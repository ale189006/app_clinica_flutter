<?php
require_once __DIR__.'/../config/db.php';
try{
  $sql = "SELECT d.nombre_doctor AS nombre, COALESCE(e.especialidad,'') AS especialidad,
           COUNT(*) AS total_citas,
           SUM(ec.estado='atendida') AS atendidas,
           SUM(ec.estado='pendiente') AS pendientes,
           SUM(ec.estado='cancelada') AS canceladas
           FROM cita c
           JOIN doctor d ON d.id_doctor=c.id_doctor
           LEFT JOIN especialidad e ON e.id_especialidad=d.id_especialidad
           JOIN estado_cita ec ON ec.id_estado=c.id_estado
           GROUP BY d.id_doctor
           ORDER BY total_citas DESC";
  $rows=$pdo->query($sql)->fetchAll();
  echo json_encode(['success'=>true,'data'=>$rows]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
