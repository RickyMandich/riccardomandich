#!/bin/sh
set -e

chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

# Rinfresca public/build (volume condiviso con nginx) con gli asset dell'immagine
if [ -d /opt/build-assets ]; then
    mkdir -p /var/www/html/public/build
    rm -rf /var/www/html/public/build/*
    cp -a /opt/build-assets/. /var/www/html/public/build/
fi

exec "$@"
