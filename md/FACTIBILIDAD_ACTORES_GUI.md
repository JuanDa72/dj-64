# Factibilidad: ejecutar los escenarios de actores desde la GUI

Análisis y diseño. **No se implementó nada.** Único archivo escrito: este reporte.

Alcance: integrar en la interfaz gráfica (`core/gui/app.py`, Tkinter) la ejecución
de los 3 escenarios oficiales de comunicación entre actores
(`celda.djl`, `semaforo.djl`, `celda_movil.djl` en `pruebas/actores/`) para
probarlos de forma visual, sin teclear comandos. Se acepta correr **dos ventanas**
de la GUI a la vez (una por máquina).

Todo lo que sigue se verificó leyendo el código real (ramo `main`, último commit
`d017464 gui: transformador de etapas del SPL`).

---

## 1. Cómo funciona hoy la red (`core/dj64/red.py` + `core/dj64/perifericos.py`)

### `red.py`
- **`ConexionTCP(nodo, host='127.0.0.1', puerto=PUERTO, paciencia=30.0)`**. `PUERTO = 6464`.
  - `nodo` debe ser 1 o 2 (`ValueError` si no).
  - **nodo 1** hace `bind`/`listen(1)` en `host:puerto` (con `SO_REUSEADDR` fuera de Windows).
    Si se pide puerto 0, guarda el puerto real asignado (`getsockname()[1]`).
  - **nodo 2** hace `create_connection((host, puerto), timeout=0.3)` con reintentos cada 0.05 s.
  - Un solo par: tras `accept()` el socket de escucha se cierra (`listen(1)`, "son dos máquinas: no se acepta otra").
- **No bloqueante**: sockets en `setblocking(False)` + `select`. El avance ocurre en `sincronizar(descanso)`;
  con `descanso=0` no espera nada (así la GUI no se congela). El orden de arranque **no importa**:
  lo enviado antes de que la otra conecte queda en el buffer `_tx` y se transmite al conectar.
- **`ErrorDeRed`**: se lanza si la otra máquina no apareció dentro de `paciencia` segundos
  (`_revisar_paciencia`) o si se desconectó (`terminada` + sin datos pendientes).
- **`cerrar(espera=2.0)`**: entrega lo que falte (`sendall`), `shutdown(SHUT_WR)` y drena hasta que
  la otra cierre, para no perder el último paquete `FIN` por descarte de TCP.
- **`Monitor`**: reconoce los paquetes de la librería de actores (`MENSAJE`, `CREAR`, `MIGRAR`,
  `FICHA`, `FIN`, `HOLA`), los cuenta y, con `avisar`, los describe en texto. Hay un monitor por
  sentido (`envia` / `recibe`). No interviene en la ejecución.

### `perifericos.py` — registros MMIO de red (`AdaptadorRed`)
| Dirección | Nombre | Significado |
|---|---|---|
| `0xFFFF0011` | `PANTALLA_NUMERO` | escritura: muestra el número con signo + salto de línea |
| `0xFFFF0030` | `RED_ENVIAR` | escritura: envía una palabra de 64 bits |
| `0xFFFF0031` | `RED_RECIBIR` | lectura: siguiente palabra (0 si no hay) |
| `0xFFFF0032` | `RED_ESTADO` | lectura: cuántas palabras hay en cola |
| `0xFFFF0033` | `RED_NODO` | lectura: 1 o 2; **0 si no hay red** |
| `0xFFFF0034` | `RED_ESPERA` | como `RED_ESTADO`, pero si no hay palabras espera `descanso` s |

- `unir(conexion, avisar=None)` enchufa la conexión y crea los monitores con el *callback* `avisar`.
- `_sincronizar(descanso)` lee de la conexión; si la otra terminó y no quedan datos, lanza `ErrorDeRed`.
- `descanso = DESCANSO = 0.005` por omisión; **la GUI lo pone en 0** para no congelarse
  (`red.descanso = 0.0` en `_abrir_red`).
- `en_espera`: queda `True` cuando el último `RED_ESPERA` no trajo datos. La GUI lo usa para
  cortar el lote de Turbo y ceder el control al bucle de Tkinter.

