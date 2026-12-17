#!/usr/bin/env python3
# Lista las alertas (incidentes) abiertas o cerradas de Cloud Monitoring usando la API REST.
import json, subprocess, urllib.request
P = "practica-gcp-ube"
tok = subprocess.check_output(["gcloud", "auth", "print-access-token"], text=True).strip()
req = urllib.request.Request(f"https://monitoring.googleapis.com/v3/projects/{P}/alerts?pageSize=10",
                             headers={"Authorization": f"Bearer {tok}"})
alertas = json.load(urllib.request.urlopen(req)).get("alerts", [])
if not alertas:
    print("No hay alertas registradas todavia")
for a in alertas:
    print("Politica :", a.get("policy", {}).get("displayName"))
    print("Estado   :", a.get("state"))
    print("Recurso  :", a.get("resource", {}).get("labels", {}).get("instance_id", "-"),
          "| metrica:", a.get("metric", {}).get("type"))
    print("Abierta  :", a.get("openTime"), "| Cerrada:", a.get("closeTime", "-"))
    print("-" * 70)
