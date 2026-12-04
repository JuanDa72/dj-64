# ROADMAP DE DESARROLLO Y PLAN DE TRABAJO: MÁQUINA EMULADA DJ-64

Este documento registra el estado comprobable en este repositorio y las tareas que aún faltan para la entrega final del **Taller 2**. Las tareas marcadas como completadas tienen implementación aquí; las restantes siguen siendo trabajo futuro. El alcance es el código presente en el repositorio, no posibles entregas externas.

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

- [x] Rutinas de operaciones IEEE 754 de doble precisión en `fpu.asm`.
- [x] Raíz cuadrada mediante el método de Herón en `raiz.asm`.
- [x] Estimación de la constante de Brun en `brun.asm`.
- [x] Generación de `.obj` y `.hex` en el formato vigente.
- [x] Pruebas de ejecución y resultados en `core/pruebas_tarea17.py` (ejecutadas correctamente).

---

## 4. Fase 3: Taller 1 — Sistema de Procesamiento del Lenguaje (SPL) en FLEX / C

**Estado: completada y probada.** Los cuatro módulos están integrados en `spl/` (`preprocesador.l`, `ensamblador.l`, `enlazador.l`, `lexico.l`), adaptados al formato vigente `H/D/C/R/E` y validados automáticamente con `spl/compilar_y_probar.sh` (`0` fallos en los 18 escenarios, incluyendo verificación directa contra `core/dj64` y `core/gui`).

### Componentes del Taller 1

#### 1. Ensamblador Automático en FLEX (`spl/ensamblador.l`)
- [x] Modificar el generador de código objeto para que emita exclusivamente la cabecera `H <nombre> <n_cod> <n_dat>`, las secciones `D` y `C`, las marcas `R` en línea y el punto de entrada `E` (más metadatos `;G` y `;X` en comentarios para símbolos globales/externos antes del enlace).
- [x] Eliminar por completo el código de generación de la tabla `M` al final del archivo.
- [x] Asignar las direcciones de las variables `.datos` inmediatamente después del offset de la última instrucción `.codigo`.

#### 2. Enlazador-Cargador en FLEX (`spl/enlazador.l`)
- [x] Implementar la resolución de símbolos externos entre múltiples módulos `.obj` (`raiz_mod.obj + fpu.obj`, `brun_mod.obj + fpu.obj`).
- [x] Adaptar el algoritmo de reubicación para que interprete el prefijo `R` en línea, agrupe las secciones `C` y `D` de todos los módulos de forma contigua y produzca tanto un `.obj` enlazado como una imagen `.hex` directamente compatibles con `core/dj64/cargador.py` y `core/gui/app.py`.

#### 3. Preprocesador en FLEX (`spl/preprocesador.l`)
- [x] Implementar soporte para macros de sustitución (`#define`) y directivas de inclusión anidada de archivos fuente (`#include`) con detección de inclusiones circulares.

#### 4. Analizador Léxico (Lexer) del Compilador (`spl/lexico.l`)
- [x] Definir la tabla de tokens (11 categorías léxicas), expresiones regulares de palabras reservadas de **DJL**, identificadores, constantes enteras/reales de 64 bits, tabla de símbolos y detección de 13 tipos de errores léxicos.

---

## 5. Fase 4: Tarea 27 — Traductor CacaoCore64 a DJ-64 (en FLEX)

Desarrollar un traductor automático en FLEX que convierta código escrito en el lenguaje ensamblador de CacaoCore64 al ensamblador y ejecutable nativo de DJ-64.

### Subtareas de Desarrollo

- [ ] **Mapeo de Instrucciones:** Definir la tabla de equivalencias entre las instrucciones de CacaoCore64 y las instrucciones F1–F5 de DJ-64.
- [ ] **Traducción de Registros:** Mapear los registros de origen a los registros `R0`–`R7` de DJ-64, asegurando la preservación de `R7` como `SP`.
- [ ] **Generación de Salida `.obj`:** Garantizar que el traductor emita archivos `.obj` compatibles con el nuevo formato `R` y contigüidad dinámicamente estructurada.

---

## 6. Fase 5: Tarea 29 — Librería de Estructuras de Datos en Ensamblador

**Estado: completada y probada.** Las librerías reutilizables (`vectores.asm` y `matrices.asm`) y los programas de aplicación con `#include` y `#define` están en `spl/programas/` y `core/programas/`, validados tanto en `core/pruebas_tarea29.py` como en el pipeline de `spl/compilar_y_probar.sh`.

### Subtareas de Desarrollo

