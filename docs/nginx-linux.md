---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Linux · NGINX</p>
<p class="portada-titulo">NGINX en Linux</p>
<p class="portada-caso">Servidor web, proxy inverso y TLS</p>
<div class="portada-capas">
<p><span>Servir</span>Estático y estático con caché</p>
<p><span>Enviar</span>Proxy a backends</p>
<p><span>Operar</span>systemd y recarga suave</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Uso, configuración, mantenimiento y monitoreo de NGINX open source en un servidor Linux. Incluye systemd, archivos de configuración, proxy inverso, TLS y hábitos de operación.</p>
<ul class="portada-lista">
<li>Instalación y comando diario</li>
<li>Angular en 443: Certbot y autofirmado</li>
<li>Logs, estado y buenas prácticas</li>
</ul>
<p class="portada-nota">Documento didáctico. Los nombres de sitio y rutas son de ejemplo.</p>
</div>
</section>

# NGINX en Linux

**NGINX** es un servidor que atiende HTTP y HTTPS con pocos procesos y muchas conexiones a la vez. En Linux suele instalarse como paquete, configurarse en `/etc/nginx/` y administrarse con **systemd** y el binario `nginx`. Este texto cubre ese escenario: no NGINX Plus, no OpenResty en detalle, no un controlador de Kubernetes ni un WAF de terceros.

## Qué es NGINX

NGINX separa dos papeles en el proceso:

- **Proceso maestro (master):** lee la configuración, abre puertos privilegiados si hace falta, lanza workers y aplica `reload` sin cortar el servicio entero.
- **Procesos worker:** atienden conexiones. Cada worker es un proceso del sistema; no hay un hilo por cliente como en servidores más antiguos.

En la práctica NGINX hace tres trabajos habituales en el mismo binario:

| Papel | Qué hace |
| --- | --- |
| Servidor web | Sirve archivos estáticos (`root`, `index`) desde disco. |
| Proxy inverso | Recibe la petición del cliente y la reenvía a otra aplicación (`proxy_pass`). |
| Terminación TLS | Descifra HTTPS en NGINX y habla HTTP o HTTPS con el backend. |

El cliente solo ve el puerto de NGINX. La aplicación puede escuchar en `127.0.0.1` sin exponerse a internet.

## Instalación y servicio

