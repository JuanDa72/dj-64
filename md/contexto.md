# Contexto del proyecto DJ-64 (puesta al día para otra sesión)

Este documento resume todo lo necesario para entender el proyecto de una sola
lectura, pensado para que una nueva sesión de Kiro (u otra persona) se ponga al
día rápido. Es un mapa del repositorio y de las decisiones de diseño; no
reemplaza a `README.md`, `ROADMAP_PROYECTO_DJ64.md` ni `CORRECCIONES_TALLER1.md`,
sino que indica dónde está cada cosa y por qué.

> Estado al escribir esto: rama `main`, HEAD `e44e6ea "fix tarea 29"`.
> La Tarea 29 quedó integrada y probada sobre la versión con el Taller 2.

---

## 1. Qué es el proyecto

Es un **computador emulado de 64 bits llamado DJ-64** (arquitectura Von Neumann)
con todo su ecosistema de software, construido como trabajo de la asignatura
Lenguajes de Programación. Tiene tres grandes capas:

1. **La máquina DJ-64** (en Python): CPU, memoria, ISA, cargador, periféricos y
   una GUI en Tkinter. Ejecuta código máquina del DJ-64.
2. **El SPL (Sistema de Procesamiento de Lenguaje)** en FLEX/C: preprocesador,
   ensamblador, enlazador-cargador y analizador léxico.
3. **El compilador DJL** (Taller 2) en FLEX + Bison/YACC + C: traduce un
   lenguaje de alto nivel propio (DJL) a ensamblador del DJ-64.

Todo converge en el mismo formato objeto reubicable y se ejecuta en el mismo
emulador.

---

## 2. Arquitectura DJ-64 (lo esencial)

- **Palabra de 64 bits.** 8 registros `R0`–`R7`.
- **`R7` es el puntero de pila (SP).** La pila crece hacia direcciones menores.
  `Push`/`Pop`/`Llamar`/`Ret` la usan. `SP` inicial = `0xF000`.
- **Bus de direcciones de 32 bits.** `PC` (CP) e `MAR` son de 32 bits.
- **Banderas:** `Z` (cero), `N` (negativo), `P` (positivo). Las fija la ALU en
  operaciones aritméticas/lógicas/comparación; `Copiar`, `Cargar*`, `Almacenar`,
  `Lea`, `Push`, `Pop` y los saltos NO las tocan.
- **41 instrucciones en 5 formatos** (F1 sin operandos, F2 reg+memoria, F3
  reg+inmediato, F4 saltos/llamadas, F5 uno/dos registros). La tabla canónica
  está en `core/dj64/isa.py` (diccionario `INSTRUCCIONES`) y documentada en
  `core/documentación/tabla-instrucciones-dj64.md`.
- **Punto flotante:** IEEE 754 de doble precisión **por software**, implementado
  en ensamblador en `fpu.asm` (Tarea 17). La máquina no tiene FPU en hardware.
- **MMIO de periféricos:** pantalla y teclado mapeados en memoria, p. ej.
  `0xFFFF0010` (PANTALLA_CARACTER) y `0xFFFF0000` (TECLADO_DATO).

### Formato objeto `.obj` (muy importante, es transversal)

El ejecutable reubicable tiene estos bloques (sin la vieja tabla `M`):

```
H <nombre> <num_palabras_codigo> <num_palabras_datos>
D
[R] <dir_relativa_hex8> <palabra_hex16>      palabras de datos
C
[R] <dir_relativa_hex8> <palabra_hex16>      instrucciones
E <dir_entrada_relativa_hex8>
```

- Los datos van **contiguos tras el código** (no hay salto estático a `0x1000`).
- El prefijo **`R`** marca una palabra reubicable: el cargador le suma la
  dirección base de carga (LAD) a sus 32 bits bajos, en una sola pasada.

---

## 3. Mapa del repositorio

