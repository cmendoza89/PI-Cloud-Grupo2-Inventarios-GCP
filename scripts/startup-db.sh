#!/bin/bash
# Script de inicio de vm-db: MariaDB + datos iniciales + respaldo diario + Ops Agent
apt-get update
apt-get install -y mariadb-server
sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mariadb.conf.d/50-server.cnf
systemctl restart mariadb

mysql <<'SQL'
CREATE DATABASE IF NOT EXISTS inventario;
CREATE USER IF NOT EXISTS 'app'@'10.10.1.%' IDENTIFIED BY 'Inventario2026!';
GRANT SELECT, INSERT, UPDATE, DELETE ON inventario.* TO 'app'@'10.10.1.%';
USE inventario;
CREATE TABLE IF NOT EXISTS productos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(80) NOT NULL,
  categoria VARCHAR(40),
  stock INT NOT NULL DEFAULT 0,
  precio DECIMAL(8,2) NOT NULL,
  actualizado TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP);
INSERT IGNORE INTO productos (id,nombre,categoria,stock,precio) VALUES
 (1,'Laptop Lenovo IdeaPad','Tecnologia',12,650.00),
 (2,'Mouse inalambrico','Accesorios',45,12.50),
 (3,'Monitor 24 pulgadas','Tecnologia',4,180.00),
 (4,'Resma papel A4','Oficina',60,4.75),
 (5,'Impresora multifuncion','Tecnologia',3,220.00);
SQL

# Respaldo diario de la base de datos hacia Cloud Storage (02:00)
cat > /usr/local/bin/respaldo.sh <<'R'
#!/bin/bash
F=/tmp/inventario_$(date +%F_%H%M).sql.gz
mysqldump inventario | gzip > "$F"
gcloud storage cp "$F" gs://practica-gcp-ube-respaldos/respaldos/ && rm -f "$F"
R
chmod +x /usr/local/bin/respaldo.sh
echo "0 2 * * * root /usr/local/bin/respaldo.sh" > /etc/cron.d/respaldo-inventario

# Agente de operaciones (metricas de memoria/disco y logs para Cloud Monitoring)
curl -sSO https://dl.google.com/cloudagents/add-google-cloud-ops-agent-repo.sh
bash add-google-cloud-ops-agent-repo.sh --also-install
