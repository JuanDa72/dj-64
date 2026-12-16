# Diseño: probar cada etapa del SPL desde la GUI del DJ-64

Propuesta de diseño (solo investigación). No se modifica código. Objetivo: extender
la GUI Tkinter (`core/gui/app.py`) para que el usuario seleccione un archivo de
entrada, elija una etapa del SPL y reciba el artefacto que produce esa etapa, sin
editar ni programar los archivos.

---

## 1. Cómo invoca la GUI al SPL hoy

La GUI ya llama a los binarios de `spl/` por `subprocess`, introducido en el merge
reciente (commit 6363609). El patrón vive en `core/gui/app.py`:

- **Rutas de los binarios** (`core/gui/app.py:38-42`), calculadas desde la ubicación
  del propio módulo:
  - `DIRECTORIO_CORE = dirname(dirname(__file__))` → `core/`
  - `DIRECTORIO_RAIZ = dirname(DIRECTORIO_CORE)` → raíz del repo
  - `DIRECTORIO_SPL = RAIZ/spl`
  - `PREPROCESADOR_SPL = spl/preprocesador`, `COMPILADOR_SPL = spl/compilador`,
    `PROGRAMAS_SPL = spl/programas`
  - **No existen aún** constantes para `spl/ensamblador`, `spl/enlazador` ni `spl/lexico`.

- **Helper genérico de subprocess** `_ejecutar_etapa_spl(descripcion, argumentos)`
  (`core/gui/app.py:619-646`). Es el punto de reutilización clave:
  - comprueba `os.path.isfile(ejecutable)` y, si falta, lanza `ErrorDeCarga` pidiendo
    compilar con `spl/compilar_y_probar.sh`;
  - ejecuta `subprocess.run(argumentos, capture_output=True, text=True, check=False)`;
  - vuelca `stdout` y `stderr` al log de la GUI (`_agregar_log`), línea a línea;
  - si `returncode != 0`, construye un mensaje legible (prioriza `stderr`) y lanza
    `ErrorDeCarga(f"{descripcion}: ...")`.
  - **devuelve `stdout` (la salida estándar), no el artefacto en disco.**

- **Flujo DJL existente** `_compilar_djl(ruta)` (`core/gui/app.py:648-684`): replica
  el camino de `spl.sh` para un `.djl`, escribiendo intermedios en una carpeta
  temporal `tempfile.mkdtemp(prefix="dj64_djl_")`:
  1. `preprocesador ruta.djl carpeta/nombre.pp.djl`
  2. `compilador carpeta/nombre.pp.djl -o carpeta/nombre.asm`
  3. `preprocesador -I spl/programas carpeta/nombre.asm carpeta/nombre.pp.asm`
     (resuelve el `#include "djl.asm"` que trae la FPU)
  4. `_quitar_directivas_de_enlace(pp_asm)` (`core/gui/app.py:686-697`): vacía en
     Python las líneas `.global`/`.externo` (el ensamblador en Python solo ve un
     módulo). Esto replica el paso de "Union" de `spl.sh`.
  - devuelve la ruta del `.pp.asm` autocontenido, que luego se ensambla con el
    **ensamblador en Python** (`dj64.ensamblador.Ensamblador`), no con el de `spl/`.

- **Punto de entrada de carga**: `_seleccionar_archivo` (`core/gui/app.py:591-617`)
  abre `filedialog.askopenfilename` (acepta `.obj .hex .bin .asm .djl`), pide la LAD
  con `simpledialog`, y llama a `cargar_archivo(ruta, lad)` (`core/gui/app.py:698-770`).
  `cargar_archivo` compila el `.djl` con `_compilar_djl` y desde ahí lo trata como
  `.asm`.

- **Estructura de la ventana**: `_crear_interfaz` (`core/gui/app.py:155-188`) arma dos
  `ttk.Panedwindow` (superior/inferior) con cuatro `LabelFrame`: "01 CPU Y BANDERAS",
  "02 CONTROL Y DECODIFICADOR", "03 RAM Y CACHE", "04 CONSOLA Y E/S MMIO". El panel 02
  (`_crear_panel_controles`, `core/gui/app.py:244-343`) es donde viven el botón de
  carga, el combo de ejemplos y los botones de ejecución, y hay un `log_text` en el
  panel 04 (`_crear_panel_io`) que ya recibe la salida de las etapas.

