<?php
require_once __DIR__.'/../config/db.php';
$id=$_POST['id_doctor']??null;
$nombre=$_POST['nombre_doctor']??'';
$id_especialidad=$_POST['id_especialidad']??null;
$telefono=$_POST['telefono']??null;
$correo=$_POST['correo']??null;
$id_usuario=$_POST['id_usuario']??null;
if(!$id){ echo json_encode(['success'=>false,'message'=>'id_doctor requerido']); exit; }
try{
  $st=$pdo->prepare('UPDATE doctor SET nombre_doctor=?,id_especialidad=?,telefono=?,correo=?,id_usuario=? WHERE id_doctor=?');
  $st->execute([$nombre,$id_especialidad,$telefono,$correo,$id_usuario,$id]);
  echo json_encode(['success'=>true,'message'=>'Doctor actualizado']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
