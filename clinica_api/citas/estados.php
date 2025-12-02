<?php
require_once __DIR__.'/../config/db.php';
try{
  $rows=$pdo->query('SELECT id_estado, estado FROM estado_cita ORDER BY id_estado')->fetchAll();
  echo json_encode(['success'=>true,'data'=>$rows]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
