<?php
require_once __DIR__.'/../config/db.php';
$id_doctor = $_GET['id_doctor'] ?? '';
try{
  $st=$pdo->prepare('SELECT DISTINCT p.id_paciente,p.dni,p.nombres,p.apellidos,p.edad,p.telefono,p.direccion FROM cita c JOIN paciente p ON p.id_paciente=c.id_paciente WHERE c.id_doctor=?');
  $st->execute([$id_doctor]);
  echo json_encode(['success'=>true,'data'=>$st->fetchAll()]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
