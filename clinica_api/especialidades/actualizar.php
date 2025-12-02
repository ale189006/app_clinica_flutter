<?php
require_once __DIR__.'/../config/db.php';
header('Content-Type: application/json');

try {
    $id = $_POST['id_especialidad'] ?? '';
    $especialidad = $_POST['especialidad'] ?? '';
    
    if (empty($id) || empty($especialidad)) {
        echo json_encode(['success' => false, 'message' => 'Datos incompletos']);
        exit;
    }
    
    $stmt = $pdo->prepare('UPDATE especialidad SET especialidad = ? WHERE id_especialidad = ?');
    $stmt->execute([$especialidad, $id]);
    
    echo json_encode(['success' => true, 'message' => 'Especialidad actualizada correctamente']);
} catch(Exception $e) {
    echo json_encode(['success' => false, 'message' => 'Error al actualizar especialidad']);
}
?>