# Proyecto Integrador – Computación en la Nube (Grupo 2)

**Sistema de Inventarios en Google Cloud Platform**

Integrantes: Mendoza Cristhian · Olmedo Derick · Vaca Camilo · Carrión Antonio
Universidad Bolivariana del Ecuador – Diciembre 2026

## Descripción
Aplicación web de inventarios (PHP + MariaDB) desplegada en Google Cloud con una
arquitectura de dos capas:

| Componente | Detalle |
|---|---|
| Red | VPC `vpc-inventarios` (modo personalizado) con `subred-frontend` 10.10.1.0/24 y `subred-datos` 10.10.2.0/24 |
| Cómputo | `vm-web` (Apache + PHP, IP pública) y `vm-db` (MariaDB, **sin IP pública**), ambas e2-small Debian 12 |
| Seguridad | Firewall con mínimo acceso (80 al web, 3306 solo web→bd, SSH solo por IAP), Cloud NAT, cuenta de servicio con permisos mínimos |
| Almacenamiento | Bucket `practica-gcp-ube-respaldos` con ciclo de vida (30 d → Nearline, 90 d → Coldline, 365 d → eliminar) y respaldo diario por cron |
| Monitoreo | Ops Agent, uptime check, alertas de CPU y sitio caído con aviso por correo, panel con 4 gráficos |

![Arquitectura](capturas/00-arquitectura.png)

## Estructura del repositorio
```
app/index.php                 Aplicación web de inventarios
scripts/01_red_vpc.sh         VPC y subredes
scripts/02_firewall.sh        Reglas de firewall
scripts/03_cloud_nat.sh       Cloud Router + Cloud NAT
scripts/04_storage_iam.sh     Cuenta de servicio y bucket con ciclo de vida
scripts/ciclo-vida.json       Política de ciclo de vida del bucket
scripts/05_maquinas_virtuales.sh  Creación de vm-db y vm-web
scripts/startup-db.sh         Instalación de MariaDB, datos y respaldo automático
scripts/startup-web.sh        Instalación de Apache/PHP y despliegue de la app
scripts/07..10_*.sh           Pruebas: seguridad, respaldo, carga y alerta
scripts/11_apagar_y_encender.sh  Apagar/encender VMs y pausar/activar alertas
monitoreo/06_monitoreo.sh     Canal de correo, uptime check, alertas y panel
monitoreo/*.json              Definición de alertas y del panel
monitoreo/*.py                Consultas a la API de Cloud Monitoring
capturas/                     Evidencias de la implementación
```

## Cómo desplegarlo
Desde Cloud Shell, en el proyecto de GCP:
```bash
cd scripts
bash 01_red_vpc.sh && bash 02_firewall.sh && bash 03_cloud_nat.sh
bash 04_storage_iam.sh && bash 05_maquinas_virtuales.sh
cd ../monitoreo && bash 06_monitoreo.sh
```
Para ahorrar costos cuando no se usa:
```bash
bash scripts/11_apagar_y_encender.sh apagar     # y "encender" para volver a usarlo
```

## Resultados de las pruebas
- Conectividad y seguridad: 6 de 6 pruebas correctas (HTTP accesible, 3306 bloqueado desde internet, BD sin IP pública, tráfico interno web→bd permitido, salida por Cloud NAT, usuario de BD con permisos mínimos).
- Respaldo: `respaldo.sh` genera `inventario_AAAA-MM-DD_HHMM.sql.gz` y lo sube al bucket.
- Carga: 3000 peticiones con 50 en paralelo → 2998 respuestas HTTP 200 (99,93 %), ~288 peticiones/s, mediana 76 ms.
- Alerta: CPU de vm-web forzada al 100 % con `stress-ng` → la alerta "CPU alta" se abrió (estado OPEN, 01:37 UTC).

> Nota: la contraseña de la base de datos está en texto plano solo por fines académicos;
> en producción se guardaría en Secret Manager.