En Debian y Ubuntu el paquete `nginx` trae la unidad `nginx.service`. En RHEL, AlmaLinux y Rocky, el paquete suele llamarse igual. Para versiones recientes muchos equipos usan el [repositorio oficial de NGINX](https://nginx.org/en/linux_packages.html); el nombre del paquete y la ruta de logs pueden cambiar un poco, pero la idea es la misma.

```bash
nginx -v
systemctl status nginx.service
sudo systemctl enable --now nginx.service
```

| Comando | Efecto |
| --- | --- |
| `sudo systemctl start nginx` | Arranca NGINX si estaba parado. |
| `sudo systemctl stop nginx` | Para el maestro y los workers. |
| `sudo systemctl reload nginx` | Pide a NGINX que relea la config y recargue sin cortar conexiones activas. |
| `sudo systemctl restart nginx` | Para y vuelve a arrancar. Útil si el reload falla o tras un cambio de binario. |
| `sudo systemctl enable nginx` | Deja el servicio en el arranque del sistema. |

`reload` es la operación habitual tras editar configuración. `restart` corta todas las conexiones. Tras actualizar el paquete del sistema, conviene `nginx -t` y luego `reload` o `restart` según lo que indique la distribución.

## Uso diario

El administrador alterna entre **systemctl** y el binario **nginx**:

```bash
sudo nginx -t
sudo nginx -T
sudo systemctl reload nginx
curl -sI http://127.0.0.1/
```

| Herramienta | Para qué |
| --- | --- |
| `nginx -t` | Comprueba sintaxis y rutas de certificados sin aplicar cambios. Obligatorio antes de cada reload en producción. |
| `nginx -T` | Muestra la configuración ya mezclada (todos los `include`), útil para ver qué regla manda. |
| `systemctl reload nginx` | Aplica la config que pasó `-t`. |
| `curl -sI` o `curl -vk` | Prueba un `server_name`, un puerto o HTTPS desde la propia máquina. |

Si `nginx -t` falla, no hagas `reload`: el proceso viejo sigue con la config anterior y el disco queda con un error que hay que corregir.

## Árbol de configuración

El archivo raíz es `/etc/nginx/nginx.conf`. Casi nunca se edita entero; al final trae `include` hacia otros archivos.

| Ruta | Uso |
| --- | --- |
| `/etc/nginx/nginx.conf` | Contexto global: `user`, `worker_processes`, bloque `events`, bloque `http` con includes. |
| `/etc/nginx/conf.d/*.conf` | Un archivo por sitio o por rol. Común en RHEL y en instalaciones mínimas. |
| `/etc/nginx/sites-available/` | Sitios definidos (Debian/Ubuntu). |
| `/etc/nginx/sites-enabled/` | Enlaces simbólicos a lo que está activo. Solo lo enlazado se carga. |
| `/etc/nginx/mime.types` | Tipos MIME incluidos desde `http`. |
| `/var/log/nginx/access.log` y `error.log` | Logs por defecto (rutas pueden variar). |

Regla práctica: un sitio nuevo en Debian suele ser un archivo en `sites-available`, un enlace en `sites-enabled` y `nginx -t && systemctl reload nginx`. En RHEL, un `.conf` nuevo en `conf.d/` suele bastar.

## Bloques y directivas

La configuración es jerárquica. Cada bloque `{ }` anida contexto.

| Bloque | Nivel | Contenido típico |
| --- | --- | --- |
| `events` | Global | `worker_connections` — cuántas conexiones por worker. |
| `http` | Global | Directivas HTTP compartidas y `server` dentro. |
| `server` | Virtual host | `listen`, `server_name`, `location`, TLS. |
| `location` | URI | `root`, `proxy_pass`, reglas por ruta. |
| `upstream` | Dentro de `http` | Grupo de backends para balanceo. |

Directivas que aparecen en casi todo despliegue:

| Directiva | Qué fija |
| --- | --- |
| `listen` | Puerto e interfaz (`80`, `443 ssl`, `8080`). |
| `server_name` | Nombres que activan este `server` (SNI en HTTPS). |
| `root` | Directorio de archivos para peticiones estáticas. |
| `index` | Archivo por defecto (`index.html`). |
| `location` | Coincidencia de URI (`/`, `/api/`, `=` exacta, `~` regex). |
| `proxy_pass` | URL del backend (`http://127.0.0.1:8080`). |
| `ssl_certificate` y `ssl_certificate_key` | Par de certificado y clave privada. |
| `access_log` / `error_log` | Ruta o `off` por `server` o `location`. |

El primer `location` que coincide gana según el tipo de modificador. Una `location /api/` más específica debe ir antes o usar prefijo claro; las regex tienen reglas de precedencia que conviene revisar en la documentación oficial cuando mezclas `^~` y `~`.

## Proxy inverso

Un `server` escucha en el puerto público. Las peticiones hacia `/api/` van a una aplicación que solo escucha en localhost.

```nginx
upstream api_backend {
    server 127.0.0.1:8080;
    keepalive 32;
}

server {
    listen 80;
    server_name ejemplo.local;

    location /api/ {
        proxy_pass http://api_backend/;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 10s;
        proxy_read_timeout 60s;
    }
}
```

La barra final en `proxy_pass` importa: `http://api_backend/` reescribe la URI; sin barra se pasa la URI completa. Las cabeceras `X-Forwarded-*` permiten al backend saber IP real y si el cliente usó HTTPS delante del proxy.

| Pieza del ejemplo | Rol |
| --- | --- |
| `upstream api_backend` | Nombre lógico del backend; permite añadir más `server` luego para balanceo. |
| `keepalive 32` | Reutiliza conexiones HTTP hacia el backend; reduce latencia frente a abrir TCP en cada petición. |
| `proxy_http_version 1.1` | HTTP/1.1 es necesario para keepalive hacia el upstream. |
| `proxy_set_header Host` | El backend recibe el mismo host que eligió el cliente (virtual host, enlaces absolutos). |
| `X-Real-IP` | IP del cliente vista por NGINX. |
| `X-Forwarded-For` | Cadena de proxies; útil si hay más de uno delante. |
| `X-Forwarded-Proto` | `http` o `https` tal como llegó NGINX; la API puede generar URLs correctas. |
| `proxy_*_timeout` | Evita workers colgados si el backend no responde; ajusta según latencia real de la API. |

Si el backend tarda o cae, el `error.log` mostrará `upstream timed out` o `connection refused`. Ajusta timeouts y comprueba que el proceso escucha en la IP y puerto del `upstream`.

## TLS

**HTTPS** añade cifrado y autenticación del servidor: el cliente y NGINX negocian TLS en el puerto **443** antes de enviar la petición HTTP. NGINX necesita dos piezas en disco: el **certificado** (público, lo ve el navegador) y la **clave privada** (solo en el servidor; sin ella no puede descifrar).

En un host con varios sitios, el cliente envía el nombre en **SNI** (`server_name`); NGINX elige el bloque `server` correcto y el par certificado/clave que corresponde a ese nombre.

HTTPS se configura en el mismo `server` o en uno dedicado al puerto 443:

```nginx
server {
    listen 443 ssl;
    server_name ejemplo.local;

    ssl_certificate     /etc/ssl/certs/ejemplo.crt;
    ssl_certificate_key /etc/ssl/private/ejemplo.key;

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers off;

    location / {
        root /var/www/ejemplo;
        index index.html;
    }
}

server {
    listen 80;
    server_name ejemplo.local;
    return 301 https://$host$request_uri;
}
```

| Directiva o línea | Qué hace en este ejemplo |
| --- | --- |
| `listen 443 ssl` | Escucha en 443 y activa TLS en este `server`. |
| `ssl_certificate` | Ruta al certificado (o cadena) que el servidor presenta al cliente. |
| `ssl_certificate_key` | Clave privada emparejada con ese certificado. |
| `ssl_protocols` | Versiones TLS permitidas; 1.2 y 1.3 son el mínimo razonable hoy. |
| `ssl_prefer_server_ciphers off` | En TLS 1.3 el cliente suele elegir cipher; esta línea evita preferencias obsoletas del servidor. |
| `return 301 https://$host$request_uri` | En el puerto 80, responde redirección permanente a la misma ruta pero por HTTPS. `$host` respeta el nombre que pidió el cliente. |

En producción los certificados suelen venir de Let's Encrypt (`certbot`) o del PKI del banco. La clave privada no debe ser legible por usuarios de la aplicación; permisos `640` y grupo del que use NGINX (`www-data` / `nginx`).

Redirigir todo el HTTP a HTTPS evita credenciales y cookies en claro. Mantén `nginx -t` después de cada cambio de ruta de certificado: un certificado caducado, un CN/SAN que no coincide con `server_name` o una ruta mal escrita impiden el `reload` o rompen el handshake (ver `SSL_do_handshake() failed` en `error.log`).

## Angular en el puerto 443

Este apartado une tres capas que en producción van separadas pero encadenadas: **compilar** la app, **publicar** los archivos en el servidor y **exponer** esos archivos por HTTPS con NGINX.

### Cómo encaja Angular con NGINX

Angular, una vez compilado, es una **SPA** (aplicación de una sola página): el navegador carga `index.html` y unos bundles JavaScript; las rutas como `/clientes/123` las resuelve el **enrutador de Angular en el cliente**, no existen como carpetas en disco. NGINX no ejecuta TypeScript ni Node en este modelo: solo sirve archivos estáticos.

Si NGINX usara solo `try_files $uri $uri/ =404`, al refrescar el navegador en `/clientes/123` buscaría un archivo llamado `123` y devolvería **404**. Por eso el patrón habitual es devolver `index.html` cuando no hay archivo físico; el bundle ya cargado o que cargará con esa página rehidrata la ruta.

Flujo resumido:

1. En la máquina de build: `ng build --configuration production` genera la carpeta `dist/…` (en Angular 17+ suele ser `dist/nombre-proyecto/browser`).
2. En el servidor: copias ese contenido a una ruta fija, por ejemplo `/var/www/mi-app`, con permisos de lectura para el usuario worker de NGINX.
3. En NGINX: un `server` con `listen 443 ssl` apunta `root` a esa carpeta y usa `try_files` para la SPA.

Ejemplo de publicación (ajusta usuario y ruta):

```bash
# En el servidor, directorio destino
sudo mkdir -p /var/www/mi-app
sudo rsync -av --delete ./dist/mi-app/browser/ /var/www/mi-app/
sudo chown -R root:www-data /var/www/mi-app
sudo find /var/www/mi-app -type d -exec chmod 755 {} \;
sudo find /var/www/mi-app -type f -exec chmod 644 {} \;
```

`rsync --delete` evita dejar JS viejos mezclados tras un despliegue nuevo. El usuario `www-data` (o `nginx`) debe poder leer; no hace falta que sea dueño si los permisos de grupo o «otros» permiten lectura.

### Bloque estático: qué hace cada directiva

El mismo bloque se reutiliza dentro del `server` en 80 (antes del certificado) y en 443 (con TLS):

```nginx
location / {
    root /var/www/mi-app;
    index index.html;
    try_files $uri $uri/ /index.html;
}
```

| Directiva | Significado |
| --- | --- |
| `location /` | Aplica a todas las URIs de este `server` salvo otras `location` más específicas (p. ej. `/api/`). |
| `root /var/www/mi-app` | Ante la petición `/main.js`, NGINX busca el archivo `/var/www/mi-app/main.js`. |
| `index index.html` | Si la URI es un directorio, sirve `index.html` dentro de él. |
| `try_files $uri $uri/ /index.html` | 1) ¿Existe archivo? → sírvelo. 2) ¿Existe directorio? → trátalo (con `index`). 3) Si no → sirve `/index.html` (ruta interna, sin redirección visible al usuario). |

