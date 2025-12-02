<?php
require_once __DIR__.'/../config/db.php';
$id=$_POST['id_paciente']??null;
if(!$id){ echo json_encode(['success'=>false,'message'=>'id_paciente requerido']); exit; }
try{
  $st=$pdo->prepare('DELETE FROM paciente WHERE id_paciente=?');
  $st->execute([$id]);
  echo json_encode(['success'=>true,'message'=>'Paciente eliminado']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
