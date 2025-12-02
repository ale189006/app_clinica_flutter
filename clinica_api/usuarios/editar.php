<?php
require_once __DIR__.'/../config/db.php';
$id=$_POST['id_usuario']??null; $usuario=$_POST['usuario']??null; $correo=$_POST['correo']??null; $password=$_POST['password']??null; $rol=$_POST['rol']??null;
if(!$id){ echo json_encode(['success'=>false,'message'=>'id_usuario requerido']); exit; }
try{
  $id_rol=null; if($rol){ $stR=$pdo->prepare('SELECT id_rol FROM rol WHERE LOWER(rol)=LOWER(?) LIMIT 1'); $stR->execute([$rol]); $r=$stR->fetch(); $id_rol=$r?$r['id_rol']:null; }
  $sql='UPDATE usuario SET '; $params=[]; $parts=[];
  if($usuario!==null){ $parts[]='usuario=?'; $params[]=$usuario; }
  if($correo!==null){ $parts[]='correo=?'; $params[]=$correo; }
  if($password){ $parts[]='password=?'; $params[]=password_hash($password,PASSWORD_BCRYPT); }
  if($id_rol){ $parts[]='id_rol=?'; $params[]=$id_rol; }
  if(empty($parts)){ echo json_encode(['success'=>false,'message'=>'Sin cambios']); exit; }
  $sql.=implode(',', $parts).' WHERE id_usuario=?'; $params[]=$id;
  $st=$pdo->prepare($sql); $st->execute($params);
  echo json_encode(['success'=>true,'message'=>'Usuario actualizado']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
