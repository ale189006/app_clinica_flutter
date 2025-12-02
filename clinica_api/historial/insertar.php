<?php
require_once __DIR__.'/../config/db.php';
$id_historial = $_POST['id_historial'] ?? null;
$id_cita = $_POST['id_cita'] ?? null;
$id_doctor = $_POST['id_doctor'] ?? null;
$diagnostico = $_POST['diagnostico'] ?? null;
$tratamiento = $_POST['tratamiento'] ?? null;
$observaciones = $_POST['observaciones'] ?? null;
if(!$id_cita || !$id_doctor){ echo json_encode(['success'=>false,'message'=>'id_cita e id_doctor requeridos']); exit; }
try{
  $stC=$pdo->prepare('SELECT id_doctor FROM cita WHERE id_cita=? LIMIT 1');
  $stC->execute([$id_cita]);
  $c=$stC->fetch();
  if(!$c || (int)$c['id_doctor'] !== (int)$id_doctor){ echo json_encode(['success'=>false,'message'=>'No autorizado para esta cita']); exit; }
  if($id_historial){
    $st=$pdo->prepare('UPDATE historial_clinico SET diagnostico=?,tratamiento=?,observaciones=? WHERE id_historial=?');
    $st->execute([$diagnostico,$tratamiento,$observaciones,$id_historial]);
    echo json_encode(['success'=>true,'message'=>'Historial actualizado']);
  } else {
    $st=$pdo->prepare('INSERT INTO historial_clinico(id_cita,diagnostico,tratamiento,observaciones,fecha_registro) VALUES(?,?,?,?,NOW())');
    $st->execute([$id_cita,$diagnostico,$tratamiento,$observaciones]);
    echo json_encode(['success'=>true,'message'=>'Historial registrado']);
  }
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
