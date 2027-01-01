---
lang: es
---

<section class="portada">
<div class="portada-banda">
<p class="portada-kicker">Sistemas · Rust</p>
<p class="portada-titulo">Rust</p>
<p class="portada-caso">Programación, ownership y 50 prácticas</p>
<div class="portada-capas">
<p><span>Fundamentos</span>Cargo, tipos y control</p>
<p><span>Ownership</span>Préstamos, errores y traits</p>
<p><span>Laboratorio</span>50 prácticas con solución</p>
</div>
</div>
<div class="portada-cuerpo">
<p class="portada-autor"><span>Autor</span>Marlon Figueroa</p>
<p class="portada-lead">Manual para programar en Rust con criterio de sistemas: crates que leen, informan y vigilan un directorio de laboratorio, con ownership explícito, errores con Result y cincuenta prácticas resueltas.</p>
<ul class="portada-lista">
<li>Cargo, tipos, ownership, colecciones y control</li>
<li>Errores, archivos, traits, módulos y concurrencia</li>
<li>Cincuenta prácticas de laboratorio con criterio y solución</li>
</ul>
<p class="portada-nota">Documento didáctico. Los nombres de crates, archivos y rutas de ejemplo no corresponden a un sistema real. Las prácticas se ejecutan en un directorio de laboratorio.</p>
</div>
</section>

# Rust

**Rust** es un lenguaje compilado para programar sistemas con control de memoria y sin recolector de basura. El compilador comprueba, antes de generar el binario, quién es dueño de cada valor, quién puede leerlo y quién puede modificarlo. Esa comprobación se llama **ownership**. El resultado es un programa que no usa un valor después de liberarlo y que no comparte una escritura sin sincronización.

Este texto es un manual de programador. Cubre Rust estable y la edición 2021, con Cargo como herramienta de construcción. El laboratorio de las prácticas trabaja sobre un directorio propio, nunca sobre rutas reales del sistema. Cada ejemplo corto cabe en un crate de un solo archivo o en `src/main.rs`.

Rust no sustituye al sistema operativo. Un programa de laboratorio abre archivos, lee argumentos y termina con un código de salida. El compilador garantiza la memoria; el programador sigue decidiendo qué hacer cuando falta un archivo o un argumento.

## Qué es Rust

Tres rasgos lo definen en el día a día:

- **Compila a un binario nativo.** `rustc` traduce el crate. En el trabajo diario se usa `cargo`, que llama al compilador, resuelve dependencias y ejecuta tests.
- **El ownership se comprueba al compilar.** Cada valor tiene un dueño. Cuando el dueño sale de su ámbito, el valor se libera.
- **Los errores se escriben en el tipo.** Una función que puede fallar devuelve `Result`. Una función que puede no encontrar un valor devuelve `Option`.

La **edición** (`edition = "2021"`) fija el dialecto del lenguaje. No es la versión del compilador. Un crate de la edición 2021 se compila con un `rustc` estable reciente.

| Recurso | Qué ofrece |
| --- | --- |
| `rustc --version` | Versión del compilador. |
| `cargo --version` | Versión de Cargo. |
| `rustup show` | Toolchain activa. |
| `cargo --help` | Órdenes de construcción, test y documentación. |

## rustc, Cargo y el primer crate

`rustc` compila un archivo suelto. Sirve para un experimento de una página. Un programa real vive en un **crate**: el paquete que Cargo construye.

```bash
cargo new hola-lab
cd hola-lab
cargo run
```

`cargo new` crea `Cargo.toml` y `src/main.rs`. El manifiesto declara el nombre, la versión y la edición. El archivo fuente contiene `main`.

```rust
fn main() {
    println!("laboratorio listo");
}
```

`cargo check` comprueba tipos y ownership sin generar el binario final. `cargo build` escribe el ejecutable en `target/debug`. `cargo run` construye y lanza. `cargo test` ejecuta los tests. `cargo fmt` formatea. `cargo clippy` avisa de usos torpes.

<figure>
<img src="../diagramas/export/rust-cargo-compile.svg" alt="Ciclo de compilacion de un crate con Cargo">
<figcaption>Figura 1. Un crate se revisa, se comprueba con <code>cargo check</code> y, si compila, se construye. Si falla, se lee el error y se corrige. Fuente: <code>diagramas/mermaid/rust/cargo-compile.mmd</code>.</figcaption>
</figure>

Un binario se declara con `src/main.rs`. Una biblioteca se declara con `src/lib.rs`. Un crate puede tener ambos: la biblioteca concentra la lógica y el binario lee argumentos y códigos de salida.

## Variables, mutabilidad y tipos

Por defecto una variable es inmutable. `let` liga un nombre. `let mut` permite cambiar el valor, no el tipo.

```rust
fn main() {
    let laboratorio = "lab-rust";
    let mut intentos = 0;
    intentos += 1;
    println!("{laboratorio}: {intentos}");
}
```

Los tipos escalares habituales son enteros (`i32`, `u64`, `usize`), coma flotante (`f64`), booleanos (`bool`) y caracteres (`char`). `usize` es el tipo de los índices y de las longitudes.

Una función declara parámetros y, si devuelve un valor, el tipo tras `->`. La última expresión, sin punto y coma, es el retorno.

```rust
fn doble(n: i32) -> i32 {
    n * 2
}

fn main() {
    let n = doble(21);
    if n == 42 {
        println!("listo");
    }
}
```

`if` es una expresión: puede producir un valor. Los bucles son `loop`, `while` y `for`. `for` recorre un iterador, no un índice suelto, salvo que se pida `0..n`.

```rust
fn main() {
    for i in 1..=3 {
        println!("practica {i}");
    }
}
```

## Ownership, move, clone y préstamos

Cada valor tiene un dueño. Asignar un `String` mueve el dueño. El nombre anterior deja de ser usable.

```rust
fn main() {
    let origen = String::from("inventario");
    let destino = origen;
    println!("{destino}");
}
```

Los enteros implementan `Copy`: asignarlos copia el número y el origen sigue válido. Un `String` no implementa `Copy`. Si hace falta una segunda copia independiente, se pide `clone`.

Un **préstamo** permite usar el valor sin tomar el dueño. `&T` es un préstamo compartido. `&mut T` es un préstamo exclusivo. Mientras exista un préstamo mutable, no puede haber otro préstamo del mismo valor.

```rust
fn longitud(texto: &str) -> usize {
    texto.len()
}

fn main() {
    let nombre = String::from("stock");
    println!("{}", longitud(&nombre));
    println!("{nombre}");
}
```

Un **slice** es una vista de una secuencia: `&[T]` o `&str`. No posee los datos. El slice vive mientras viva el dueño.

<figure>
<img src="../diagramas/export/rust-ownership.svg" alt="Move, prestamo y clone de un valor">
<figcaption>Figura 2. Un valor se mueve, se presta o se clona. El dueño original solo sigue usable tras un préstamo o un clone. Fuente: <code>diagramas/mermaid/rust/ownership.mmd</code>.</figcaption>
</figure>

<figure>
<img src="../diagramas/export/rust-ambito.svg" alt="Ciclo de un valor y su ambito">
<figcaption>Figura 3. El valor nace en su ámbito, se usa y se libera al terminar ese ámbito. Fuente: <code>diagramas/mermaid/rust/ambito.mmd</code>.</figcaption>
</figure>

## Structs, enums, match, Option y Result

Un `struct` agrupa campos con nombre. Un `enum` elige una variante. `match` compara el valor con patrones y obliga a cubrir todos los casos.

```rust
struct Item {
    nombre: String,
    cantidad: u32,
}

enum Estado {
    Disponible,
    Agotado,
}

fn estado(item: &Item) -> Estado {
    if item.cantidad == 0 {
        Estado::Agotado
    } else {
        Estado::Disponible
    }
}
```

`Option<T>` es `Some(T)` o `None`. `Result<T, E>` es `Ok(T)` o `Err(E)`. Ninguno se ignora en silencio: hay que tratarlos con `match`, `if let`, `unwrap_or` o `?`.

```rust
fn primero(valores: &[i32]) -> Option<i32> {
    valores.first().copied()
}

fn main() {
    match primero(&[7, 9]) {
        Some(n) => println!("{n}"),
        None => println!("vacio"),
    }
}
```

<figure>
<img src="../diagramas/export/rust-match-option.svg" alt="Decision con match sobre Option o Result">
<figcaption>Figura 4. <code>match</code> separa el valor útil de <code>None</code> o <code>Err</code> y reúne el resultado. Fuente: <code>diagramas/mermaid/rust/match-option.mmd</code>.</figcaption>
</figure>

