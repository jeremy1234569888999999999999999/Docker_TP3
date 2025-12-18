#!/bin/bash
set -e

cd "$(dirname "$0")"

# docker ou sudo docker
D="docker"
$D ps >/dev/null 2>&1 || D="sudo docker"

# Vérifs (on s'attend à avoir déjà les fichiers du TP)
[ -f script/Dockerfile ]     || { echo "Manque: script/Dockerfile"; exit 1; }
[ -f config/default.conf ]   || { echo "Manque: config/default.conf"; exit 1; }
[ -f sql/create.sql ]        || { echo "Manque: sql/create.sql"; exit 1; }
[ -f src/index.php ]         || { echo "Manque: src/index.php"; exit 1; }
[ -f src/test.php ]          || { echo "Manque: src/test.php"; exit 1; }

# Nettoyage
$D rm -f http script data >/dev/null 2>&1 || true
$D network create tp3_net >/dev/null 2>&1 || true

# Build PHP (mysqli)
$D build -t tp3-php-mysqli ./script >/dev/null

# DATA (MariaDB) + init SQL
$D run -d --name data --network tp3_net \
  -e MARIADB_RANDOM_ROOT_PASSWORD=1 \
  -v "$PWD/sql:/docker-entrypoint-initdb.d:ro" \
  mariadb:latest >/dev/null

# SCRIPT (PHP-FPM)
$D run -d --name script --network tp3_net \
  -v "$PWD/src:/app" \
  tp3-php-mysqli >/dev/null

# HTTP (Nginx)
$D run -d --name http --network tp3_net \
  -p 8080:80 \
  -v "$PWD/src:/app:ro" \
  -v "$PWD/config/default.conf:/etc/nginx/conf.d/default.conf:ro" \
  nginx:1.29 >/dev/null

echo "OK: http://localhost:8080/"
echo "OK: http://localhost:8080/test.php"
$D ps
