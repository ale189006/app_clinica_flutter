<?php
require_once __DIR__.'/../config/db.php';
header('Content-Type: application/json');

try {
    $especialidad = $_POST['especialidad'] ?? '';
    
    if (empty($especialidad)) {
        echo json_encode(['success' => false, 'message' => 'El nombre es obligatorio']);
        exit;
    }
    
    $stmt = $pdo->prepare('INSERT INTO especialidad (especialidad) VALUES (?)');
    $stmt->execute([$especialidad]);
    
    echo json_encode(['success' => true, 'message' => 'Especialidad creada correctamente']);
} catch(Exception $e) {
    echo json_encode(['success' => false, 'message' => 'Error al crear especialidad']);
}
?>