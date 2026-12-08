# ROADMAP DE DESARROLLO Y PLAN DE TRABAJO: MÁQUINA EMULADA DJ-64

Este documento registra el estado comprobable en este repositorio y las tareas que aún faltan. El **Taller 2** (compilador de DJL) está implementado en la rama `taller2-compilador`. Las tareas marcadas como completadas tienen implementación aquí; las restantes siguen siendo trabajo futuro. El alcance es el código presente en el repositorio, no posibles entregas externas.

---

## 1. Cambios Estructurales en la Arquitectura DJ-64

Todas las tareas y herramientas deben alinearse obligatoriamente con las siguientes refactorizaciones aplicadas a la máquina emulada:

### Especificación del Nuevo Formato Objeto (`.obj`)
Se elimina definitivamente el uso de los registros de reubicación `M` al final del archivo. La estructura del ejecutable objeto reubicable queda definida por los siguientes bloques:

*   **Encabezado (`H`):** `H <nombre_programa> <num_instrucciones_codigo> <num_palabras_datos>`
*   **Sección de Datos (`D`):** En el archivo se escribe antes de `C`, pero sus direcciones relativas son contiguas e inmediatamente posteriores al código.
    *   Línea normal: `  <dir_relativa_hex_8d> <palabra_64b_hex_16d>`
    *   Línea reubicable: `R <dir_relativa_hex_8d> <palabra_64b_hex_16d>`
*   **Sección de Código (`C`):** 
    *   Instrucción normal: `  <dir_relativa_hex_8d> <palabra_64b_hex_16d>`
    *   Instrucción reubicable: `R <dir_relativa_hex_8d> <palabra_64b_hex_16d>`
*   **Punto de Entrada (`E`):** `E <dir_relativa_inicio_hex_8d>`

### Convenciones Operativas del Hardware
1.  **Contigüidad Dinámica de Memoria:** En los módulos reubicables `.obj`, queda eliminado el salto estático de los datos a `0x1000`. La sección `.data` inicia en el offset relativo `N` (donde `N` es la cantidad total de palabras ocupadas por el código).
2.  **Reubicación en Una Sola Pasada:** El Cargador inspecciona la letra inicial `R`. Si la línea contiene `R`, suma la Dirección Base de Carga (`LAD`) a los 32 bits inferiores de la palabra al momento de escribir en la RAM.
3.  **Puntero de Pila (`SP`):** El registro **`R7`** actúa como `SP` oficial de la arquitectura para las instrucciones `Push`, `Pop`, `Llamar` y `Ret`.

---

## 2. Fase 1: Tarea 10 — Emulador y GUI Tkinter

**Estado: completada y probada.** La implementación está en `core/dj64/` y `core/gui/`.

#### Cargador (`core/dj64/cargador.py`, `core/gui/app.py`)
- [x] Solicitar la dirección base de carga (`LAD`) en hexadecimal en la GUI.
- [x] Cargar `.obj` con reubicación en línea (`R`).
- [x] Cargar `.hex` con sus direcciones desplazadas por `LAD`.
- [x] Cargar `.bin` contiguo desde `LAD`.
- [x] Ensamblar `.asm` al vuelo y cargarlo.

#### GUI (`core/gui/app.py`)
- [x] Mostrar las banderas `Z`, `N` y `P`, resaltando las activas.
- [x] Mostrar `PC`, `IR`, `SP` (`R7`), `MAR`, `MDR` y `R0`–`R6` (`PC`/`MAR` como direcciones de 32 bits; palabras y registros de 64 bits).
- [x] Permitir editar una palabra de RAM y modificar un bit individual (0–63) indicando su dirección.
- [x] Permitir modificar manualmente el `PC` (`CP`).
- [x] Al ejecutar `Parar`, registrar también el estado final de `R0`, `PC` y las banderas (`formatear_resumen_parada` en `core/gui/formato.py`).
- [x] Ofrecer un selector de ejemplos: factorial, Fibonacci, búsqueda binaria, raíz cuadrada y constante de Brun.

