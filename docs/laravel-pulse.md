---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Laravel · Pulse</p>
<p class="portada-titulo">Laravel Pulse</p>
<p class="portada-caso">Métricas, servicio y panel de control</p>
<div class="portada-capas">
<p><span>Tablero</span>Ruta /pulse</p>
<p><span>Servicio</span>pulse:check con systemd</p>
<p><span>Control</span>Arrancar, detener, reiniciar</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Cómo instalar y usar Laravel Pulse, dejar el proceso de comprobación como servicio del sistema y operar ese servicio desde un tablero propio: activar, detener y reiniciar.</p>
<ul class="portada-lista">
<li>Instalación, autorización y lectura de tarjetas</li>
<li>Unidad systemd de pulse:check y pulse:work</li>
<li>Tablero de control con sudoers acotado</li>
</ul>
<p class="portada-nota">Documento didáctico. El caso Portal Horizonte y las rutas de ejemplo no corresponden a un sistema real.</p>
</div>
</section>

# Laravel Pulse

**Laravel Pulse** es el paquete de primera parte que muestra, en un tablero, el rendimiento y el uso de una aplicación Laravel. Recoge peticiones lentas, trabajos lentos, consultas lentas, excepciones, colas, caché y, si corre el proceso de comprobación, el uso de CPU, memoria y disco de cada servidor.

Este texto cubre la implementación y el uso de Pulse en una aplicación Laravel, el servicio que mantiene `pulse:check` en marcha y un tablero propio que activa, detiene y reinicia ese servicio. El caso de ejemplo es **Portal Horizonte**, una aplicación ficticia en un servidor Linux con systemd. Quedan fuera Laravel Telescope como depurador evento a evento, Laravel Nightwatch como servicio alojado y un clúster de Kubernetes.

## Qué es Pulse

Pulse observa la aplicación mientras atiende tráfico. No sustituye el log de errores ni un APM de trazas distribuidas. Su trabajo es responder, de un vistazo, dónde se atasca el sistema y quién lo usa más.

Hay tres piezas, y conviene no mezclarlas:

| Pieza | Qué es |
| --- | --- |
| Recorders | Clases que escuchan eventos del framework y anotan entradas: una petición, un trabajo, una consulta, una excepción. |
| Almacén | Tablas en MySQL, MariaDB o PostgreSQL. En tráfico alto, un flujo de Redis delante de esas tablas. |
| Tablero `/pulse` | Vista Livewire con tarjetas. Lee agregados y los muestra por ventana de tiempo. |

La tarjeta **Servers** pide una cuarta pieza: el comando `php artisan pulse:check`. Ese comando es un proceso de larga duración. En cada servidor que se quiera ver en la tarjeta hay que dejarlo corriendo. Si se cierra la terminal, la tarjeta deja de actualizar CPU, memoria y disco.

Pulse y Telescope resuelven preguntas distintas. Pulse agrega: las diez rutas más lentas de la última hora. Telescope guarda el evento concreto: esta petición, con estas consultas y este usuario. En un servidor de producción suele bastar Pulse. Telescope, si se usa, se reserva a un entorno acotado.

## Qué hace falta

Pulse se instala dentro de la aplicación Laravel. El almacén de primera parte pide MySQL, MariaDB o PostgreSQL. Si la aplicación usa SQLite u otro motor, las tablas de Pulse van a una base aparte de uno de esos tres.

| Recurso | Para qué |
| --- | --- |
| Laravel 11 o posterior, PHP 8.2 o posterior | El paquete `laravel/pulse` de la línea actual. |
| Composer | Instalar el paquete. |
| MySQL, MariaDB o PostgreSQL | Tablas `pulse_*`. |
| Caché configurada | `pulse:restart` deja la señal de reinicio en la caché. |
| systemd | Supervisar `pulse:check` en el servidor Linux. |
| Un usuario autenticado con permiso | El tablero `/pulse` y el tablero de control del servicio. |

En desarrollo local basta `php artisan serve` o el servidor de la máquina, más una terminal con `pulse:check`. En el servidor, PHP-FPM o el worker que ya sirve la aplicación, y systemd para el proceso de Pulse.