## Módulos, crates y visibilidad

Un **módulo** organiza nombres. `mod inventario;` busca `inventario.rs` o `inventario/mod.rs`. Lo que no lleva `pub` es privado al módulo padre.

```rust
mod inventario {
    pub fn total(cantidades: &[u32]) -> u32 {
        cantidades.iter().sum()
    }
}

fn main() {
    println!("{}", inventario::total(&[2, 3]));
}
```

`Cargo.toml` declara el paquete. Las dependencias externas se añaden en `[dependencies]`. En el laboratorio de esta guía basta la biblioteca estándar: no hace falta red ni crates de terceros.

`use` acorta una ruta. `crate::` nombra la raíz del crate actual. `super::` nombra el módulo padre.

## Colecciones, String, iteradores y closures

`Vec<T>` es un vector que crece. `HashMap<K, V>` asocia claves y valores. `String` posee texto UTF-8. `&str` es una vista prestada de ese texto o de un literal.

```rust
fn main() {
    let mut stock = Vec::new();
    stock.push(String::from("tuerca"));
    for nombre in &stock {
        println!("{nombre}");
    }
}
```

Un iterador produce valores bajo demanda. `map`, `filter` y `sum` encadenan el trabajo. `collect` reúne el resultado en una colección.

```rust
fn main() {
    let cantidades = [2, 0, 5];
    let vivos: Vec<_> = cantidades.iter().copied().filter(|n| *n > 0).collect();
    println!("{}", vivos.len());
}
```

Un **closure** es `|x| x + 1`. Puede capturar variables del entorno. Si el closure se guarda o se envía a otro hilo, el compilador exige que esa captura respete el ownership.

## Traits, genéricos y lifetimes

Un **trait** declara un comportamiento. Un tipo lo implementa con `impl Trait for Tipo`. Un **genérico** escribe la misma función para varios tipos que cumplan un límite.

```rust
fn mayor<T: PartialOrd>(a: T, b: T) -> T {
    if a >= b { a } else { b }
}
```

Un **lifetime** nombra cuánto tiempo vive un préstamo. En el uso diario aparece cuando una función devuelve una referencia que procede de uno de sus argumentos.

```rust
fn mas_largo<'a>(a: &'a str, b: &'a str) -> &'a str {
    if a.len() >= b.len() { a } else { b }
}
```

El compilador infiere muchos lifetimes. Se escriben cuando la relación entre préstamos no es evidente. No se usan para alargar la vida de un valor: solo describen préstamos que ya existen.

## Errores, archivos, tests y documentación

`?` propaga un error: si la expresión es `Err`, la función retorna ese error; si es `Ok`, entrega el valor. La función que usa `?` debe devolver `Result` u `Option`.

```rust
use std::fs;
use std::io;

fn leer(ruta: &str) -> Result<String, io::Error> {
    fs::read_to_string(ruta)
}

fn informe(ruta: &str) -> Result<usize, io::Error> {
    let texto = leer(ruta)?;
    Ok(texto.lines().count())
}
```

<figure>
<img src="../diagramas/export/rust-errores-pregunta.svg" alt="Propagacion de errores con el operador interrogacion">
<figcaption>Figura 5. Una llamada que devuelve <code>Result</code> continúa o propaga el error con <code>?</code>. Fuente: <code>diagramas/mermaid/rust/errores-pregunta.mmd</code>.</figcaption>
</figure>

<figure>
<img src="../diagramas/export/rust-lectura-archivo.svg" alt="Lectura de un archivo y salida con error">
<figcaption>Figura 6. La lectura toma la ruta del laboratorio, abre el archivo y escribe el informe o deja constancia del error. Fuente: <code>diagramas/mermaid/rust/lectura-archivo.mmd</code>.</figcaption>
</figure>

Un test vive en el mismo archivo, bajo `#[cfg(test)]`, o en `tests/`. `#[test]` marca la función. `assert_eq!` compara. `cargo test` ejecuta el conjunto.

```rust
fn suma(a: i32, b: i32) -> i32 {
    a + b
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn suma_dos_enteros() {
        assert_eq!(suma(2, 3), 5);
    }
}
```

La documentación de un ítem público se escribe con `///`. `cargo doc --open` genera las páginas. Un comentario `//` explica una decisión; no repite el código.

`main` puede devolver `Result`. Si termina en `Err`, el proceso sale con código distinto de cero. Para un código concreto se usa `std::process::exit` o `ExitCode`.

## Concurrencia

`std::thread::spawn` lanza un hilo. `join` espera a que termine. Un valor que cruza de hilo debe ser `Send`. Un valor que se comparte por referencia entre hilos debe ser `Sync`.

Un canal `mpsc` envía mensajes de varios productores a un consumidor. El envío mueve el valor. El receptor itera hasta que se cierran los emisores.

```rust
use std::sync::mpsc;
use std::thread;

fn main() {
    let (tx, rx) = mpsc::channel();
    thread::spawn(move || {
        tx.send(4).unwrap();
    });
    println!("{}", rx.recv().unwrap());
}
```

`Mutex<T>` protege un valor. `lock` devuelve un guard: mientras el guard vive, el hilo usa el valor. Al soltar el guard, otro hilo puede entrar. `Arc<T>` comparte el dueño entre hilos. El patrón habitual es `Arc<Mutex<T>>`.

<figure>
<img src="../diagramas/export/rust-mutex-estados.svg" alt="Estados de un recurso protegido por Mutex">
<figcaption>Figura 7. Un <code>Mutex</code> pasa de libre a intento, espera si está ocupado y vuelve a libre al soltar el guard. Fuente: <code>diagramas/mermaid/rust/mutex-estados.mmd</code>.</figcaption>
</figure>

<figure>
<img src="../diagramas/export/rust-canal-hilos.svg" alt="Envio por canal entre hilos">
<figcaption>Figura 8. El productor envía por el canal y el hilo principal recibe hasta cerrar los envíos. Fuente: <code>diagramas/mermaid/rust/canal-hilos.mmd</code>.</figcaption>
</figure>

`unwrap` en un ejemplo corto aborta si el hilo o el canal fallan. En el laboratorio, un programa de verdad trata el error y elige un código de salida.

## Anatomía de un programa de laboratorio

Un programa de las prácticas 48 a 50 sigue el mismo esqueleto:

1. Lee argumentos. Si faltan o sobran, escribe el uso por `stderr` y sale con 2.
2. Trabaja solo dentro del directorio recibido.
3. Escribe el informe por `stdout` o en un archivo del laboratorio.
4. Devuelve 0 si el trabajo termina y 1 si falla una lectura o una escritura.

```rust
use std::env;
use std::process::ExitCode;

fn main() -> ExitCode {
    let args: Vec<String> = env::args().collect();
    if args.len() != 2 {
        eprintln!("uso: inventario <directorio>");
        return ExitCode::from(2);
    }
    println!("directorio={}", args[1]);
    ExitCode::SUCCESS
}
```

<figure>
<img src="../diagramas/export/rust-anatomia-lab.svg" alt="Anatomia del programa de laboratorio">
<figcaption>Figura 9. El programa valida argumentos, ejecuta el trabajo o muestra el uso, y termina con un código de salida. Fuente: <code>diagramas/mermaid/rust/anatomia-lab.mmd</code>.</figcaption>
</figure>

## Laboratorio

Crea un directorio propio y trabaja solo ahí:

```bash
mkdir -p lab-rust
cd lab-rust
```

Cada práctica indica si hace falta `cargo new`. No compiles sobre `/`, `$HOME` ni un disco de datos. Los archivos de entrada se crean dentro de `lab-rust`.

Las soluciones están escritas para Rust estable y la edición 2021. `cargo check` debe pasar antes de dar la práctica por cerrada.

<figure>
<img src="../diagramas/export/rust-mapa-practicas.svg" alt="Mapa de las cincuenta practicas">
<figcaption>Figura 10. Las cincuenta prácticas avanzan de Cargo al ownership, los tipos, los errores, los traits y la concurrencia. Fuente: <code>diagramas/mermaid/rust/mapa-practicas.mmd</code>.</figcaption>
</figure>

