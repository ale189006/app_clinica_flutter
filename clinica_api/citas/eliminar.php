<?php
require_once __DIR__.'/../config/db.php';
$id=$_POST['id_cita']??null;
if(!$id){ echo json_encode(['success'=>false,'message'=>'id_cita requerido']); exit; }
try{
  $st=$pdo->prepare('DELETE FROM cita WHERE id_cita=?'); $st->execute([$id]);
  echo json_encode(['success'=>true,'message'=>'Cita eliminada']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