## Instalación

En la raíz de Portal Horizonte:

```bash
composer require laravel/pulse
php artisan vendor:publish --provider="Laravel\Pulse\PulseServiceProvider"
php artisan migrate
```

`vendor:publish` deja `config/pulse.php` y las migraciones. `migrate` crea las tablas. Después, con la aplicación en marcha, el tablero está en `/pulse`.

Si solo hace falta el archivo de configuración, sin volver a publicar migraciones:

```bash
php artisan vendor:publish --tag=pulse-config
```

Muchas opciones se controlan con variables de entorno. Las que más se tocan al poner Pulse en marcha son estas:

```ini
PULSE_ENABLED=true
PULSE_PATH=pulse
PULSE_SERVER_NAME=portal-horizonte-1
```

`PULSE_ENABLED=false` apaga la captura sin desinstalar el paquete. `PULSE_PATH` cambia la ruta del tablero. `PULSE_SERVER_NAME` es el nombre que verá la tarjeta Servers. Si no se declara, Pulse usa el valor de `gethostname()`. Cada servidor que ejecute `pulse:check` necesita un nombre distinto.

Si la configuración de caché define `serializable_classes`, las tarjetas por defecto piden estas clases en esa lista:

```php
<?php

'serializable_classes' => [
    // ...
    Carbon\CarbonImmutable::class,
    Illuminate\Support\Collection::class,
    stdClass::class,
],
```

Comprueba el tablero en local, con `APP_ENV=local`:

```bash
php artisan serve
```

Abre `http://127.0.0.1:8000/pulse`. En `local`, Pulse deja entrar sin el gate de producción. Fuera de `local`, la misma URL responde 403 hasta que se defina `viewPulse`.

## Autorización del tablero

En producción el tablero no queda abierto. El gate `viewPulse` decide quién entra. Se declara en `app/Providers/AppServiceProvider.php`:

```php
<?php

namespace App\Providers;

use App\Models\User;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function boot(): void
    {
        Gate::define('viewPulse', function (User $user) {
            return $user->isAdmin();
        });
    }
}
```

`isAdmin()` es el criterio de Portal Horizonte. Sustitúyelo por el rol, el permiso o la lista de correos que use la aplicación. El usuario tiene que estar autenticado: el gate recibe el modelo `User`, no una visita anónima.

El mismo archivo puede resolver cómo se muestra cada usuario en las tarjetas de uso. Pulse guarda el identificador. Al pintar el tablero busca `name` y `email` en el modelo autenticable y pide el avatar a Gravatar. Para cambiar esos campos:

```php
<?php

use Laravel\Pulse\Facades\Pulse;

Pulse::user(fn ($user) => [
    'name' => $user->name,
    'extra' => $user->email,
    'avatar' => $user->avatar_url,
]);
```

Quien entra a `/pulse` ve métricas de toda la aplicación: rutas, trabajos, consultas y, a veces, identificadores de usuario. Ese permiso es de operación, no de cualquier cuenta del portal.

## Uso del tablero

El tablero se abre en `/pulse`. Arriba se elige la ventana: 1 hora, 6 horas, 24 horas o 7 días. Cada tarjeta se actualiza sola. El uso diario es leer, no configurar.

| Tarjeta | Qué muestra | Cuándo mirarla |
| --- | --- | --- |
| Servers | CPU, memoria y disco de cada servidor con `pulse:check`. | Un pico de carga, un disco que se llena, un nodo que dejó de reportar. |
| Application Usage | Los usuarios con más peticiones, más trabajos o más peticiones lentas. | Un usuario o un proceso que concentra el tráfico. |
| Exceptions | Frecuencia y recencia de excepciones, agrupadas por clase y origen. | Tras un despliegue o un aviso de error. |
| Queues | Trabajos encolados, en proceso, procesados, liberados y fallidos. | Una cola que crece o un worker parado. |
| Slow Requests | Peticiones por encima del umbral, 1000 ms por defecto. | Una ruta que el usuario percibe lenta. |
| Slow Jobs | Trabajos de cola por encima del umbral. | Un job que bloquea al worker. |
| Slow Queries | Consultas SQL por encima del umbral. | Un listado o un informe que dispara el tiempo de respuesta. |
| Slow Outgoing Requests | Llamadas del cliente HTTP de Laravel por encima del umbral. | Una API externa que retrasa la petición propia. |
| Cache | Aciertos y fallos, en global y por clave. | Una caché que no acierta y deja pasar la carga a la base. |

