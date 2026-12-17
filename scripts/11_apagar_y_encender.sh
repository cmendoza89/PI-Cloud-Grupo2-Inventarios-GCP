#!/bin/bash
# 11. Ahorro de costos: apagar o encender el sistema completo
#   bash 11_apagar_y_encender.sh apagar
#   bash 11_apagar_y_encender.sh encender
POL=$(gcloud alpha monitoring policies list --format="value(name)")
if [ "$1" = "apagar" ]; then
  gcloud compute instances stop vm-web vm-db --zone=us-central1-a
  for p in $POL; do gcloud alpha monitoring policies update $p --no-enabled -q >/dev/null; done
  echo "VMs detenidas y alertas pausadas (solo se cobra el disco)"
else
  gcloud compute instances start vm-db vm-web --zone=us-central1-a
  for p in $POL; do gcloud alpha monitoring policies update $p --enabled -q >/dev/null; done
  echo "VMs encendidas y alertas activas"
fi
gcloud compute instances list --filter="name=(vm-web vm-db)" --format="table(name,status)"
