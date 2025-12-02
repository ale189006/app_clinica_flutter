<?php
require_once __DIR__.'/../config/db.php';
$id=$_POST['id_usuario']??null; if(!$id){ echo json_encode(['success'=>false,'message'=>'id_usuario requerido']); exit; }
try{
  $st=$pdo->prepare('DELETE FROM usuario WHERE id_usuario=?'); $st->execute([$id]);
  echo json_encode(['success'=>true,'message'=>'Usuario eliminado']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