La tarjeta Servers permanece vacía o congelada si `pulse:check` no corre. El resto de tarjetas se alimenta del tráfico de la aplicación: una petición HTTP o un trabajo de cola basta para que los recorders anoten.

Para cambiar el mosaico se publica la vista:

```bash
php artisan vendor:publish --tag=pulse-dashboard
```

Queda `resources/views/vendor/pulse/dashboard.blade.php`. El componente `<x-pulse>` arma una rejilla de 12 columnas. `full-width` usa todo el ancho. Cada tarjeta acepta `cols` y `rows`. `expand` muestra la tarjeta entera, sin desplazamiento interno.

```html
<x-pulse>
    <livewire:pulse.servers cols="full" ignore-after="3 hours" />
    <livewire:pulse.usage cols="4" rows="2" />
    <livewire:pulse.slow-queries expand />
</x-pulse>
```

`ignore-after` oculta un servidor que dejó de reportar hace más de ese tiempo. Sirve cuando se sustituye una máquina y el nombre viejo ya no debe ocupar la tarjeta.

Si una consulta SQL es tan larga que el resaltado atasca el navegador:

```html
<livewire:pulse.slow-queries without-highlighting />
```

## Recorders y umbrales

Los recorders viven en `config/pulse.php`, dentro de `recorders`. Cada uno puede llevar `enabled`, `sample_rate`, umbral e `ignore`. El umbral por defecto de peticiones, trabajos, consultas y llamadas salientes es 1000 milisegundos.

Un umbral distinto para una ruta que ya se sabe lenta:

```php
<?php

Recorders\SlowRequests::class => [
    'threshold' => [
        '#^/admin/#' => 5000,
        'default' => env('PULSE_SLOW_REQUESTS_THRESHOLD', 1000),
    ],
],
```

La primera expresión regular que coincide gana. Si ninguna coincide, se usa `default`. El mismo patrón vale para `SlowJobs`, `SlowQueries` y `SlowOutgoingRequests`.

Para no anotar el tráfico de Pulse ni el de comprobación de salud:

```php
<?php

'ignore' => [
    '#^/pulse$#',
    '#^/up$#',
],
```

Algunos recorders agrupan claves parecidas con `groups`: una expresión regular busca y sustituye. Así `/pedidos/1842` y `/pedidos/1843` pueden verse como `/pedidos/*`. El primer patrón que coincide es el que se aplica.

Hay un filtro de aplicación, aparte del `ignore` de cada recorder. Sirve para no registrar la actividad de quien opera el tablero:

```php
<?php

use Illuminate\Support\Facades\Auth;
use Laravel\Pulse\Entry;
use Laravel\Pulse\Facades\Pulse;
use Laravel\Pulse\Value;

Pulse::filter(function (Entry|Value $entry) {
    return Auth::user()?->isNotAdmin() ?? true;
});
```

El filtro se declara en `boot` de `AppServiceProvider`. Si la función devuelve verdadero, Pulse guarda la entrada.

El recorder **Servers** mide CPU, memoria y los directorios declarados en la configuración. Sin `pulse:check` en ese servidor, la tarjeta no tiene muestras nuevas.

## El proceso pulse:check

`php artisan pulse:check` sondea el servidor y escribe las muestras que lee la tarjeta Servers. Es un proceso de larga duración. En una terminal de desarrollo:

```bash
php artisan pulse:check
```

La terminal queda ocupada. Al cerrarla, el proceso muere. En el servidor hace falta un supervisor que lo mantenga vivo y lo vuelva a lanzar si cae. La documentación de Pulse nombra Supervisor. En un Linux actual el mismo papel lo cumple una unidad systemd, que es el camino de esta guía.

`pulse:check` carga el código al arrancar. Un despliegue que cambia recorders, umbrales o el propio Pulse no entra en el proceso viejo. Hay dos reinicios distintos:

