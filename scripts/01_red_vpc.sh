#!/bin/bash
# 1. Red VPC personalizada con dos subredes (web pública y datos privada)
gcloud compute networks create vpc-inventarios --subnet-mode=custom

gcloud compute networks subnets create subred-frontend \
  --network=vpc-inventarios --region=us-central1 --range=10.10.1.0/24

gcloud compute networks subnets create subred-datos \
  --network=vpc-inventarios --region=us-central1 --range=10.10.2.0/24 \
  --enable-private-ip-google-access
