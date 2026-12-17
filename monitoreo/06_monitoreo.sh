#!/bin/bash
# 6. Cloud Monitoring: canal de notificacion, uptime check, alertas y panel
P=practica-gcp-ube
IP=$(gcloud compute instances describe vm-web --zone=us-central1-a \
     --format="value(networkInterfaces[0].accessConfigs[0].natIP)")

# Canal de notificacion por correo
CANAL=$(gcloud beta monitoring channels create --display-name="Correo del grupo" \
  --type=email --channel-labels=email_address=inubetec@gmail.com --format="value(name)")

# Uptime check: revisa cada minuto que la pagina responda desde varias regiones
gcloud monitoring uptime create uptime-web-inventarios --resource-type=uptime-url \
  --resource-labels=host=$IP,project_id=$P --path=/ --period=1 --timeout=10

# Alerta de CPU alta
gcloud alpha monitoring policies create --policy-from-file=alerta-cpu.json \
  --notification-channels=$CANAL

# Alerta de sitio caido (usa el ID del uptime check)
CHECK=$(gcloud monitoring uptime list-configs --filter="displayName=uptime-web-inventarios" \
  --format="value(name.basename())")
sed "s/CHECK_ID/$CHECK/" alerta-sitio-caido.json > /tmp/alerta-sitio.json
gcloud alpha monitoring policies create --policy-from-file=/tmp/alerta-sitio.json \
  --notification-channels=$CANAL

# Panel (dashboard) personalizado
gcloud monitoring dashboards create --config-from-file=dashboard.json