| Acción | Qué hace |
| --- | --- |
| `php artisan pulse:restart` | Deja una señal en la caché. El proceso termina con orden y el supervisor lo vuelve a lanzar. Es el reinicio del despliegue. |
| `systemctl restart pulse-check.service` | systemd para la unidad y arranca otra. Corta el proceso aunque la caché no responda. |

`pulse:restart` pide una caché que funcione. Si `CACHE_STORE` apunta a un driver mal configurado, la señal no llega y el proceso sigue con el código anterior.

Cuando el ingest es Redis, aparece un segundo proceso de larga duración: `php artisan pulse:work`. Mueve las entradas del flujo de Redis a las tablas. También hay que supervisarlo, y `pulse:restart` lo alcanza igual.

## Servicio con systemd

La unidad convierte `pulse:check` en un servicio del sistema: arranca con la máquina, se puede parar y reiniciar, y deja rastro en el journal. El detalle de unidades y de `systemctl` está en la guía de servicios en Linux. Aquí va la unidad concreta de Pulse.

Archivo `/etc/systemd/system/pulse-check.service`:

```ini
[Unit]
Description=Laravel Pulse check (Portal Horizonte)
Documentation=https://laravel.com/docs/pulse
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/var/www/portal-horizonte
ExecStart=/usr/bin/php artisan pulse:check
Restart=on-failure
RestartSec=5
KillSignal=SIGTERM
TimeoutStopSec=30
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
```

Ajusta tres valores a la máquina real: el usuario del pool de PHP (`www-data` en Debian y Ubuntu; en RHEL suele ser `nginx` o `apache`), la ruta de la aplicación y la ruta de `php` (`command -v php`). `WorkingDirectory` tiene que ser la raíz de Laravel, donde está `artisan`. El proceso corre con el mismo usuario que la aplicación, no como root.

Si el ingest es Redis, una segunda unidad `pulse-work.service` copia el mismo esquema y cambia `Description` y `ExecStart` a `/usr/bin/php artisan pulse:work`.

Alta y comprobación:

```bash
sudo systemd-analyze verify /etc/systemd/system/pulse-check.service
sudo systemctl daemon-reload
sudo systemctl enable --now pulse-check.service
systemctl status pulse-check.service
journalctl -u pulse-check.service -n 50 --no-pager
```

`enable --now` deja la unidad en el arranque y la pone en marcha ahora. `status` debe mostrar `active (running)` y `enabled`. En el journal aparece el arranque de Artisan. Si la unidad queda `failed`, el journal dice si faltó `WorkingDirectory`, si `php` no está en esa ruta o si la aplicación no pudo conectar a la base.

Comandos de operación en la terminal:

| Comando | Efecto |
| --- | --- |
| `systemctl status pulse-check.service` | Estado, PID y últimas líneas del journal. |
| `sudo systemctl start pulse-check.service` | Arranca el proceso si estaba parado. |
| `sudo systemctl stop pulse-check.service` | Para el proceso. La tarjeta Servers deja de recibir muestras. |
| `sudo systemctl restart pulse-check.service` | Para y vuelve a arrancar. Recarga el código de la aplicación. |
| `sudo systemctl enable pulse-check.service` | Lo pide en el próximo arranque. No lo inicia ahora. |
| `journalctl -u pulse-check.service -e` | Sigue el registro de la unidad. |

Tras editar el archivo de la unidad: `daemon-reload` y después `restart`. Sin `daemon-reload`, systemd sigue con la definición anterior.

`Restart=on-failure` vuelve a lanzar el proceso si termina con error. Un `stop` explícito lo deja parado: systemd no lo interpreta como fallo. Eso importa para el tablero de control: detener el servicio desde el panel tiene que ser un `stop`, no un `kill` suelto.

## Tablero de control del servicio

El tablero `/pulse` muestra métricas. No arranca ni para unidades de systemd. Para operar el servicio desde el navegador, Portal Horizonte añade un segundo tablero: `/operacion/pulse`. Esa pantalla muestra el estado de `pulse-check.service` y ofrece tres acciones: activar, detener y reiniciar.

El flujo es este:

