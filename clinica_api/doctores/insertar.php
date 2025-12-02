<?php
require_once __DIR__.'/../config/db.php';
$nombre=$_POST['nombre_doctor']??'';
$id_especialidad=$_POST['id_especialidad']??null;
$telefono=$_POST['telefono']??null;
$correo=$_POST['correo']??null;
$id_usuario=$_POST['id_usuario']??null;
if($nombre===''){ echo json_encode(['success'=>false,'message'=>'Nombre requerido']); exit; }
try{
  $st=$pdo->prepare('INSERT INTO doctor(nombre_doctor,id_especialidad,telefono,correo,id_usuario) VALUES(?,?,?,?,?)');
  $st->execute([$nombre,$id_especialidad,$telefono,$correo,$id_usuario]);
  echo json_encode(['success'=>true,'message'=>'Doctor registrado']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