**Resumen del patrón:** subprocess directo a los binarios ya compilados en `spl/`,
con rutas derivadas de `__file__`; un helper (`_ejecutar_etapa_spl`) centraliza
ejecución, logging y manejo de errores; los artefactos intermedios se escriben en una
carpeta temporal. Hoy ese flujo solo cubre preprocesador + compilador para la carga de
`.djl`; **las etapas no se exponen por separado al usuario.**

---

## 2. Interfaz de línea de comandos real de cada etapa

Verificado en las fuentes (`*.l`, `compilador.y`) y en `spl.sh` / `compilar_y_probar.sh`.

### Binarios y su `main`

| Binario | Fuente | `main` (uso real) |
|---|---|---|
| `preprocesador` | `preprocesador.l:273` | `preprocesador [-I carpeta]... entrada [salida]` — sin `salida`, escribe a **stdout** |
| `ensamblador` | `ensamblador.l:410` | `ensamblador entrada.asm salida.obj [-s]` (`-s`: tabla de símbolos a stdout) |
| `enlazador` | `enlazador.l:346` | `enlazador -o enlazado.obj [-l LAD -x imagen.hex] a.obj b.obj ...` (getopt `o:l:x:`) |
| `lexico` | `lexico.l:413` | `lexico programa.djl [tokens.txt]` — informe a **stdout**, tokens al archivo opcional |
| `compilador` | `compilador.y:590` | `compilador programa.djl [-o salida.asm] [-l listado.txt] [-d] [-t] [-p decimales]` |

Notas importantes:

- **El `compilador` es un solo binario Bison que hace léxico + sintáctico + semántico
  + generación juntos.** No hay binarios separados de "sintáctico", "semántico" ni
  "generador": esas etapas DJL se seleccionan con **banderas** del mismo `compilador`.
  `lexico.l` se compila dos veces: como `./lexico` (analizador léxico del Taller 01,
  modo stand-alone) y, con `-DCOMPILADOR`, como el front-end léxico enlazado dentro de
  `./compilador` (`compilar_y_probar.sh`, el `#ifdef COMPILADOR` en `lexico.l:410`).
- Banderas del `compilador` (`compilador.y:595-600`):
  - `-o salida.asm`: código generado (si falta, a stdout).
  - `-l listado.txt`: listado léxico + tabla de símbolos a un archivo.
  - `-d`: "prueba de escritorio" del análisis sintáctico LALR(1) a **stdout** (traza
    de pila/preanálisis/acción, termina en `aceptar`/`rechazar`).
  - `-t`: tabla de símbolos a **stdout**.
  - `-p N`: decimales con que `print` muestra floats.
  - Errores léxicos/sintácticos/semánticos salen por **stderr**; con cualquiera,
    `return 1` y no genera código.
- `preprocesador -I carpeta`: añade carpetas de búsqueda de `#include` (hasta 16); el
  flujo de `.asm` usa `-I spl/programas` para hallar `djl.asm`/`fpu.asm`.
- `ensamblador`: el nombre del módulo objeto se deriva del nombre del `.obj` de salida;
  errores por stderr, `return 1`.
- `enlazador`: con `-o` escribe el objeto enlazado; con `-l LAD -x imagen.hex` además
  produce la imagen `.hex` en memoria (esto es lo que `spl.sh` llama "Cargador"). Acepta
  varios `.obj` de entrada.

### Tabla etapa → binario → entrada → comando exacto → artefacto

Rutas abreviadas: `S=spl/`, `OUT=` carpeta temporal de salida, `N=` nombre base.

