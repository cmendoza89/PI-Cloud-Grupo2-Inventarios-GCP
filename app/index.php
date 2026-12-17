<?php
// Sistema de Inventarios - Proyecto Integrador Computacion en la Nube (Grupo 2)
$db = new mysqli('10.10.2.10', 'app', 'Inventario2026!', 'inventario');
if ($db->connect_error) { die('Error de conexion con la base de datos: ' . $db->connect_error); }
if ($_SERVER['REQUEST_METHOD'] === 'POST' && !empty($_POST['nombre'])) {
  $st = $db->prepare('INSERT INTO productos (nombre,categoria,stock,precio) VALUES (?,?,?,?)');
  $st->bind_param('ssid', $_POST['nombre'], $_POST['categoria'], $_POST['stock'], $_POST['precio']);
  $st->execute(); header('Location: /'); exit;
}
$res = $db->query('SELECT * FROM productos ORDER BY id');
$tot = $db->query('SELECT COUNT(*) n, SUM(stock*precio) v FROM productos')->fetch_assoc();
?><!DOCTYPE html><html lang="es"><head><meta charset="utf-8"><title>Inventarios</title>
<style>body{font-family:Arial;margin:30px;background:#f4f6f9}h1{color:#0b2a4a}
table{border-collapse:collapse;background:#fff;width:100%}th{background:#0b2a4a;color:#fff}
th,td{padding:7px 10px;border:1px solid #ccd}.bajo{background:#fde2e2}
.box{background:#fff;padding:12px;margin:12px 0;border:1px solid #ccd}input{padding:5px;margin:3px}</style></head><body>
<h1>Sistema de Inventarios</h1>
<p>Servidor: <b><?= gethostname() ?></b> | Productos: <b><?= $tot['n'] ?></b> |
Valor total: <b>$<?= number_format($tot['v'], 2) ?></b></p>
<table><tr><th>ID</th><th>Producto</th><th>Categoria</th><th>Stock</th><th>Precio</th><th>Actualizado</th></tr>
<?php while ($r = $res->fetch_assoc()): ?>
<tr class="<?= $r['stock'] < 5 ? 'bajo' : '' ?>"><td><?= $r['id'] ?></td><td><?= htmlspecialchars($r['nombre']) ?></td>
<td><?= htmlspecialchars($r['categoria']) ?></td><td><?= $r['stock'] ?></td><td>$<?= $r['precio'] ?></td><td><?= $r['actualizado'] ?></td></tr>
<?php endwhile; ?></table>
<div class="box"><b>Agregar producto</b><form method="post">
<input name="nombre" placeholder="Nombre" required><input name="categoria" placeholder="Categoria">
<input name="stock" type="number" placeholder="Stock" required><input name="precio" type="number" step="0.01" placeholder="Precio" required>
<button>Guardar</button></form></div>
<p style="color:#777">Filas en rojo: stock bajo (menos de 5 unidades).</p></body></html>
