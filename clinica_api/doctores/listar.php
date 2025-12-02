<?php
require_once __DIR__.'/../config/db.php';
try{
  $rows=$pdo->query('SELECT d.id_doctor,d.nombre_doctor,d.telefono,d.correo,d.id_especialidad,e.especialidad,d.id_usuario FROM doctor d LEFT JOIN especialidad e ON e.id_especialidad=d.id_especialidad ORDER BY d.id_doctor DESC')->fetchAll();
  echo json_encode(['success'=>true,'data'=>$rows]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
