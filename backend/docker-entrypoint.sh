#!/usr/bin/env bash
set -e

PORT="${PORT:-8080}"

if [ ! -f /var/www/html/.env ]; then
  cat > /var/www/html/.env <<EOF
CI_ENVIRONMENT = ${CI_ENVIRONMENT:-production}
app.baseURL = '${APP_BASE_URL:-http://localhost:8080/}'
database.default.database = ${DB_DATABASE:-database.sqlite}
database.default.DBDriver = ${DB_DRIVER:-SQLite3}
database.default.DBPrefix =
EOF
fi

sed -ri "s/Listen 80/Listen ${PORT}/g" /etc/apache2/ports.conf
sed -ri "s/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/g" /etc/apache2/sites-available/000-default.conf

php spark migrate --force || true
chown -R www-data:www-data /var/www/html/writable /var/www/html/public/uploads

exec apache2-foreground
