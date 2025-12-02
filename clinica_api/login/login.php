<?php
require_once __DIR__.'/../config/db.php';

error_reporting(E_ALL);
ini_set('display_errors', 1);
header('Content-Type: application/json; charset=utf-8');

error_log("DEBUG LOGIN: solicitud recibida");


$correo = $_POST['correo'] ?? '';
$password = $_POST['password'] ?? '';

error_log("DEBUG LOGIN: correo recibido = " . $correo . " | password length = " . strlen($password));

if($correo===''){ echo json_encode(['success'=>false,'message'=>'Correo requerido']); exit; }
try{
  $st=$pdo->prepare('SELECT u.id_usuario,u.usuario,u.id_rol,r.rol,u.password,d.id_doctor FROM usuario u LEFT JOIN rol r ON r.id_rol=u.id_rol LEFT JOIN doctor d ON d.id_usuario=u.id_usuario WHERE u.correo=? LIMIT 1');
  $st->execute([$correo]);
  error_log("DEBUG LOGIN: consulta ejecutada, filas afectadas = " . $st->rowCount());
  $u=$st->fetch();
  if(!$u){ echo json_encode(['success'=>false,'message'=>'Usuario no encontrado']); exit; }

  error_log("DEBUG LOGIN: contraseña hash = " . $u['password'] . " | contraseña ingresada = " . $password);
  $ok = password_verify($password, $u['password']) || $u['password'] === $password;
  if(!$ok){ echo json_encode(['success'=>false,'message'=>'Credenciales inválidas']); exit; }
  unset($u['password']);
  echo json_encode(['success'=>true,'data'=>$u]);
}catch(Exception $e){ 
  
  error_log("DEBUG LOGIN: error = " . $e->getMessage());
  echo json_encode(['success'=>false,'message'=>'Error']); }
?>