| N. | Práctica | Bloque |
| --- | --- | --- |
| 01 | Primer crate con Cargo | Fundamentos |
| 02 | rustc frente a cargo | Fundamentos |
| 03 | Variables y mutabilidad | Fundamentos |
| 04 | Tipos escalares | Fundamentos |
| 05 | Funciones y retorno | Fundamentos |
| 06 | if y bucles | Fundamentos |
| 07 | Formato y comentarios | Fundamentos |
| 08 | Test mínimo del crate | Fundamentos |
| 09 | Move de un String | Ownership |
| 10 | Copy de enteros | Ownership |
| 11 | Clone explícito | Ownership |
| 12 | Préstamo inmutable | Ownership |
| 13 | Préstamo mutable | Ownership |
| 14 | Slice de array | Ownership |
| 15 | Slice de String | Ownership |
| 16 | Función que presta | Ownership |
| 17 | Struct de inventario | Tipos |
| 18 | Métodos con impl | Tipos |
| 19 | Enum de estado | Tipos |
| 20 | match exhaustivo | Tipos |
| 21 | Option y valor por defecto | Tipos |
| 22 | Result sin pánico didáctico | Tipos |
| 23 | Vector de structs | Tipos |
| 24 | HashMap de stock | Tipos |
| 25 | String frente a str | Tipos |
| 26 | Iteradores y collect | Tipos |
| 27 | Propagación con interrogación | Errores |
| 28 | Error propio | Errores |
| 29 | Leer un archivo | Errores |
| 30 | Escribir un informe | Errores |
| 31 | Recorrer un directorio | Errores |
| 32 | Tests de Result | Errores |
| 33 | Documentar un módulo | Errores |
| 34 | Códigos de salida | Errores |
| 35 | Trait de resumen | Traits |
| 36 | Función genérica | Traits |
| 37 | Lifetime en una función | Traits |
| 38 | Módulos y pub | Traits |
| 39 | Biblioteca y binario | Traits |
| 40 | Closures | Traits |
| 41 | Adaptadores de iterador | Traits |
| 42 | From e Into | Traits |
| 43 | Hilo y join | Concurrencia |
| 44 | Canal mpsc | Concurrencia |
| 45 | Mutex y Arc | Concurrencia |
| 46 | Send en un mensaje | Concurrencia |
| 47 | Suma en paralelo | Concurrencia |
| 48 | Inventario de laboratorio | Integrador |
| 49 | Informe del inventario | Integrador |
| 50 | Vigilancia local | Integrador |

## Prácticas 01 a 08. Fundamentos y Cargo

### Práctica 01. Primer crate con Cargo

| Campo | Detalle |
| --- | --- |
| Objetivo | Crear un crate binario y ejecutarlo. |
| Conceptos | `cargo new`, `src/main.rs`, `cargo run`. |
| Preparación | Estar en `lab-rust`. |
| Tareas | Crea el crate `hola-lab`. Haz que imprima `laboratorio listo`. |
| Criterio de éxito | `cargo run` imprime esa línea y termina con código 0. |
| Pistas | `println!` añade el salto de línea. |

**Solución.**

```bash
cargo new hola-lab
```

```rust
fn main() {
    println!("laboratorio listo");
}
```

### Práctica 02. rustc frente a cargo

| Campo | Detalle |
| --- | --- |
| Objetivo | Compilar un archivo suelto y el mismo programa como crate. |
| Conceptos | `rustc`, `target/debug`. |
| Preparación | Un archivo `suelto.rs` en `lab-rust`. |
| Tareas | Compila `suelto.rs` con `rustc`. Después crea un crate que imprima lo mismo y localiza el binario de Cargo. |
| Criterio de éxito | Ambos binarios imprimen `ok`. El de Cargo está bajo `target/debug`. |
| Pistas | `rustc suelto.rs -o suelto`. |

**Solución.**

```rust
fn main() {
    println!("ok");
}
```

```bash
rustc suelto.rs -o suelto
./suelto
cargo new ok-lab
# copiar el mismo main a src/main.rs
cargo build
./ok-lab/target/debug/ok-lab
```

### Práctica 03. Variables y mutabilidad

| Campo | Detalle |
| --- | --- |
| Objetivo | Distinguir un nombre inmutable de un contador mutable. |
| Conceptos | `let`, `let mut`. |
| Preparación | Crate `mut-lab`. |
| Tareas | Guarda el nombre del laboratorio en un `let`. Incrementa un contador tres veces e imprime ambos. |
| Criterio de éxito | La salida contiene el nombre y el número 3. Quitar `mut` impide compilar. |
| Pistas | El tipo del contador puede inferirse como `i32`. |

**Solución.**

```rust
fn main() {
    let laboratorio = "lab-rust";
    let mut n = 0;
    n += 1;
    n += 1;
    n += 1;
    println!("{laboratorio} {n}");
}
```

### Práctica 04. Tipos escalares

| Campo | Detalle |
| --- | --- |
| Objetivo | Declarar enteros, un flotante, un booleano y un carácter. |
| Conceptos | `u32`, `f64`, `bool`, `char`, `usize`. |
| Preparación | Crate `tipos-lab`. |
| Tareas | Declara cada valor con tipo explícito e imprímelos en una línea. |
| Criterio de éxito | `cargo check` pasa. La salida muestra los cinco valores. |
| Pistas | Un literal `3` es `i32` si no se indica otra cosa. |

**Solución.**

```rust
fn main() {
    let piezas: u32 = 12;
    let peso: f64 = 1.5;
    let activo: bool = true;
    let marca: char = 'L';
    let indice: usize = 0;
    println!("{piezas} {peso} {activo} {marca} {indice}");
}
```

### Práctica 05. Funciones y retorno

| Campo | Detalle |
| --- | --- |
| Objetivo | Extraer un cálculo a una función. |
| Conceptos | Parámetros, `->`, expresión final. |
| Preparación | Crate `fn-lab`. |
| Tareas | Escribe `area(ancho, alto)` que devuelva el producto. `main` imprime el área de 6 por 7. |
| Criterio de éxito | La salida es `42`. |
| Pistas | No pongas punto y coma en la última línea de la función. |

**Solución.**

```rust
fn area(ancho: u32, alto: u32) -> u32 {
    ancho * alto
}

fn main() {
    println!("{}", area(6, 7));
}
```

### Práctica 06. if y bucles

| Campo | Detalle |
| --- | --- |
| Objetivo | Clasificar un número y recorrer un rango. |
| Conceptos | `if` como expresión, `for`, `..=`. |
| Preparación | Crate `control-lab`. |
| Tareas | Escribe `signo` que devuelva `"cero"`, `"positivo"` o `"negativo"`. En `main`, recorre `1..=3` e imprime cada número. |
| Criterio de éxito | `signo(0)` es `"cero"`. El bucle imprime tres líneas. |
| Pistas | `if` puede ser la última expresión de la función. |

**Solución.**

```rust
fn signo(n: i32) -> &'static str {
    if n == 0 {
        "cero"
    } else if n > 0 {
        "positivo"
    } else {
        "negativo"
    }
}

fn main() {
    println!("{}", signo(0));
    for i in 1..=3 {
        println!("{i}");
    }
}
```

### Práctica 07. Formato y comentarios

| Campo | Detalle |
| --- | --- |
| Objetivo | Dejar el crate formateado y con un comentario útil. |
| Conceptos | `cargo fmt`, `//`. |
| Preparación | Crate `fmt-lab` con un `main` mal indentado a propósito. |
| Tareas | Añade un comentario que diga qué imprime el programa. Ejecuta `cargo fmt`. |
| Criterio de éxito | `cargo fmt --check` termina con 0. El comentario no describe lo obvio línea a línea. |
| Pistas | `rustfmt` viene con la toolchain estable. |

**Solución.**

```rust
// Muestra el nombre del laboratorio de las prácticas.
fn main() {
    println!("lab-rust");
}
```

### Práctica 08. Test mínimo del crate

| Campo | Detalle |
| --- | --- |
| Objetivo | Añadir el primer test y ejecutarlo. |
| Conceptos | `#[cfg(test)]`, `#[test]`, `assert_eq!`. |
| Preparación | Crate `test-lab` con la función `area` de la práctica 05. |
| Tareas | Escribe un test que compruebe `area(6, 7) == 42`. |
| Criterio de éxito | `cargo test` informa de un test pasado. |
| Pistas | El módulo de tests usa `super::*`. |

**Solución.**

```rust
fn area(ancho: u32, alto: u32) -> u32 {
    ancho * alto
}

fn main() {
    println!("{}", area(6, 7));
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn area_de_seis_por_siete() {
        assert_eq!(area(6, 7), 42);
    }
}
```