```
core/                         LA MÁQUINA DJ-64 (Python)
├── dj64/
│   ├── isa.py                repertorio de instrucciones (codificar/decodificar)
│   ├── cpu.py                CPU: registros, ALU, banderas, pila R7, ciclo de instrucción
│   ├── memoria.py            RAM direccionada por palabras
│   ├── ensamblador.py        ensamblador .asm -> .obj / palabras (soporta .incluir y .equ)
│   ├── cargador.py           carga .obj (reubica R), .hex y .bin
│   └── perifericos.py        pantalla y teclado (MMIO)
├── gui/                      interfaz gráfica Tkinter (app.py es la principal)
├── programas/                programas en ensamblador DJ-64 (.asm)
│   ├── fpu.asm               FPU IEEE 754 por software (Tarea 17) — NO TOCAR su aritmética
│   ├── raiz.asm, brun.asm    usan la FPU (Tarea 17)
│   ├── factorial, fibonacci, busqueda, perifericos
│   ├── vectores.asm          LIBRERÍA de vectores (Tarea 29)
│   ├── matrices.asm          LIBRERÍA de matrices (Tarea 29)
│   ├── mergesort.asm, caminos_grafo.asm, produccion_matricial.asm  (programas Tarea 29)
│   └── compilados/           salidas .obj/.hex de ejemplo
├── emulador.py               consola interactiva (CLI)
├── run_gui.py                lanza la GUI
├── compilar_ejemplos.py      "compila" (ensambla) los ejemplos a compilados/
└── pruebas_*.py              suites de prueba (ver sección 6)

spl/                          EL SPL EN FLEX/C + COMPILADOR DJL (Taller 2)
├── preprocesador.l           resuelve #include y #define (texto). Guarda de inclusión.
├── ensamblador.l             ensamblador .asm -> .obj (versión FLEX)
├── enlazador.l               enlazador + CARGADOR (opción -x: LAD, reubicación R, .hex)
├── lexico.l                  analizador léxico DJL (tabla de símbolos + de constantes);
│                             se compila con -DCOMPILADOR como front-end del compilador
├── compilador.y             GRAMÁTICA Bison/YACC del compilador DJL (Taller 2)
├── semantico.c              análisis semántico del compilador DJL
├── generador.c             generación de código del compilador DJL
├── programas/
│   ├── djl.asm              librería de runtime del compilador: #include "fpu.asm" + E/S
│   └── (copias de fpu, raiz, brun, vectores, matrices, mergesort, ...)
├── gramatica/djl.ebnf        gramática E-BNF + verificar_ebnf.py
├── pruebas/
│   ├── asm/, obj/, preprocesador/, enlazador/, djl/   (pruebas Taller 1)
│   └── compilador/           programas DJL de prueba del Taller 2 (.djl) + referencia.py
├── salidas/                  TODAS las salidas generadas (se versionan) .pp.asm/.obj/.hex/...
├── spl.sh                    ORQUESTADOR principal (ver sección 5)
├── compilar_y_probar.sh      compila los módulos FLEX/Bison y corre TODAS las pruebas SPL
├── correr_dj64.py            ejecuta un .hex/.obj en el emulador de core/dj64
└── verificar.py              compara salidas FLEX contra el ensamblador de Python

README.md                     visión general + cómo correr GUI/CLI
ROADMAP_PROYECTO_DJ64.md      estado tarea por tarea (la fuente de verdad del avance)
CORRECCIONES_TALLER1.md       decisiones de diseño del Taller 1 (LEER, ver sección 7)
contexto.md                   este archivo
```

---

## 4. Estado de las tareas (resumen; el detalle está en el ROADMAP)

| Id | Tarea | Estado |
|----|-------|--------|
| T10 | Emulador & GUI Tkinter | ✅ Completada y probada |
| T17 | FPU & punto flotante (IEEE 754 por software, `fpu.asm`) | ✅ Completada y probada. NO se modifica su aritmética |
| TAL1 | SPL en FLEX/C (preprocesador, ensamblador, enlazador, léxico) | ✅ Completada; correcciones aplicadas (`CORRECCIONES_TALLER1.md`) |
| T27 | Traductor CacaoCore64 → DJ-64 | ⬜ Pendiente |
| T29 | Librería de estructuras de datos (`vectores.asm`, `matrices.asm`) | ✅ Completada y probada |
| TAL2 | Compilador DJL (Bison/YACC + C) | ✅ Completado y probado — PERO ver nota abajo |

**Nota sobre el Taller 2 (TAL2):** el usuario sospecha que el compilador DJL
**tiene errores** y quedó pendiente revisarlo en otra sesión (no había tiempo).
No se ha diagnosticado todavía. Las suites de `compilar_y_probar.sh` pasan, pero
eso no descarta errores en casos no cubiertos. Si se abre este tema, acordar
primero el alcance con el usuario.

