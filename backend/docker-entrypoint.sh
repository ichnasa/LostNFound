#!/usr/bin/env bash
set -e

PORT="${PORT:-8080}"

if [ ! -f /var/www/html/.env ]; then
  cat > /var/www/html/.env <<EOF
CI_ENVIRONMENT = ${CI_ENVIRONMENT:-production}
app.baseURL = '${APP_BASE_URL:-http://localhost:8080/}'
database.default.hostname = ${DB_HOST:-127.0.0.1}
database.default.database = ${DB_DATABASE:-lost_and_found_kampus}
database.default.username = ${DB_USERNAME:-root}
database.default.password = ${DB_PASSWORD:-}
database.default.DBDriver = ${DB_DRIVER:-MySQLi}
database.default.DBPrefix =
database.default.port = ${DB_PORT:-3306}
EOF
fi

sed -ri "s/Listen 80/Listen ${PORT}/g" /etc/apache2/ports.conf
sed -ri "s/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/g" /etc/apache2/sites-available/000-default.conf

php spark migrate --force || true
chown -R www-data:www-data /var/www/html/writable /var/www/html/public/uploads

exec apache2-foreground
