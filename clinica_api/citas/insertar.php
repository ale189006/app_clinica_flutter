<?php
require_once __DIR__.'/../config/db.php';
$id_paciente=$_POST['id_paciente']??null; $id_doctor=$_POST['id_doctor']??null; $fecha=$_POST['fecha']??null; $hora=$_POST['hora']??null; $motivo=$_POST['motivo']??null; $id_estado=$_POST['id_estado']??1;
if(!$id_paciente||!$id_doctor||!$fecha||!$hora){ echo json_encode(['success'=>false,'message'=>'Datos incompletos']); exit; }
try{
  $st=$pdo->prepare('INSERT INTO cita(id_paciente,id_doctor,fecha,hora,motivo,id_estado) VALUES(?,?,?,?,?,?)');
  $st->execute([$id_paciente,$id_doctor,$fecha,$hora,$motivo,$id_estado]);
  echo json_encode(['success'=>true,'message'=>'Cita registrada']);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