Las peticiones a `*.js`, `*.css` e imágenes con hash en el nombre siguen yendo al archivo real; solo las rutas «de aplicación» caen en el fallback.

### HTTPS con Let's Encrypt (Certbot)

**Let's Encrypt** es una autoridad de certificación gratuita. Emite certificados de vida corta (~90 días). **Certbot** es el cliente que habla con la CA, guarda los PEM en el disco y puede modificar NGINX.

El método más común con NGINX es **HTTP-01**: Let's Encrypt pide una prueba en `http://tu-dominio/.well-known/acme-challenge/...`. NGINX debe atender el puerto **80** con el `server_name` correcto para que la prueba llegue a este servidor. Por eso el orden habitual es: sitio en HTTP funcionando → luego Certbot → luego redirección total a HTTPS.

Requisitos previos: el registro DNS de `app.ejemplo.com` apunta a la IP del servidor; firewall y balanceadores permiten tráfico entrante en 80 y 443.

#### Paso 1 — Instalar Certbot y el plugin de NGINX

En Debian/Ubuntu:

```bash
sudo apt update
sudo apt install certbot python3-certbot-nginx
```

| Paquete | Función |
| --- | --- |
| `certbot` | Binario que obtiene, renueva y revoca certificados; escribe en `/etc/letsencrypt/`. |
| `python3-certbot-nginx` | Plugin que lee tu config NGINX, añade el desafío ACME y puede crear el bloque `listen 443 ssl`. |