| Etapa | Binario | Entrada acepta | Comando exacto | Artefacto / dónde |
|---|---|---|---|---|
| Preprocesador (ASM) | `S/preprocesador` | `.asm` | `S/preprocesador -I S/programas ENTRADA.asm OUT/N.pp.asm` | `OUT/N.pp.asm` (ASM expandido); stderr: conteo de includes/macros |
| Preprocesador (DJL) | `S/preprocesador` | `.djl` | `S/preprocesador ENTRADA.djl OUT/N.pp.djl` | `OUT/N.pp.djl` (DJL expandido) |
| Ensamblador | `S/ensamblador` | `.asm` (idealmente `.pp.asm`) | `S/ensamblador ENTRADA.asm OUT/N.obj -s` | `OUT/N.obj` (módulo objeto H/D/C/R/E); `-s` → tabla de símbolos a stdout |
| Enlazador/Cargador | `S/enlazador` | uno o más `.obj` | `S/enlazador -o OUT/N.enlazado.obj -l LAD -x OUT/N.hex ENTRADA.obj [...]` | `OUT/N.enlazado.obj` + `OUT/N.hex` (imagen en memoria) |
| Análisis léxico | `S/lexico` | `.djl` (idealmente `.pp.djl`) | `S/lexico ENTRADA.djl OUT/N.tok` | stdout: informe (tokens, tabla de símbolos, tabla de constantes, resumen); `OUT/N.tok`: tokens |
| Análisis sintáctico | `S/compilador` | `.djl` (idealmente `.pp.djl`) | `S/compilador -d ENTRADA.djl -o OUT/N.asm` | stdout: prueba de escritorio LALR(1) (traza + `aceptar`/`rechazar`) |
| Análisis semántico | `S/compilador` | `.djl` | `S/compilador -t ENTRADA.djl -o OUT/N.asm` | stdout: tabla de símbolos; stderr: errores semánticos; `return!=0` si hay errores |
| Generación de código | `S/compilador` | `.djl` | `S/compilador ENTRADA.djl -o OUT/N.asm -l OUT/N.lst -p 6` | `OUT/N.asm` (ensamblador DJ-64) + `OUT/N.lst` (listado) |

> El léxico/sintáctico/semántico/generación de DJL dan resultados más limpios sobre la
> entrada **ya preprocesada** (`.pp.djl`). `spl.sh` siempre preprocesa el `.djl` antes
> de pasarlo al `compilador`. En la GUI conviene que cada etapa DJL preprocese primero
> (igual que `_compilar_djl`) salvo que el usuario seleccione directamente un `.pp.djl`.

---

## 3. Qué entrada acepta cada etapa (reglas para la GUI)

| Tipo de archivo seleccionado | Etapas ofrecibles |
|---|---|
| `.djl` | Preprocesador (DJL), Análisis léxico, Análisis sintáctico, Análisis semántico, Generación de código |
| `.pp.djl` (ya preprocesado) | Análisis léxico, Análisis sintáctico, Análisis semántico, Generación de código (y Preprocesador, idempotente) |
| `.asm` | Preprocesador (ASM), Ensamblador |
| `.pp.asm` | Ensamblador |
| `.obj` | Enlazador/Cargador |

Regla de validación en la GUI: **la lista de etapas disponibles se filtra según la
extensión del archivo seleccionado.** Un `.asm` nunca ofrece etapas DJL; un `.djl`
nunca ofrece ensamblador/enlazador directamente (primero habría que compilarlo, que es
el flujo de carga ya existente). El enlazador es la única etapa que puede tomar varios
`.obj`.

---

## 4. Opciones de integración en la GUI

### Opción A — Panel/pestaña "SPL / Etapas" dentro de la ventana principal
Añadir un quinto área (o convertir el `Panedwindow` en un `ttk.Notebook` con una
pestaña "Emulador" y otra "SPL / Etapas"). La pestaña SPL tendría: selector de archivo,
combo de etapa (filtrado por extensión), campos opcionales (LAD para el enlazador,
decimales para generación), botón "Ejecutar etapa", y un visor `Text` para el artefacto
+ botón "Guardar como...".
- Encaje: reutiliza `_ejecutar_etapa_spl`, `tempfile`, las constantes de ruta y el
  estilo ya definido en `_configurar_estilos`. El visor es un `Text` como `log_text`.
- Pros: todo en una ventana; el usuario ve emulador y etapas sin cambiar de contexto;
  puede encadenar "generar código → cargar el `.asm` resultante" en el emulador.
- Contras: la ventana ya tiene cuatro paneles densos; meter un quinto aprieta el
  layout. Un `Notebook` reorganiza la jerarquía actual de paneles (cambio mayor en
  `_crear_interfaz`).

### Opción B — Diálogo aparte "Probar etapas del SPL" (`Toplevel`)
Un botón nuevo en el panel 02 ("Probar etapa SPL...") abre un `tk.Toplevel` modal con
los mismos controles (selector + combo de etapa + opciones + "Ejecutar" + visor +
"Guardar"). La ventana principal no cambia su layout.
- Encaje: reutiliza `_ejecutar_etapa_spl` y las rutas; el `Toplevel` es autocontenido
  y no toca `_crear_interfaz`. Mínimo acoplamiento con el resto de la GUI.