- [x] **Gestión de Vectores (`vectores.asm`):**
  - Rutinas para acceso/asignación (`vec_obtener`, `vec_asignar`), inserción/eliminación (`vec_insertar`, `vec_eliminar`), búsqueda (`vec_buscar_lineal`, `vec_buscar_binaria`), ordenamiento recursivo por mezclas (*MergeSort*, `vec_mergesort`), `vec_producto_punto`, `vec_suma` y `vec_imprimir`.
- [x] **Gestión de Matrices (`matrices.asm`):**
  - Rutinas para indexación (`mat_dir`, `mat_obtener`, `mat_asignar`), recorrido por filas y columnas (`mat_recorrer_filas`, `mat_recorrer_cols`), transposición (`mat_transponer`), multiplicación (`mat_multiplicar`), suma (`mat_sumar`), producto matriz-vector (`mat_mult_vector`), `mat_identidad` y `mat_imprimir`.
- [x] **Uso Riguroso de la Pila y Preprocesamiento:**
  - Todas las subrutinas preservan el marco de pila utilizando `R7` (`SP`) y los registros `R1`–`R6` mediante `Push` y `Pop` (incluyendo los marcos recursivos y búfer temporal de mezcla en `vec_mergesort`), integrándose vía `#include` con `spl/preprocesador.l` o enlazado modular con `.global`/`.externo`.
- [x] **Validación con MergeSort y 2 Problemas Adicionales:**
  - Probados en `core/pruebas_tarea29.py` y `spl/compilar_y_probar.sh` mediante `mergesort.asm` (y `mergesort_mod.asm`), `caminos_grafo.asm` ($A^k$ en grafos dirigidos) y `produccion_matricial.asm` ($C = U \cdot W + F$ y optimización de costos).

---

## 7. Fase 6: Taller 2 — Compilador Completo (FLEX + YACC / Bison)

Construir el compilador completo que traduzca programas en lenguaje de alto nivel a código máquina ejecutable en la arquitectura DJ-64.

### Subtareas de Desarrollo

- [ ] **Analizador Sintáctico y Semántico (`parser.y` en YACC/Bison):**
  - Definir la gramática formal para declaraciones de variables, expresiones aritméticas y flotantes, asignaciones y funciones.
- [ ] **Estructuras de Control:**
  - Generar saltos condicionales e incondicionales (F4) para sentencias `if`, `else`, `while` y `for`.
- [ ] **Soporte Nativo de Punto Flotante:**
  - Integrar en la generación de código del compilador las rutinas FPU de 64 bits desarrolladas en la Tarea 17.
- [ ] **Integración con el Cargador:**
  - Producir ejecutables `.obj` o binarios que se carguen directamente en la GUI del emulador para verificar su ejecución final.

---

## 8. Matriz Resumen de Tareas y Estado del Proyecto

| Identificador | Tarea / Entregable | Módulo Afectado | Requisito Clave de Formato | Estado Actual |
| :--- | :--- | :--- | :--- | :--- |
| **T10** | Emulador & GUI Tkinter | `core/dj64/`, `core/gui/` | Carga de 4 formatos y GUI de inspección/edición. | ✅ Completada y probada |
| **T17** | FPU & Punto Flotante | `core/programas/fpu.asm`, `core/programas/raiz.asm`, `core/programas/brun.asm` | IEEE 754 de 64 bits, programas y pruebas de ejecución. | ✅ Completada y probada |
| **TAL1** | SPL en FLEX / C | `spl/preprocesador.l`, `spl/ensamblador.l`, `spl/enlazador.l`, `spl/lexico.l` | Herramientas del SPL y formato objeto vigente (`H/D/C/R/E`). | ✅ Completada y probada |
| **T27** | Traductor CacaoCore | `traductor.l` (FLEX) | Mapeo a ISA DJ-64 y formato `.obj` contiguo. | ⬜ Pendiente; no se encontró implementación en este repositorio |
| **T29** | Estructuras de Datos | `spl/programas/vectores.asm`, `spl/programas/matrices.asm`, `core/programas/` | Librerías de vectores y matrices (`#include` / `.global`), uso de `R7` como `SP` y `core/pruebas_tarea29.py`. | ✅ Completada y probada |
| **TAL2** | Compilador YACC/Bison | `parser.y`, `codegen.cpp` | Compilador de alto nivel y ejecutable DJ-64. | ⬜ Pendiente; no se encontró implementación en este repositorio |

---

*Estados revisados contra los archivos presentes en el repositorio.*
