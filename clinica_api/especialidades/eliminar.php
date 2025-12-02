<?php
require_once __DIR__.'/../config/db.php';
header('Content-Type: application/json');

try {
    $id = $_POST['id_especialidad'] ?? '';
    
    if (empty($id)) {
        echo json_encode(['success' => false, 'message' => 'ID no proporcionado']);
        exit;
    }
    
    $stmt = $pdo->prepare('DELETE FROM especialidad WHERE id_especialidad = ?');
    $stmt->execute([$id]);
    
    echo json_encode(['success' => true, 'message' => 'Especialidad eliminada correctamente']);
} catch(Exception $e) {
    echo json_encode(['success' => false, 'message' => 'No se puede eliminar (puede tener doctores asignados)']);
}
?>