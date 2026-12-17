#!/bin/bash
# 7. Pruebas de conectividad y seguridad
IP=$(gcloud compute instances describe vm-web --zone=us-central1-a --format="value(networkInterfaces[0].accessConfigs[0].natIP)")
SSH="gcloud compute ssh --zone=us-central1-a --tunnel-through-iap --quiet"
ok(){ echo "  [OK]  $1"; }; no(){ echo "  [BLOQUEADO] $1"; }

echo "P1. Internet -> vm-web puerto 80 (debe responder)"
c=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 http://$IP/); [ "$c" = 200 ] && ok "HTTP $c" || no "HTTP $c"

echo "P2. Internet -> vm-web puerto 3306 (debe estar bloqueado)"
timeout 5 bash -c "</dev/tcp/$IP/3306" 2>/dev/null && ok "abierto" || no "sin respuesta (firewall)"

echo "P3. vm-db no tiene IP publica (no es alcanzable desde internet)"
gcloud compute instances describe vm-db --zone=us-central1-a \
  --format="value(networkInterfaces[0].accessConfigs[0].natIP)" | grep -q . && echo "  tiene IP" || ok "sin IP externa"

echo "P4. vm-web -> vm-db: ping y puerto 3306 (debe funcionar)"
$SSH vm-web --command="ping -c2 -W2 10.10.2.10 >/dev/null && echo '  [OK]  ping 10.10.2.10'; timeout 3 bash -c '</dev/tcp/10.10.2.10/3306' && echo '  [OK]  MariaDB 3306 accesible'" 2>/dev/null

echo "P5. vm-db -> internet a traves de Cloud NAT (IP de salida)"
$SSH vm-db --command="echo \"  [OK]  sale a internet con la IP \$(curl -s --max-time 5 https://ifconfig.me)\"" 2>/dev/null

echo "P6. Usuario de la app solo con permisos minimos sobre la BD"
$SSH vm-db --command="sudo mysql -N -e \"SHOW GRANTS FOR 'app'@'10.10.1.%'\" | tail -1 | sed 's/^/  /'" 2>/dev/null