---

## 3. Fase 2: Tarea 17 — Aritmética de Punto Flotante (IEEE 754 de 64 bits)

**Estado: completada y probada.** La FPU está implementada en `core/programas/fpu.asm`; los programas son `raiz.asm` y `brun.asm` (no `fpu_lib.asm`, `raiz_cuadrada.asm` ni `constante_brun.asm`).

> **Nota (revisión Taller 1):** Esta fase **NO se modifica**. La representación IEEE 754 de 64 bits y las rutinas de `fpu.asm` quedan intactas. La revisión del Taller 1 (`CORRECCIONES_TALLER1.md`) solo cambia **cómo se integra** la FPU con los programas que la usan (unir los `.asm` en vez de enlazar `.obj` separados), no la aritmética. No tocar `fpu.asm` ni la lógica de punto flotante por causa de esa revisión.

- [x] Rutinas de operaciones IEEE 754 de doble precisión en `fpu.asm`.
- [x] Raíz cuadrada mediante el método de Herón en `raiz.asm`.
- [x] Estimación de la constante de Brun en `brun.asm`.
- [x] Generación de `.obj` y `.hex` en el formato vigente.
- [x] Pruebas de ejecución y resultados en `core/pruebas_tarea17.py` (ejecutadas correctamente).

---

## 4. Fase 3: Taller 1 — Sistema de Procesamiento del Lenguaje (SPL) en FLEX / C

**Estado: completada; correcciones del Taller 1 aplicadas (ver `CORRECCIONES_TALLER1.md`).** Los cuatro módulos están integrados en `spl/` (`preprocesador.l`, `ensamblador.l`, `enlazador.l`, `lexico.l`), adaptados al formato vigente `H/D/C/R/E` y validados con `spl/compilar_y_probar.sh`. El ensamblador y el cargador están verificados y sin pendientes.
- El **preprocesador** tiene guarda de inclusión.
- El orquestador **`spl/spl.sh`** une el programa con sus librerías `.asm` y produce un único `.obj` autocontenido, sin `;G`/`;X`.
- El **analizador léxico** tiene la tabla de símbolos ampliada y una tabla de constantes.

Solo queda la reutilización de librerías **DJL** ya compiladas (compilar cada librería una vez y unir su `.asm`). Su diseño está en `CORRECCIONES_TALLER1.md`, sección 2; el compilador del Taller 2 ya existe, así que se puede hacer cuando se decida. Mientras tanto, las librerías DJL se reutilizan en el fuente, con `#include` (como `pruebas/djl/heron.djl`).

### Componentes del Taller 1

#### 1. Ensamblador Automático en FLEX (`spl/ensamblador.l`)
- [x] Modificar el generador de código objeto para que emita exclusivamente la cabecera `H <nombre> <n_cod> <n_dat>`, las secciones `D` y `C`, las marcas `R` en línea y el punto de entrada `E` (más metadatos `;G` y `;X` en comentarios para símbolos globales/externos antes del enlace).
- [x] Eliminar por completo el código de generación de la tabla `M` al final del archivo.
- [x] Asignar las direcciones de las variables `.datos` inmediatamente después del offset de la última instrucción `.codigo`.

#### 2. Enlazador-Cargador en FLEX (`spl/enlazador.l`)
- [x] Implementar la resolución de símbolos externos entre múltiples módulos `.obj` (`raiz_mod.obj + fpu.obj`, `brun_mod.obj + fpu.obj`).
- [x] Adaptar el algoritmo de reubicación para que interprete el prefijo `R` en línea, agrupe las secciones `C` y `D` de todos los módulos de forma contigua y produzca tanto un `.obj` enlazado como una imagen `.hex` directamente compatibles con `core/dj64/cargador.py` y `core/gui/app.py`.

