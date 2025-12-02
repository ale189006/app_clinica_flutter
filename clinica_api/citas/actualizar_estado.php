<?php
require_once __DIR__.'/../config/db.php';
$id_cita=$_POST['id_cita']??null; $id_estado=$_POST['id_estado']??null;
if(!$id_cita||!$id_estado){ echo json_encode(['success'=>false,'message'=>'Datos incompletos']); exit; }
try{
  $st=$pdo->prepare('UPDATE cita SET id_estado=? WHERE id_cita=?');
  $st->execute([$id_estado,$id_cita]);
  echo json_encode(['success'=>true,'message'=>'Estado actualizado']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
