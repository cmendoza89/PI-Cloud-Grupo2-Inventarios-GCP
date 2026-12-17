#!/bin/bash
# 8. Prueba del respaldo automatico hacia Cloud Storage
gcloud compute ssh vm-db --zone=us-central1-a --tunnel-through-iap --quiet \
  --command="sudo /usr/local/bin/respaldo.sh; cat /etc/cron.d/respaldo-inventario" 2>/dev/null
gcloud storage ls -l gs://practica-gcp-ube-respaldos/respaldos/
