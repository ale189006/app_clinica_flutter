<?php
require_once __DIR__.'/../config/db.php';
try{
  $rows=$pdo->query('SELECT id_paciente,dni,nombres,apellidos,edad,telefono,direccion FROM paciente ORDER BY id_paciente DESC')->fetchAll();
  echo json_encode(['success'=>true,'data'=>$rows]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
