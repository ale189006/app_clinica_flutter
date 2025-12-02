<?php
require_once __DIR__.'/../config/db.php';
$usuario=$_POST['usuario']??''; $correo=$_POST['correo']??''; $password=$_POST['password']??''; $rol=$_POST['rol']??'';
if($usuario===''||$correo===''||$password===''||$rol===''){ echo json_encode(['success'=>false,'message'=>'Datos incompletos']); exit; }
try{
  $stR=$pdo->prepare('SELECT id_rol FROM rol WHERE LOWER(rol)=LOWER(?) LIMIT 1'); $stR->execute([$rol]); $r=$stR->fetch(); $id_rol=$r ? $r['id_rol'] : null;
  if(!$id_rol){ echo json_encode(['success'=>false,'message'=>'Rol inválido']); exit; }
  $hash = password_hash($password, PASSWORD_BCRYPT);
  $st=$pdo->prepare('INSERT INTO usuario(usuario,correo,password,id_rol) VALUES(?,?,?,?)');
  $st->execute([$usuario,$correo,$hash,$id_rol]);
  echo json_encode(['success'=>true,'message'=>'Usuario creado']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
