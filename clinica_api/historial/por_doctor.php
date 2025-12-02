<?php
require_once __DIR__.'/../config/db.php';
$id_doctor = $_GET['id_doctor'] ?? '';
try{
  $st=$pdo->prepare("SELECT h.*, c.id_paciente, p.nombres AS paciente, c.id_doctor, d.nombre_doctor AS doctor
                      FROM historial_clinico h
                      JOIN cita c ON c.id_cita=h.id_cita
                      LEFT JOIN paciente p ON p.id_paciente=c.id_paciente
                      LEFT JOIN doctor d ON d.id_doctor=c.id_doctor
                      WHERE c.id_doctor=?
                      ORDER BY h.fecha_registro DESC");
  $st->execute([$id_doctor]);
  echo json_encode(['success'=>true,'data'=>$st->fetchAll()]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
