#!/bin/bash
# Script de inicio de vm-web: Apache + PHP + aplicacion de inventarios + Ops Agent
apt-get update
apt-get install -y apache2 php libapache2-mod-php php-mysql
rm -f /var/www/html/index.html
curl -s -H "Metadata-Flavor: Google" \
  "http://metadata.google.internal/computeMetadata/v1/instance/attributes/app-php" \
  > /var/www/html/index.php
systemctl restart apache2

curl -sSO https://dl.google.com/cloudagents/add-google-cloud-ops-agent-repo.sh
bash add-google-cloud-ops-agent-repo.sh --also-install