1. Un administrador autenticado abre `/operacion/pulse`.
2. Laravel consulta `systemctl show` y pinta si la unidad está activa, inactiva o en fallo.
3. El administrador pulsa Activar, Detener o Reiniciar.
4. Laravel ejecuta solo ese verbo, solo sobre esa unidad, con `sudo -n`.
5. La pantalla vuelve a leer el estado y deja constancia de quién pidió la acción.

La aplicación web no recibe permiso para mandar en systemd en general. Recibe permiso para tres verbos sobre un nombre de unidad fijo.

### Permiso en sudoers

El usuario de PHP-FPM, aquí `www-data`, puede leer el estado de la unidad sin privilegio. Arrancar, detener y reiniciar piden root. Se concede solo eso, en `/etc/sudoers.d/pulse-check`:

```bash
Cmnd_Alias PULSE_CHECK_CTL = \
    /usr/bin/systemctl start pulse-check.service, \
    /usr/bin/systemctl stop pulse-check.service, \
    /usr/bin/systemctl restart pulse-check.service
www-data ALL=(root) NOPASSWD: PULSE_CHECK_CTL
```

Comprueba la ruta real de `systemctl` con `command -v systemctl`. En algunas distribuciones es `/bin/systemctl`. El archivo se edita con `visudo -f /etc/sudoers.d/pulse-check` y queda con modo `0440`.

Prueba desde la cuenta de la aplicación, no desde root:

```bash
sudo -u www-data sudo -n /usr/bin/systemctl is-active pulse-check.service
sudo -u www-data sudo -n /usr/bin/systemctl restart pulse-check.service
```

La primera línea puede funcionar incluso sin sudoers, porque `is-active` no cambia el estado. La segunda tiene que terminar sin pedir contraseña. Si `sudo` pide clave, PHP-FPM no podrá operar el servicio: el tablero verá un error, no un reinicio a medias.

`NOPASSWD` aquí no abre la máquina. Abre tres comandos exactos. Un `systemctl restart nginx` o un `systemctl stop ssh` siguen denegados.

### Gate, rutas y controlador

El permiso de métricas y el permiso de mando se separan. Ver `/pulse` no implica poder parar el proceso.

```php
<?php

Gate::define('viewPulse', function (User $user) {
    return $user->isAdmin();
});

Gate::define('managePulseService', function (User $user) {
    return $user->isAdmin();
});
```

En Portal Horizonte ambos gates usan `isAdmin()`. En un equipo más grande, `managePulseService` puede quedar en un rol de operación y `viewPulse` en un rol de solo lectura.

Rutas en `routes/web.php`:

```php
<?php

use App\Http\Controllers\PulseServiceController;
use Illuminate\Support\Facades\Route;

Route::middleware(['auth'])->prefix('operacion/pulse')->group(function () {
    Route::get('/', [PulseServiceController::class, 'show'])
        ->name('operacion.pulse');
    Route::post('/activar', [PulseServiceController::class, 'start'])
        ->name('operacion.pulse.start');
    Route::post('/detener', [PulseServiceController::class, 'stop'])
        ->name('operacion.pulse.stop');
    Route::post('/reiniciar', [PulseServiceController::class, 'restart'])
        ->name('operacion.pulse.restart');
});
```

Las tres acciones van por POST, con el token CSRF del formulario. Un GET no cambia el estado del servicio.

Controlador `app/Http/Controllers/PulseServiceController.php`:

