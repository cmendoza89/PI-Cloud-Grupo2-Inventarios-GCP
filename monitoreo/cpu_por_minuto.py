#!/usr/bin/env python3
# Muestra el uso de CPU de vm-web minuto a minuto (API de Cloud Monitoring)
import json, subprocess, sys, urllib.parse, urllib.request
from datetime import datetime, timedelta, timezone
P = "practica-gcp-ube"; MIN = int(sys.argv[1]) if len(sys.argv) > 1 else 20
tok = subprocess.check_output(["gcloud", "auth", "print-access-token"], text=True).strip()
fin = datetime.now(timezone.utc); ini = fin - timedelta(minutes=MIN)
q = urllib.parse.urlencode({"filter": 'metric.type="compute.googleapis.com/instance/cpu/utilization" AND metric.labels.instance_name="vm-web"',
    "interval.startTime": ini.isoformat(), "interval.endTime": fin.isoformat()})
r = urllib.request.Request(f"https://monitoring.googleapis.com/v3/projects/{P}/timeSeries?{q}", headers={"Authorization": f"Bearer {tok}"})
print("HORA (UTC)  CPU vm-web   (umbral de alerta: 80 %)")
for s in json.load(urllib.request.urlopen(r)).get("timeSeries", []):
    for p in reversed(s["points"]):
        v = p["value"]["doubleValue"] * 100
        print(f"{p['interval']['endTime'][11:16]}       {v:6.1f} %  {'#' * min(40, int(v / 5))}{'  <-- sobre el umbral' if v > 80 else ''}")
