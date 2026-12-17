#!/bin/bash
# 2. Reglas de firewall (todo lo que no se permite queda bloqueado)
# HTTP desde internet solo hacia el servidor web
gcloud compute firewall-rules create fw-permitir-http --network=vpc-inventarios \
  --direction=INGRESS --allow=tcp:80 --source-ranges=0.0.0.0/0 --target-tags=web

# SSH solo a traves de Identity-Aware Proxy (rango oficial de Google)
gcloud compute firewall-rules create fw-permitir-ssh-iap --network=vpc-inventarios \
  --direction=INGRESS --allow=tcp:22 --source-ranges=35.235.240.0/20

# MySQL/MariaDB solo desde el servidor web hacia la base de datos
gcloud compute firewall-rules create fw-web-a-bd --network=vpc-inventarios \
  --direction=INGRESS --allow=tcp:3306 --source-tags=web --target-tags=bd

# Ping entre las subredes internas (diagnostico)
gcloud compute firewall-rules create fw-icmp-interno --network=vpc-inventarios \
  --direction=INGRESS --allow=icmp --source-ranges=10.10.0.0/16
