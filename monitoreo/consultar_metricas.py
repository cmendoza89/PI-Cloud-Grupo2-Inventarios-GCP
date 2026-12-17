#!/usr/bin/env python3
# Consulta la API de Cloud Monitoring y muestra el promedio y maximo de CPU
# y memoria de las VMs en los ultimos N minutos (evidencia desde la terminal).
import json, subprocess, sys, urllib.parse, urllib.request
from datetime import datetime, timedelta, timezone
P = "practica-gcp-ube"; MIN = int(sys.argv[1]) if len(sys.argv) > 1 else 30
tok = subprocess.check_output(["gcloud", "auth", "print-access-token"], text=True).strip()
IDS = dict(l.split() for l in subprocess.check_output(["gcloud","compute","instances","list","--format=value(id,name)"], text=True).splitlines())
fin = datetime.now(timezone.utc); ini = fin - timedelta(minutes=MIN)
def serie(filtro):
    q = urllib.parse.urlencode({"filter": filtro, "interval.startTime": ini.isoformat(),
        "interval.endTime": fin.isoformat(), "aggregation.alignmentPeriod": "60s",
        "aggregation.perSeriesAligner": "ALIGN_MEAN"})
    r = urllib.request.Request(f"https://monitoring.googleapis.com/v3/projects/{P}/timeSeries?{q}",
        headers={"Authorization": f"Bearer {tok}"})
    return json.load(urllib.request.urlopen(r)).get("timeSeries", [])
print(f"Metricas de los ultimos {MIN} minutos (Cloud Monitoring API)")
print(f"{'VM':8} {'METRICA':18} {'PROMEDIO':>9} {'MAXIMO':>9} {'MUESTRAS':>9}")
for nombre, f, esc in [("CPU %", 'metric.type="compute.googleapis.com/instance/cpu/utilization"', 100),
                       ("Memoria %", 'metric.type="agent.googleapis.com/memory/percent_used" AND metric.labels.state="used"', 1)]:
    for s in serie(f):
        vm = s["metric"]["labels"].get("instance_name") or IDS.get(s["resource"]["labels"]["instance_id"], "?")
        if vm not in ("vm-web", "vm-db"): continue
        vals = [p["value"]["doubleValue"] * esc for p in s["points"]]
        print(f"{vm:8} {nombre:18} {sum(vals)/len(vals):9.1f} {max(vals):9.1f} {len(vals):9}")
