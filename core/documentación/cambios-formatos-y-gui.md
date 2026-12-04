# Documentación Técnica: Nuevo Formato `.obj` / `.hex`, FPU IEEE 754 e Interfaz Gráfica

Este documento describe de forma completa todos los cambios introducidos respecto a la versión base **`dj-64-main`**, de manera que cualquier integrante del equipo o evaluador externo comprenda **qué cambió, por qué se hizo y cómo funciona internamente**, así como el alcance exacto de la interfaz gráfica frente al emulador por consola.

---

## 1. Rediseño de los Formatos `.obj` y `.hex` (Memoria Contigua y Carga en Una Pasada)

### 1.1. ¿Qué problema tenía el formato anterior (`dj-64-main`)?

En `dj-64-main`, el ensamblador y el cargador tenían tres limitaciones importantes:

1. **Hueco fijo de memoria (`0x1000`):** Al generar un `.obj` o ensamblar un `.hex`, el código empezaba en la dirección relativa `0x0000` (o absoluta `0x1000`), pero la sección `.datos` se forzaba por defecto a empezar en el desplazamiento fijo `0x1000` (o `0x2000` en `.hex`). Si un programa tenía apenas 14 instrucciones (como `fibonacci.asm`), quedaban **4082 palabras vacías** entre el código y los datos; y si un programa grande (por ejemplo con librerías como `fpu.asm`) superaba 4096 palabras de código, lanzaba error de colisión.
2. **Doble escritura en RAM durante la carga (`T` + `M` al final):** El archivo `.obj` usaba registros `T dir palabra` y al final listaba registros `M dir`. Eso obligaba al `Cargador` a escribir primero la palabra cruda en la RAM y, más tarde, volver a leer la RAM, sumarle `LAD` a los 32 bits bajos y reescribirla.
3. **Pérdida de distinción entre Código y Datos:** Tanto las instrucciones como las variables de `.datos` se escribían indistintamente como registros `T` (en `.obj`) o pares planos `DIRECCION PALABRA` (en `.hex`), por lo que una interfaz visual o depurador no podía distinguir con certeza si una celda de memoria contenía una instrucción ejecutable o una constante de datos.

---

### 1.2. Especificación del Nuevo Formato de Módulo Objeto (`.obj`)

Implementado en [`dj64/ensamblador.py`](../dj64/ensamblador.py) (`Ensamblador.generar_objeto`) y leído por [`dj64/cargador.py`](../dj64/cargador.py) (`Cargador.cargar_objeto_texto`).

#### Estructura línea por línea:

```text
H <nombre> <num_codigo> <num_datos>
D
[R] <dir_rel_hex_8> <palabra_hex_16>
...
C
[R] <dir_rel_hex_8> <palabra_hex_16>
...
E <entrada_rel_hex_8>
```

| Elemento | Sintaxis | Significado |
| :--- | :--- | :--- |
| **Encabezado `H`** | `H nombre num_codigo num_datos` | Declara el nombre del módulo, cuántas palabras exactas hay en la sección de código (`num_codigo`, decimal) y cuántas en la sección de datos (`num_datos`, decimal). |
| **Marcador `D`** | `D` | Abre la **sección de datos**. Sus direcciones relativas son **contiguas al código**: empiezan en `num_codigo` y terminan en `num_codigo + num_datos - 1`. |
| **Palabra fija** | `  0000000E 000000000000000A` | Palabra que **no requiere reubicación** (constante numérica, texto o instrucción sin dirección de etiqueta, ej. `F1`, `F3`, `F5` o `F2`/`F4` hacia dirección absoluta `.equ`). Se copia en `RAM[LAD + dir_rel]` sin alterar sus bits. *(Los dos espacios iniciales son solo alineación visual; el parser separa por espacios en blanco).* |
| **Palabra reubicable (`R`)** | `R 00000000 200000000000000E` | Palabra cuyos **32 bits menos significativos** contienen una dirección relativa del módulo (instrucción `F2`/`F4` que referencia una etiqueta, o puntero simbólico en `.datos`). Al cargarla en `LAD`, el cargador suma `LAD` en una sola operación antes de escribir en RAM: `(palabra & ~0xFFFFFFFF) \| ((palabra + LAD) & 0xFFFFFFFF)`. |
| **Marcador `C`** | `C` | Abre la **sección de código** (instrucciones en direcciones relativas `0` a `num_codigo - 1`). |
| **Fin `E`** | `E 00000000` | Fin del módulo y punto de entrada relativo en hexadecimal. El cargador fija `PC = (LAD + entrada) & 0xFFFFFFFF`. |
| **Comentarios** | `; texto` | Cualquier texto después de `;` y las líneas en blanco se ignoran. |