**Conclusión del modelo de red:** la comunicación exige **dos extremos de socket TCP**, uno por
máquina. El diseño es asimétrico (uno escucha, el otro conecta) pero tolerante al orden de arranque.

---

## 2. Soporte de red que YA tiene la GUI (verificado en `core/gui/app.py` y `core/run_gui.py`)

Mucho más de lo que podría suponerse. **Ya existe:**

1. **Arranque como nodo por línea de comandos** — `main()` (app.py ~línea 1113):
   ```
   python3 run_gui.py imagen.hex --nodo 1 [--host H] [--puerto P]
   python3 run_gui.py imagen.hex --nodo 2 [--host H] [--puerto P]
   ```
   `--nodo/--host/--puerto` con `PUERTO=6464` por defecto. Al pasar `--nodo` **activa Turbo
   automáticamente** (`aplicacion.turbo_var.set(True)`). Esto es exactamente el flujo que
   documenta `md/PLAN_PROYECTO_ACTORES.md` (líneas 128-129).
2. **Botón "Conectar con otra maquina"** (`self.boton_red`, ~línea 456) → `_configurar_red`
   (~933): un `simpledialog` pide "maquina (1 o 2) host puerto"; valor por defecto
   `1 127.0.0.1 6464`. Vacío = sin red. Llama a `conectar_red(nodo, host, puerto)`.
3. **`conectar_red` / `_abrir_red` / `_cerrar_red`** (~954-983): abren un `ConexionTCP` con
   `paciencia=3600` (una hora, no 30 s), ponen `red.descanso=0.0`, enganchan el *callback*
   `_agregar_log` como monitor de traza, y cambian el título a `DJ-64 M1|...` / `DJ-64 M2|...`.
   `_cerrar_red` hace `conexion.cerrar(0.3)`.
4. **`_paso_cpu`** (~990): envuelve `cpu.paso()` y convierte `ErrorDeRed` en parada con mensaje
   `"ERROR DE RED: ..."`; al detenerse llama `_cerrar_red()` para entregar el último paquete.
5. **Modo Turbo** (`turbo_var`, checkbox ~343; `_ejecutar_lote` ~1002): ejecuta un lote de ~0.03 s,
   corta si `red.en_espera`, y refresca una sola vez. Es el modo pensado para red (comentario
   explícito "para respetar el manejo de red que agregó main"). El bucle de Tkinter con
   `root.after` (`_tick_ejecucion` ~1088) alterna lotes sin congelar la UI.
6. **Reseteo con red**: `_reiniciar` (~1040) y `cargar_archivo` (~797) vuelven a llamar `_abrir_red()`.
7. **Carga y compilación de `.djl`**: `cargar_archivo` (~733) acepta `.djl` y lo compila con
   `_compilar_djl` (~684), que replica el camino del SPL (preprocesador DJL → compilador DJL →
   preprocesador del ensamblador → quita `.global`/`.externo`) usando los binarios de `spl/`
   (`PREPROCESADOR_SPL`, `COMPILADOR_SPL`). El `.asm` resultante entra al ensamblador en Python.
8. **Salida MMIO en pantalla**: `_salida_pantalla` (~485) escribe en `pantalla_text`; cubre
   `PANTALLA_NUMERO`/`PANTALLA_CARACTER`.
9. **Teclado virtual**: `_entrada_teclado` (~476) abre un `simpledialog.askstring` modal y parsea
   enteros separados por espacio. También hay botón "teclear" (`perifericos.teclado.teclear`, ~901).
10. **Enviar palabras por red a mano**: botón "Enviar palabra por red" → `_enviar_red` (~905),
    escribe en `RED_ENVIAR`.
11. **Estado de red en pantalla**: `_estado_red` (~926) y la barra de estado muestran
    `Red RX .. TX ..  M1/M2 ...`.