- Pros: cambio localizado y de bajo riesgo; no desordena los cuatro paneles; fácil de
  mantener y de quitar; buen aislamiento de errores de etapa.
- Contras: ventana extra; el resultado no está "a la vista" junto al emulador (aunque
  puede ofrecer "Cargar este artefacto en el emulador").

### Opción C — Extender el diálogo de carga existente
Reusar `_seleccionar_archivo` añadiendo, tras elegir archivo, un combo de "¿qué etapa?"
que por defecto sea "Cargar y ejecutar" (comportamiento actual) y opcionalmente "Solo
preprocesar", "Solo tokenizar", etc., mostrando el artefacto.
- Pros: reaprovecha el flujo de selección ya conocido por el usuario.
- Contras: mezcla dos intenciones distintas (ejecutar vs. inspeccionar una etapa) en un
  mismo diálogo; `simpledialog`/`filedialog` no dan espacio para un visor de artefacto;
  difícil mostrar salidas largas. La peor en claridad.

### Recomendación: **Opción B (diálogo `Toplevel` dedicado)**
Razón: es la de menor riesgo y menor acoplamiento con el layout actual (no reescribe
`_crear_interfaz` ni mete un quinto panel en una ventana ya densa), mientras reutiliza
tal cual el helper `_ejecutar_etapa_spl`, las constantes de ruta y `tempfile`. Aísla
bien los errores de cada etapa en su propio visor y puede ofrecer un botón "Cargar en
el emulador" para el `.asm`/`.obj`/`.hex` resultante, cubriendo el caso de encadenar
con la ejecución sin comprometerse a la reorganización en `Notebook` de la Opción A.
Si más adelante se quiere permanencia visual, el mismo contenido del `Toplevel` se
puede trasplantar a una pestaña (Opción A) sin rehacer la lógica.

---

## 5. Contrato técnico de la opción recomendada (B)

### Constantes nuevas (junto a `core/gui/app.py:38-42`)
```
ENSAMBLADOR_SPL = os.path.join(DIRECTORIO_SPL, "ensamblador")
ENLAZADOR_SPL   = os.path.join(DIRECTORIO_SPL, "enlazador")
LEXICO_SPL      = os.path.join(DIRECTORIO_SPL, "lexico")
```
(`PREPROCESADOR_SPL`, `COMPILADOR_SPL`, `PROGRAMAS_SPL` ya existen.)

### Tabla de etapas (estructura de datos)
Un diccionario que describa cada etapa de forma declarativa, para un **método genérico
parametrizado** en vez de un método por etapa. Por cada etapa:
`clave`, `etiqueta` visible, `extensiones` de entrada aceptadas, `binario`, función que
construye los `argumentos` dados (ruta_entrada, carpeta_tmp, opciones), y de dónde leer
el artefacto (`stdout` o un archivo de salida). Ejemplo de campos:
- Preprocesador (ASM): binario `PREPROCESADOR_SPL`, args `[-I, PROGRAMAS_SPL, in, out.pp.asm]`, artefacto = archivo `out.pp.asm`.
- Léxico: binario `LEXICO_SPL`, args `[in.pp.djl, out.tok]`, artefacto = stdout (informe) + archivo `out.tok`.
- Sintáctico: binario `COMPILADOR_SPL`, args `[-d, in.pp.djl, -o, out.asm]`, artefacto = stdout.
- Semántico: binario `COMPILADOR_SPL`, args `[-t, in.pp.djl, -o, out.asm]`, artefacto = stdout.
- Generación: binario `COMPILADOR_SPL`, args `[in.pp.djl, -o, out.asm, -l, out.lst, -p, DEC]`, artefacto = archivo `out.asm` (+ `out.lst`).
- Ensamblador: binario `ENSAMBLADOR_SPL`, args `[in.asm, out.obj, -s]`, artefacto = archivo `out.obj` (+ tabla por stdout).
- Enlazador: binario `ENLAZADOR_SPL`, args `[-o, out.enlazado.obj, -l, LAD, -x, out.hex, in.obj]`, artefacto = `out.hex`.

### Widgets a añadir (en el `Toplevel`)
- Botón "Probar etapa SPL..." en el panel de controles (`_crear_panel_controles`),
  junto a "Fijar PC / CP".
