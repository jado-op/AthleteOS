#!/bin/sh
# Brings AthleteOS back on the server it shares with the Hunting Game backend,
# after its folder was deleted: the backend (Docker Compose + Postgres) at
# https://api.lejacob.dev/athleteos (and the old /fitness path), the website
# athleteos.lejacob.dev and the server jobs. The Hunting Game is never
# touched: its vhost only gains one Include line for AthleteOS's paths.
#
#   sudo sh restore-on-server.sh          # look only: what is still there (changes nothing)
#   sudo sh restore-on-server.sh run      # restore
#
# What it keeps when it can (so no data is lost and nobody is signed out):
#   - the database volume (student-athlete_db-data) — never deleted;
#   - passwords and keys from the still-existing API container (docker inspect,
#     docker cp), when backend/.env is gone;
#   - a dump of the database before anything changes (/root/backups/).
set -eu

MODE=${1:-check}
ROOT=/root/fitness
REPO_URL=${REPO_URL:-https://github.com/jado-op/athleteos.git}
API=student-athlete-api-1
DB=student-athlete-db-1
VOLUME=student-athlete_db-data
STAMP=$(date -u +%Y%m%dT%H%M%SZ)

say() { printf '\n== %s\n' "$*"; }
die() { printf '\nSTOP: %s\n' "$*" >&2; exit 1; }
has_container() { docker inspect "$1" >/dev/null 2>&1; }
running() { [ "$(docker inspect -f '{{.State.Running}}' "$1" 2>/dev/null)" = true ]; }
api_vhost() { grep -lE '^[[:space:]]*ServerName[[:space:]]+api\.lejacob\.dev' /etc/apache2/sites-available/*.conf 2>/dev/null | head -1; }

[ "$(id -u)" = 0 ] || die "run as root: sudo sh $0 $MODE"
command -v docker >/dev/null || die "docker is not installed"

# ---------------------------------------------------------------- look
say "What is there now"
printf 'code folder      %s\n' "$( [ -d "$ROOT/.git" ] && echo "$ROOT (git)" || { [ -d "$ROOT" ] && echo "$ROOT (no git)" || echo missing; })"
printf 'backend/.env     %s\n' "$( [ -f "$ROOT/backend/.env" ] && echo present || echo missing)"
printf 'API container    %s\n' "$(has_container $API && docker inspect -f '{{.State.Status}}' $API || echo missing)"
printf 'DB container     %s\n' "$(has_container $DB && docker inspect -f '{{.State.Status}}' $DB || echo missing)"
printf 'DB volume        %s\n' "$(docker volume inspect $VOLUME >/dev/null 2>&1 && echo "present ($VOLUME)" || echo missing)"
printf 'API on :8421     %s\n' "$(curl -fs -m 5 http://127.0.0.1:8421/health 2>/dev/null || echo 'no answer')"
V=$(api_vhost || true)
printf 'api vhost        %s\n' "${V:-not found}"
if [ -n "$V" ]; then
  printf '  /athleteos     %s\n' "$(grep -q 'athleteos-locations.conf' "$V" && echo included || echo 'not yet')"
  printf '  /fitness       %s\n' "$(grep -q '"/fitness"' "$V" && echo 'own block' || echo 'none in vhost')"
fi
printf 'website vhost    %s\n' "$( [ -f /etc/apache2/sites-available/athleteos.lejacob.dev.conf ] && echo present || echo missing)"
printf 'website files    %s\n' "$( [ -f /var/www/athleteos/index.html ] && echo present || echo missing)"
printf 'node             %s\n' "$(node -v 2>/dev/null || echo missing)"
printf 'cron jobs        %s\n' "$(crontab -l 2>/dev/null | grep -c "$ROOT/backend/deploy" || true)"
[ "$MODE" = run ] || { printf '\nNothing changed. Restore with: sudo sh %s run\n' "$0"; exit 0; }

# ---------------------------------------------------------------- safety copy
say "Safety copy of the database"
mkdir -p /root/backups && chmod 700 /root/backups
if running $DB; then
  docker exec $DB sh -c 'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" --no-owner' | gzip -9 > "/root/backups/athleteos-before-restore-$STAMP.sql.gz"
  ls -lh "/root/backups/athleteos-before-restore-$STAMP.sql.gz"
else
  echo "database container not running: no dump (the volume itself is kept)"
fi

# ---------------------------------------------------------------- code
say "Code in $ROOT"
command -v git >/dev/null || { apt-get update -qq && apt-get install -y -qq git >/dev/null; }
if [ -d "$ROOT/.git" ]; then
  git -C "$ROOT" pull --ff-only
else
  tmp=$(mktemp -d)
  git clone -q "$REPO_URL" "$tmp/repo"
  mkdir -p "$ROOT"
  cp -an "$tmp/repo/." "$ROOT/"   # never overwrites what is still there (.env, secrets)
  rm -rf "$tmp"
  git -C "$ROOT" reset -q --hard origin/master
fi
cd "$ROOT/backend"
mkdir -p secrets

# ---------------------------------------------------------------- .env and keys
say "backend/.env and keys"
RESET_DB_PASSWORD=no
if [ ! -f .env ]; then
  umask 077
  if has_container $API; then
    echo "taking passwords and settings from the existing API container"
    docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' $API > "/root/backups/api-env-$STAMP"
    url=$(grep '^DATABASE_URL=' "/root/backups/api-env-$STAMP" | cut -d= -f2-)
    # postgresql://USER:PASSWORD@db:5432/DB?schema=public
    user=$(printf '%s' "$url" | sed -E 's#^postgresql://([^:]+):.*#\1#')
    pass=$(printf '%s' "$url" | sed -E 's#^postgresql://[^:]+:([^@]*)@.*#\1#')
    name=$(printf '%s' "$url" | sed -E 's#^.*/([^/?]+)(\?.*)?$#\1#')
    {
      echo "POSTGRES_USER=$user"
      echo "POSTGRES_PASSWORD=$pass"
      echo "POSTGRES_DB=$name"
      echo "API_PORT=8421"
      grep -E '^(SESSION_SECRET|APPLE_BUNDLE_ID|APPLE_SIWA_KEY_ID|APPLE_SIWA_TEAM_ID|APPLE_SIWA_PRIVATE_KEY_PATH|APNS_KEY_ID|APNS_TEAM_ID|APNS_PRIVATE_KEY_PATH|APPLE_APP_IDS|APP_STORE_ID|PACKS_DIR)=' "/root/backups/api-env-$STAMP" || true
      echo "PUBLIC_BASE_URL=https://api.lejacob.dev/athleteos"
      echo "APP_VERSION=dev"
    } > .env
    grep -q '^SESSION_SECRET=.' .env || die "the old container had no SESSION_SECRET; check /root/backups/api-env-$STAMP"
  else
    echo "no old API container: new .env (everyone signs in again once)"
    {
      echo "POSTGRES_USER=athlete"
      echo "POSTGRES_PASSWORD=$(openssl rand -hex 32)"
      echo "POSTGRES_DB=student_athlete"
      echo "API_PORT=8421"
      echo "SESSION_SECRET=$(openssl rand -base64 48 | tr -d '\n')"
      echo "APPLE_BUNDLE_ID=com.studentathlete.app"
      echo "PUBLIC_BASE_URL=https://api.lejacob.dev/athleteos"
      echo "APP_VERSION=dev"
    } > .env
    # An old database without its password: give it the new one.
    docker volume inspect $VOLUME >/dev/null 2>&1 && RESET_DB_PASSWORD=yes
  fi
  umask 022
fi
grep -q '^API_PORT=8421$' .env || die "backend/.env must say API_PORT=8421 (Apache sends /athleteos there)"
grep -q '^PUBLIC_BASE_URL=' .env || echo "PUBLIC_BASE_URL=https://api.lejacob.dev/athleteos" >> .env
sed -i "s/^APP_VERSION=.*/APP_VERSION=$(git rev-parse --short HEAD)/" .env
if [ -z "$(ls secrets 2>/dev/null)" ] && has_container $API; then
  docker cp "$API:/run/secrets/siwa/." secrets/ 2>/dev/null && echo "keys copied from the old container: $(ls secrets | tr '\n' ' ')" || echo "no keys in the old container"
fi

# ---------------------------------------------------------------- run
say "Backend"
docker compose up -d db
for _ in $(seq 1 40); do
  docker compose exec -T db sh -c 'pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB"' >/dev/null 2>&1 && break
  sleep 2
done
if [ "$RESET_DB_PASSWORD" = yes ]; then
  echo "setting the database password from the new .env"
  pass=$(grep '^POSTGRES_PASSWORD=' .env | cut -d= -f2-)
  printf "ALTER USER \"%s\" PASSWORD '%s';\n" "$(grep '^POSTGRES_USER=' .env | cut -d= -f2-)" "$pass" \
    | docker compose exec -T db sh -c 'psql -q -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
fi
docker compose up -d --build
ok=no
for _ in $(seq 1 60); do curl -fs -m 5 http://127.0.0.1:8421/health >/dev/null 2>&1 && { ok=yes; break; }; sleep 3; done
[ "$ok" = yes ] || die "the API does not answer on 127.0.0.1:8421 — see: cd $ROOT/backend && docker compose logs --tail 80 api"
echo "API: $(curl -fs http://127.0.0.1:8421/health)"

# ---------------------------------------------------------------- Apache
say "Apache: /athleteos in the shared api.lejacob.dev vhost"
V=$(api_vhost || true)
[ -n "$V" ] || die "no Apache site with ServerName api.lejacob.dev found; the Hunting Game vhost should be there"
cp "$ROOT/backend/deploy/apache/athleteos-locations.conf" /etc/apache2/athleteos-locations.conf
if ! grep -q 'athleteos-locations.conf' "$V"; then
  cp "$V" "/root/backups/$(basename "$V").$STAMP"
  python3 - "$V" <<'PY'
import re, sys
path = sys.argv[1]
lines = open(path).read().split('\n')
include = '    Include /etc/apache2/athleteos-locations.conf'
in443, done, out = False, False, []
for line in lines:
    if re.match(r'\s*<VirtualHost\s+[^>]*:443\s*>', line):
        in443 = True
    if in443 and not done and (re.match(r'\s*ProxyPass\s+/\s', line) or re.match(r'\s*<Location\s+"?/"?\s*>', line) or re.match(r'\s*</VirtualHost>', line)):
        out.append(include)
        done = True
    if re.match(r'\s*</VirtualHost>', line):
        in443 = False
    out.append(line)
if not done:
    sys.exit('no :443 VirtualHost for api.lejacob.dev found')
open(path, 'w').write('\n'.join(out))
PY
  # The old snippet's own /fitness block would double the include's; take it out.
  python3 - "$V" <<'PY'
import re, sys
path = sys.argv[1]
s = open(path).read()
s = re.sub(r'\n[ \t]*<Location "/fitness">\s*\n[ \t]*ProxyPass "http://127\.0\.0\.1:8421"\s*\n[ \t]*ProxyPassReverse "http://127\.0\.0\.1:8421"\s*\n[ \t]*</Location>[ \t]*', '', s)
open(path, 'w').write(s)
PY
  if ! apache2ctl configtest; then
    cp "/root/backups/$(basename "$V").$STAMP" "$V"
    die "Apache config test failed — the vhost was put back as it was"
  fi
  echo "added to $V (copy of the old file in /root/backups/)"
else
  echo "already included"
fi

say "Apache: website athleteos.lejacob.dev"
site=/etc/apache2/sites-available/athleteos.lejacob.dev.conf
if [ ! -f "$site" ]; then
  for f in /etc/apache2/cloudflare-ips.conf /etc/cloudflare/origindev.pem /etc/cloudflare/origindev.key /etc/cloudflare/origin_ca_rsa_root.pem; do
    [ -s "$f" ] || die "$f is missing (the website vhost needs it; the api vhost shows what this server uses instead)"
  done
  cp "$ROOT/website/deploy/athleteos.lejacob.dev.conf" "$site"
  a2ensite -q athleteos.lejacob.dev >/dev/null
fi
a2enmod -q proxy proxy_http ssl headers deflate >/dev/null
apache2ctl configtest
systemctl restart apache2   # restart, never reload, on this server

say "Website"
if ! command -v node >/dev/null || [ "$(node -p 'process.versions.node.split(".")[0]')" -lt 20 ]; then
  curl -fsSL https://deb.nodesource.com/setup_22.x | bash - >/dev/null
  apt-get install -y -qq nodejs >/dev/null
fi
command -v rsync >/dev/null || apt-get install -y -qq rsync >/dev/null
mkdir -p /var/www/athleteos
[ -s /root/.config/athleteos/apple-team-id ] || echo "note: /root/.config/athleteos/apple-team-id missing — the NFC link only opens the beta page"
sh "$ROOT/website/deploy.sh"

say "Server jobs"
add_cron() { crontab -l 2>/dev/null | grep -qF "$2" || { crontab -l 2>/dev/null; echo "$1 $2"; } | crontab -; }
if [ -s /root/.config/fitness-backup/passphrase ]; then
  add_cron "15 3 * * *" "$ROOT/backend/deploy/backup.sh >> /var/log/fitness-backup.log 2>&1"
  echo "nightly backup: on"
else echo "nightly backup: off (/root/.config/fitness-backup/passphrase missing)"; fi
if [ -s /root/.config/fitness-ops/alert-email ] && [ -x /usr/sbin/sendmail ]; then
  add_cron "*/5 * * * *" "$ROOT/backend/deploy/uptime.sh"
  add_cron "*/10 * * * *" "/usr/bin/python3 $ROOT/backend/deploy/parent-emails.py >> /var/log/fitness-parent-emails.log 2>&1"
  echo "uptime check and parent emails: on"
else echo "uptime check and parent emails: off (needs /root/.config/fitness-ops/alert-email and sendmail)"; fi

say "Check through Apache"
for path in /athleteos/health /fitness/health /; do
  printf '  api.lejacob.dev%-18s %s\n' "$path" "$(curl -sk -o /dev/null -w '%{http_code}' --resolve api.lejacob.dev:443:127.0.0.1 "https://api.lejacob.dev$path")"
done
printf '  athleteos.lejacob.dev/       %s\n' "$(curl -sk -o /dev/null -w '%{http_code}' --resolve athleteos.lejacob.dev:443:127.0.0.1 https://athleteos.lejacob.dev/)"
echo "(\"/\" is the Hunting Game — it should answer as before.)"
say "Done"