En RHEL/Alma/Rocky instala desde EPEL o el [repositorio oficial de Certbot](https://certbot.eff.org/); los nombres suelen ser los mismos.

#### Paso 2 — Sitio en HTTP con la SPA lista

Define un `server` solo en el puerto 80 con el nombre real y los archivos ya desplegados. Certbot localizará este bloque por `server_name`:

```nginx
server {
    listen 80;
    server_name app.ejemplo.com;

    root /var/www/mi-app;
    index index.html;
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

| Línea | Por qué importa aquí |
| --- | --- |
| `listen 80` | Puerto que usa HTTP-01 desde internet. |
| `server_name app.ejemplo.com` | Debe coincidir con el dominio del certificado y con el DNS. |
| `root` + `try_files` | Tu app ya debe responder en HTTP antes de pedir el certificado; así validas despliegue y desafío a la vez. |

Aplicar la config sin errores:

```bash
sudo nginx -t && sudo systemctl reload nginx
```

`nginx -t` valida sintaxis y que las rutas de certificados existentes (si hay) sean legibles; no deja el servicio a medias si algo falla.

#### Paso 3 — Emitir el certificado e integrar HTTPS

```bash
sudo certbot --nginx -d app.ejemplo.com
```

| Parte del comando | Qué hace |
| --- | --- |
| `certbot` | Cliente ACME. |
| `--nginx` | Usa el plugin: edita (o sugiere editar) los archivos en `/etc/nginx/`. |
| `-d app.ejemplo.com` | Dominio incluido en el certificado (puedes repetir `-d` para varios nombres). |

El asistente pide correo (avisos de expiración), aceptación de términos y, al final, si quieres **redirigir todo HTTP a HTTPS**. En producción conviene aceptar esa redirección.

Tras el éxito, los archivos útiles viven en `/etc/letsencrypt/live/app.ejemplo.com/` (enlaces a versiones con fecha en `archive/`). Un bloque **443** equivalente al que deja Certbot — o que puedes mantener a mano — es:

```nginx
server {
    listen 443 ssl http2;
    server_name app.ejemplo.com;

    ssl_certificate     /etc/letsencrypt/live/app.ejemplo.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/app.ejemplo.com/privkey.pem;
    include             /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam         /etc/letsencrypt/ssl-dhparams.pem;

    root /var/www/mi-app;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }
}