> **Nota importante de nomenclatura frente al Taller 01 (C/Flex):**
> En este núcleo de Python, el prefijo **`R`** dentro de un `.obj` significa **palabra Reubicable localmente** (reemplazando a los antiguos registros `T` + `M` separados). No debe confundirse con el registro `R simbolo dir` de *referencia externa* del enlazador en C del Taller 01: el ensamblador en Python une librerías mediante `.incluir "fpu.asm"` en un solo módulo autocontenido.

#### Comparación real con `fibonacci.obj` (14 palabras de código, 2 de datos):

| Antes (`dj-64-main` — datos fijos en `0x1000`, registros `T`/`M`) | Ahora (datos contiguos en `0x000E`, secciones `D`/`C` y prefijo `R`) |
| :--- | :--- |
| <pre>H fibonacci 16<br>T 00000000 2000000000001000<br>T 00000001 4000000100000000<br>...<br>T 0000000C 2800000100001001<br>T 0000000D 0000000000000000<br>T 00001000 000000000000000A<br>T 00001001 0000000000000000<br>M 00000000<br>M 00000005<br>M 0000000B<br>M 0000000C<br>E 00000000</pre> | <pre>H fibonacci 14 2<br>D<br>  0000000E 000000000000000A<br>  0000000F 0000000000000000<br>C<br>R 00000000 200000000000000E<br>  00000001 4000000100000000<br>...<br>R 0000000C 280000010000000F<br>  0000000D 0000000000000000<br>E 00000000</pre> |

#### Validaciones estrictas del nuevo `Cargador.cargar_objeto_texto`:
* Rechaza archivos sin encabezado `H`, sin registro final `E`, o con tamaños negativos.
* Verifica por separado que la cantidad real de palabras leídas bajo `C` coincida con `num_codigo` y las leídas bajo `D` coincidan con `num_datos`.
* Rechaza cualquier palabra que aparezca antes de `H` o fuera de una sección válida (`D` o `C`).

---

### 1.3. Especificación del Nuevo Formato Hexadecimal Absoluto (`.hex`)

Implementado en [`dj64/ensamblador.py`](../dj64/ensamblador.py) (`Ensamblador.ensamblar` y `Ensamblado.lineas_hex`) y leído por `Cargador.cargar_hex`.

1. **Datos contiguos por omisión:** `Ensamblador.ensamblar(base_codigo=0x1000, base_datos=None)` calcula automáticamente `base_datos = base_codigo + len(palabras_codigo)` cuando `base_datos` es `None` (conservando compatibilidad si alguien pasa `base_datos=0x2000` explícitamente).
2. **Marcadores de sección `D` y `C`:** `lineas_hex()` antepone una línea `D` antes de las palabras de datos y una línea `C` antes de las palabras de código:
   ```text
   ; fibonacci: codigo desde 0x1000, datos contiguos desde 0x0000100E
   D
   0000100E  000000000000000A
   0000100F  0000000000000000
   C
   00001000  200000000000100E
   ...
   ```
3. **Retrocompatibilidad en `Cargador.cargar_hex`:** El cargador ignora limpiamente las líneas `D` y `C` al escribir en RAM, por lo que sigue aceptando tanto `.hex` nuevos como `.hex` antiguos, mientras que la GUI usa `D` y `C` para clasificar cada dirección como `DATOS` o `CODIGO`.

---

## 2. Integración de Punto Flotante IEEE 754 (Tarea 17)

Se incorporaron al proyecto la biblioteca de punto flotante de doble precisión (64 bits) y sus aplicaciones y pruebas:

