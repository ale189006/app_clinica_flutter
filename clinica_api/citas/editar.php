<?php
require_once __DIR__.'/../config/db.php';
$id_cita = $_POST['id_cita'] ?? null;
$id_paciente = $_POST['id_paciente'] ?? null;
$id_doctor = $_POST['id_doctor'] ?? null;
$fecha = $_POST['fecha'] ?? null;
$hora = $_POST['hora'] ?? null;
$motivo = $_POST['motivo'] ?? null;
if(!$id_paciente || !$id_doctor || !$fecha || !$hora){ echo json_encode(['success'=>false,'message'=>'Datos incompletos']); exit; }
try{
  if($id_cita){
    $st=$pdo->prepare('UPDATE cita SET id_paciente=?, id_doctor=?, fecha=?, hora=?, motivo=? WHERE id_cita=?');
    $st->execute([$id_paciente,$id_doctor,$fecha,$hora,$motivo,$id_cita]);
    echo json_encode(['success'=>true,'message'=>'Cita actualizada']);
  } else {
    $st=$pdo->prepare('INSERT INTO cita(id_paciente,id_doctor,fecha,hora,motivo,id_estado) VALUES(?,?,?,?,?,1)');
    $st->execute([$id_paciente,$id_doctor,$fecha,$hora,$motivo]);
    echo json_encode(['success'=>true,'message'=>'Cita registrada']);
  }
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
