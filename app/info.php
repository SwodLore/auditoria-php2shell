<?php
// Pagina de diagnostico: muestra solo datos de configuracion relevantes para la auditoria.
header('Content-Type: text/plain; charset=utf-8');
echo "PHP_VERSION        : " . PHP_VERSION . PHP_EOL;
echo "SAPI               : " . php_sapi_name() . PHP_EOL;
echo "expose_php         : " . (ini_get('expose_php') ? 'On' : 'Off') . PHP_EOL;
echo "display_errors     : " . (ini_get('display_errors') ?: 'Off') . PHP_EOL;
echo "memory_limit       : " . ini_get('memory_limit') . PHP_EOL;
echo "session.upload_progress.enabled : " . (ini_get('session.upload_progress.enabled') ? 'On' : 'Off') . PHP_EOL;
echo "Sistema operativo  : " . php_uname('s') . ' ' . php_uname('r') . PHP_EOL;
