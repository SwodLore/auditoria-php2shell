# Recoleccion de evidencias - Integrante 2 (entorno Docker + Apache + PHP)
# Uso: desde la carpeta auditoria-php2shell ->  .\scripts\recolectar-evidencias.ps1 -Etiqueta antes
param([string]$Etiqueta = "antes")

$dir = Join-Path $PSScriptRoot "..\evidencias\$Etiqueta"
New-Item -ItemType Directory -Force $dir | Out-Null
$c = "php-audit"

function Save-Evidence($nombre, [scriptblock]$cmd) {
    $archivo = Join-Path $dir $nombre
    "# Fecha: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n# Comando: $($cmd.ToString().Trim())`n" | Out-File $archivo -Encoding utf8
    & $cmd 2>&1 | Out-File $archivo -Append -Encoding utf8
    Write-Host "OK  $nombre"
}

Save-Evidence "01-docker-version.txt"   { docker --version; docker compose version }
Save-Evidence "02-docker-ps.txt"        { docker ps --filter name=php-audit --format "table {{.Names}}`t{{.Image}}`t{{.Status}}`t{{.Ports}}" }
Save-Evidence "03-php-version.txt"      { docker exec $c php -v }
Save-Evidence "04-apache-version.txt"   { docker exec $c apache2 -v }
Save-Evidence "05-curl-cabeceras.txt"   { curl.exe -s -i http://127.0.0.1:8080/ }
Save-Evidence "06-configuracion-php.txt" { curl.exe -s http://127.0.0.1:8080/info.php }
Save-Evidence "07-docker-inspect.txt"   { docker inspect $c --format "Imagen={{.Config.Image}}`nUsuario={{.Config.User}}`nMemoria={{.HostConfig.Memory}}`nNanoCPUs={{.HostConfig.NanoCpus}}`nSecurityOpt={{.HostConfig.SecurityOpt}}`nPuertos={{json .HostConfig.PortBindings}}`nRedes={{range `$k,`$v := .NetworkSettings.Networks}}{{`$k}} {{end}}" }
Save-Evidence "08-docker-top.txt"       { docker top $c }
Save-Evidence "09-docker-stats.txt"     { docker stats --no-stream $c }
Save-Evidence "10-docker-logs.txt"      { docker logs --timestamps $c }
Save-Evidence "11-netstat-8080.txt"     { netstat -ano | findstr :8080 }
Save-Evidence "12-docker-image.txt"     { docker image inspect (docker inspect $c --format "{{.Config.Image}}") --format "Id={{.Id}}`nCreada={{.Created}}`nTamano={{.Size}}" }

Write-Host "`nEvidencias guardadas en: $((Resolve-Path $dir).Path)"
