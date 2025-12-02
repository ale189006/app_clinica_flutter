<?php
require_once __DIR__.'/../config/db.php';
$id=$_POST['id_doctor']??null;
if(!$id){ echo json_encode(['success'=>false,'message'=>'id_doctor requerido']); exit; }
try{
  $st=$pdo->prepare('DELETE FROM doctor WHERE id_doctor=?');
  $st->execute([$id]);
  echo json_encode(['success'=>true,'message'=>'Doctor eliminado']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