---

## 5. Cómo se compila y ejecuta (flujos)

### Orquestador `spl/spl.sh` (la vía canónica)

```
./spl.sh [-l LAD] [-o carpeta] [-p decimales] [-e] programa.djl | programa.asm
```

- Para un **`.djl`** (alto nivel): preprocesador → compilador (`.asm`) → y el
  `.asm` generado sigue el camino de abajo. El `.asm` que genera el compilador
  incluye `djl.asm` (que trae la FPU).
- Para un **`.asm`**: preprocesador (resuelve `#include`/`#define`) → **unión**
  (quita `.global`/`.externo`) → ensamblador (`.obj` sin `;G`/`;X`) → cargador
  (`.hex`) → con `-e`, ejecuta en el emulador.

### Otras formas de correr

- GUI: `cd core && python run_gui.py` (o `python -m gui`).
- CLI: `cd core && python emulador.py`.
- Un `.hex`/`.obj` suelto: `python spl/correr_dj64.py imagen.hex`.

---

## 6. Pruebas (todas verdes al escribir esto)

Desde `core/`:
- `python pruebas_tarea9.py` — ciclo de instrucción, modos paso/completo.
- `python pruebas_tarea17.py` — raíz (Herón) y constante de Brun con la FPU.
- `python pruebas_fpu.py` — rutinas IEEE 754.
- `python pruebas_componentes.py` — cobertura de las 41 instrucciones.
- `python pruebas_tarea29.py` — librerías de vectores/matrices y sus 3 problemas.

Desde `spl/`:
- `./compilar_y_probar.sh` — compila los módulos FLEX/Bison y corre TODAS las
  pruebas del SPL: preprocesador, ensamblador, enlazador, léxico, flujo SPL
  completo (sección 5) y el compilador DJL (sección 6). Requiere `flex`, `bison`
  y `gcc`.

Dependencias del sistema: Python 3.8+ con `tkinter`; `flex`, `bison`, `gcc`
para el SPL/compilador.

---

## 7. Decisiones de diseño que NO se deben romper (Taller 1)

Están en `CORRECCIONES_TALLER1.md`. Las claves:

1. **El `.obj` debe ser simple y autocontenido: sin registros `;G` ni `;X`.**
   `;G` (símbolo global exportado) y `;X` (símbolo externo pedido) solo sirven
   para ensamblar módulos por separado y enlazarlos. El proyecto **descartó** ese
   modelo.
2. **Modelo de reutilización de librerías = unir los `.asm` antes de ensamblar.**
   Un programa que usa una librería hace `#include "lib.asm"`; el preprocesador
   pega el texto; el ensamblador ve todas las etiquetas juntas y las resuelve él
   mismo. Resultado: un único `.obj` autocontenido.
3. **Por tanto, las librerías NO llevan `.global`/`.externo`.** Esas directivas
   son residuo del modelo viejo. `spl.sh` incluso las borra en el paso de unión.
   Excepción histórica: `fpu.asm` conserva sus `.global` porque el enlace por
   módulos separados se sigue probando aparte (capacidad opcional); al pasar por
   `spl.sh` se quitan igual.
4. **Separación de responsabilidades del preprocesado.** `#include`/`#define` los
   resuelve el **preprocesador de FLEX**, NO el ensamblador de Python
   (`core/dj64/ensamblador.py`), que solo entiende `.incluir` y `.equ`. No se le
   debe añadir soporte de `#include`/`#define`.
5. El léxico del Taller 1 tiene tabla de símbolos ampliada y tabla de constantes;
   el enlazador conserva el cargador intacto.

---

## 8. Tarea 29 en detalle (lo último integrado)

**Qué es:** dos librerías reutilizables escritas a mano en ensamblador DJ-64:
- `vectores.asm`: `vec_obtener`, `vec_asignar`, `vec_insertar`, `vec_eliminar`,
  `vec_buscar_lineal`, `vec_buscar_binaria`, `vec_mergesort` (MergeSort recursivo
  con buffer en la pila `R7`), `vec_producto_punto`, `vec_suma`, `vec_imprimir`.