* **[`programas/fpu.asm`](../programas/fpu.asm)**: Emulador por software de punto flotante IEEE 754 (`fpu_sumar`, `fpu_restar`, `fpu_mult`, `fpu_div`, `fpu_desde_entero`, `fpu_a_entero`, `fpu_comparar`, `fpu_neg`, `fpu_abs`, `fpu_imprimir` y rutinas de texto/enteros), con redondeo al par más cercano y modo *flush-to-zero* para subnormales.
* **[`programas/raiz.asm`](../programas/raiz.asm)** y **[`programas/brun.asm`](../programas/brun.asm)** (más sus precompilados `.obj` y `.hex` generados por [`compilar_ejemplos.py`](../compilar_ejemplos.py)): Cálculo de raíz cuadrada por el método de Herón y estimación de la constante de Brun (primos gemelos).
* **[`correr_tarea17.py`](../correr_tarea17.py)**, **[`pruebas_fpu.py`](../pruebas_fpu.py)** y **[`pruebas_tarea17.py`](../pruebas_tarea17.py)**: Ejecutor directo y suites de verificación bit a bit contra la FPU real de Python.

---

## 3. Arquitectura y Funcionamiento de la Interfaz Gráfica (`core/gui/`)

La GUI permite operar, depurar e inspeccionar visualmente el computador DJ-64 sin depender del menú numérico por consola, manteniendo **separación limpia entre el modelo (`dj64/`) y la vista (`gui/`)**.

### 3.1. Cambios mínimos hechos al núcleo (`dj64/memoria.py`) para soportar la GUI
Para no acoplar `dj64` con `tkinter`, solo se añadieron dos métodos de consulta sin efectos secundarios en `dj64/memoria.py`:
* `RAM.celdas()`: devuelve `sorted(self._celdas.items())` con las direcciones de RAM ocupadas.
* `Cache.lineas_activas()`: devuelve `(indice, etiqueta, base, palabras)` de cada línea válida residente en caché.

### 3.2. Responsabilidad de cada módulo en `core/gui/`

| Archivo | Rol en la arquitectura |
| :--- | :--- |
| [`gui/tema.py`](../gui/tema.py) | Define la paleta oscura tipo IDE (`FONDO`, `PANEL`, `VERDE`, `AZUL`, `AMARILLO`) y la constante `BASE_CODIGO = 0x1000`. |
| [`gui/plataforma.py`](../gui/plataforma.py) | Activa la conciencia de DPI por monitor en Windows (`SetProcessDpiAwareness(1)`) para evitar texto borroso y gestiona el maximizado automático multiplataforma (`zoomed` / `-zoomed` / geometría completa + atajos `Win+Arriba` y `F11`). |
| [`gui/memoria.py`](../gui/memoria.py) | Define `MemoriaObservada(Memoria)`, que intercepta `leer_palabra` y `escribir_palabra` del bus de la CPU para exponer en vivo los registros **`MAR`** (*Memory Address Register*) y **`MDR`** (*Memory Data Register*). |
| [`gui/cargador_archivos.py`](../gui/cargador_archivos.py) | Funciones `leer_secciones_objeto` y `leer_secciones_hex` que recorren los marcadores `D` y `C` del archivo cargado para identificar qué celdas son `CODIGO` y cuáles `DATOS`. |
| [`gui/formato.py`](../gui/formato.py) | `formatear_instruccion(palabra)` desensambla en tiempo real el registro `IR` (ej. `Cargar R0, 0x0000100E`), y `clasificar_direccion(...)` etiqueta cada celda de RAM como `MMIO`, `CODIGO`, `DATOS`, `PILA` (`SP <= dir < 0xF000`) o `RAM`. |
| [`gui/app.py`](../gui/app.py) | Clase `InterfazEmuladorDJ64`: construye los 4 paneles redimensionables (`ttk.Panedwindow`), gestiona la carga de los 4 formatos (`.obj`, `.hex`, `.bin`, `.asm`), los diálogos de edición de `PC`/RAM/MMIO y el bucle de ejecución no bloqueante (`root.after`). |

### 3.3. Los 4 Paneles y Todos sus Controles Interactivos

1. **`01 CPU Y BANDERAS ALU` (arriba izquierda):**
   * Indicadores luminosos de las banderas **`Z`**, **`N`** y **`P`** (se iluminan en verde cuando están activas en `1`).
   * Registros especiales de control y bus: **`PC / CP`** (admite **doble clic** directo para cambiar la dirección del `PC`), **`IR / RI`**, **`SP / PE (R7)`**, **`MAR`** y **`MDR`**.
   * Tabla completa del banco **`R0`–`R7`** en hexadecimal de 64 bits con barra de desplazamiento.
