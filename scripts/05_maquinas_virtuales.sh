#!/bin/bash
# 5. Maquinas virtuales en Compute Engine
SA=sa-inventarios@practica-gcp-ube.iam.gserviceaccount.com

# Base de datos: subred privada, SIN IP publica, IP interna fija
gcloud compute instances create vm-db --zone=us-central1-a --machine-type=e2-small \
  --subnet=subred-datos --private-network-ip=10.10.2.10 --no-address \
  --image-family=debian-12 --image-project=debian-cloud --boot-disk-size=10GB \
  --tags=bd --service-account=$SA --scopes=cloud-platform \
  --metadata-from-file=startup-script=startup-db.sh

# Servidor web: subred publica, con IP externa y etiqueta "web"
gcloud compute instances create vm-web --zone=us-central1-a --machine-type=e2-small \
  --subnet=subred-frontend --private-network-ip=10.10.1.10 \
  --image-family=debian-12 --image-project=debian-cloud --boot-disk-size=10GB \
  --tags=web --service-account=$SA --scopes=cloud-platform \
  --metadata-from-file=startup-script=startup-web.sh,app-php=../app/index.php