```php
<?php

namespace App\Http\Controllers;

use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Process;
use Illuminate\View\View;

class PulseServiceController extends Controller
{
    private const UNIT = 'pulse-check.service';

    public function show(): View
    {
        Gate::authorize('managePulseService');

        return view('operacion.pulse', [
            'status' => $this->status(),
        ]);
    }

    public function start(Request $request): RedirectResponse
    {
        return $this->run($request, 'start', 'activar');
    }

    public function stop(Request $request): RedirectResponse
    {
        return $this->run($request, 'stop', 'detener');
    }

    public function restart(Request $request): RedirectResponse
    {
        return $this->run($request, 'restart', 'reiniciar');
    }

    private function run(Request $request, string $verb, string $label): RedirectResponse
    {
        Gate::authorize('managePulseService');

        $result = Process::timeout(20)->run([
            'sudo', '-n', '/usr/bin/systemctl', $verb, self::UNIT,
        ]);

        Log::info('pulse.service.'.$verb, [
            'user_id' => $request->user()->id,
            'ok' => $result->successful(),
            'error' => $result->errorOutput(),
        ]);

        $message = $result->successful()
            ? 'Se pidió '.$label.' el servicio de Pulse.'
            : 'No se pudo '.$label.' el servicio de Pulse.';

        return redirect()
            ->route('operacion.pulse')
            ->with($result->successful() ? 'status' : 'error', $message);
    }

    private function status(): array
    {
        $result = Process::timeout(10)->run([
            '/usr/bin/systemctl', 'show', self::UNIT,
            '--property=ActiveState,SubState,MainPID,NRestarts,UnitFileState',
            '--no-pager',
        ]);

        $values = [];
        foreach (explode("\n", trim($result->output())) as $line) {
            if (str_contains($line, '=')) {
                [$key, $value] = explode('=', $line, 2);
                $values[$key] = $value;
            }
        }

        return [
            'active' => $values['ActiveState'] ?? 'unknown',
            'sub' => $values['SubState'] ?? 'unknown',
            'pid' => $values['MainPID'] ?? '0',
            'restarts' => $values['NRestarts'] ?? '0',
            'enabled' => $values['UnitFileState'] ?? 'unknown',
            'ok' => $result->successful(),
        ];
    }
}
```

El nombre de la unidad es una constante. El verbo sale de tres métodos, cada uno con su ruta. El cuerpo de la petición no elige ni la unidad ni el comando. `Process` recibe una lista de argumentos, no una cadena de shell: no hay interpolación que un formulario pueda desviar.

Vista `resources/views/operacion/pulse.blade.php`:

```html
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="utf-8">
    <title>Servicio de Pulse · Portal Horizonte</title>
</head>
<body>
    <h1>Servicio de Pulse</h1>
    <p>Unidad <code>pulse-check.service</code></p>

    @if (session('status'))
        <p>{{ session('status') }}</p>
    @endif
    @if (session('error'))
        <p>{{ session('error') }}</p>
    @endif

    <dl>
        <dt>Actividad</dt>
        <dd>{{ $status['active'] }} / {{ $status['sub'] }}</dd>
        <dt>PID</dt>
        <dd>{{ $status['pid'] }}</dd>
        <dt>Reinicios de la unidad</dt>
        <dd>{{ $status['restarts'] }}</dd>
        <dt>En el arranque</dt>
        <dd>{{ $status['enabled'] }}</dd>
    </dl>

    <form method="post" action="{{ route('operacion.pulse.start') }}">
        @csrf
        <button type="submit">Activar</button>
    </form>
    <form method="post" action="{{ route('operacion.pulse.stop') }}">
        @csrf
        <button type="submit">Detener</button>
    </form>
    <form method="post" action="{{ route('operacion.pulse.restart') }}">
        @csrf
        <button type="submit">Reiniciar</button>
    </form>

    <p><a href="{{ url('/pulse') }}">Abrir el tablero de métricas</a></p>
</body>
</html>
```

La vista de ejemplo es deliberadamente corta. En la aplicación real hereda el layout autenticado del portal. Lo que no cambia es el contrato: estado visible, tres formularios POST y enlace al tablero de métricas.

Tras un `stop`, `ActiveState` pasa a `inactive`. La tarjeta Servers de `/pulse` deja de recibir muestras nuevas; las anteriores siguen visibles hasta que salen de la ventana. Tras un `start` o un `restart`, `ActiveState` vuelve a `active` y el PID cambia.

Si también existe `pulse-work.service`, el mismo tablero puede listar las dos unidades. Cada verbo sigue acotado en sudoers a esos dos nombres. El controlador no acepta un nombre de unidad enviado por el navegador.

### Qué no hace este tablero

El panel opera el ciclo de vida del proceso. No edita `config/pulse.php`, no publica vistas y no sustituye `php artisan migrate`. Tampoco habilita ni deshabilita la unidad en el arranque: `enable` y `disable` siguen en la terminal, con un administrador del sistema. Así un clic en Detener para el proceso de ahora y deja intacta la decisión de si debe volver en el próximo boot.