server {
    listen 80;
    server_name app.ejemplo.com;
    return 301 https://$host$request_uri;
}
```

| Directiva / archivo | Rol |
| --- | --- |
| `listen 443 ssl http2` | HTTPS en 443; `http2` permite HTTP/2 sobre TLS (multiplexación de peticiones). |
| `fullchain.pem` | Certificado del sitio + intermediarios; el navegador puede validar la cadena hasta una CA de confianza. |
| `privkey.pem` | Clave privada; nunca la sirvas como archivo estático ni la subas al repositorio de la app. |
| `options-ssl-nginx.conf` | Ciphers y opciones TLS recomendadas por Certbot; centraliza buenas prácticas. |
| `ssl-dhparam.pem` | Parámetros Diffie-Hellman para cipher suites que lo usan; refuerza el intercambio de claves. |

Si `options-ssl-nginx.conf` o `ssl-dhparams.pem` no existen, créalos con la guía de Certbot para tu versión; sin ellos puedes usar solo `ssl_protocols TLSv1.2 TLSv1.3` como en el bloque autofirmado, pero pierdes el perfil predefinido.

#### Renovación y operación

Los certificados de Let's Encrypt caducan; la renovación es parte del diseño:

```bash
sudo certbot renew --dry-run
sudo systemctl list-timers | grep certbot
```

| Acción | Explicación |
| --- | --- |
| `certbot renew` | Solo renueva lo que está por vencer; no duplica certificados sanos cada día. |
| `--dry-run` | Simula contra la API de staging; útil para comprobar que el timer no fallará en silencio. |
| Timer systemd | Ejecuta `renew` dos veces al día; si hay certificado nuevo, los hooks recargan NGINX. |

Si cambias solo la app Angular, suele bastar `rsync` al `root`; no hace falta tocar Certbot. Si cambias `server_name` o dominios, emite un certificado nuevo con `-d` actualizado.

**API en el mismo sitio:** el front y la API comparten nombre y certificado. Las peticiones a `/api/` no deben caer en `try_files` de la SPA; define una `location /api/` con `proxy_pass` hacia tu backend en `127.0.0.1`, como en la sección de proxy inverso, dentro del mismo bloque `server` en 443.

### Certificado autofirmado (laboratorio)

Aquí **tú** actúas como autoridad de certificación: generas certificado y clave en el servidor. El cifrado en tránsito funciona, pero ningún navegador confía en esa CA por defecto. Sirve para aprender, entornos locales o VLAN donde importas el `.crt` en cada equipo.

No uses autofirmado en un dominio público si esperas que los usuarios entren sin advertencias.

#### Paso 1 — Crear certificado y clave con OpenSSL

```bash
sudo mkdir -p /etc/ssl/private
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/mi-app-selfsigned.key \
  -out /etc/ssl/certs/mi-app-selfsigned.crt \
  -subj "/CN=app.ejemplo.local"
