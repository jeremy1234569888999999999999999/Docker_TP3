#!/bin/bash
set -e

# se placer dans le dossier de l'étape 1
cd "$(dirname "$0")"

# dossiers
mkdir -p src config

# fichiers (créés seulement s'ils n'existent pas déjà)
if [ ! -f src/index.php ]; then
  cat > src/index.php <<'EOF'
<?php
phpinfo();
EOF
fi

if [ ! -f config/default.conf ]; then
  cat > config/default.conf <<'EOF'
server {
  listen 80;
  server_name _;
  root /app;
  index index.php;

  location / {
    try_files $uri $uri/ /index.php?$args;
  }

  location ~ \.php$ {
    include fastcgi_params;
    fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
    fastcgi_pass script:9000;
  }
}
EOF
fi

# docker ou sudo docker (si pas les droits sur /var/run/docker.sock)
DOCKER="docker"
$DOCKER ps >/dev/null 2>&1 || DOCKER="sudo docker"

# nettoyage + réseau
$DOCKER rm -f http script >/dev/null 2>&1 || true
$DOCKER network create tp3_net >/dev/null 2>&1 || true

# conteneur PHP-FPM
$DOCKER run -d --name script --network tp3_net \
  -v "$PWD/src:/app" \
  php:8.2-fpm

# conteneur Nginx
$DOCKER run -d --name http --network tp3_net \
  -p 8080:80 \
  -v "$PWD/src:/app:ro" \
  -v "$PWD/config/default.conf:/etc/nginx/conf.d/default.conf:ro" \
  nginx:1.29

echo "OK -> http://localhost:8080/"