## Operación diaria

El día a día combina el tablero de métricas, el tablero de control y, cuando hace falta, la terminal.

| Pregunta | Dónde se responde |
| --- | --- |
| ¿Qué ruta o consulta va lenta? | `/pulse`, tarjetas Slow Requests y Slow Queries. |
| ¿El servidor está cargado? | `/pulse`, tarjeta Servers. Si está vacía, mira el servicio. |
| ¿`pulse:check` está vivo? | `/operacion/pulse` o `systemctl status pulse-check.service`. |
| ¿Hay que pararlo un rato? | Detener en `/operacion/pulse`, o `systemctl stop`. |
| ¿Hubo un despliegue? | `php artisan pulse:restart`, o Reiniciar en el tablero. |
| ¿Por qué no arranca? | `journalctl -u pulse-check.service -e`. |

En el despliegue de Portal Horizonte, después de `composer install`, `migrate` y el recambio de código:

```bash
php artisan pulse:restart
php artisan queue:restart
```

`pulse:restart` cubre `pulse:check` y `pulse:work`. `queue:restart` es de los workers de cola, no de Pulse. Si la caché no está disponible, el tablero de control puede pedir Reiniciar, que pasa por systemd y no depende de la señal en caché.

Parar Pulse no para la aplicación. El portal sigue atendiendo peticiones. Se pierde la captura nueva de métricas y, en particular, las muestras de servidor. Es una pausa de observación, no un modo de mantenimiento del sitio.

## Rendimiento

Pulse está pensado para entrar en una aplicación existente sin otra pieza de infraestructura. En tráfico alto hay cuatro palancas.

**Otra base.** `PULSE_DB_CONNECTION=pulse` manda las tablas de Pulse a una conexión distinta de la de la aplicación. Así la captura no compite con el tráfico de negocio en el mismo esquema.

**Ingest por Redis.** `PULSE_INGEST_DRIVER=redis` escribe las entradas en un flujo de Redis. Hace falta Redis 6.2 o posterior y `phpredis` o `predis`. Entonces hay que correr `pulse:work` como servicio, igual que `pulse:check`. Esa conexión de Redis queda aparte de la cola de trabajos, si la cola también usa Redis.

**Muestreo.** `sample_rate` en `0.1` guarda alrededor del 10 % de las entradas de ese recorder. El tablero escala el valor y lo marca con `~`. Cuantas más entradas haya, más se puede bajar la tasa sin perder la forma de la métrica.

**Recorte.** Pulse borra las entradas que quedan fuera de la ventana del tablero. El recorte ocurre al ingerir, con una lotería configurable en `config/pulse.php`.

Si Pulse no puede escribir, por defecto traga el error para no tumbar la petición del usuario. Para ver esos fallos en el log:

```php
<?php

use Illuminate\Support\Facades\Log;
use Laravel\Pulse\Facades\Pulse;

Pulse::handleExceptionsUsing(function ($e) {
    Log::debug('Fallo al capturar datos de Pulse', [
        'message' => $e->getMessage(),
    ]);
});
```

## Problemas frecuentes

| Síntoma | Qué revisar |
| --- | --- |
| `/pulse` responde 403 fuera de local | Falta el gate `viewPulse`, o el usuario no cumple la condición. |
| `/pulse` redirige al login | El tablero pide sesión. Entra con una cuenta que pase el gate. |
| La tarjeta Servers no se mueve | `pulse:check` no corre, o `PULSE_SERVER_NAME` se pisa entre dos máquinas. |
| `pulse:restart` no recarga el proceso | La caché no guarda la señal. Comprueba `CACHE_STORE` y, si hace falta, reinicia la unidad. |
| El tablero de control no cambia el estado | sudoers, ruta de `systemctl`, o PHP-FPM corre con otro usuario distinto de `www-data`. |
| `sudo` pide contraseña desde PHP | La regla no coincide: usuario, ruta o nombre de unidad. Prueba con `sudo -u www-data sudo -n`. |
| La unidad queda `failed` al arrancar | `journalctl -u pulse-check.service`. Suele ser `WorkingDirectory`, `php` o la base. |
| Tras Detener, systemd lo vuelve a lanzar | La unidad tiene `Restart=always` y el proceso salió con código cero, o alguien hizo `kill` en lugar de `stop`. Usa `Restart=on-failure` y para con `systemctl stop`. |
| Las tablas no existen | Faltó `migrate` después de publicar las migraciones de Pulse. |
| SQLite en la aplicación | Pulse pide MySQL, MariaDB o PostgreSQL, aunque sea en una conexión aparte. |

