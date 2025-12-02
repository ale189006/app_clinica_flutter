<?php
require_once __DIR__.'/../config/db.php';
$id = $_POST['id_paciente'] ?? null;
$dni = $_POST['dni'] ?? '';
$nombres = $_POST['nombres'] ?? '';
$apellidos = $_POST['apellidos'] ?? '';
$edad = $_POST['edad'] ?? null;
$telefono = $_POST['telefono'] ?? null;
$direccion = $_POST['direccion'] ?? null;
if(!$id){ echo json_encode(['success'=>false,'message'=>'id_paciente requerido']); exit; }
try{
  $st=$pdo->prepare('UPDATE paciente SET dni=?,nombres=?,apellidos=?,edad=?,telefono=?,direccion=? WHERE id_paciente=?');
  $st->execute([$dni,$nombres,$apellidos,$edad,$telefono,$direccion,$id]);
  echo json_encode(['success'=>true,'message'=>'Paciente actualizado']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