> **Nota (revisión Taller 1, ver `CORRECCIONES_TALLER1.md`):** La resolución de símbolos externos entre `.obj` separados (`raiz_mod.obj + fpu.obj`) **está implementada y probada, y se conserva como capacidad disponible**, pero **deja de ser el flujo principal** del SPL. Por decisión del Taller 1, para que los `.obj` queden lo más simples posible, el flujo principal **une todos los `.asm` antes de ensamblar** y produce **un único `.obj` autocontenido sin registros `;G` ni `;X`** (sin resolución de externos). La librería **FPU (`fpu.asm`) se integra por ese camino** (uniendo su `.asm`), no por enlace de `.obj` separados. Esto **NO cambia la aritmética de punto flotante** (la representación IEEE 754 de 64 bits y las rutinas de `fpu.asm` siguen intactas, ver Fase 2 / Tarea 17); solo cambia **cómo se integra** la FPU con los programas que la usan. Los ejemplos `raiz_mod.asm` / `brun_mod.asm` se mantienen únicamente como prueba del enlazador (ahora en `spl/pruebas/enlazador/`), no como flujo recomendado.

#### 3. Preprocesador en FLEX (`spl/preprocesador.l`)
- [x] Implementar soporte para macros de sustitución (`#define`) y directivas de inclusión anidada de archivos fuente (`#include`) con detección de inclusiones circulares.

#### 4. Analizador Léxico (Lexer) del Compilador (`spl/lexico.l`)
- [x] Definir la tabla de tokens (11 categorías léxicas), expresiones regulares de palabras reservadas de **DJL**, identificadores, constantes enteras/reales de 64 bits, tabla de símbolos y detección de 13 tipos de errores léxicos.

---

## 5. Fase 4: Tarea 27 — Traductor CacaoCore64 a DJ-64 (en FLEX)

Desarrollar un traductor automático en FLEX que convierta código escrito en el lenguaje ensamblador de CacaoCore64 al ensamblador y ejecutable nativo de DJ-64.

> **Dependencias (leer antes de implementar):** Esta fase **depende del nuevo formato objeto** definido en la sección 1 (`H/D/C/R/E`, reubicación en línea con `R`, datos contiguos tras el código, sin tabla `M`). El tercer ítem (emitir `.obj`) debe seguir ese formato exacto. Además, **si el traductor produce `.obj`, aplica la decisión del Taller 1** (`CORRECCIONES_TALLER1.md`, sección 2): objetos lo más simples posible, autocontenidos, sin registros `;G`/`;X`. Se puede implementar en paralelo a las correcciones del Taller 1 **solo si** se respeta el formato objeto vigente; no requiere que las correcciones del preprocesador/léxico estén terminadas, porque el traductor parte de ensamblador CacaoCore64, no de alto nivel DJL.

### Subtareas de Desarrollo

- [ ] **Mapeo de Instrucciones:** Definir la tabla de equivalencias entre las instrucciones de CacaoCore64 y las instrucciones F1–F5 de DJ-64.
- [ ] **Traducción de Registros:** Mapear los registros de origen a los registros `R0`–`R7` de DJ-64, asegurando la preservación de `R7` como `SP`.
- [ ] **Generación de Salida `.obj`:** Garantizar que el traductor emita archivos `.obj` compatibles con el nuevo formato `R` y contigüidad dinámicamente estructurada (ver sección 1 y la decisión de `.obj` autocontenidos del Taller 1).

---

## 6. Fase 5: Tarea 29 — Librería de Estructuras de Datos en Ensamblador

Construir una librería reutilizable en ensamblador de DJ-64 para el manejo de vectores y matrices en memoria RAM.

**Estado: completada y probada.** Las librerías están en `core/programas/vectores.asm` y `core/programas/matrices.asm` (copia idéntica en `spl/programas/`). Son `.asm` puros, **sin `.global`/`.externo`**: se reutilizan uniendo su `.asm` con el del programa mediante `#include`, que resuelve el preprocesador del SPL; el `.obj` resultante es autocontenido, sin `;G`/`;X`, como exige la decisión del Taller 1. Tres programas de ejemplo las ejercitan (`mergesort.asm`, `caminos_grafo.asm`, `produccion_matricial.asm`) y la suite `core/pruebas_tarea29.py` valida cada rutina y los tres problemas (0 fallos).

