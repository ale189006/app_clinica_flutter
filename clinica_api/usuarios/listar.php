<?php
require_once __DIR__.'/../config/db.php';
try{
  $rows=$pdo->query('SELECT u.id_usuario,u.usuario,u.correo,u.id_rol,r.rol,d.id_doctor FROM usuario u LEFT JOIN rol r ON r.id_rol=u.id_rol LEFT JOIN doctor d ON d.id_usuario=u.id_usuario ORDER BY u.id_usuario DESC')->fetchAll();
  echo json_encode(['success'=>true,'data'=>$rows]);
}catch(Exception $e){ echo json_encode(['success'=>false,'message'=>'Error']); }
?>