Un 403 en `/operacion/pulse` es el gate `managePulseService`. Un 419 al pulsar Activar es el token CSRF: el formulario tiene que llevar `@csrf`.

## Buenas prácticas

**El tablero de métricas pide sesión y gate.** `/pulse` enseña rutas, consultas y usuarios. En producción no queda abierto por estar en `local` en el `.env` del servidor.

**El proceso de comprobación es un servicio.** Una terminal con `pulse:check` vale en el puesto de desarrollo. En el servidor, systemd (o Supervisor) lo mantiene vivo y lo relanza si cae.

**El mando del servicio está acotado.** El tablero de control ejecuta `start`, `stop` y `restart` sobre `pulse-check.service`. El nombre de la unidad vive en el código y en sudoers. El navegador no lo elige.

**Quien mira métricas y quien para el proceso pueden ser roles distintos.** `viewPulse` y `managePulseService` se declaran por separado.

**Cada servidor tiene su nombre.** `PULSE_SERVER_NAME` evita que dos máquinas se pisen en la tarjeta Servers.

**El despliegue reinicia Pulse.** `pulse:restart` al final del release. Si la caché no es de fiar, `systemctl restart pulse-check.service`.

**La captura no usa la cuenta root.** La unidad lleva `User=` y `Group=` del pool de la aplicación.

**Los umbrales se ajustan al tráfico real.** 1000 ms es un punto de partida. Una ruta de informe puede declarar su propio umbral para no inundar la tarjeta.

## Puesta en marcha

Orden recomendado en el servidor de Portal Horizonte:

1. Instalar el paquete, publicar configuración y migrar.
2. Definir `viewPulse` y `managePulseService`.
3. Declarar `PULSE_SERVER_NAME`.
4. Crear `pulse-check.service`, `daemon-reload` y `enable --now`.
5. Comprobar `/pulse` con un administrador y ver que Servers se actualiza.
6. Instalar sudoers y el tablero `/operacion/pulse`.
7. Probar Activar, Detener y Reiniciar, y confirmar el estado en la misma pantalla y con `systemctl status`.
8. Añadir `pulse:restart` al script de despliegue.

## Glosario

| Término | En este documento |
| --- | --- |
| Pulse | Paquete de Laravel que agrega métricas de rendimiento y uso. |
| Recorder | Pieza que captura un tipo de evento y lo guarda. |
| Tablero `/pulse` | Vista de tarjetas con las métricas. |
| `pulse:check` | Proceso que sondea CPU, memoria y disco del servidor. |
| `pulse:work` | Proceso que pasa entradas de Redis a las tablas, si el ingest es Redis. |
| `pulse:restart` | Señal en caché para que esos procesos terminen y el supervisor los relance. |
| `pulse-check.service` | Unidad systemd que supervisa `pulse:check` en Portal Horizonte. |
| Tablero `/operacion/pulse` | Pantalla propia para activar, detener y reiniciar esa unidad. |
| `viewPulse` | Gate que autoriza el tablero de métricas. |
| `managePulseService` | Gate que autoriza el tablero de control del servicio. |
| Ingest | Camino por el que las entradas llegan al almacén: base directa o Redis. |
| Sample rate | Fracción de eventos que un recorder guarda. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

La fuente es este Markdown. El PDF se imprime desde el HTML que produce Pandoc.

```bash
bash scripts/build-laravel-pulse-pdf.sh
```

Hacen falta Pandoc, Google Chrome y `puppeteer-core`. El PDF queda en `docs/laravel-pulse.pdf`.

:::
