<?php
require_once __DIR__.'/../config/db.php';
$id_doctor = $_GET['id_doctor'] ?? null;
try{
  $sql='SELECT c.id_cita,c.id_paciente,c.id_doctor,c.fecha,c.hora,c.motivo,c.id_estado,e.estado FROM cita c LEFT JOIN estado_cita e ON e.id_estado=c.id_estado';
  $params=[];
  if($id_doctor){ $sql.=' WHERE c.id_doctor=?'; $params[]=$id_doctor; }
  $sql.=' ORDER BY c.fecha DESC, c.hora DESC';
  $st=$pdo->prepare($sql); $st->execute($params);
  echo json_encode(['success'=>true,'data'=>$st->fetchAll()]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