sudo chmod 640 /etc/ssl/private/mi-app-selfsigned.key
```

| Opción / argumento | Qué significa |
| --- | --- |
| `req -x509` | Crea un certificado autofirmado en un solo paso (no una CSR pendiente de firma externa). |
| `-nodes` | Sin cifrar la clave privada en disco (NGINX puede arrancar sin pedir contraseña en cada reload). |
| `-days 365` | Validez en días; tras eso hay que regenerar o el handshake fallará. |
| `-newkey rsa:2048` | Genera clave RSA nueva de 2048 bits junto con el certificado. |
| `-keyout` / `-out` | Rutas de clave privada y certificado público. |
| `-subj "/CN=..."` | Nombre común del certificado; debe coincidir con lo que el usuario escribe en el navegador (o con una entrada en `/etc/hosts`). |
| `chmod 640` | Solo root y el grupo autorizado leen la clave; el resto de usuarios no. |

#### Paso 2 — Referenciar el par en NGINX (puerto 443)

La parte Angular es idéntica a producción; solo cambian las rutas `ssl_*`:

```nginx
server {
    listen 443 ssl;
    server_name app.ejemplo.local;

    ssl_certificate     /etc/ssl/certs/mi-app-selfsigned.crt;
    ssl_certificate_key /etc/ssl/private/mi-app-selfsigned.key;

    ssl_protocols TLSv1.2 TLSv1.3;

    root /var/www/mi-app;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }
}

server {
    listen 80;
    server_name app.ejemplo.local;
    return 301 https://$host$request_uri;
}
```

Tras guardar en `conf.d/` o `sites-available`:

```bash
sudo nginx -t && sudo systemctl reload nginx
```

#### Paso 3 — Probar y confiar en el certificado

- **`/etc/hosts`** en tu PC: línea `203.0.113.10 app.ejemplo.local` si el servidor no tiene DNS interno.
- **`curl -vk https://app.ejemplo.local/`** — `-k` ignora la verificación (solo diagnóstico); `-v` muestra el handshake y el CN del certificado.
- **Navegador:** la primera visita muestra advertencia; en lab puedes aceptarla una vez o importar `mi-app-selfsigned.crt` como CA/confianza en el sistema operativo.

| Criterio | Let's Encrypt (Certbot) | Autofirmado |
| --- | --- | --- |
| Uso | Producción con nombre público | Lab, pruebas, red interna |
| Confianza del navegador | Sí, cadena reconocida | Advertencia hasta importar o aceptar |
| Renovación | Automática con `certbot renew` | Manual antes de que venza `-days` |
| Requisitos | DNS correcto y puerto 80 (u otro desafío ACME) | Solo OpenSSL y NGINX |
| Misma config SPA | `root` + `try_files` → `/index.html` | Igual |