## Prácticas 09 a 16. Ownership, préstamos y slices

### Práctica 09. Move de un String

| Campo | Detalle |
| --- | --- |
| Objetivo | Observar que asignar un `String` mueve el dueño. |
| Conceptos | Move, valor no usable. |
| Preparación | Crate `move-lab`. |
| Tareas | Crea un `String`, asígnalo a otro nombre e imprime solo el destino. Deja comentada la línea que usaría el origen. |
| Criterio de éxito | El programa compila. Descomentar el uso del origen produce un error de ownership. |
| Pistas | El mensaje del compilador habla de *borrow of moved value* o *use of moved value*. |

**Solución.**

```rust
fn main() {
    let origen = String::from("inventario");
    let destino = origen;
    // println!("{origen}");
    println!("{destino}");
}
```

### Práctica 10. Copy de enteros

| Campo | Detalle |
| --- | --- |
| Objetivo | Comprobar que un entero se copia al asignarlo. |
| Conceptos | `Copy`. |
| Preparación | Crate `copy-lab`. |
| Tareas | Asigna un `u32` a otro nombre e imprime ambos. |
| Criterio de éxito | Los dos nombres imprimen el mismo número y el programa compila. |
| Pistas | `u32` implementa `Copy`. |

**Solución.**

```rust
fn main() {
    let origen: u32 = 8;
    let destino = origen;
    println!("{origen} {destino}");
}
```

### Práctica 11. Clone explícito

| Campo | Detalle |
| --- | --- |
| Objetivo | Obtener una segunda cadena independiente. |
| Conceptos | `clone`. |
| Preparación | Crate `clone-lab`. |
| Tareas | Clona un `String`, modifica el clon con `push_str` e imprime ambos. |
| Criterio de éxito | El original no cambia. El clon sí. |
| Pistas | `clone` tiene coste: copia el contenido. |

**Solución.**

```rust
fn main() {
    let original = String::from("stock");
    let mut copia = original.clone();
    copia.push_str("-b");
    println!("{original}");
    println!("{copia}");
}
```

### Práctica 12. Préstamo inmutable

| Campo | Detalle |
| --- | --- |
| Objetivo | Leer un `String` sin tomar el dueño. |
| Conceptos | `&String`, `&str`. |
| Preparación | Crate `prestamo-lab`. |
| Tareas | Escribe `mostrar(texto: &str)` e imprímelo. En `main`, llama con `&nombre` y vuelve a usar `nombre`. |
| Criterio de éxito | El nombre se imprime dos veces. |
| Pistas | `&String` se convierte a `&str` en la llamada. |

**Solución.**

```rust
fn mostrar(texto: &str) {
    println!("{texto}");
}

fn main() {
    let nombre = String::from("tuerca");
    mostrar(&nombre);
    println!("{nombre}");
}
```

### Práctica 13. Préstamo mutable

| Campo | Detalle |
| --- | --- |
| Objetivo | Modificar un vector a través de una referencia exclusiva. |
| Conceptos | `&mut`, un solo préstamo mutable. |
| Preparación | Crate `mutref-lab`. |
| Tareas | Escribe `agregar(items: &mut Vec<u32>, n: u32)`. Añade dos números e imprime el vector. |
| Criterio de éxito | El vector queda `[1, 2]`. |
| Pistas | `push` exige acceso mutable. |

**Solución.**

```rust
fn agregar(items: &mut Vec<u32>, n: u32) {
    items.push(n);
}

fn main() {
    let mut items = Vec::new();
    agregar(&mut items, 1);
    agregar(&mut items, 2);
    println!("{items:?}");
}
```

### Práctica 14. Slice de array

| Campo | Detalle |
| --- | --- |
| Objetivo | Pasar una vista de un array a una función. |
| Conceptos | `&[u32]`. |
| Preparación | Crate `slice-lab`. |
| Tareas | Escribe `suma(valores: &[u32]) -> u32`. Suma `[2, 3, 4]`. |
| Criterio de éxito | La salida es `9`. |
| Pistas | `&array` se convierte al slice. |

**Solución.**

```rust
fn suma(valores: &[u32]) -> u32 {
    let mut total = 0;
    for n in valores {
        total += *n;
    }
    total
}

fn main() {
    let datos = [2, 3, 4];
    println!("{}", suma(&datos));
}
```

### Práctica 15. Slice de String

| Campo | Detalle |
| --- | --- |
| Objetivo | Tomar un tramo de texto sin clonar la cadena. |
| Conceptos | `&str`, rangos, UTF-8. |
| Preparación | Crate `strslice-lab`. |
| Tareas | De la cadena `laboratorio`, imprime el slice `[0..3]` y la longitud de la cadena completa. |
| Criterio de éxito | La salida muestra `lab` y `11`. El corte cae en límite de carácter. |
| Pistas | Un corte a mitad de un carácter UTF-8 entra en pánico. |

**Solución.**

```rust
fn main() {
    let texto = String::from("laboratorio");
    println!("{}", &texto[0..3]);
    println!("{}", texto.len());
}
```

### Práctica 16. Función que presta

| Campo | Detalle |
| --- | --- |
| Objetivo | Devolver un dato derivado sin quedarse con el dueño. |
| Conceptos | Préstamo de entrada, valor de salida. |
| Preparación | Crate `presta-lab`. |
| Tareas | Escribe `primera_palabra(texto: &str) -> &str` que devuelva el tramo hasta el primer espacio, o el texto entero si no hay espacio. |
| Criterio de éxito | `primera_palabra("caja azul")` es `caja`. El `String` original sigue usable. |
| Pistas | `split_whitespace` o `find`. El lifetime lo infiere el compilador. |

**Solución.**

```rust
fn primera_palabra(texto: &str) -> &str {
    match texto.find(' ') {
        Some(i) => &texto[..i],
        None => texto,
    }
}

fn main() {
    let linea = String::from("caja azul");
    println!("{}", primera_palabra(&linea));
    println!("{linea}");
}
```

## Prácticas 17 a 26. Structs, enums, match y colecciones

### Práctica 17. Struct de inventario

| Campo | Detalle |
| --- | --- |
| Objetivo | Modelar un artículo con nombre y cantidad. |
| Conceptos | `struct`, campos, instancia. |
| Preparación | Crate `struct-lab`. |
| Tareas | Define `Item` e imprime un artículo `tuerca` con cantidad 4. |
| Criterio de éxito | La salida nombra el artículo y la cantidad. |
| Pistas | Los campos se leen con punto. |

**Solución.**

```rust
struct Item {
    nombre: String,
    cantidad: u32,
}

fn main() {
    let item = Item {
        nombre: String::from("tuerca"),
        cantidad: 4,
    };
    println!("{} {}", item.nombre, item.cantidad);
}
```

### Práctica 18. Métodos con impl

| Campo | Detalle |
| --- | --- |
| Objetivo | Añadir comportamiento al struct. |
| Conceptos | `impl`, `&self`, `&mut self`. |
| Preparación | Crate `impl-lab` con `Item`. |
| Tareas | Añade `agotado(&self) -> bool` y `reponer(&mut self, n: u32)`. |
| Criterio de éxito | Un artículo a 0 está agotado. Tras reponer 3, deja de estarlo. |
| Pistas | `agotado` solo lee. `reponer` modifica. |

**Solución.**

```rust
struct Item {
    nombre: String,
    cantidad: u32,
}

impl Item {
    fn agotado(&self) -> bool {
        self.cantidad == 0
    }

    fn reponer(&mut self, n: u32) {
        self.cantidad += n;
    }
}

fn main() {
    let mut item = Item {
        nombre: String::from("tuerca"),
        cantidad: 0,
    };
    println!("{}", item.agotado());
    item.reponer(3);
    println!("{} {}", item.nombre, item.agotado());
}
```

### Práctica 19. Enum de estado

| Campo | Detalle |
| --- | --- |
| Objetivo | Representar el estado de un artículo con variantes. |
| Conceptos | `enum`, `Estado::Disponible`. |
| Preparación | Crate `enum-lab`. |
| Tareas | Define `Estado { Disponible, Agotado }` y una función que lo calcule a partir de la cantidad. |
| Criterio de éxito | Cantidad 0 produce `Agotado`. |
| Pistas | El `enum` no necesita datos en esta práctica. |

**Solución.**

