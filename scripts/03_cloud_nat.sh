#!/bin/bash
# 3. Cloud NAT: la VM de base de datos no tiene IP publica,
#    pero necesita salir a internet para instalar paquetes y actualizaciones
gcloud compute routers create router-inventarios \
  --network=vpc-inventarios --region=us-central1

gcloud compute routers nats create nat-inventarios --router=router-inventarios \
  --region=us-central1 --nat-all-subnet-ip-ranges --auto-allocate-nat-external-ips
