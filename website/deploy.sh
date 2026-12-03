#!/bin/sh
# Build the website and publish it to /var/www/athleteos (Apache vhost
# athleteos.lejacob.dev, see deploy/athleteos.lejacob.dev.conf).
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
if [ -f /etc/apache2/sites-available/athleteos.lejacob.dev.conf ]; then
  if ! cmp -s deploy/athleteos.lejacob.dev.conf /etc/apache2/sites-available/athleteos.lejacob.dev.conf; then
    cp deploy/athleteos.lejacob.dev.conf /etc/apache2/sites-available/athleteos.lejacob.dev.conf
    a2enmod headers deflate >/dev/null
    apache2ctl configtest && systemctl restart apache2
    echo "apache config updated"
  fi
fi
echo "published to /var/www/athleteos"