```rust
enum Estado {
    Disponible,
    Agotado,
}

fn estado(cantidad: u32) -> Estado {
    if cantidad == 0 {
        Estado::Agotado
    } else {
        Estado::Disponible
    }
}

fn main() {
    match estado(0) {
        Estado::Disponible => println!("disponible"),
        Estado::Agotado => println!("agotado"),
    }
}
```

### Práctica 20. match exhaustivo

| Campo | Detalle |
| --- | --- |
| Objetivo | Cubrir todas las variantes de un enum con datos. |
| Conceptos | `match`, patrones con valor. |
| Preparación | Crate `match-lab`. |
| Tareas | Define `Movimiento { Entrada(u32), Salida(u32), Nada }` y una función que aplique el movimiento a un stock. |
| Criterio de éxito | Una salida mayor que el stock deja el stock en 0, sin envolver. |
| Pistas | `saturating_sub` evita el desbordamiento. |

**Solución.**

```rust
enum Movimiento {
    Entrada(u32),
    Salida(u32),
    Nada,
}

fn aplicar(stock: u32, mov: Movimiento) -> u32 {
    match mov {
        Movimiento::Entrada(n) => stock + n,
        Movimiento::Salida(n) => stock.saturating_sub(n),
        Movimiento::Nada => stock,
    }
}

fn main() {
    println!("{}", aplicar(2, Movimiento::Salida(5)));
}
```

### Práctica 21. Option y valor por defecto

| Campo | Detalle |
| --- | --- |
| Objetivo | Leer el primer elemento de un slice vacío o lleno. |
| Conceptos | `Option`, `unwrap_or`. |
| Preparación | Crate `option-lab`. |
| Tareas | Escribe `primero_o_cero(valores: &[u32]) -> u32`. |
| Criterio de éxito | Un slice vacío devuelve 0. `[9, 1]` devuelve 9. |
| Pistas | `first().copied()`. |

**Solución.**

```rust
fn primero_o_cero(valores: &[u32]) -> u32 {
    valores.first().copied().unwrap_or(0)
}

fn main() {
    println!("{}", primero_o_cero(&[]));
    println!("{}", primero_o_cero(&[9, 1]));
}
```

### Práctica 22. Result sin pánico didáctico

| Campo | Detalle |
| --- | --- |
| Objetivo | Convertir un texto a número y tratar el fallo. |
| Conceptos | `Result`, `parse`, `match`. |
| Preparación | Crate `result-lab`. |
| Tareas | Escribe `parsear(texto: &str) -> Result<u32, std::num::ParseIntError>`. En `main`, prueba `"12"` y `"doce"`. |
| Criterio de éxito | El primer caso imprime 12. El segundo imprime `invalido`. El programa no entra en pánico. |
| Pistas | `texto.parse()`. |

**Solución.**

```rust
fn parsear(texto: &str) -> Result<u32, std::num::ParseIntError> {
    texto.parse()
}

fn main() {
    for texto in ["12", "doce"] {
        match parsear(texto) {
            Ok(n) => println!("{n}"),
            Err(_) => println!("invalido"),
        }
    }
}
```

### Práctica 23. Vector de structs

| Campo | Detalle |
| --- | --- |
| Objetivo | Guardar varios artículos y sumar cantidades. |
| Conceptos | `Vec<Item>`, `for`. |
| Preparación | Crate `vec-lab`. |
| Tareas | Crea tres artículos y calcula el total de unidades. |
| Criterio de éxito | El total es la suma de las cantidades. |
| Pistas | Recorre `&items` para no mover el vector. |

**Solución.**

```rust
struct Item {
    nombre: String,
    cantidad: u32,
}

fn main() {
    let items = vec![
        Item { nombre: String::from("tuerca"), cantidad: 2 },
        Item { nombre: String::from("arandela"), cantidad: 5 },
        Item { nombre: String::from("eje"), cantidad: 1 },
    ];
    let mut total = 0;
    for item in &items {
        total += item.cantidad;
        println!("{}", item.nombre);
    }
    println!("{total}");
}
```

### Práctica 24. HashMap de stock

| Campo | Detalle |
| --- | --- |
| Objetivo | Indexar cantidades por nombre. |
| Conceptos | `HashMap`, `entry`, `or_insert`. |
| Preparación | Crate `mapa-lab`. |
| Tareas | Inserta `tuerca` con 2 y súmale 3 mediante `entry`. Imprime el valor final. |
| Criterio de éxito | La cantidad de `tuerca` es 5. |
| Pistas | `use std::collections::HashMap`. |

**Solución.**

```rust
use std::collections::HashMap;

fn main() {
    let mut stock = HashMap::new();
    stock.insert(String::from("tuerca"), 2);
    *stock.entry(String::from("tuerca")).or_insert(0) += 3;
    println!("{}", stock["tuerca"]);
}
```

### Práctica 25. String frente a str

| Campo | Detalle |
| --- | --- |
| Objetivo | Aceptar texto prestado y devolver texto propio cuando haga falta. |
| Conceptos | `&str`, `String`, `to_string`. |
| Preparación | Crate `texto-lab`. |
| Tareas | Escribe `etiqueta(nombre: &str) -> String` que devuelva `item:` seguido del nombre. |
| Criterio de éxito | Sirve igual con un literal y con un `String`. |
| Pistas | `format!("item:{nombre}")`. |

**Solución.**

```rust
fn etiqueta(nombre: &str) -> String {
    format!("item:{nombre}")
}

fn main() {
    let propio = String::from("eje");
    println!("{}", etiqueta("tuerca"));
    println!("{}", etiqueta(&propio));
}
```

### Práctica 26. Iteradores y collect

| Campo | Detalle |
| --- | --- |
| Objetivo | Filtrar cantidades positivas y reunirlas. |
| Conceptos | `iter`, `filter`, `collect`. |
| Preparación | Crate `iter-lab`. |
| Tareas | De `[2, 0, 5, 0, 1]`, obtén un `Vec<u32>` solo con los mayores que cero. |
| Criterio de éxito | El vector es `[2, 5, 1]`. |
| Pistas | `copied()` convierte `&u32` en `u32`. |

**Solución.**

```rust
fn main() {
    let datos = [2, 0, 5, 0, 1];
    let vivos: Vec<u32> = datos.iter().copied().filter(|n| *n > 0).collect();
    println!("{vivos:?}");
}
```

## Prácticas 27 a 34. Errores, archivos y tests

### Práctica 27. Propagación con interrogación

| Campo | Detalle |
| --- | --- |
| Objetivo | Encadenar dos parseos con `?`. |
| Conceptos | `?`, función que devuelve `Result`. |
| Preparación | Crate `pregunta-lab`. |
| Tareas | Escribe `sumar_textos(a: &str, b: &str) -> Result<u32, ParseIntError>` que parsee ambos y sume. |
| Criterio de éxito | `"2"` y `"3"` dan `Ok(5)`. `"x"` y `"3"` dan `Err`. |
| Pistas | El tipo de error de la función debe coincidir con el de `parse`. |

**Solución.**

```rust
use std::num::ParseIntError;

fn sumar_textos(a: &str, b: &str) -> Result<u32, ParseIntError> {
    let x: u32 = a.parse()?;
    let y: u32 = b.parse()?;
    Ok(x + y)
}

fn main() {
    println!("{:?}", sumar_textos("2", "3"));
    println!("{:?}", sumar_textos("x", "3"));
}
```

### Práctica 28. Error propio

| Campo | Detalle |
| --- | --- |
| Objetivo | Devolver un error del laboratorio, no solo el de la biblioteca. |
| Conceptos | `enum` de error, `From`. |
| Preparación | Crate `error-lab`. |
| Tareas | Define `LabError { Vacio, Numero }` y `parsear_cantidad` que rechace un texto vacío antes de parsear. |
| Criterio de éxito | `""` produce `Vacio`. `"no"` produce `Numero`. `"4"` produce `Ok(4)`. |
| Pistas | `impl From<ParseIntError> for LabError` permite usar `?`. |

**Solución.**

```rust
use std::num::ParseIntError;

#[derive(Debug)]
enum LabError {
    Vacio,
    Numero,
}

impl From<ParseIntError> for LabError {
    fn from(_: ParseIntError) -> Self {
        LabError::Numero
    }
}

fn parsear_cantidad(texto: &str) -> Result<u32, LabError> {
    if texto.is_empty() {
        return Err(LabError::Vacio);
    }
    let n = texto.parse()?;
    Ok(n)
}

fn main() {
    println!("{:?}", parsear_cantidad(""));
    println!("{:?}", parsear_cantidad("no"));
    println!("{:?}", parsear_cantidad("4"));
}
```