### Qué FALTA (la brecha real)
La GUI ya es **una máquina de la red completa y funcional**. Lo que no existe es la **orquestación
de los dos nodos desde un solo clic**:
- No hay un selector de "escenarios de actores" que liste `celda.djl / semaforo.djl / celda_movil.djl`.
- Una instancia **no lanza** la otra ventana: hoy el usuario abre dos terminales a mano
  (PLAN líneas 123-129). No hay `subprocess` que lance `run_gui.py --nodo 2`.
- No hay acuerdo automático de puerto libre entre las dos ventanas (hoy ambas usan 6464 fijo,
  o el usuario lo teclea).
- La entrada de teclado del `semaforo` es un `simpledialog` **modal y bloqueante**, no un campo
  de texto integrado; con red activa esto puede congelar el bucle Turbo mientras el diálogo está
  abierto.
- No hay botón de "traza de paquetes" dedicado (la traza ya llega al log vía `_agregar_log`, pero
  no se activa/desactiva desde la GUI; en CLI es `--traza`).

---

## 3. Cómo el CLI arma el escenario hoy (lo que la GUI debería automatizar)

- **`spl/spl.sh`**: `-r` compila el `.djl` → `.hex` (preprocesador → compilador → preprocesador del
  ensamblador → ensamblador → cargador, con `-I ejemplos/spl/_lib`), guarda en `spl/salidas/NOMBRE.hex`
  y llama `correr_red.py --guardar ... [--traza con -t] NOMBRE.hex`. `-e` corre una sola máquina.
- **`spl/correr_red.py`**: `puerto_libre()` pide al SO un puerto efímero (`bind(('127.0.0.1', 0))`),
  lanza **dos `subprocess.Popen` de `correr_dj64.py`** (uno `--nodo 1`, otro `--nodo 2`), ambos con el
  **mismo `--puerto`** y la misma imagen. `--traza` se propaga. Entrelaza las dos pantallas en hilos
  (`M1 | ...` / `M2 | ...`). **La entrada de teclado va solo al nodo 1** (`stdin=None`); el nodo 2
  recibe `DEVNULL`. Opcionalmente guarda `NOMBRE.m1.txt` / `NOMBRE.m2.txt`.
- **`spl/correr_dj64.py`**: crea `ConexionTCP(nodo, host, puerto)`, `perifericos.red.unir(conexion,
  informar if traza else None)` y corre `cpu.correr(MAX_PASOS)`. El nodo 1 lee de `stdin` cuando el
  programa hace `read`; el nodo 2 no.

**Lo que esto define para la GUI:**
1. Compilar el `.djl` una vez a `.hex` y cargar **la misma imagen** en las dos ventanas.
2. Elegir **un puerto libre** y pasárselo a las dos.
3. Arrancar nodo 1 (escucha) y nodo 2 (conecta); el orden es indiferente (buffer `_tx`).
4. `semaforo` espera **una línea del teclado en el nodo 1** (`read(pedir)` en `semaforo.djl` línea 84;
   `echo 1 | ...` = con semáforo, `0` = sin). → la ventana del nodo 1 necesita un campo de entrada.
5. `celda_movil` con `-t`/`--traza` muestra cada paquete (MENSAJE/CREAR/MIGRAR/FICHA/FIN).

---

## 4. Opciones de diseño

### Opción A — Panel "Escenarios de actores" que lanza DOS ventanas ya conectadas (recomendada)
Un diálogo/panel nuevo en la GUI con: lista de los 3 `.djl` (ruta `pruebas/actores/`), casilla
"traza de paquetes", casilla/campo "entrada del semáforo" (prellenado `1`), botón **Lanzar**.
Al pulsar:
1. Compila el `.djl` → `.hex` reutilizando `_compilar_djl` + el cargador (o invoca `spl.sh -r`
   sólo para compilar; mejor reutilizar `_compilar_djl` que ya existe).
2. Pide un puerto libre con el mismo truco de `correr_red.puerto_libre()`.
3. La instancia actual se vuelve **nodo 1** (`conectar_red(1, '127.0.0.1', puerto)`, carga el `.hex`)
   y lanza con `subprocess.Popen` una **segunda ventana**:
   `python3 run_gui.py <hex> --nodo 2 --puerto <puerto>` (el `main()` ya soporta esos flags y
   auto-activa Turbo). Autoconexión inmediata porque la paciencia es de 3600 s.

