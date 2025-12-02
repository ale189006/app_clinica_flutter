<?php
require_once '../config/conexion.php';

$database = new Database();
$db = $database->getConnection();

// Obtener parámetros GET
$fecha_inicio = isset($_GET['fecha_inicio']) ? $_GET['fecha_inicio'] : null;
$fecha_fin = isset($_GET['fecha_fin']) ? $_GET['fecha_fin'] : null;

try {
    if($fecha_inicio && $fecha_fin) {
        $query = "SELECT c.*, 
                  p.nombre as nombre_paciente, p.dni,
                  d.nombre as nombre_doctor, d.especialidad
                  FROM cita c
                  INNER JOIN paciente p ON c.id_paciente = p.id_paciente
                  INNER JOIN doctor d ON c.id_doctor = d.id_doctor
                  WHERE c.fecha BETWEEN :fecha_inicio AND :fecha_fin
                  ORDER BY c.fecha, c.hora";
        
        $stmt = $db->prepare($query);
        $stmt->bindParam(":fecha_inicio", $fecha_inicio);
        $stmt->bindParam(":fecha_fin", $fecha_fin);
    } else {
        $query = "SELECT c.*, 
                  p.nombre as nombre_paciente, p.dni,
                  d.nombre as nombre_doctor, d.especialidad
                  FROM cita c
                  INNER JOIN paciente p ON c.id_paciente = p.id_paciente
                  INNER JOIN doctor d ON c.id_doctor = d.id_doctor
                  ORDER BY c.fecha DESC, c.hora DESC";
        
        $stmt = $db->prepare($query);
    }
    
    $stmt->execute();
    $citas = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    echo json_encode([
        "success" => true,
        "data" => $citas,
        "total" => count($citas)
    ]);
} catch(PDOException $e) {
    echo json_encode([
        "success" => false,
        "message" => "Error: " . $e->getMessage()
    ]);
}
?>