2. **`02 CONTROL Y DECODIFICADOR` (arriba derecha):**
   * Botón **`Cargar (.obj / .hex / .bin / .asm)`**:
     * Pide la dirección base de carga **`LAD`** en hexadecimal (por omisión `0x00000000`, ej. `0x00001000` o `0x00005000`).
     * Soporta directamente **4 formatos**: módulos reubicables **`.obj`**, listados **`.hex`** (`LAD` se suma como desplazamiento a las direcciones del archivo), binarios crudos de 64 bits big-endian **`.bin`**, y código fuente en ensamblador **`.asm`** (lo ensambla en memoria al vuelo con `Ensamblador.generar_objeto` y lo reubica en `LAD`).
     * La carga es **transaccional**: si un `.asm` tiene errores de sintaxis o un archivo está corrupto, muestra el error y conserva intacto el programa anterior.
   * Botón **`Fijar PC / CP`**: permite saltar manualmente a cualquier dirección hexadecimal y reactivar la CPU si estaba detenida.
   * Selector desplegable **`EJEMPLO`** + botón **`Cargar ejemplo`**: carga y ensambla con un clic en `0x1000` cualquiera de los 5 programas integrados (*Factorial*, *Fibonacci*, *Búsqueda binaria*, *Raíz cuadrada IEEE 754* y *Constante de Brun IEEE 754*).
   * Botones **`STEP > Paso`**, **`RUN >> Ejecutar`**, **`PAUSE ||`** y **`RESET`** (reinicia registros, `PC`, `MAR`/`MDR` y vacía caché conservando la RAM).
   * Control deslizante **`VELOCIDAD`** (`10 ms` a `1000 ms` por ciclo).
   * Recuadro del **Decodificador `IR / RI`** junto al contador de **`Ciclos`**.
3. **`03 RAM Y CACHE` (abajo izquierda):**
   * Resumen en vivo de palabras activas en RAM y métricas de caché (`Hits`, `Misses` y `Hit rate %`).
   * Botones **`Modificar palabra`** (escribe una palabra hexadecimal de 64 bits directamente en cualquier dirección de RAM manteniendo coherencia con la caché) y **`Modificar bit`** (cambia un único bit `0..63` en cualquier dirección de RAM).
   * Tabla de **RAM** con resaltado automático y seguimiento (`auto-scroll`) sobre la instrucción apuntada por el **`PC`**.
   * Tabla de **Líneas activas de caché** (`IDX`, `TAG`, `BASE` y las 4 `PALABRAS` del bloque).
4. **`04 CONSOLA Y E/S MMIO` (abajo derecha):**
   * Barra de estado MMIO en vivo: cola de `Teclado`, puntero y lecturas/escrituras de `Disco`, y colas `RX`/`TX` de `Red`.
   * **Pantalla MMIO (`0xFFFF0010`–`0xFFFF0011`)**: muestra el texto y números emitidos por el programa.
   * Botón **`Simular tecla`**: pre-encola caracteres en `TECLADO_DATO` (`0xFFFF0000`) antes o durante la ejecución (además del diálogo automático cuando un programa lee el teclado vacío).
   * Botón **`Enviar palabra por red`**: escribe palabras en el registro MMIO `RED_ENVIAR` (`0xFFFF0030`) pasando por el bus de memoria (`MAR`/`MDR`).
   * **Log de ejecución**: bitácora detallada con desplazamiento vertical y horizontal de cada instrucción ejecutada, eventos de E/S o edición de memoria, y un **resumen final de estado** al ejecutar `Parar` (`R0` en hexadecimal y decimal con signo, `PC`, `SP`, banderas `Z/N/P` y total de `Ciclos`).

---

## 4. Correcciones Aplicadas al Recorte Visual de la Interfaz

Con la incorporación de los nuevos controles (`Fijar PC`, selector de ejemplos, `Modificar palabra/bit` y botones MMIO), la altura solicitada superaba los `879 px` a `100%` DPI y `1124 px` a `150%` DPI, lo que ocultaba el decodificador `IR / RI`, el contador `Ciclos` y aplastaba las vistas de `Caché` y `Log` en pantallas de `1366x768`. Se aplicaron las siguientes correcciones en [`gui/app.py`](../gui/app.py) y [`gui/plataforma.py`](../gui/plataforma.py):

