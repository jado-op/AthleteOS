#!/bin/sh
# Weekly restore test: decrypts the newest nightly backup and loads it into a
# throwaway Postgres container with no network, then checks that the tables
# came back. Production is never touched. Writes one line to
# /root/.config/fitness-ops/restore-test.status ("ok …" or the failure);
# the watchdog phones the owner when it isn't "ok".
# Cron (root): 45 4 * * 0 /root/fitness/backend/deploy/restore-test.sh >> /var/log/fitness-restore-test.log 2>&1
set -u
umask 077
CONF=/root/.config/fitness-backup
STATUS=/root/.config/fitness-ops/restore-test.status
NAME=athleteos-restore-test
STAMP=$(date -u +%FT%TZ)
fail() { echo "$STAMP FAILED: $1"; echo "failed $STAMP: $1" > "$STATUS"; docker rm -f "$NAME" >/dev/null 2>&1; exit 1; }

latest=$(ls -t /root/backups/fitness/athleteos-*.sql.gz.gpg 2>/dev/null | head -1)
[ -n "$latest" ] || fail "no backup file"

docker rm -f "$NAME" >/dev/null 2>&1
docker run -d --name "$NAME" --network none -e POSTGRES_PASSWORD=restoretest -e POSTGRES_USER=athlete \
  -e POSTGRES_DB=restore postgres:16-alpine >/dev/null || fail "could not start the throwaway database"
i=0
until docker exec "$NAME" pg_isready -q -U athlete -d restore 2>/dev/null; do
  i=$((i+1)); [ $i -lt 60 ] || fail "throwaway database did not start"; sleep 1
done
sleep 2

gpg --batch --quiet --decrypt --passphrase-file "$CONF/passphrase" "$latest" 2>/dev/null | gunzip \
  | docker exec -i "$NAME" psql -q -v ON_ERROR_STOP=1 -U athlete -d restore >/dev/null 2>/tmp/restore-test.err \
  || fail "restore of $(basename "$latest") failed: $(tail -1 /tmp/restore-test.err)"
rm -f /tmp/restore-test.err

q() { docker exec "$NAME" psql -tA -U athlete -d restore -c "$1"; }
tables=$(q "select count(*) from information_schema.tables where table_schema='public'")
[ "${tables:-0}" -ge 20 ] || fail "only ${tables:-0} tables came back"
athletes=$(q 'select count(*) from "Athlete"') || fail "Athlete table unreadable"
migrations=$(q 'select count(*) from "_prisma_migrations"') || fail "migration table unreadable"

docker rm -f "$NAME" >/dev/null
echo "$STAMP ok $(basename "$latest"): $tables tables, $athletes athletes, $migrations migrations"
echo "ok $STAMP $(basename "$latest"): $tables tables, $athletes athletes" > "$STATUS"