- En el `Toplevel`: un `ttk.Entry` + botón "Examinar" (o `filedialog`) para el archivo;
  un `ttk.Combobox` de etapas en estado `readonly`; `Entry`s opcionales para LAD
  (enlazador, por defecto `1000`) y decimales (generación, por defecto `6`); botón
  "Ejecutar etapa" (`Accent.TButton`); un `Text` con scroll para el visor del artefacto
  (como `log_text`); botón "Guardar como..." (`filedialog.asksaveasfilename`); opcional
  "Cargar en el emulador" para artefactos `.asm`/`.obj`/`.hex`.
- Al elegir archivo, recalcular los valores del combo filtrando por extensión (sección
  3). Si no hay etapas válidas, deshabilitar "Ejecutar".

### Método genérico por etapa (pseudocódigo)
```
def _ejecutar_etapa_seleccionada():
    etapa = ETAPAS[combo.get()]
    ruta  = entry_archivo.get()
    validar extensión ∈ etapa.extensiones  (si no, messagebox.showerror)
    carpeta = tempfile.mkdtemp(prefix="dj64_spl_")
    # etapas DJL (no-preprocesador) sobre un .djl crudo: preprocesar antes a .pp.djl
    entrada = _preprocesar_si_hace_falta(ruta, carpeta, etapa)
    args = etapa.construir_args(entrada, carpeta, opciones_ui)
    try:
        stdout = self._ejecutar_etapa_spl(etapa.etiqueta, args)
    except ErrorDeCarga as e:
        mostrar e en el visor + messagebox.showerror; return
    artefacto = stdout if etapa.artefacto=="stdout" else leer(archivo_salida)
    visor.insert(artefacto)
    guardar_como.enable(); recordar ruta del artefacto en disco
```

### Dónde escribir salidas temporales
Igual que `_compilar_djl`: `tempfile.mkdtemp(prefix="dj64_spl_")`. Los artefactos de
archivo (`.pp.asm`, `.obj`, `.hex`, `.asm`, `.lst`, `.tok`) quedan ahí; "Guardar
como..." los copia a donde el usuario elija. No escribir dentro de `spl/salidas/` para
no mezclarse con los resultados de `compilar_y_probar.sh`.

### Manejo de errores por etapa
`_ejecutar_etapa_spl` ya hace lo correcto: vuelca stdout+stderr al log y lanza
`ErrorDeCarga` con el detalle si `returncode != 0`. Para este diálogo:
- Capturar `ErrorDeCarga` y mostrar el mensaje **en el visor del Toplevel** además del
  log, para que los errores léxicos/sintácticos/semánticos (que salen por stderr) sean
  visibles en el contexto de la etapa.
- Léxico (`return 1` si hay errores léxicos) y compilador (`return 1` con conteo de
  errores por stderr) seguirán disparando ese camino de error; mostrar el stderr tal
  cual es lo deseable porque trae las líneas de error.
- Caso especial: con `-d`/`-t` el `compilador` puede imprimir a stdout **y** devolver
  `!=0` si el programa tiene errores; conviene mostrar siempre el stdout aunque el
  returncode sea distinto de cero (adaptar la lectura, ya que hoy el helper prioriza
  stderr en el mensaje de error pero igual registra stdout en el log).

### Validación "esta etapa solo acepta este tipo de archivo"
Doble barrera: (1) el combo solo ofrece etapas compatibles con la extensión del archivo
elegido (sección 3); (2) antes de ejecutar, revalidar `os.path.splitext(ruta)[1]`
contra `etapa.extensiones` y abortar con `messagebox.showerror` si no coincide (defensa
ante edición manual del `Entry`).

---

## 6. Riesgos y dependencias

- **Requiere los binarios compilados.** `preprocesador`, `ensamblador`, `enlazador`,
  `lexico` y `compilador` se generan con `flex`/`bison`/`gcc` vía
  `spl/compilar_y_probar.sh` (o se compilan solos dentro de `spl.sh`). La GUI **no los
  compila**: `_ejecutar_etapa_spl` solo verifica `os.path.isfile` y, si faltan, pide
  correr `spl/compilar_y_probar.sh`. El nuevo diálogo debe dar el mismo mensaje claro
  por binario ausente (hoy el chequeo asume "compilador de DJL"; conviene un mensaje
  que nombre el binario que falta). No hay garantía de que `flex`/`bison`/`gcc` estén
  instalados en la máquina del usuario.