- `matrices.asm`: `mat_dir`, `mat_obtener`, `mat_asignar`, `mat_recorrer_filas`,
  `mat_recorrer_cols`, `mat_transponer`, `mat_multiplicar`, `mat_sumar`,
  `mat_mult_vector`, `mat_identidad`, `mat_imprimir`.

**Convención de llamada:** argumentos en `R0..R3` (algunas usan hasta `R5`),
retorno en `R0`. Toda rutina preserva `R1..R6` y `R7` con Push/Pop (y `R0` en las
que no retornan valor).

**Programas de ejemplo (usan las librerías vía `#include`):** `mergesort.asm`,
`caminos_grafo.asm` (A^k en un grafo), `produccion_matricial.asm`.

**Cómo se integró (historia, para no repetir el error):** la Tarea 29 venía de
una rama antigua (`origin/fase-5-Libreria-Estructura-Datos`) escrita para un
modelo viejo: las librerías traían `.global` y el ensamblador de Python había
sido extendido para entender `#include`/`#define`. Eso contradecía el Taller 1.
La corrección fue:
- Quitar las `.global` de `vectores.asm`/`matrices.asm` (quedan `.asm` puros).
- NO tocar `core/dj64/ensamblador.py` (sigue sin `#include`/`#define`/`.global`).
- La suite `core/pruebas_tarea29.py`: las pruebas por rutina usan el ensamblador
  de Python con `.incluir`; los 3 problemas y la inclusión conjunta pasan primero
  por el preprocesador de FLEX (y el paso de unión de `spl.sh`) y luego ensamblan
  el `.pp.asm`. El `.obj` así obtenido es idéntico, palabra por palabra, al de
  `ensamblador.l`.

**Verificado:** sin `.global`/`.externo` en las librerías; `.obj` sin `;G`/`;X`;
sin colisión de etiquetas con `fpu.asm`/`djl.asm`; todas las suites verdes
(Tarea 29, Taller 1 y Taller 2 completos).

**Relación con el Taller 2:** son independientes. El compilador DJL maneja
arreglos/matrices de alto nivel (`float a[N][N]`) **generando su propio código**;
no llama a las rutinas de la Tarea 29. Conexión futura posible (opcional, no
implementada): si el compilador soportara llamar funciones de librería externas,
la Tarea 29 sería la "librería estándar" natural de DJL. Eso requeriría
prototipos en el compilador y que su convención de llamada coincida con la de la
Tarea 29.

---

## 9. Git / ramas

- Remoto: `https://github.com/JuanDa72/dj-64.git`.
- Ramas remotas: `main` (actual, con el Taller 2 ya mergeado), y las históricas
  `fase-5-Libreria-Estructura-Datos`, `taller2-compilador`, `correcciones-taller1`,
  `F1(correccion)-F3(SPL-en-FLEX-/-C(++))`.
- **Lección aprendida:** verificar siempre `git fetch`/estado del remoto antes de
  asumir el estado del proyecto. Una vez se trabajó sobre un `main` local
  desactualizado y hubo que rebasar el trabajo sobre el `main` con el Taller 2.

---

## 10. Pendientes conocidos

- **Proyecto de actores:** implementado en la rama `proyecto-actores`; los
  entregables escritos están en borrador. Ver `PLAN_PROYECTO_ACTORES.md`.
- **Taller 2 (compilador DJL): revisado.** Se corrigieron cuatro fallos: mostrar
  el entero -2^63, calcular `-2^63 / -1` al compilar (el compilador se caía), la
  falta de pila (ahora cada función la comprueba al entrar y el programa se
  detiene con un mensaje) y el falso error de `break` después de un error de
  sintaxis. Además se compararon cientos de programas al azar con gcc, sin
  diferencias. Queda igual a propósito: `fpu_imprimir` redondea los empates
  exactos alejándose de cero (C y Python, al par), porque no se toca `fpu.asm`
  más allá de `imprimir_entero`.
- **`tarea_29.md`** está (o estaba) vacío; si existe el enunciado oficial de la
  Tarea 29, conviene pegarlo ahí. El enunciado operativo está en la sección 6 del
  ROADMAP.
- **T27** (traductor CacaoCore64 → DJ-64): pendiente.
- Reutilización de librerías DJL ya compiladas desde el compilador: documentada
  en `CORRECCIONES_TALLER1.md` sección 2, no implementada.
