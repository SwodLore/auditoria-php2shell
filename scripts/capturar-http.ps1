param([string]$Salida = "")
$ErrorActionPreference = 'Stop'
if (-not $Salida) { $Salida = Join-Path $PSScriptRoot '../evidencias/wireshark' }
New-Item -ItemType Directory -Force -Path $Salida | Out-Null
$Salida = (Resolve-Path $Salida).Path
$docker = (Get-Command docker -ErrorAction SilentlyContinue).Source
if (-not $docker) { $docker = Join-Path $env:LOCALAPPDATA 'Programs/DockerDesktop/resources/bin/docker.exe' }
$nombre = 'audit-capture-' + [guid]::NewGuid().ToString('N').Substring(0,8)
function Invoke-Docker {
    & $docker @args
    if ($LASTEXITCODE -ne 0) { throw "Docker fallo: $args" }
}
try {
    # Comparte solo la red del servidor. No monta carpetas del equipo.
    Invoke-Docker run -d --name $nombre --network container:php-audit --cap-drop ALL --cap-add NET_RAW nicolaka/netshoot:latest tcpdump -p -i any -U -w /tmp/http.pcap 'tcp port 80' | Out-Null
    Start-Sleep -Seconds 2
    foreach ($ruta in @('/', '/info.php', '/recurso-inexistente-auditoria')) {
        $archivo = switch ($ruta) { '/' {'respuesta-index.txt'} '/info.php' {'respuesta-info.txt'} default {'respuesta-404.txt'} }
        & curl.exe --noproxy '*' --max-time 15 -sS -i "http://127.0.0.1:8080$ruta" | Set-Content -Encoding UTF8 (Join-Path $Salida $archivo)
        if ($LASTEXITCODE -ne 0) { throw "Fallo la peticion a $ruta" }
    }
    # Deja que libpcap entregue los paquetes pendientes antes de detener tcpdump.
    Start-Sleep -Seconds 3
    Invoke-Docker kill --signal SIGINT $nombre | Out-Null
    Invoke-Docker wait $nombre | Out-Null
    Invoke-Docker logs $nombre 2>&1 | Out-File (Join-Path $Salida 'captura-log.txt') -Encoding UTF8
    Invoke-Docker cp "${nombre}:/tmp/http.pcap" (Join-Path $Salida 'http-contenedor.pcap')
    Invoke-Docker image inspect nicolaka/netshoot:latest --format '{{json .RepoDigests}}' | Set-Content (Join-Path $Salida 'imagen-captura.txt')
    Write-Host "Captura guardada en $Salida"
} finally {
    & $docker rm -f $nombre 2>$null | Out-Null
}
