#!/bin/bash
# 4. Cuenta de servicio con permisos minimos y bucket de respaldos
P=practica-gcp-ube
SA=sa-inventarios@$P.iam.gserviceaccount.com

gcloud iam service-accounts create sa-inventarios --display-name="SA app inventarios"
for R in roles/logging.logWriter roles/monitoring.metricWriter; do
  gcloud projects add-iam-policy-binding $P --member=serviceAccount:$SA --role=$R --condition=None -q
done

gcloud storage buckets create gs://$P-respaldos --location=us-central1 \
  --default-storage-class=STANDARD --uniform-bucket-level-access \
  --lifecycle-file=ciclo-vida.json

# La SA solo puede escribir/leer objetos en este bucket (no en todo el proyecto)
gcloud storage buckets add-iam-policy-binding gs://$P-respaldos \
  --member=serviceAccount:$SA --role=roles/storage.objectAdmin