## Manejo del proceso

| Acción | Qué ocurre |
| --- | --- |
| `systemctl reload nginx` | El maestro relee config, lanza workers nuevos y deja morir los viejos cuando terminan conexiones. |
| `systemctl restart nginx` | Cierre brusco y arranque de nuevo. |
| `nginx -s reload` | Equivalente enviado por señal al maestro (si systemd no está en medio). |
| `nginx -s quit` | Apagado ordenado. |

La directiva `user` en `nginx.conf` define con qué cuenta corren los **workers**. El maestro suele arrancar como root para abrir el puerto 80/443; los workers no deberían necesitar root. En Debian el usuario suele ser `www-data`; en RHEL, `nginx`.

No edites la configuración en caliente en el único nodo sin `-t` ni backup. Un error de sintaxis en reload rechazado es mejor que un reload que deja half-workers con config distinta.

## Mantenimiento

**Antes de cada cambio:** copia o control de versiones de `conf.d/` y `sites-available/`; `nginx -t`; `reload`.

**Logs:** crecen sin límite si no hay rotación. En muchas instalaciones `logrotate` ya trae reglas para `/var/log/nginx/*.log` con `reload` tras rotar. Comprueba que exista y que NGINX reabra los descriptores.

**Actualización del paquete:** el gestor instala el binario nuevo; la config en `/etc/nginx` se conserva salvo que el paquete deje un `.rpmnew` o `.dpkg-dist`. Revisa esos archivos tras el upgrade. Luego `nginx -t` y `systemctl reload nginx`.

**Limpieza:** quita enlaces rotos en `sites-enabled` y configs de prueba. Un `server_name` duplicado o un `default_server` olvidado produce comportamientos difíciles de depurar.

**Permisos:** solo lo que NGINX debe leer (`root`) necesita lectura para el usuario worker. No pongas claves TLS en directorios servidos como `root`.

## Monitoreo

**Logs de acceso** (`access.log`): una línea por petición — IP, método, URI, código, tamaño, referer. Sirve para volumen, códigos 4xx/5xx y rutas calientes.

**Log de errores** (`error.log`): fallos de configuración, TLS, upstream, permisos. Nivel `warn` o `error` en producción; `debug` solo en ventanas cortas porque llena disco.

Patrones que conviene vigilar:

| Mensaje o señal | Suele indicar |
| --- | --- |
| `connect() failed` / `connection refused` | Backend caído o puerto equivocado. |
| `upstream timed out` | Backend lento o `proxy_read_timeout` corto. |
| `SSL_do_handshake() failed` | Cliente antiguo, certificado mal instalado o SNI incorrecto. |
| Pico de `499` o `502` en access | Cliente cerró antes de respuesta o upstream falló. |

**stub_status** (módulo `http_stub_status_module`, a menudo incluido): endpoint de métricas básicas. Debe escucharse solo en localhost o red admin:

```nginx
location /nginx_status {
    stub_status;
    allow 127.0.0.1;
    deny all;
}
```

`curl http://127.0.0.1/nginx_status` muestra conexiones activas y contadores. Para métricas exportables a Prometheus suele usarse el exporter oficial o NGINX Plus; aquí no entra en alcance.

**systemd:** `journalctl -u nginx.service -b` recoge arranques fallidos del servicio. Combinado con `error.log` cubre la mayoría de incidentes.

## Buenas prácticas

