# Auditoría PHP2Shell: entorno vulnerable con Docker

Laboratorio académico del curso de **Auditoría de Sistemas**. Levanta un servidor **Apache + PHP 8.5.11** en Docker, versión afectada por **PHP2Shell** (CVE-2026-109618 y CVE-2026-109619, CVSS 9.2), para practicar auditoría con netstat, Wireshark y Docker, y luego remediarlo actualizando a PHP 8.5.12.

> ⚠️ **Solo uso académico.** El entorno es vulnerable a propósito. Escucha únicamente en `127.0.0.1` (no es accesible desde la red), usa datos ficticios y **no contiene código de explotación**. No lo publiques en un servidor ni cambies el puerto a `0.0.0.0`.

## Requisitos

- Docker Desktop (Windows/macOS) o Docker Engine + Docker Compose (Linux)
- curl (incluido en Windows 10/11)
- Opcional: Wireshark, Visual Studio Code

## Estructura

```
auditoria-php2shell/
├── compose.yaml                     # definición del servicio (PHP 8.5.11 + Apache)
├── app/
│   ├── index.php                    # aplicación ficticia (JSON con la versión de PHP)
│   └── info.php                     # muestra 6 directivas de configuración de PHP
├── scripts/
│   └── recolectar-evidencias.ps1    # guarda 12 evidencias en texto (PowerShell)
└── evidencias/                      # aquí se generan las evidencias (no se suben)
```

## Uso rápido

```bash
git clone https://github.com/SwodLore/auditoria-php2shell.git
cd auditoria-php2shell
docker compose up -d
```

Comprobar que funciona:

```bash
docker ps                                   # php-audit  Up  127.0.0.1:8080->80/tcp
docker exec php-audit php -v                # PHP 8.5.11
curl -i http://127.0.0.1:8080/              # cabeceras Server y X-Powered-By
curl http://127.0.0.1:8080/info.php         # configuración de PHP
```

O abrir en el navegador: <http://127.0.0.1:8080>

Apagar al terminar:

```bash
docker compose down
```

## Recolectar evidencias (Windows / PowerShell)

```powershell
.\scripts\recolectar-evidencias.ps1 -Etiqueta antes
```

Crea `evidencias/antes/` con 12 archivos: versiones, `docker ps`, cabeceras HTTP, configuración de PHP, `docker inspect`, `docker top`, `docker stats`, logs, `netstat` y datos de la imagen.

Si PowerShell bloquea el script: `powershell -ExecutionPolicy Bypass -File .\scripts\recolectar-evidencias.ps1 -Etiqueta antes`

## Guía por integrante

| Integrante | Parte | Qué usar de este repositorio |
|---|---|---|
| 1 | Packet Tracer | No lo necesita (la topología se simula en Packet Tracer) |
| 2 | Entorno Docker | Todo el repositorio |
| 3 | netstat | `docker compose up -d`, luego `netstat -ano \| findstr :8080` |
| 4 | Wireshark | Capturar en **Adapter for loopback traffic capture** con el filtro `tcp.port == 8080` y ejecutar `curl -i http://127.0.0.1:8080/` |
| 5 | PHP2Shell | `docker exec php-audit php -v` y la cabecera `X-Powered-By: PHP/8.5.11` como evidencia de la versión vulnerable |
| 6 | Remediación | Ver la sección siguiente |

## Remediación (Integrante 6)

1. En `compose.yaml` cambiar la imagen:
   ```yaml
   image: php:8.5.12-apache
   ```
2. Recrear el contenedor:
   ```bash
   docker compose pull
   docker compose up -d --force-recreate
   docker exec php-audit php -v        # debe mostrar PHP 8.5.12
   ```
3. Recolectar evidencias de nuevo y comparar con las de antes:
   ```powershell
   .\scripts\recolectar-evidencias.ps1 -Etiqueta despues
   ```

En producción se debe usar la versión soportada más reciente de PHP, no solo el primer parche.

## Controles de seguridad del contenedor

| Directiva | Valor | Para qué sirve |
|---|---|---|
| `ports` | `127.0.0.1:8080:80` | Solo accesible desde el propio equipo |
| `volumes` | `./app:/var/www/html:ro` | El código no se puede modificar desde el contenedor |
| `security_opt` | `no-new-privileges:true` | Impide escalar privilegios |
| `mem_limit` / `cpus` | `256m` / `0.5` | Evita agotar los recursos del equipo |
| `restart` | `"no"` | No se reinicia solo si se detiene |

**Nota:** no usar `internal: true` en la red. Esa opción impide que Docker publique el puerto 8080 y el servicio no respondería.

## Referencias

- NCSC-NL. (2026). *php2shell* [Repositorio de software]. https://github.com/NCSC-NL/php2shell
- The PHP Group. (2026). *PHP 8 ChangeLog*. https://www.php.net/ChangeLog-8.php
- Docker Inc. (2026). *Compose file reference*. https://docs.docker.com/reference/compose-file/
