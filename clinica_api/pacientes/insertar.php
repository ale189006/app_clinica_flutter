<?php
require_once __DIR__.'/../config/db.php';
$dni = $_POST['dni'] ?? '';
$nombres = $_POST['nombres'] ?? '';
$apellidos = $_POST['apellidos'] ?? '';
$edad = $_POST['edad'] ?? null;
$telefono = $_POST['telefono'] ?? null;
$direccion = $_POST['direccion'] ?? null;
if($dni === '' || $nombres === '' || $apellidos === ''){ echo json_encode(['success'=>false,'message'=>'Datos incompletos']); exit; }
try{
  $st=$pdo->prepare('INSERT INTO paciente(dni,nombres,apellidos,edad,telefono,direccion) VALUES(?,?,?,?,?,?)');
  $st->execute([$dni,$nombres,$apellidos,$edad,$telefono,$direccion]);
  echo json_encode(['success'=>true,'message'=>'Paciente registrado']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