### Práctica 29. Leer un archivo

| Campo | Detalle |
| --- | --- |
| Objetivo | Leer un texto del laboratorio y contar líneas. |
| Conceptos | `fs::read_to_string`, `Result`. |
| Preparación | Crea `datos/lista.txt` con tres líneas. |
| Tareas | El programa recibe la ruta, lee el archivo e imprime el número de líneas. Si falla, escribe el error por `stderr`. |
| Criterio de éxito | Con el archivo de tres líneas imprime `3`. Con una ruta ausente sale con código distinto de 0. |
| Pistas | `main` puede devolver `Result<(), Box<dyn std::error::Error>>`. |

**Solución.**

```rust
use std::env;
use std::fs;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let ruta = env::args().nth(1).ok_or("uso: leer <archivo>")?;
    let texto = fs::read_to_string(ruta)?;
    println!("{}", texto.lines().count());
    Ok(())
}
```

### Práctica 30. Escribir un informe

| Campo | Detalle |
| --- | --- |
| Objetivo | Crear un archivo de salida dentro del laboratorio. |
| Conceptos | `fs::write`. |
| Preparación | Directorio `salida/` dentro del crate o de `lab-rust`. |
| Tareas | Escribe `salida/informe.txt` con la línea `items=3`. |
| Criterio de éxito | El archivo existe y contiene esa línea. El programa no escribe fuera del laboratorio. |
| Pistas | `fs::create_dir_all("salida")`. |

**Solución.**

```rust
use std::fs;

fn main() -> std::io::Result<()> {
    fs::create_dir_all("salida")?;
    fs::write("salida/informe.txt", "items=3\n")?;
    Ok(())
}
```

### Práctica 31. Recorrer un directorio

| Campo | Detalle |
| --- | --- |
| Objetivo | Listar archivos de un directorio de laboratorio. |
| Conceptos | `fs::read_dir`. |
| Preparación | Directorio `datos/` con dos archivos. |
| Tareas | Imprime el nombre de cada entrada. Ignora el resto de la ruta. |
| Criterio de éxito | Aparecen los dos nombres. Un directorio ausente produce error. |
| Pistas | `entrada?.file_name()`. |

**Solución.**

```rust
use std::env;
use std::fs;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let dir = env::args().nth(1).ok_or("uso: listar <directorio>")?;
    for entrada in fs::read_dir(dir)? {
        let entrada = entrada?;
        println!("{}", entrada.file_name().to_string_lossy());
    }
    Ok(())
}
```

### Práctica 32. Tests de Result

| Campo | Detalle |
| --- | --- |
| Objetivo | Probar el caso de éxito y el de error. |
| Conceptos | `assert!(resultado.is_ok())`, `matches!`. |
| Preparación | Crate con `parsear_cantidad` de la práctica 28. |
| Tareas | Añade tres tests: vacío, texto inválido y número válido. |
| Criterio de éxito | `cargo test` pasa los tres. |
| Pistas | `matches!(parsear_cantidad(""), Err(LabError::Vacio))`. |

**Solución.**

```rust
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rechaza_vacio() {
        assert!(matches!(parsear_cantidad(""), Err(LabError::Vacio)));
    }

    #[test]
    fn rechaza_texto() {
        assert!(matches!(parsear_cantidad("no"), Err(LabError::Numero)));
    }

    #[test]
    fn acepta_numero() {
        assert_eq!(parsear_cantidad("4").unwrap(), 4);
    }
}
```

### Práctica 33. Documentar un módulo

| Campo | Detalle |
| --- | --- |
| Objetivo | Documentar una función pública. |
| Conceptos | `///`, `cargo doc`. |
| Preparación | Crate `doc-lab` con `src/lib.rs`. |
| Tareas | Expón `pub fn total` y documenta qué suma. Genera la documentación. |
| Criterio de éxito | `cargo doc` termina con 0. El comentario describe el contrato, no el bucle. |
| Pistas | `cargo new --lib doc-lab`. |

**Solución.**

```rust
/// Suma las cantidades de un inventario de laboratorio.
pub fn total(cantidades: &[u32]) -> u32 {
    cantidades.iter().sum()
}
```

### Práctica 34. Códigos de salida

| Campo | Detalle |
| --- | --- |
| Objetivo | Terminar con 0, 1 o 2 según el caso. |
| Conceptos | `ExitCode`, `stderr`. |
| Preparación | Crate `exit-lab`. |
| Tareas | Sin argumentos, muestra el uso y sale con 2. Si el argumento no es un directorio, sale con 1. Si lo es, imprime la ruta y sale con 0. |
| Criterio de éxito | Los tres casos producen el código pedido. `echo $?` lo comprueba. |
| Pistas | `std::path::Path::new(ruta).is_dir()`. |

**Solución.**

```rust
use std::env;
use std::path::Path;
use std::process::ExitCode;

fn main() -> ExitCode {
    let mut args = env::args();
    let _programa = args.next();
    let Some(ruta) = args.next() else {
        eprintln!("uso: exit-lab <directorio>");
        return ExitCode::from(2);
    };
    if args.next().is_some() {
        eprintln!("uso: exit-lab <directorio>");
        return ExitCode::from(2);
    }
    if !Path::new(&ruta).is_dir() {
        eprintln!("no es un directorio: {ruta}");
        return ExitCode::from(1);
    }
    println!("{ruta}");
    ExitCode::SUCCESS
}
```

## Prácticas 35 a 42. Traits, módulos e iteradores

### Práctica 35. Trait de resumen

| Campo | Detalle |
| --- | --- |
| Objetivo | Pedir un resumen a tipos distintos. |
| Conceptos | `trait`, `impl Trait for`. |
| Preparación | Crate `trait-lab`. |
| Tareas | Define `trait Resumen { fn resumen(&self) -> String; }` e impleméntalo para `Item` y para `u32`. |
| Criterio de éxito | Ambos tipos producen un texto. Una función `imprimir(valor: &impl Resumen)` acepta los dos. |
| Pistas | El trait debe estar en ámbito para llamar al método. |

**Solución.**

```rust
trait Resumen {
    fn resumen(&self) -> String;
}

struct Item {
    nombre: String,
    cantidad: u32,
}

impl Resumen for Item {
    fn resumen(&self) -> String {
        format!("{}:{}", self.nombre, self.cantidad)
    }
}

impl Resumen for u32 {
    fn resumen(&self) -> String {
        format!("n={self}")
    }
}

fn imprimir(valor: &impl Resumen) {
    println!("{}", valor.resumen());
}

fn main() {
    let item = Item {
        nombre: String::from("tuerca"),
        cantidad: 4,
    };
    imprimir(&item);
    imprimir(&7);
}
```

### Práctica 36. Función genérica

| Campo | Detalle |
| --- | --- |
| Objetivo | Escribir una sola función para varios tipos comparables. |
| Conceptos | Genéricos, límite `PartialOrd`. |
| Preparación | Crate `gen-lab`. |
| Tareas | Escribe `mayor` para cualquier `T: PartialOrd` y pruébala con enteros y con `&str`. |
| Criterio de éxito | `mayor(3, 9)` es 9. `mayor("eje", "tuerca")` es `tuerca`. |
| Pistas | El retorno mueve `T`; con referencias, `T` es la propia referencia. |

**Solución.**

```rust
fn mayor<T: PartialOrd>(a: T, b: T) -> T {
    if a >= b { a } else { b }
}

fn main() {
    println!("{}", mayor(3, 9));
    println!("{}", mayor("eje", "tuerca"));
}
```

### Práctica 37. Lifetime en una función

| Campo | Detalle |
| --- | --- |
| Objetivo | Devolver la referencia más larga de dos textos. |
| Conceptos | Lifetime explícito. |
| Preparación | Crate `vida-lab`. |
| Tareas | Escribe `mas_largo<'a>(a: &'a str, b: &'a str) -> &'a str`. |
| Criterio de éxito | Con `"eje"` y `"tuerca"` devuelve `"tuerca"`. Los originales siguen usables. |
| Pistas | El lifetime dice que la salida vive lo que vivan ambas entradas. |

**Solución.**

```rust
fn mas_largo<'a>(a: &'a str, b: &'a str) -> &'a str {
    if a.len() >= b.len() { a } else { b }
}

fn main() {
    let a = String::from("eje");
    let b = String::from("tuerca");
    println!("{}", mas_largo(&a, &b));
}
```

### Práctica 38. Módulos y pub