> **Relación con el Taller 2:** son cosas independientes y conviven sin chocar. El compilador DJL del Taller 2 maneja arreglos y matrices de alto nivel (`float a[N][N]`, indexación y bucles anidados) **generando su propio código**; no llama a estas rutinas. La Tarea 29 es una librería que un programador escribe a mano en ensamblador. Comparten la misma máquina, el mismo modelo de `#include` y la convención de `R7` como `SP`, pero sin dependencia de una sobre otra. Las etiquetas `vec_`/`mat_` no colisionan con las `fpu_`/`djl_` de la librería de tiempo de ejecución del compilador (`djl.asm`), así que ambas pueden incluirse en un mismo programa.

> **Dependencias (contexto):** `vectores.asm` y `matrices.asm` son **librerías `.asm` reutilizables** que siguen la decisión de reutilización del Taller 1 (`CORRECCIONES_TALLER1.md`, sección 2): al usar una librería, **se unen los `.asm` antes de ensamblar** y se produce un único `.obj` autocontenido, **sin** `.global`/`.externo` ni registros `;G`/`;X`. Las rutinas preservan `R7` como `SP` según la sección 1.

### Subtareas de Desarrollo

- [x] **Gestión de Vectores (`vectores.asm`):**
  - Inserción, búsqueda (lineal y binaria), ordenamiento por mezclas (`vec_mergesort`), además de obtener/asignar/eliminar, producto punto, suma e impresión. La mezcla del MergeSort se apoya en la pila `R7`.
- [x] **Gestión de Matrices (`matrices.asm`):**
  - Recorrido por filas/columnas, transpuesta, multiplicación de matrices, suma, producto matriz-vector, identidad e impresión.
- [x] **Uso Riguroso de la Pila:**
  - Todas las subrutinas preservan `R1..R6` (y `R0` en las que no retornan valor) y dejan `R7` (`SP`) intacto, apilando y desapilando con `Push`/`Pop`. La suite comprueba la preservación en cada rutina.

---

## 7. Fase 6: Taller 2 — Compilador Completo (FLEX + YACC / Bison)

Construir el compilador completo que traduzca programas en lenguaje de alto nivel a código máquina ejecutable en la arquitectura DJ-64.

> **Dependencias (leer antes de implementar):** Esta fase es la que más depende de las decisiones previas.
> - **Formato objeto/hex:** el código que genere debe salir en el formato de la sección 1 (`H/D/C/R/E`, reubicación en línea, datos contiguos) y cargarse con el cargador vigente.
> - **Modelo de librerías del Taller 1** (`CORRECCIONES_TALLER1.md`, sección 2): la integración de la FPU (punto flotante) y de las librerías de la Tarea 29 debe seguir el modelo de **unir los `.asm` y producir un `.obj` autocontenido sin `;G`/`;X`**, no el de enlazar `.obj` separados. El ítem "Soporte Nativo de Punto Flotante" se apoya en `fpu.asm` **integrada por ese camino**.
> - **Reutiliza el léxico del Taller 1** (`spl/lexico.l`): conviene cerrar antes las correcciones del léxico (tabla de símbolos ampliada y tabla de constantes) porque el compilador construye sus tablas sobre esa base.
> - **Consecuencia:** TAL2 no debería empezarse hasta que las correcciones del Taller 1 estén cerradas; de lo contrario el generador de código y las tablas se construirían sobre mecanismos que van a cambiar.

