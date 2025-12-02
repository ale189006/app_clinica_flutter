<?php
/**
 * GENERADOR DE CONTRASEÑAS HASH PARA SISTEMA CLÍNICA
 * Compatible con password_verify() y comparación directa
 */

// ============================================
// CONFIGURACIÓN
// ============================================

// Contraseña en texto plano que quieres hashear
$password_plain = 'admin123';

// ============================================
// GENERAR HASH CON BCRYPT
// ============================================

$password_hash = password_hash($password_plain, PASSWORD_BCRYPT);

// ============================================
// RESULTADOS
// ============================================

echo "==========================================\n";
echo "CONTRASEÑAS GENERADAS\n";
echo "==========================================\n\n";

echo "1. CONTRASEÑA EN TEXTO PLANO:\n";
echo "   " . $password_plain . "\n\n";

echo "2. HASH BCRYPT (para base de datos):\n";
echo "   " . $password_hash . "\n\n";

echo "==========================================\n";
echo "SQL PARA INSERTAR EN LA BASE DE DATOS\n";
echo "==========================================\n\n";

echo "INSERT INTO usuario (usuario, correo, password, id_rol) VALUES\n";
echo "    ('admin', 'admin@clinica.com', '{$password_hash}', 1);\n\n";

// ============================================
// VERIFICACIÓN (Simulación de login)
// ============================================

echo "==========================================\n";
echo "PRUEBA DE VERIFICACIÓN\n";
echo "==========================================\n\n";

// Simular datos del usuario desde la BD
$u = [
    'usuario' => 'admin',
    'password' => $password_hash
];

// Contraseña ingresada por el usuario en el login
$password_ingresada = 'admin123';

// Lógica de verificación (tu código)
$ok = password_verify($password_ingresada, $u['password']) || $u['password'] === $password_ingresada;

echo "Password ingresada: " . $password_ingresada . "\n";
echo "Password en BD: " . substr($u['password'], 0, 30) . "...\n";
echo "Resultado verificación: " . ($ok ? "✓ CORRECTA" : "✗ INCORRECTA") . "\n\n";

// ============================================
// OTRAS CONTRASEÑAS SEGURAS SUGERIDAS
// ============================================

echo "==========================================\n";
echo "OTRAS CONTRASEÑAS HASH GENERADAS\n";
echo "==========================================\n\n";

$passwords_sugeridas = [
    'Admin@2024' => password_hash('Admin@2024', PASSWORD_BCRYPT),
    'Clinica#2024' => password_hash('Clinica#2024', PASSWORD_BCRYPT),
    'Secure$Pass123' => password_hash('Secure$Pass123', PASSWORD_BCRYPT)
];

foreach ($passwords_sugeridas as $plain => $hash) {
    echo "Contraseña: {$plain}\n";
    echo "Hash: {$hash}\n\n";
}

echo "==========================================\n";
echo "NOTAS IMPORTANTES\n";
echo "==========================================\n\n";
echo "• El hash cambia cada vez que ejecutas password_hash()\n";
echo "• Cada hash es único pero todos son válidos\n";
echo "• password_verify() funciona con cualquier hash de la misma contraseña\n";
echo "• NUNCA guardes contraseñas en texto plano en producción\n";
echo "• La comparación directa (===) solo funciona si guardas texto plano (NO RECOMENDADO)\n\n";

?>