| Campo | Detalle |
| --- | --- |
| Objetivo | Ocultar un detalle y exponer una función. |
| Conceptos | `mod`, `pub`, privacidad. |
| Preparación | Crate `mod-lab`. |
| Tareas | Crea el módulo `inventario` con `pub fn total` y una función privada `no_negativo`. `main` solo llama a `total`. |
| Criterio de éxito | Llamar a `inventario::no_negativo` desde `main` no compila. `total` sí. |
| Pistas | El módulo puede vivir en el mismo archivo. |

**Solución.**

```rust
mod inventario {
    fn no_negativo(n: u32) -> u32 {
        n
    }

    pub fn total(cantidades: &[u32]) -> u32 {
        cantidades.iter().copied().map(no_negativo).sum()
    }
}

fn main() {
    println!("{}", inventario::total(&[2, 3]));
}
```

### Práctica 39. Biblioteca y binario

| Campo | Detalle |
| --- | --- |
| Objetivo | Separar la lógica del programa de argumentos. |
| Conceptos | `src/lib.rs`, `src/main.rs`, nombre del crate. |
| Preparación | Crate `inv-lab` con ambos archivos. |
| Tareas | La biblioteca expone `total`. El binario llama a `inv_lab::total`. |
| Criterio de éxito | `cargo run` imprime la suma. `cargo test` puede probar la biblioteca sin lanzar el binario. |
| Pistas | El nombre del crate usa guion bajo en el código: `inv_lab`. |

**Solución.**

```rust
// src/lib.rs
pub fn total(cantidades: &[u32]) -> u32 {
    cantidades.iter().sum()
}
```

```rust
// src/main.rs
fn main() {
    println!("{}", inv_lab::total(&[2, 3, 4]));
}
```

### Práctica 40. Closures

| Campo | Detalle |
| --- | --- |
| Objetivo | Filtrar con un cierre que captura un umbral. |
| Conceptos | Closure, captura por referencia. |
| Preparación | Crate `cierre-lab`. |
| Tareas | Dado un umbral `3` y el slice `[1, 4, 3, 5]`, cuenta cuántos valores lo superan. |
| Criterio de éxito | La cuenta es 2. |
| Pistas | `filter(\|n\| **n > umbral)`. |

**Solución.**

```rust
fn main() {
    let umbral = 3;
    let datos = [1, 4, 3, 5];
    let cuenta = datos.iter().filter(|n| **n > umbral).count();
    println!("{cuenta}");
}
```

### Práctica 41. Adaptadores de iterador

| Campo | Detalle |
| --- | --- |
| Objetivo | Encadenar `map` y `sum`. |
| Conceptos | Adaptadores, consumo del iterador. |
| Preparación | Crate `adapt-lab`. |
| Tareas | Duplica cada cantidad de `[1, 2, 3]` y suma el resultado. |
| Criterio de éxito | La salida es `12`. |
| Pistas | `map` no hace nada hasta que `sum` consume. |

**Solución.**

```rust
fn main() {
    let datos = [1, 2, 3];
    let total: u32 = datos.iter().map(|n| n * 2).sum();
    println!("{total}");
}
```

### Práctica 42. From e Into

| Campo | Detalle |
| --- | --- |
| Objetivo | Convertir un literal a `String` de forma explícita. |
| Conceptos | `From`, `Into`. |
| Preparación | Crate `from-lab`. |
| Tareas | Escribe `fn como_nombre(texto: &str) -> String` usando `String::from`. En `main`, convierte también con `into`. |
| Criterio de éxito | Ambas conversiones producen un `String` usable. |
| Pistas | `let nombre: String = "eje".into();` |

**Solución.**

```rust
fn como_nombre(texto: &str) -> String {
    String::from(texto)
}

fn main() {
    let a = como_nombre("tuerca");
    let b: String = "eje".into();
    println!("{a} {b}");
}
```

## Prácticas 43 a 50. Concurrencia e integrador

### Práctica 43. Hilo y join

| Campo | Detalle |
| --- | --- |
| Objetivo | Lanzar un hilo y esperar su resultado. |
| Conceptos | `thread::spawn`, `join`, `move`. |
| Preparación | Crate `hilo-lab`. |
| Tareas | El hilo calcula la suma de `[1, 2, 3]`. `main` espera e imprime el número. |
| Criterio de éxito | La salida es `6`. El vector se mueve al hilo. |
| Pistas | `join().unwrap()` entrega el valor de retorno del cierre. |

**Solución.**

```rust
use std::thread;

fn main() {
    let datos = vec![1, 2, 3];
    let mango = thread::spawn(move || datos.iter().sum::<i32>());
    println!("{}", mango.join().unwrap());
}
```

### Práctica 44. Canal mpsc

| Campo | Detalle |
| --- | --- |
| Objetivo | Enviar tres mensajes desde un hilo productor. |
| Conceptos | `mpsc::channel`, `send`, `recv`. |
| Preparación | Crate `canal-lab`. |
| Tareas | El productor envía `1`, `2` y `3` y termina. El hilo principal suma lo recibido. |
| Criterio de éxito | La suma es `6`. El bucle de recepción termina al cerrarse el emisor. |
| Pistas | `for n in rx` termina cuando no quedan emisores. |

**Solución.**

```rust
use std::sync::mpsc;
use std::thread;

fn main() {
    let (tx, rx) = mpsc::channel();
    thread::spawn(move || {
        for n in 1..=3 {
            tx.send(n).unwrap();
        }
    });
    let mut total = 0;
    for n in rx {
        total += n;
    }
    println!("{total}");
}
```

### Práctica 45. Mutex y Arc

| Campo | Detalle |
| --- | --- |
| Objetivo | Incrementar un contador desde dos hilos. |
| Conceptos | `Arc`, `Mutex`, `lock`. |
| Preparación | Crate `mutex-lab`. |
| Tareas | Cada hilo suma 50. Al final el contador vale 100. |
| Criterio de éxito | Diez ejecuciones seguidas imprimen 100. Sin `Mutex` el programa no compila si se comparte el entero mutable. |
| Pistas | Clona el `Arc` antes de cada `spawn`. |

**Solución.**

```rust
use std::sync::{Arc, Mutex};
use std::thread;

fn main() {
    let contador = Arc::new(Mutex::new(0));
    let mut mangos = Vec::new();
    for _ in 0..2 {
        let contador = Arc::clone(&contador);
        mangos.push(thread::spawn(move || {
            for _ in 0..50 {
                *contador.lock().unwrap() += 1;
            }
        }));
    }
    for mango in mangos {
        mango.join().unwrap();
    }
    println!("{}", *contador.lock().unwrap());
}
```

### Práctica 46. Send en un mensaje

| Campo | Detalle |
| --- | --- |
| Objetivo | Enviar un `String` por el canal y comprobar que el origen ya no se usa. |
| Conceptos | `Send`, move al mensaje. |
| Preparación | Crate `send-lab`. |
| Tareas | Mueve un `String` al hilo, envíalo por el canal e imprímelo en `main`. |
| Criterio de éxito | El programa compila. Usar el `String` en `main` después del `move` no compila. |
| Pistas | `String` es `Send`. |

**Solución.**

```rust
use std::sync::mpsc;
use std::thread;

fn main() {
    let (tx, rx) = mpsc::channel();
    let nombre = String::from("tuerca");
    thread::spawn(move || {
        tx.send(nombre).unwrap();
    });
    println!("{}", rx.recv().unwrap());
}
```

### Práctica 47. Suma en paralelo

| Campo | Detalle |
| --- | --- |
| Objetivo | Partir un vector y sumar cada mitad en un hilo. |
| Conceptos | `split_at`, `join`. |
| Preparación | Crate `paralelo-lab`. |
| Tareas | Suma `[1, 2, 3, 4, 5, 6]` con dos hilos e imprime el total. |
| Criterio de éxito | La salida es `21`. |
| Pistas | Cada hilo necesita su propio `Vec` o un slice movido con cuidado; clonar cada mitad es aceptable en el laboratorio. |

**Solución.**

```rust
use std::thread;

fn main() {
    let datos = vec![1, 2, 3, 4, 5, 6];
    let (izq, der) = datos.split_at(3);
    let izq = izq.to_vec();
    let der = der.to_vec();
    let a = thread::spawn(move || izq.iter().sum::<i32>());
    let b = thread::spawn(move || der.iter().sum::<i32>());
    let total = a.join().unwrap() + b.join().unwrap();
    println!("{total}");
}
```

