<?php
require_once __DIR__.'/../config/db.php';
try{
  $rows=$pdo->query('SELECT h.*, c.id_paciente, p.nombres AS paciente, c.id_doctor, d.nombre_doctor AS doctor FROM historial_clinico h JOIN cita c ON c.id_cita=h.id_cita LEFT JOIN paciente p ON p.id_paciente=c.id_paciente LEFT JOIN doctor d ON d.id_doctor=c.id_doctor ORDER BY h.fecha_registro DESC')->fetchAll();
  echo json_encode(['success'=>true,'data'=>$rows]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
