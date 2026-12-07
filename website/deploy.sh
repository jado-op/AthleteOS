#!/bin/sh
# Build the website and publish it to /var/www/athleteos (Apache vhost
# athle.lejacob.dev, see deploy/athle.lejacob.dev.conf; the old name in
# deploy/athleteos.lejacob.dev.conf).
#
#   sudo sh website/deploy.sh
#
# The Apple Team ID for the Universal Link file (NFC card) is read from
# APPLE_TEAM_ID or /root/.config/athleteos/apple-team-id — never kept in the repo.
set -eu
cd "$(dirname "$0")"
if [ -z "${APPLE_TEAM_ID:-}" ] && [ -r /root/.config/athleteos/apple-team-id ]; then
  APPLE_TEAM_ID=$(tr -d ' \n' < /root/.config/athleteos/apple-team-id)
fi
export APPLE_TEAM_ID="${APPLE_TEAM_ID:-}"
node build.mjs
[ -f dist/.well-known/apple-app-site-association ] || echo "warning: no APPLE_TEAM_ID — the NFC link opens the beta page, never the app"
rsync -a --delete dist/ /var/www/athleteos/
# Two hosts, one folder: athle.lejacob.dev is the site; athleteos.lejacob.dev (the old
# name) keeps /open and the Universal Link file and sends everything else to the new
# name — but only once the new name resolves, so the site never redirects into nothing.
changed=0
install_site() { # $1 = conf name
  if ! cmp -s "deploy/$1.conf" "/etc/apache2/sites-available/$1.conf"; then
    cp "deploy/$1.conf" "/etc/apache2/sites-available/$1.conf"
    a2ensite -q "$1" >/dev/null
    changed=1
  fi
}
if [ -d /etc/apache2/sites-available ]; then
  install_site athle.lejacob.dev
  if getent hosts athle.lejacob.dev >/dev/null; then
    install_site athleteos.lejacob.dev
  else
    echo "athle.lejacob.dev doesn't resolve yet: athleteos.lejacob.dev keeps serving the site"
  fi
  if [ "$changed" = 1 ]; then
    a2enmod headers deflate proxy proxy_http >/dev/null
    apache2ctl configtest && systemctl restart apache2
    echo "apache config updated"
  fi
fi
echo "published to /var/www/athleteos"