- Ejecutar **siempre** `nginx -t` antes de `reload`.
- **Menor privilegio:** workers con `user` dedicado; aplicaciones detrás del proxy sin puertos públicos.
- **Ocultar versión** en respuestas de error: `server_tokens off;` en `http` (no sustituye parches de seguridad).
- **Límite de peticiones** básico ante abuso: `limit_req_zone` y `limit_req` en `location` sensibles.
- **Cabeceras de seguridad** en `server` o `location` cuando sirves HTML (`X-Frame-Options`, `Content-Security-Policy` según política).
- **No usar root del sistema** como `root` de un sitio.
- **Backups y cambios graduales:** un sitio por archivo; nombres claros; comentario con fecha y ticket si aplica.
- **Fail cerrando:** si TLS o upstream no está listo, mejor que el `server` no responda bien que servir tráfico a un backend equivocado sin aviso en logs.

## Ejemplo reunido

Sitio ficticio `app.ejemplo.local`: front **Angular** (o SPA similar) en `/`, API Java u otro backend en `/api/`, todo en HTTPS. El certificado del ejemplo asume un `.crt` de CA interna o autofirmado; en internet público sustituye las rutas `ssl_*` por las de Let's Encrypt del apartado anterior.

Lectura por bloques:

1. **`upstream app_api`** — El proceso de la API escucha en `127.0.0.1:8080`; no está expuesto en el firewall.
2. **Primer `server` (puerto 80)** — Solo redirige a HTTPS; no sirve contenido en claro.
3. **Segundo `server` (443)** — Termina TLS, registra en logs propios y reparte tráfico por `location`.

```nginx
upstream app_api {
    server 127.0.0.1:8080;
}

server {
    listen 80;
    server_name app.ejemplo.local;
    return 301 https://$host$request_uri;
}

server {
    listen 443 ssl;
    server_name app.ejemplo.local;

    ssl_certificate     /etc/ssl/certs/app.ejemplo.local.crt;
    ssl_certificate_key /etc/ssl/private/app.ejemplo.local.key;

    access_log /var/log/nginx/app.ejemplo.access.log;
    error_log  /var/log/nginx/app.ejemplo.error.log warn;

    location / {
        root /var/www/app.ejemplo;
        index index.html;
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass http://app_api/;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto https;
    }
}
```

| `location` | Comportamiento |
| --- | --- |
| `/` | Archivos del build Angular bajo `/var/www/app.ejemplo`; rutas de app sin archivo físico reciben `index.html`. |
| `/api/` | Todo lo que empieza por `/api/` va al upstream; la barra final en `proxy_pass` quita ese prefijo al reenviar (p. ej. `/api/users` → backend `/users` si el backend está montado en raíz). |

Guardar como `/etc/nginx/conf.d/app.ejemplo.conf` (RHEL) o en `sites-available` + enlace en `sites-enabled` (Debian). Siempre validar antes de aplicar:

```bash
sudo nginx -t && sudo systemctl reload nginx
```

Comprobación manual: `curl -sI https://app.ejemplo.local/` debe devolver `200` o `304`; `curl -sI https://app.ejemplo.local/api/health` debe reflejar lo que responda el backend en `:8080`.

## Glosario

| Término | En este documento |
| --- | --- |
| Master | Proceso que lee config y gestiona workers. |
| Worker | Proceso que atiende conexiones de clientes. |
| Virtual host | Bloque `server` con su `server_name` y `listen`. |
| Upstream | Grupo de servidores backend detrás de `proxy_pass`. |
| Location | Regla que elige qué hacer con una URI. |
| Reload graceful | Recarga de config sin cortar conexiones ya abiertas. |
| Terminación TLS | NGINX descifra HTTPS hacia el cliente. |
| Proxy inverso | NGINX recibe la petición pública y llama al backend. |
| SPA | Una sola página cargada; rutas posteriores las resuelve JavaScript en el navegador. |
| `try_files` | Orden de búsqueda de archivo en disco antes de un fallback interno. |
| SNI | Nombre de host enviado en el handshake TLS para elegir certificado y `server`. |
| ACME / HTTP-01 | Protocolo de Let's Encrypt; prueba de control del dominio vía HTTP en puerto 80. |
| Certbot | Cliente que obtiene y renueva certificados Let's Encrypt e integra con NGINX. |