### Práctica 48. Inventario de laboratorio

| Campo | Detalle |
| --- | --- |
| Objetivo | Leer un directorio y contar archivos regulares. |
| Conceptos | Argumentos, `read_dir`, código de salida. |
| Preparación | Directorio `datos/` con tres archivos y un subdirectorio. |
| Tareas | El programa recibe el directorio. Imprime `archivos=N` contando solo archivos, no carpetas. Uso incorrecto: código 2. Fallo de lectura: código 1. |
| Criterio de éxito | Con tres archivos imprime `archivos=3`. El subdirectorio no suma. |
| Pistas | `entrada.file_type()?.is_file()`. |

**Solución.**

```rust
use std::env;
use std::fs;
use std::process::ExitCode;

fn contar(dir: &str) -> std::io::Result<u32> {
    let mut n = 0;
    for entrada in fs::read_dir(dir)? {
        if entrada?.file_type()?.is_file() {
            n += 1;
        }
    }
    Ok(n)
}

fn main() -> ExitCode {
    let Some(dir) = env::args().nth(1) else {
        eprintln!("uso: inventario <directorio>");
        return ExitCode::from(2);
    };
    match contar(&dir) {
        Ok(n) => {
            println!("archivos={n}");
            ExitCode::SUCCESS
        }
        Err(err) => {
            eprintln!("{err}");
            ExitCode::from(1)
        }
    }
}
```

### Práctica 49. Informe del inventario

| Campo | Detalle |
| --- | --- |
| Objetivo | Escribir un informe con nombre y tamaño de cada archivo. |
| Conceptos | `metadata`, `fs::write`, orden estable. |
| Preparación | El mismo `datos/` de la práctica 48. |
| Tareas | Recibe el directorio y la ruta del informe. Escribe una línea `nombre bytes` por archivo, ordenada por nombre. No escribas el informe dentro del directorio inventariado si esa ruta se pasa aparte. |
| Criterio de éxito | El informe lista los tres archivos. Una ruta de salida fuera de un directorio existente falla con código 1. |
| Pistas | Recoge los pares en un `Vec` y ordénalo. |

**Solución.**

```rust
use std::env;
use std::fs;
use std::process::ExitCode;

fn informe(dir: &str) -> std::io::Result<String> {
    let mut filas = Vec::new();
    for entrada in fs::read_dir(dir)? {
        let entrada = entrada?;
        if !entrada.file_type()?.is_file() {
            continue;
        }
        let nombre = entrada.file_name().to_string_lossy().into_owned();
        let bytes = entrada.metadata()?.len();
        filas.push((nombre, bytes));
    }
    filas.sort_by(|a, b| a.0.cmp(&b.0));
    let mut texto = String::new();
    for (nombre, bytes) in filas {
        texto.push_str(&format!("{nombre} {bytes}\n"));
    }
    Ok(texto)
}

fn main() -> ExitCode {
    let args: Vec<String> = env::args().collect();
    if args.len() != 3 {
        eprintln!("uso: informe <directorio> <salida>");
        return ExitCode::from(2);
    }
    match informe(&args[1]).and_then(|texto| fs::write(&args[2], texto)) {
        Ok(()) => ExitCode::SUCCESS,
        Err(err) => {
            eprintln!("{err}");
            ExitCode::from(1)
        }
    }
}
```

### Práctica 50. Vigilancia local

| Campo | Detalle |
| --- | --- |
| Objetivo | Comparar dos inventarios del mismo directorio y avisar si cambia el número de archivos. |
| Conceptos | Integración de lectura, informe y código de salida. |
| Preparación | Directorio `datos/` y un archivo `salida/estado.txt` que guarda el último recuento, o no existe todavía. |
| Tareas | Recibe el directorio y la ruta del estado. Cuenta archivos. Si no hay estado previo, escribe el recuento y termina con 0. Si el recuento cambió, imprime `cambio: antes -> ahora`, actualiza el estado y termina con 0. Si no cambió, imprime `estable=N`. |
| Criterio de éxito | La primera ejecución crea el estado. Añadir un archivo produce la línea `cambio`. Una ejecución sin cambios imprime `estable`. |
| Pistas | Lee el estado con `read_to_string` y trata `NotFound` como ausencia, no como fallo. |

**Solución.**

```rust
use std::env;
use std::fs;
use std::io::ErrorKind;
use std::process::ExitCode;

fn contar(dir: &str) -> std::io::Result<u32> {
    let mut n = 0;
    for entrada in fs::read_dir(dir)? {
        if entrada?.file_type()?.is_file() {
            n += 1;
        }
    }
    Ok(n)
}

fn leer_estado(ruta: &str) -> std::io::Result<Option<u32>> {
    match fs::read_to_string(ruta) {
        Ok(texto) => Ok(texto.trim().parse().ok()),
        Err(err) if err.kind() == ErrorKind::NotFound => Ok(None),
        Err(err) => Err(err),
    }
}

fn main() -> ExitCode {
    let args: Vec<String> = env::args().collect();
    if args.len() != 3 {
        eprintln!("uso: vigilar <directorio> <estado>");
        return ExitCode::from(2);
    }
    let resultado = (|| -> std::io::Result<()> {
        let ahora = contar(&args[1])?;
        match leer_estado(&args[2])? {
            None => {
                fs::write(&args[2], format!("{ahora}\n"))?;
                println!("inicial={ahora}");
            }
            Some(antes) if antes != ahora => {
                println!("cambio: {antes} -> {ahora}");
                fs::write(&args[2], format!("{ahora}\n"))?;
            }
            Some(antes) => println!("estable={antes}"),
        }
        Ok(())
    })();
    match resultado {
        Ok(()) => ExitCode::SUCCESS,
        Err(err) => {
            eprintln!("{err}");
            ExitCode::from(1)
        }
    }
}
```

## Buenas prácticas

**Compilar pronto.** `cargo check` antes de `cargo run`. El error de ownership se corrige más barato que un pánico.

**Prestar por defecto.** Una función que solo lee pide `&str` o `&[T]`. Toma el dueño cuando de verdad necesita guardarlo.

**Tratar `Option` y `Result`.** `unwrap` vale en un test o en un prototipo. Un programa de laboratorio propaga el error y elige un código de salida.

**Dejar el crate formateado.** `cargo fmt` y `cargo clippy` evitan discutir el estilo y cazan clones inútiles.

**Probar el contrato.** Un test nombra el caso: vacío, inválido, éxito. El laboratorio no necesita una red de mocks para estas prácticas.

**No compartir una escritura sin `Mutex`.** Si dos hilos modifican el mismo dato, el tipo debe impedirlo o protegerlo.

**Trabajar en el directorio de laboratorio.** Las rutas se reciben por argumento. El programa no inventa un camino hacia el sistema real.

## Glosario

| Término | En este documento |
| --- | --- |
| Crate | Paquete que Cargo construye, biblioteca o binario. |
| Cargo | Herramienta que crea, compila, prueba y documenta un crate. |
| Edición | Dialecto del lenguaje declarado en `Cargo.toml`. |
| Ownership | Regla de un solo dueño por valor, comprobada al compilar. |
| Move | Transferencia del dueño; el nombre anterior deja de ser usable. |
| Copy | Copia implícita de tipos simples, como los enteros. |
| Clone | Copia explícita del contenido. |
| Préstamo | Uso temporal de un valor sin tomar el dueño. |
| Slice | Vista de una secuencia o de un texto. |
| Trait | Contrato de comportamiento que un tipo puede implementar. |
| Lifetime | Nombre de la duración de un préstamo. |
| `Option` | Valor presente o ausente. |
| `Result` | Éxito o error. |
| `?` | Operador que propaga un error a quien llamó. |
| `Send` | El valor puede moverse a otro hilo. |
| `Sync` | El valor puede compartirse por referencia entre hilos. |
| `Mutex` | Cerrojo que protege un valor mutable. |
| Canal | Cola que mueve mensajes entre hilos. |
| Código de salida | Número que el proceso deja al sistema. Cero es éxito. |

::: {.fuera-del-pdf}

## Regenerar el PDF {.unlisted}

La fuente es este Markdown. Los diagramas salen de `diagramas/mermaid/rust`. El PDF se imprime desde el HTML que produce Pandoc.

```bash
bash scripts/build-rust-pdf.sh
```

Hacen falta Pandoc, Google Chrome, Node, `puppeteer-core` y `@mermaid-js/mermaid-cli`. El PDF queda en `docs/rust.pdf`.

:::