**Estado: completada (rama `taller2-compilador`).** El compilador está en `spl/` (`compilador.y`, `semantico.c`, `generador.c`, `djl.h`, con `lexico.l` del Taller 1 en modo `-DCOMPILADOR`) y `spl/spl.sh` lo integra como etapas 0a (preprocesador) y 0b (compilador): `./spl.sh -e programa.djl` compila, ensambla, carga y ejecuta. La gramática E-BNF está en `spl/gramatica/djl.ebnf` (53 no terminales, verificada con `verificar_ebnf.py`). Bison: 203 estados, 0 conflictos. Pruebas: sección 6 de `spl/compilar_y_probar.sh` (7 programas comparados con `pruebas/compilador/referencia.py`, prueba de escritorio, errores léxicos, sintácticos y semánticos).

### Subtareas de Desarrollo

- [x] **Analizador Sintáctico y Semántico (`spl/compilador.y` en Bison, `spl/semantico.c`):**
  - Gramática LALR(1) de DJL: registros, arreglos de varias dimensiones, constantes, funciones con prototipos y recursión, todas las sentencias estructuradas; tabla de símbolos con ámbitos, tipos y conversiones; recuperación de errores y mensajes con los tokens esperados (LAC).
- [x] **Estructuras de Control:**
  - Código de saltos con cortocircuito para `if`, `else`, `while`, `do-while`, `for`, `break` y `continue` (`spl/generador.c`).
- [x] **Soporte Nativo de Punto Flotante:**
  - `float` IEEE 754 de 64 bits con las rutinas de `fpu.asm` (sin modificarla), que entra con `spl/programas/djl.asm` por el modelo del Taller 1 (unir `.asm`, `.obj` autocontenido).
- [x] **Integración con el Cargador:**
  - El `.hex` que produce `spl.sh` corre en el emulador (`spl/correr_dj64.py`, con `read` desde el teclado) en el formato de la sección 1.
- [ ] **Reutilizar librerías DJL ya compiladas** (pendiente del Taller 1, opcional; ver la sección 4).

---

## 8. Matriz Resumen de Tareas y Estado del Proyecto

| Identificador | Tarea / Entregable | Módulo Afectado | Requisito Clave de Formato | Estado Actual |
| :--- | :--- | :--- | :--- | :--- |
| **T10** | Emulador & GUI Tkinter | `core/dj64/`, `core/gui/` | Carga de 4 formatos y GUI de inspección/edición. | ✅ Completada y probada |
| **T17** | FPU & Punto Flotante | `core/programas/fpu.asm`, `core/programas/raiz.asm`, `core/programas/brun.asm` | IEEE 754 de 64 bits, programas y pruebas de ejecución. | ✅ Completada y probada (no se modifica) |
| **TAL1** | SPL en FLEX / C | `spl/preprocesador.l`, `spl/ensamblador.l`, `spl/enlazador.l`, `spl/lexico.l` | Herramientas del SPL y formato objeto vigente (`H/D/C/R/E`). | ✅ Completada; correcciones aplicadas (ver `CORRECCIONES_TALLER1.md`). Solo falta reutilizar librerías DJL ya compiladas (ya se puede: el compilador existe) |
| **T27** | Traductor CacaoCore | `traductor.l` (FLEX) | Mapeo a ISA DJ-64 y formato `.obj` contiguo. | ⬜ Pendiente. Depende del formato objeto (sección 1) y de `.obj` autocontenidos (Taller 1) |
| **T29** | Estructuras de Datos | `core/programas/vectores.asm`, `core/programas/matrices.asm` | Librerías de vectores y matrices; uso de `R7` como `SP`. | ✅ Completada y probada. Librerías `.asm` puras (sin `.global`/`.externo`), integradas por `#include` vía el preprocesador del SPL (`.obj` autocontenido, sin `;G`/`;X`). Pruebas en `core/pruebas_tarea29.py`. Independiente del manejo de arreglos del Taller 2 |
| **TAL2** | Compilador YACC/Bison | `spl/compilador.y`, `spl/semantico.c`, `spl/generador.c` | Compilador de alto nivel y ejecutable DJ-64. | ✅ Completado y probado (`spl/compilar_y_probar.sh`, sección 6). Pendiente opcional: reutilizar librerías DJL ya compiladas |

---

*Estados revisados contra los archivos presentes en el repositorio.*