1. **Disposición compacta en rejilla (`grid`) con pesos elásticos:** En el panel `02` se agruparon en filas horizontales `Cargar` + `Fijar PC`, `EJEMPLO` + `Combo` + `Cargar ejemplo`, `VELOCIDAD` + slider + etiqueta `ms`, y el encabezado `INSTRUCCION EN IR / RI` junto a `Ciclos: N`. Los paneles `03` y `04` usan `rowconfigure(..., weight=...)` para repartir proporcionalmente el alto disponible entre RAM/Caché y Pantalla/Log sin recortar ningún botón.
2. **Orden de maximizado y recálculo de divisores (`sashes`):** La ventana se maximiza después de construir los widgets y recalcula la posición de los divisores en `after_idle` y en el primer `<Configure>` real de `self.paneles` según la altura requerida de cada mitad.
3. **Escalado DPI real en tablas `Treeview`:** `rowheight` ahora se calcula dinámicamente con `max(20, fuente_tabla.metrics("linespace") + 6)` para que las filas de registros, RAM y caché nunca se corten a `125%` o `150%` de escala en Windows.
4. **Barras de desplazamiento completas:** Se añadieron scrollbar vertical en el banco `R0–R7` y scrollbar horizontal en el `Log de ejecución`, además de ajuste dinámico de `wraplength` en `IR / RI`.

---

## 5. Comparativa Honesta de Alcance: Interfaz Gráfica (`run_gui.py`) vs Consola (`emulador.py`)

| Funcionalidad | En Consola (`emulador.py`) | En Interfaz Gráfica (`run_gui.py`) | Estado / Detalle |
| :--- | :---: | :---: | :--- |
| Cargar `.obj`, `.hex`, `.bin` y ensamblar `.asm` con `LAD` | Sí (op. 1–5) | **Sí** | Soporta los 4 formatos directamente desde el botón de carga. |
| Selector rápido de programas de ejemplo | Sí (op. 13, Tarea 9) | **Sí (Tareas 9 y 17)** | La GUI incluye los 3 de Tarea 9 más `raiz.asm` y `brun.asm` (FPU). |
| Exportar/guardar un `.asm` a archivo `.obj` en disco | Sí (opción 2) | **No (ensambla en RAM)** | En la GUI cargar un `.asm` lo ensambla y carga directo en memoria; para guardar el archivo `.obj` en disco se usa `compilar_ejemplos.py` o la opción 2 de consola. |
| Modificar una palabra o un bit individual de la RAM | Sí (op. 6 y 7) | **Sí** | Botones `Modificar palabra` y `Modificar bit` en el panel `03`. |
| Fijar manualmente el `PC / CP` | Sí (opción 10) | **Sí** | Botón `Fijar PC / CP` o doble clic sobre la celda `PC / CP` en el panel `01`. |
| Ejecutar paso a paso, continuo (con velocidad), pausar y reiniciar | Sí (op. 11, 12, 17) | **Sí** | Slider de velocidad de `10 ms` a `1000 ms` por instrucción. |
| Inspeccionar registros, banderas `Z/N/P`, `MAR`/`MDR`, RAM y Caché | Sí (op. 8, 9, 14) | **Sí** | `MAR`, `MDR` y etiquetas `CODIGO`/`DATOS`/`PILA`/`MMIO` visibles en todo momento. |
| Pantalla MMIO y Teclado MMIO (bajo demanda y pre-encolado) | Sí (opción 15) | **Sí** | Diálogo automático al leer + botón `Simular tecla` para encolar datos. |
| Red MMIO (`TX` vs `RX`) y Disco MMIO | Sí (opción 15) | **Parcial** | El botón `Enviar palabra por red` escribe en `RED_ENVIAR` (`TX`), y la barra superior muestra contadores de `Disco` y `Red RX/TX`. Inyectar paquetes entrantes en la cola `RX` (`red.inyectar`) o volcar el diccionario interno de sectores del disco sigue haciéndose desde la opción 15 de `emulador.py`. |
| Disparar una interrupción externa manual (`generar_interrupcion`) | Sí (opción 16) | **No implementado** | Disponible únicamente en la opción 16 de `emulador.py`. |
