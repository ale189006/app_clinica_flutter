<?php
require_once __DIR__.'/../config/db.php';
try{
  $doctores=$pdo->query('SELECT COUNT(*) AS total FROM doctor')->fetch();
  $pacientes=$pdo->query('SELECT COUNT(*) AS total FROM paciente')->fetch();
  $citas=$pdo->query('SELECT COUNT(*) AS total FROM cita')->fetch();
  $estados=$pdo->query("SELECT e.estado, COUNT(*) AS cantidad FROM cita c JOIN estado_cita e ON e.id_estado=c.id_estado GROUP BY e.estado")->fetchAll();
  $top=$pdo->query("SELECT p.id_paciente, CONCAT(p.nombres,' ',p.apellidos) AS nombre, p.dni, COUNT(*) AS total_citas FROM cita c JOIN paciente p ON p.id_paciente=c.id_paciente GROUP BY p.id_paciente ORDER BY total_citas DESC LIMIT 5")->fetchAll();
  echo json_encode(['success'=>true,'data'=>[
    'total_doctores'=>$doctores['total'],
    'total_pacientes'=>$pacientes['total'],
    'total_citas'=>$citas['total'],
    'citas_por_estado'=>$estados,
    'top_pacientes'=>$top
  ]]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