- **Binarios potencialmente desactualizados.** `spl.sh` recompila si el `.l`/`.y` es más
  nuevo que el binario; la GUI no. Un binario viejo en `spl/` daría resultados que no
  coinciden con las fuentes. Riesgo a documentar (o, a futuro, ofrecer un botón
  "Recompilar SPL" que invoque `compilar_y_probar.sh`).
- **Acoplamiento con las rutas de carpeta / reorganización en curso.** Las rutas están
  cableadas con `DIRECTORIO_SPL = RAIZ/spl` y los nombres de binario (`core/gui/app.py:38-42`).
  Hay otra propuesta de reorganización de carpetas en curso: **si `spl/` se mueve o se
  renombra, o si los binarios cambian de nombre/ubicación, estas constantes y las nuevas
  (`ENSAMBLADOR_SPL`, `ENLAZADOR_SPL`, `LEXICO_SPL`) se rompen.** Señalar este diseño
  como **dependiente de la ubicación de `spl/`**; conviene centralizar las rutas de los
  binarios en un único lugar (ya casi lo están) para que la reorganización toque un solo
  bloque. Coordinar el orden: si la reorganización va primero, construir estas
  constantes sobre la estructura nueva.
- **Diferencia con el ensamblador en Python.** La GUI ensambla `.asm` con
  `dj64.ensamblador.Ensamblador` (Python), no con `spl/ensamblador` (C). Si el diálogo
  expone la etapa "Ensamblador" con `spl/ensamblador`, el `.obj` resultante puede diferir
  del que produce el emulador. Es intencional para "probar la etapa del SPL", pero hay
  que dejar claro en la UI que es el ensamblador de `spl/` (C), no el del emulador.
- **`.global`/`.externo`.** El `.obj` producido por `spl/ensamblador` sobre un `.pp.asm`
  que aún tenga `.global`/`.externo` conservará `;G`/`;X`. Para "Ensamblador" aislado
  está bien (es lo que hace `compilar_y_probar.sh` paso 2); solo el flujo de carga
  completo los quita (`_quitar_directivas_de_enlace`). No mezclar ambos comportamientos.

---

## Resumen ejecutivo

- **Cómo invoca la GUI al SPL hoy:** `subprocess.run` directo a `spl/preprocesador` y
  `spl/compilador` mediante el helper `_ejecutar_etapa_spl` (`core/gui/app.py:619`),
  con rutas derivadas de `__file__` (`core/gui/app.py:38-42`) e intermedios en una
  carpeta `tempfile`. Solo se usa en `_compilar_djl` (`core/gui/app.py:648`) para cargar
  `.djl`; las etapas no se exponen por separado, y aún no hay constantes para
  `ensamblador`/`enlazador`/`lexico`.
- **Tabla etapa→comando→artefacto (resumida):**
  - Preprocesador: `preprocesador [-I spl/programas] in out.pp` → `.pp.asm`/`.pp.djl`.
  - Ensamblador: `ensamblador in.asm out.obj -s` → `.obj` (+ tabla a stdout).
  - Enlazador/Cargador: `enlazador -o out.obj -l LAD -x out.hex in.obj...` → `.obj` + `.hex`.
  - Léxico: `lexico in.djl out.tok` → informe de tokens/símbolos a stdout + `.tok`.
  - Sintáctico: `compilador -d in.djl -o out.asm` → prueba de escritorio LALR(1) a stdout.
  - Semántico: `compilador -t in.djl -o out.asm` → tabla de símbolos a stdout (errores a stderr).
  - Generación: `compilador in.djl -o out.asm -l out.lst -p 6` → `.asm` + `.lst`.
  - (Léxico/sintáctico/semántico/generación son **el mismo binario `compilador`** con
    banderas distintas, no binarios separados.)
- **Opción recomendada:** B — un diálogo `Toplevel` "Probar etapas del SPL", con selector
  de archivo + combo de etapa filtrado por extensión + opciones (LAD, decimales) + visor
  del artefacto + "Guardar como..." + opcional "Cargar en el emulador". Razón: menor
  riesgo y menor acoplamiento con el layout actual, reutiliza directamente
  `_ejecutar_etapa_spl` y `tempfile`, aísla errores por etapa, y es trivial de trasplantar
  a una pestaña si luego se quiere permanencia visual. Un método genérico parametrizado
  por una tabla de etapas evita duplicar un método por etapa.
