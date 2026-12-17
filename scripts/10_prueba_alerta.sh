#!/bin/bash
# 10. Prueba de la alerta de CPU: se fuerza la CPU de vm-web al 100% durante 7 minutos
gcloud compute ssh vm-web --zone=us-central1-a --tunnel-through-iap --quiet --command="
sudo apt-get install -y -qq stress-ng >/dev/null 2>&1
nohup stress-ng --cpu 0 --timeout 420s >/dev/null 2>&1 &
echo 'stress-ng iniciado en' \$(hostname) 'por 7 minutos'"