**Reutiliza:** `main()`/`--nodo/--puerto` (ya existe), `conectar_red/_abrir_red` (ya existe),
`_compilar_djl` (ya existe), Turbo+`_tick_ejecucion` (ya existe), `_paso_cpu`/`ErrorDeRed`
(ya existe), monitor→`_agregar_log` para traza (ya existe).
**A implementar:** el panel selector, el `puerto_libre`, el `Popen` de la segunda ventana, el campo
de entrada del semáforo que inyecte al teclado del nodo 1 (reemplazar el `simpledialog` modal por
un `Entry` no bloqueante que llame `teclado.teclear`), y un botón de traza (o activarla siempre en
estos escenarios).
- **Pros:** un solo clic; máxima reutilización (casi todo ya existe); dos procesos del SO = respeta
  el requisito del socket; cada ventana muestra su propia pantalla MMIO; el no determinismo y el
  orden de arranque ya están resueltos por el modelo de red.
- **Cons:** coordinar el cierre de la ventana hija; pasar la entrada del semáforo sólo al nodo 1;
  la ventana hija es un proceso aparte (no comparte estado, lo cual aquí es correcto).
- **Esfuerzo:** **bajo-medio** (≈ 1-2 días). Es "pegamento" sobre piezas existentes.

### Opción B — Una GUI (máquina) con botón "abrir la máquina compañera"
La ventana actual es una máquina; un botón "Abrir máquina compañera" lanza la segunda con host/puerto
prellenados y arranque coordinado. Variante menos automática de A: el usuario elige primero qué nodo
es cada ventana.
- **Pros:** cambios mínimos sobre lo existente; flexible (permite otro computador cambiando el host).
- **Cons:** más pasos manuales que A; el usuario sigue decidiendo nodo/puerto; no resuelve por sí solo
  "elegir el escenario y probarlo fácil".
- **Esfuerzo:** **bajo** (≈ 0.5-1 día), pero entrega menos valor de usabilidad.

### Opción C — Un "tablero" con las dos máquinas en una sola ventana
Dos vistas reducidas (nodo 1 y nodo 2) embebidas en un solo proceso.
- **Problema de fondo:** el modelo de red usa un **socket TCP real** y `ConexionTCP` es por extremo;
  dos nodos **en el mismo proceso** exigirían dos `ConexionTCP` y dos CPU/Perifericos en el mismo
  bucle de Tkinter, conectándose a sí mismos por `127.0.0.1`. Es posible técnicamente (sockets
  loopback entre dos objetos del mismo proceso, alternando `sincronizar(0)` de cada uno), **pero**
  rompe el supuesto de un intérprete por máquina, complica la equidad/no determinismo del
  planificador y mezcla la salida de ambas pantallas. La propia red se diseñó "una máquina por
  proceso" (`correr_red.py` usa dos `Popen`).
- **Pros:** una sola ventana, muy visual.
- **Cons:** el de mayor riesgo; requiere un planificador cooperativo entre los dos nodos dentro del
  mismo `after`; mayor reescritura; no aporta frente a A para el objetivo pedido.
- **Esfuerzo:** **alto** (≈ 4-6 días) y con riesgo de regresiones.

---

## 5. Riesgos y obstáculos técnicos concretos

1. **El socket exige dos procesos del SO, no dos hilos.** El modelo (`ConexionTCP` + `correr_red.py`
   con dos `Popen`) está pensado "una máquina por proceso". Meter los dos nodos en el mismo proceso
   (Opción C) es el único camino que choca con esto; A y B lo respetan.
2. **Bloqueo de la UI de Tkinter.** La red ya es no bloqueante (`descanso=0`, Turbo que corta en
   `red.en_espera`, bucle con `after`), así que *la ejecución* no congela la ventana. **Pero** la
   entrada del semáforo usa `simpledialog.askstring` **modal**, que sí bloquea el bucle mientras
   está abierto: hay que sustituirlo por un `Entry` integrado que llame `teclado.teclear` sin modal.
