<?php
// Aplicacion ficticia del laboratorio. Datos 100% sinteticos.
header('Content-Type: application/json; charset=utf-8');

echo json_encode([
    'sistema'     => 'Laboratorio de auditoria',
    'empresa'     => 'Empresa ficticia S.A.C.',
    'estado'      => 'Operativo',
    'version_php' => PHP_VERSION,   // exposicion intencional de informacion tecnica (hallazgo)
    'servidor'    => $_SERVER['SERVER_SOFTWARE'] ?? 'desconocido',
    'fecha'       => date('c'),
], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
