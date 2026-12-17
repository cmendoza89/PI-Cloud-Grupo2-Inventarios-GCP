#!/bin/bash
# 9. Prueba de carga: 3000 peticiones HTTP con 50 conexiones en paralelo (curl + xargs)
IP=$(gcloud compute instances describe vm-web --zone=us-central1-a --format="value(networkInterfaces[0].accessConfigs[0].natIP)")
N=3000; C=50
INI=$(date +%s.%N)
seq $N | xargs -P $C -I{} curl -s -o /dev/null -w "%{http_code} %{time_total}\n" http://$IP/ > /tmp/carga.txt
FIN=$(date +%s.%N)
echo "Peticiones enviadas : $N  (concurrencia $C)"
echo "Respuestas HTTP 200 : $(grep -c '^200 ' /tmp/carga.txt)"
echo "Errores (no 200)    : $(grep -vc '^200 ' /tmp/carga.txt)  $(grep -v '^200 ' /tmp/carga.txt | cut -d' ' -f1 | sort | uniq -c | awk '{printf "[codigo %s: %s] ", $2, $1}')"
T=$(awk -v a=$INI -v b=$FIN 'BEGIN{print b-a}')
awk '{print $2*1000}' /tmp/carga.txt | sort -n | awk -v t="$T" '
 {a[NR]=$1; s+=$1} END {
  printf "Tiempo total        : %.1f s\n", t
  printf "Peticiones/segundo  : %.1f\n", NR/t
  printf "Tiempo promedio     : %.0f ms\n", s/NR
  printf "Mediana (p50)       : %.0f ms\n", a[int(NR*0.50)]
  printf "Percentil 95        : %.0f ms\n", a[int(NR*0.95)]
  printf "Maximo              : %.0f ms\n", a[NR] }'