3. **Elección y reparto del puerto.** Hoy 6464 fijo o tecleado. Debe copiarse el `puerto_libre()`
   de `correr_red.py` y pasárselo a la ventana hija por `--puerto`; si no, dos escenarios a la vez
   colisionan en 6464.
4. **Cierre de una ventana.** Si se cierra un nodo, el otro recibe `ErrorDeRed` ("la maquina N se
   desconectó") y `_paso_cpu` lo convierte en parada con mensaje (ya implementado). Falta que la
   ventana padre, al cerrarse, **termine el `Popen`** de la hija (como hace `correr_red.py` con
   `terminate()` en `KeyboardInterrupt`); sin eso queda un proceso huérfano.
5. **Entrada del semáforo sólo al nodo 1.** En CLI el `stdin` va al nodo 1 y el nodo 2 recibe
   `DEVNULL`. En la GUI, el campo de entrada debe existir (o estar activo) sólo en la ventana nodo 1.
6. **Pantalla MMIO por máquina.** Cada ventana ya tiene su `pantalla_text` y su `_salida_pantalla`,
   así que la salida de cada máquina se ve por separado, como `M1 | / M2 |` en CLI. No requiere trabajo.
7. **Paso a paso con red.** El modo animado y Turbo funcionan con red (`_paso_cpu` maneja `ErrorDeRed`).
   El modo paso-a-paso puro (`_paso`) técnicamente también, pero es poco práctico: con dos máquinas
   avanzando a mano es fácil que una quede esperando paquetes de la otra. **Turbo es el modo correcto**
   para estos escenarios (por eso `main()` lo activa al pasar `--nodo`). El paso-a-paso queda como
   curiosidad, no como vía de prueba.
8. **No determinismo.** `celda` da órdenes de llegada distintos entre corridas (total siempre 36);
   `semaforo` detecta el cruce. Esto es inherente y la GUI sólo debe mostrarlo, no controlarlo.

---

## 6. Dictamen y recomendación

**Dictamen: FACTIBLE con trabajo bajo-medio.** La GUI ya es un nodo de red completo (arranque por
`--nodo/--host/--puerto`, conexión no bloqueante con `paciencia` larga, Turbo pensado para red,
manejo de `ErrorDeRed`, compilación de `.djl`, pantalla y teclado MMIO). Falta sólo la **orquestación
de las dos ventanas con un clic**, que es pegamento sobre piezas existentes.

**Recomendación: Opción A** (panel "Escenarios de actores" que compila el `.djl`, elige puerto libre,
se vuelve nodo 1 y lanza `run_gui.py --nodo 2`). Es la de menor riesgo que logra "probar los 3
escenarios visualmente y fácil", porque:
- dos procesos del SO respetan el requisito del socket (sin tocar el modelo de red);
- reutiliza casi todo lo ya hecho;
- el no determinismo y el orden de arranque ya están resueltos.

### Plan de implementación por pasos (no ejecutado)
1. Añadir `puerto_libre()` (copiar el de `correr_red.py`).
2. Nuevo diálogo/panel "Escenarios de actores": lista `celda.djl / semaforo.djl / celda_movil.djl`
   desde `pruebas/actores/`, casilla "traza de paquetes", campo "entrada del semáforo" (default `1`).
3. Al Lanzar: `hex = compilar(.djl)` reutilizando `_compilar_djl` (devolver/guardar un `.hex`, o
   cargar directo el ensamblado como ya hace `cargar_archivo`); `puerto = puerto_libre()`;
   `self.conectar_red(1, '127.0.0.1', puerto)` y cargar la imagen en esta ventana (nodo 1).
4. `subprocess.Popen([sys.executable, run_gui.py, <hex>, '--nodo','2','--puerto',str(puerto)])`;
   guardar el handle para terminarlo al cerrar (`_cerrar` → `proc.terminate()`).
5. Reemplazar el `simpledialog` modal del teclado por un `Entry` no bloqueante que llame
   `self.perifericos.teclado.teclear(...)`; mostrarlo/activarlo en la ventana nodo 1. Para
   `semaforo`, precargar el valor del campo del panel antes de arrancar.
6. Botón/estado de traza: la traza ya llega al log vía el monitor `avisar=_agregar_log`; exponer un
   toggle o dejarla siempre activa en estos escenarios (equivalente a `-t`).
7. Arrancar en Turbo (ya se activa con `--nodo`; en la ventana padre llamar `turbo_var.set(True)` +
   `_iniciar_ejecucion`).
8. Pruebas manuales de los 3 escenarios comparando con `spl.sh -r` (`celda` total 36; `semaforo`
   máx. 1 adentro con `1`; `celda_movil -t` muestra MIGRAR ida y vuelta).

---

## 7. Acoplamiento con lo ya hecho

- **Transformador SPL recién añadido** (`core/gui/transformador_spl.py`, commit `d017464`): es un
  diálogo de *etapas del SPL* que **no ejecuta** en el emulador; comparte con la opción A los mismos
  binarios de `spl/` y el patrón de diálogo. El panel de escenarios puede imitar su estructura, pero
  es independiente: no hay que modificarlo.
- **Constantes de ruta tras la reorganización** (`core/gui/app.py` ~líneas 37-55): `DIRECTORIO_RAIZ`,
  `DIRECTORIO_SPL`, `PREPROCESADOR_SPL`, `COMPILADOR_SPL`, `LIB_SPL = ejemplos/spl/_lib`
  (`PROGRAMAS_SPL` ahora apunta a `LIB_SPL`). `_compilar_djl` resuelve `#include "djl.asm"` /
  `matematicas.djl` con `-I LIB_SPL`. El panel de escenarios debe añadir una constante nueva para
  `pruebas/actores/` (p. ej. `ACTORES_DJL = os.path.join(DIRECTORIO_RAIZ, "pruebas", "actores")`),
  ya que la fase 3 movió ejemplos pero **los `.djl` de actores siguen en `pruebas/actores/`**
  (confirmado: `celda.djl`, `semaforo.djl`, `celda_movil.djl` están ahí).
- **`_compilar_djl`**: hoy devuelve la ruta del `.asm` autocontenido (no un `.hex`); para lanzar la
  segunda ventana con una imagen conviene o bien generar un `.hex` (como `spl.sh`/el cargador) o bien
  pasar el `.asm` y dejar que la segunda ventana lo ensamble (más lento pero sin cambiar el flujo).
  Es una decisión de implementación, no un bloqueo.

---

## Resumen ejecutivo

- **Soporte de red que ya tiene la GUI:** es un nodo completo. Arranca con
  `run_gui.py <hex> --nodo 1|2 [--host --puerto]` (auto-Turbo), botón "Conectar con otra maquina"
  → `conectar_red`/`_abrir_red` con `ConexionTCP(paciencia=3600)` y `descanso=0`, Turbo pensado para
  red (`_ejecutar_lote` corta en `red.en_espera`), manejo de `ErrorDeRed` en `_paso_cpu`, traza de
  paquetes al log vía el monitor, pantalla MMIO por ventana, teclado MMIO, y compilación de `.djl`.
  **Falta sólo** orquestar las dos ventanas con un clic: selector de escenario, puerto libre
  compartido, lanzar la ventana compañera por `subprocess`, campo de entrada no modal para el semáforo.
- **Dictamen:** **factible con trabajo bajo-medio.**
- **Opción recomendada:** **A** — panel "Escenarios de actores" que compila el `.djl`, toma un puerto
  libre, se vuelve nodo 1 y lanza `run_gui.py --nodo 2` autoconectada.
- **Riesgos técnicos principales:** (1) el socket exige **dos procesos del SO** (descarta meter ambos
  nodos en un proceso, Opción C); (2) el teclado del semáforo usa un `simpledialog` **modal que
  bloquea** el bucle de Tkinter y hay que volverlo un `Entry` no bloqueante; (3) **puerto y ciclo de
  vida**: elegir/compartir un puerto libre y **terminar el proceso hijo** al cerrar la ventana padre
  para no dejar huérfanos.
