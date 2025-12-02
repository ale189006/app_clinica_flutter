<?php
require_once __DIR__.'/../config/db.php';
try{
  $rows=$pdo->query('SELECT id_especialidad, especialidad FROM especialidad ORDER BY especialidad')->fetchAll();
  echo json_encode(['success'=>true,'data'=>$rows]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
