# CORRECCIONES: TALLER 1 (SPL del DJ-64)

Este documento recoge las correcciones que faltaban por aplicar al Sistema de Procesamiento de Lenguaje (SPL) del Taller 1, ubicado en la carpeta `spl/`. Está dirigido a la persona encargada de arreglar estos detalles. Para cada componente se indica **qué está correcto y no se debe tocar**, **qué estaba mal** y **qué se espera** tras la corrección.

> **Estado (rama `correcciones-taller1`):** correcciones aplicadas y probadas con `spl/compilar_y_probar.sh` (0 fallos). Solo queda la **reutilización de librerías DJL ya compiladas**, que necesita el compilador DJL → ensamblador del Taller 2; su diseño quedó documentado en la sección 2. Cada punto marcado `[x]` explica en **Hecho:** cómo se resolvió.

El SPL está formado por cuatro analizadores Flex:

| Archivo | Etapa | Entrada → Salida |
|---|---|---|
| `spl/preprocesador.l` | Preprocesado | `.asm` / `.djl` → `.pp.asm` / `.pp.djl` (resuelve `#include` y `#define`) |
| `spl/lexico.l` | Análisis léxico DJL | `.pp.djl` → tokens |
| `spl/ensamblador.l` | Ensamblado | `.pp.asm` → `.obj` |
| `spl/enlazador.l` | Enlace y carga | `.obj` → `.obj` enlazado + `.hex` |

---

## Resumen de estado

| Componente | Estado | Prioridad | Nota |
|---|---|---|---|
| Preprocesador (`preprocesador.l`) | ✅ Corregido | Alta | Guarda de inclusión y comentario huérfano eliminado, ver secciones 1 y 2 |
| Reutilización de librerías en `#include` | ✅ Parte `.asm` hecha · ⏳ parte DJL documentada | Alta | `spl/spl.sh` une los `.asm` y produce un `.obj` sin `;G`/`;X`; reutilizar librerías DJL espera al compilador del Taller 2, ver sección 2 |
| Ensamblador (`ensamblador.l`) | Verificado, sin pendientes | — | Traduce asm→obj con el nuevo estándar, ver sección 3.1 (no se modificó) |
| Enlazador (`enlazador.l`) | ✅ Ajustado a la decisión | Media | Cargador intacto; el enlace `;G`/`;X` queda como prueba aparte, ver sección 3.2 |
| Cargador (dentro de `enlazador.l`) | Verificado, sin pendientes | — | Carga el obj completo y genera el `.hex`, ver sección 3.4 (no se modificó) |
| Léxico DJL (`lexico.l`) | ✅ Corregido | Alta | Tabla de símbolos ampliada + tabla de constantes nueva, ver sección 3.3 |

---

## 1. Preprocesador: detalles a corregir

### Lo que YA está correcto (no tocar)

- Resolución de `#include "archivo"` con **inclusiones anidadas** mediante pila de buffers de Flex (`yypush_buffer_state` / `yypop_buffer_state`).
- La ruta del `#include` se resuelve **relativa a la carpeta del archivo que incluye**, no al directorio de trabajo.
- **Detección de inclusión circular** (compara `realpath` contra todos los niveles de la pila) y **límite de profundidad** (`MAX_PROFUNDIDAD = 16`).
- `#define NOMBRE valor` con expansión de macros ya definidas en el momento de definir (permite `#define DOBLE (N*2)`).
- No se reemplazan macros dentro de cadenas `"..."` ni de comentarios `//`.
- Preservación de la numeración de líneas (escribe `\n` de reemplazo por cada directiva) para que los errores de etapas posteriores apunten a la línea correcta.

### Decisión de alcance (acordada)

**No** se diferencia el preprocesador entre lenguaje de alto nivel (`.djl`) y ensamblador (`.asm`). Trata ambos como texto plano, y así se queda. No hay que implementar ningún trato distinto por tipo de archivo.

### Correcciones

- [x] **Eliminar el comentario huérfano sobre asm/djl.** En el bloque `%{ ... %}` hay un comentario que no corresponde a ningún código y que ya no aplica según la decisión de alcance:
  ```c
  /* si ya esta en ensamblador saltar directamente al ensamblador para evitar
     que el compilador lea algo que no deberia estar */
  ```
  Simplemente borrarlo.
  **Hecho:** borrado.

- [x] **Implementar la reutilización de `#include` ya resueltos** (ver sección 2, que es la corrección principal).
  **Hecho:** guarda de inclusión en el preprocesador y orquestador `spl/spl.sh` (detalle en la sección 2).

---

## 2. Reutilización de librerías e inclusión (corrección principal)

### Terminología (pipeline del SPL)

Para evitar ambigüedades, se fija el significado de cada etapa:

```
.djl ──[preprocesador]──> .djl.pp ──[compilador]──> .asm ──[ensamblador]──> .obj ──[enlazador]──> .hex
```

- **Preprocesador**: resuelve `#include` y `#define` (texto).
- **Compilador**: traduce alto nivel preprocesado (`.djl.pp`) a ensamblador (`.asm`). **Es el paso caro que no se quiere repetir.**
- **Ensamblador**: traduce `.asm` a módulo objeto (`.obj`).
- **Enlazador**: une `.obj` y/o actúa como cargador (`LAD`, reubicación `R`, imagen `.hex`).

El criterio "no recompilar lo que ya está compilado" significa, en esta terminología, **no volver a pasar por el compilador una librería que ya tiene su `.asm`**.

### Problema

Hoy `raiz.asm` y `brun.asm` hacen `#include "fpu.asm"` y el preprocesador pega el **texto completo** de la librería. Si una librería de alto nivel se incluye en varios programas, se vuelve a compilar (`.djl → .asm`) cada vez. Esto no es correcto: si la librería **ya tiene su `.asm`**, debe reutilizarse ese `.asm` en lugar de recompilarla desde alto nivel.

### Decisión de alcance

- Se trae **el archivo completo**. **No** se implementa ningún mecanismo para traer una función o constante específica (se trae todo, para no complicar el proyecto).
- **Los `.obj` deben quedar lo más simples posible.** Para lograrlo, el modelo es **unir todos los `.asm` en algún punto antes de ensamblar**, de modo que salga **un único `.obj` autocontenido** y **no haya referencias `;G` ni `;X` que resolver**.
- "No recompilar" se entiende a nivel del **compilador**: una librería que ya tiene su `.asm` **no se vuelve a compilar desde alto nivel**; se reutiliza su `.asm`.

### Procedimiento esperado

Por cada `#include` de una librería:

1. **Verificar si la librería ya tiene su `.asm`** (ya fue compilada antes).
2. **Si YA existe su `.asm`:** no pegar su fuente de alto nivel ni volver a compilarla. Se reutiliza directamente ese `.asm`, que más adelante se **unirá** con el resto de los `.asm`.
3. **Si NO existe su `.asm`:** se pega su contenido de alto nivel en el `.djl`, y todo se trata como un único archivo grande de alto nivel que el compilador traduce junto (produciendo el `.asm` de la librería de paso).
4. **En algún punto antes de ensamblar, se unen todos los `.asm`** (el del programa y los de las librerías reutilizadas) en una sola entrada para el ensamblador.

El efecto: una librería se compila desde alto nivel **una sola vez**; una vez existe su `.asm`, los demás programas la reutilizan. Y como todos los `.asm` terminan unidos antes de ensamblar, el ensamblador ve todas las etiquetas juntas y las resuelve él mismo, **sin necesidad de `;G`/`;X`**, produciendo un `.obj` simple y autocontenido.

### Dónde se implementa

- La **guarda de inclusión** (no pegar dos veces el mismo texto en una compilación) va en `spl/preprocesador.l`, función `incluir()`, reusando la tabla de rutas (`realpath`) que ya existe para la detección circular, con una **lista persistente de incluidos** que no se vacía al cerrar archivos.
- La lógica de **"¿la librería ya tiene su `.asm`?" y la unión de los `.asm`** NO es responsabilidad del preprocesador (que solo mueve texto). Va en un **paso de orquestación del pipeline** (un script o `Makefile`) que decide qué compilar, qué reutilizar y cómo unir los `.asm` antes de llamar al ensamblador.

### Consecuencia sobre `;G`/`;X` (importante)

Con este modelo, al unir todos los `.asm` y ensamblar un solo `.obj`, **`;G`/`;X` dejan de ser necesarios en el flujo normal**. No es herencia inútil del formato antiguo: `;G`/`;X` son el mecanismo correcto cuando se ensambla por separado y se enlazan varios `.obj`. Simplemente este modelo elige **no** ensamblar por separado, para mantener los `.obj` simples. Ver sección 3.2 para el impacto en el enlazador.

### Lo que YA está correcto (no tocar)

- La resolución de ruta relativa del `#include`, la detección de inclusión circular y el límite de profundidad del preprocesador.
- El ensamblador ya resuelve por sí solo todas las etiquetas que estén en el `.asm` que recibe (por eso unir los `.asm` basta para no necesitar `;G`/`;X`).

### Cómo verificar

- Una librería de alto nivel incluida por dos programas debe compilarse (`.djl → .asm`) **una sola vez**; la segunda vez se reutiliza su `.asm`. ⏳ *Pendiente del compilador (Taller 2); ver "Pendiente" más abajo.*
- El `.obj` final de un programa que use librerías debe ser **autocontenido y sin registros `;G` ni `;X`**. ✅ *Pruebas 5a, 5b y 5d.*
- Confirmar que `raiz` y `brun` siguen ensamblando y corriendo igual que antes. ✅ *Pruebas 5a y 5b: la imagen `.hex` es idéntica byte por byte a la del flujo anterior, y `raiz` da la misma pantalla que con la FPU enlazada aparte.*

### Lo que se hizo (parte `.asm`)

- [x] **Guarda de inclusión** en `spl/preprocesador.l`, función `incluir()`: además de la pila, el preprocesador guarda la ruta real (`realpath`) de cada archivo que abre en una **lista persistente** (`incluidos`), que no se vacía al cerrar archivos. Si un `#include` vuelve a pedir un archivo de la lista, no se copia: se escribe una línea vacía (para no mover la numeración) y una **nota** (no es error). Primero se revisa la inclusión circular, que sí es error. El resumen final cuenta las inclusiones repetidas omitidas.
  - Prueba 1d: `matematicas.djl` se pide tres veces (dos directas y una dentro de `usa_matematicas.djl`) y se copia una.
  - Prueba 5d: `doble_inclusion.asm` pide `fpu.asm` dos veces. Sin la guarda, el ensamblador da 105 errores de símbolo repetido; con ella, el programa corre.
  - Con los programas que ya existían, la salida del preprocesador es idéntica byte por byte a la anterior.
- [x] **Orquestador `spl/spl.sh`** (flujo principal para programas `.asm`):
  ```
  programa.asm --preprocesador--> programa.pp.asm   cada #include se copia una vez
               --union----------> programa.pp.asm   sin .global ni .externo
               --ensamblador----> programa.obj      H/D/C/R/E, sin ;G ni ;X
               --cargador-------> programa.hex      enlazador -x, desde la LAD
               --DJ-64----------> pantalla          opcion -e
  ```
  Uso: `./spl.sh [-l LAD] [-o carpeta] [-e] programa.asm`. Para un `.asm`, la librería ya "tiene su `.asm`" (lo es), así que se reutiliza tal cual: el `#include` del preprocesador la une al programa. En el paso de unión, `spl.sh` deja vacías las líneas `.global`/`.externo`, porque solo sirven para ensamblar por separado y enlazar con `;G`/`;X`. Así el `.obj` sale sin `;G`/`;X`, y `spl.sh` lo comprueba. Esto se logra **sin modificar** `ensamblador.l` (verificado) ni `fpu.asm` (Tarea 17, no se toca). `fpu.asm` conserva sus `.global` porque el enlace por módulos se sigue probando aparte. Si recibe un `.djl`, `spl.sh` explica que falta el compilador y remite a esta sección.

### Pendiente: reutilizar librerías DJL ya compiladas (necesita el compilador del Taller 2)

Se decidió **dejarlo documentado, sin simularlo**, porque depende del compilador DJL → ensamblador, que aún no existe. Cuando exista, se conecta en `spl.sh` antes de la unión, así:

1. **Encontrar las librerías.** Son los `.djl` que el programa incluye, directa o indirectamente.
2. **Decidir cuáles compilar.** Por cada librería `X.djl`: si existe `X.asm` y no es más viejo que `X.djl`, se reutiliza. Si no, se compila **sola, una vez**, y se guarda `X.asm` junto a `X.djl`.
   - *Ajuste al paso 3 del procedimiento:* no se pega dentro del programa. Si se compilara junto con él, su `.asm` nunca existiría por separado y habría que recompilarla con cada programa.
3. **Preprocesar el programa sin el código de las librerías reutilizadas, pero con sus `#define`.** Por ejemplo, `heron.djl` usa `EPSILON` y `MAX_ITER`, que se definen en `matematicas.djl`.
   - Para eso el preprocesador necesitará una opción que procese un archivo incluido **solo por sus macros**.
   - Sigue siendo trabajo de texto: qué archivos se reutilizan lo decide `spl.sh`.
4. **Compilar el programa** a `programa.asm`.
5. **Unir y continuar.** Se unen `programa.asm` (primero, porque el punto de entrada es la dirección relativa 0) y los `.asm` de las librerías, por ejemplo con un archivo de `#include` (la guarda evita duplicados). Después siguen las etapas que ya existen: quitar `.global`/`.externo`, ensamblar y cargar.

Puntos que el Taller 2 debe resolver:

- **Funciones de las librerías.** El compilador debe conocerlas aunque no reciba su código, mediante declaraciones o prototipos.
- **Etiquetas únicas.** Las etiquetas que genere deben ser únicas entre unidades, por ejemplo con el nombre de la librería como prefijo, porque al unir los `.asm` todas quedan en una sola tabla de símbolos.

---

## 3. Otras secciones del Taller 1 (por revisar)

Estas secciones aún no se han revisado a fondo. Se dejan como marcadores para completar a medida que se detecten correcciones.

### 3.1 Ensamblador (`ensamblador.l`)

Revisado y verificado: traduce `.asm` (preprocesado) a `.obj` con el nuevo estándar (secciones `D`/`C` contiguas, reubicación en línea con `R`, `H`/`E`, y `;G`/`;X` correctos). Sin pendientes de formato.

### 3.2 Enlazador (`enlazador.l`)

#### Contexto: impacto del modelo elegido

El modelo (sección 2) es **unir todos los `.asm` antes de ensamblar**, para obtener **un único `.obj` autocontenido y simple, sin `;G`/`;X`**. Consecuencia directa: en el flujo normal **no hay varios `.obj` que unir** ni referencias externas que resolver entre archivos.

Esto separa el enlazador actual en dos funciones:

1. **Unir varios módulos y resolver referencias externas** (`;G`/`;X`, tabla de símbolos globales, dos pasadas de concatenación). Con este modelo, **esta parte deja de usarse en el flujo normal**, porque los `.asm` se unen antes de ensamblar.
2. **Cargador**: aplicar la dirección base `LAD`, reubicar en una sola pasada las palabras marcadas `R` y escribir la imagen `.hex`. **Esta parte sigue siendo necesaria**, porque incluso un `.obj` autocontenido debe cargarse en una dirección concreta para producir el `.hex` que corre el emulador.

#### Correcciones

- [x] **Mantener el cargador** (lo que hace la opción `-x`: `LAD`, reubicación de las `R`, generación del `.hex`). Es imprescindible para el flujo actual y no se toca su comportamiento.
  **Hecho:** el código del enlazador-cargador no cambió. `spl.sh` lo usa como cargador del `.obj` autocontenido. La prueba 5c carga ese `.obj` en el Cargador de `core/dj64` y en la GUI, y la RAM queda idéntica a la imagen `.hex` de Flex.
- [x] **El enlace de múltiples módulos (`;G`/`;X`) no se usa en el flujo normal.** Como los `.asm` se unen antes de ensamblar, el `.obj` resultante no lleva `;G`/`;X`. No es obligatorio eliminar esa lógica del código (puede quedar como capacidad disponible), pero el camino principal no la usa.
  **Hecho:** se conserva como capacidad disponible. El encabezado de `enlazador.l` aclara que en el flujo principal solo actúa como cargador. Sus pruebas (sección 3 de `compilar_y_probar.sh`) quedaron rotuladas como opcionales, fuera del flujo principal.
- [x] **Retirar los ejemplos `raiz_mod.asm` / `brun_mod.asm` del flujo principal.** Existen para probar el enlace por separado (usan `.externo` + enlazar contra `fpu.obj`), que es el modelo que se descarta. Conservarlos únicamente como prueba del cargador/enlazador si se quiere, pero el camino recomendado es unir los `.asm` y ensamblar un solo `.obj` (como `raiz.asm` / `brun.asm`).
  **Hecho:** se movieron de `spl/programas/` a `spl/pruebas/enlazador/`, con una nota al inicio que explica que son prueba del enlazador. El flujo principal (`spl.sh`, prueba 5) usa `raiz.asm` y `brun.asm`.

#### Nota sobre el formato antiguo

En el estándar viejo, `R` era un registro de una tabla de reubicación al final y `D` formaba parte de esa tabla. En el estándar actual eso ya se eliminó: `R` es el prefijo de palabra reubicable, y `D`/`C` son los rótulos de las secciones de datos y código. El enlazador ya está adaptado a este formato nuevo; no queda lógica del formato antiguo por migrar.

### 3.3 Léxico DJL (`lexico.l`)

La tabla de símbolos está incompleta y falta una tabla para los números. De ahí salen dos correcciones.

#### Estado actual (para contexto)

El léxico devuelve hoy tres bloques: el listado de tokens, una **tabla de símbolos solo de identificadores** y un **resumen** de conteos por categoría.

- La tabla de símbolos (`simbolos[]`) guarda únicamente tres campos por identificador: `nombre`, `linea` (de primera aparición) y `usos` (número de apariciones). Solo la función `identificador()` escribe en ella.
- Los números **no entran en ninguna tabla**: los enteros (`entero()`) y reales (regla `{REAL}`) solo se emiten como token y se cuentan en el resumen (`CONSTANTE_ENTERA`, `CONSTANTE_REAL`). Ninguna de esas acciones toca una tabla.

#### Corrección 1 — Ampliar la tabla de símbolos

- [ ] **Agregar más información a la tabla de símbolos de identificadores**, como hacen los analizadores léxicos completos. Hoy solo tiene `nombre`, `línea` y `usos`. Campos a añadir:
  - **Número / índice de símbolo** (ya se imprime la columna `#`, pero conviene tenerlo como campo explícito para que otras fases lo referencien).
  - **Categoría o tipo de token** del símbolo (identificador; si más adelante se distingue, variable/función/campo).
  - **Lista o conteo de líneas donde aparece** (no solo la de primera aparición), útil como referencia cruzada.
  - **Longitud del lexema**.
  - Campos que el léxico **no** puede llenar por sí solo (tipo de dato `int`/`float`, ámbito, dirección) quedan para fases posteriores; dejar el campo reservado o documentar que no aplica en esta fase.
  **Hecho:** cada `Simbolo` guarda:
  - `indice`;
  - `nombre`;
  - `categoria` (`IDENTIFICADOR`; si es variable, función o campo lo decidirá la fase 2);
  - `longitud`;
  - `usos`;
  - `lineas`: lista sin repetir de las líneas donde aparece, la primera es la de su primera aparición.

  `tipo`, `ambito` y `direccion` quedan reservados: se imprimen como `-` y llevan una nota de qué fase los llena.

  Además, cada token de identificador lleva el índice de su entrada (columna `TABLA` del listado, p. ej. `S3`, y un campo nuevo en `tokens.txt`). Así las fases siguientes llegan a la tabla desde el token.
- [x] Ajustar la impresión de la tabla para mostrar las columnas nuevas.
  **Hecho:** `# NOMBRE CATEGORIA LONG USOS TIPO AMBITO DIR LINEAS`.

#### Corrección 2 — Agregar una tabla de constantes (tabla de números)

- [x] **Crear una tabla de constantes** (nombre técnico habitual: *tabla de constantes* o *tabla de literales*; a veces *tabla de constantes numéricas*). Es una tabla **separada** de la de símbolos, que recoge las constantes literales del programa.
  - Alcance mínimo: las **constantes numéricas** (enteras y reales). Incluir también caracteres (`CONSTANTE_CARACTER`) y cadenas (`CONSTANTE_CADENA`), que también son literales.
  - Campos sugeridos por entrada: **índice**, **valor/lexema**, **tipo de constante** (entera / real / carácter / cadena) y **línea(s) de aparición** (o conteo de usos, igual que los identificadores).
  - Decidir si se guardan **sin repetir** (una entrada por valor distinto, contando usos, como la tabla de símbolos) o todas las apariciones. Lo habitual y coherente con la tabla de símbolos actual es **sin repetir**.
  **Hecho:** cada `Constante` guarda:
  - `indice`;
  - `tipo` (entera, real, carácter o cadena);
  - `lexema` (el de su primera aparición);
  - `palabra`: su valor en una palabra de 64 bits del DJ-64, en complemento a 2, IEEE 754 o código del carácter;
  - `palabras`: cuántas palabras ocupa (una cadena ocupa una por carácter más el 0 final, como en el ensamblador);
  - `usos`;
  - `lineas`.

  Se guarda **sin repetir, una entrada por valor distinto**: `1e-12` y `0.000000000001` son la misma constante; una cadena se compara por su texto. Cada token de constante lleva su índice (`C1`, `C2`, ...).
- [x] **Modificar el código** para llenarla: hoy `entero()` y la regla `{REAL}` solo llaman a `token()`; deben además insertar la constante en la nueva tabla (una función análoga a `identificador()`, p. ej. `constante()`).
  **Hecho:** nueva función `constante(tipo)`, llamada desde `entero()` (después de validar el rango) y desde las reglas `{REAL}`, `{CARACTER}` y `{CADENA}`.
- [x] **Imprimir la nueva tabla** al final, junto a la tabla de símbolos y el resumen.
  **Hecho:** columnas `# TIPO LEXEMA VALOR PALABRA DJ-64 USOS LINEAS`. Se imprime entre la tabla de símbolos y el resumen. El resumen y la secuencia de tokens quedaron iguales que antes: mismos conteos en los cuatro programas de prueba.

La tabla de constantes es **separada** de la tabla de símbolos: los identificadores van en la de símbolos y los literales en la de constantes.

#### Observaciones menores detectadas (opcionales)

- [x] En el resumen, `TOTAL DE TOKENS` suma solo las categorías 1–11 y **excluye** los errores léxicos (se reportan aparte en `ERRORES LEXICOS`). Dejar ese criterio.
  **Hecho:** se dejó igual.
- [x] `cuenta[0]` se incrementa en `error_lexico()` pero el resumen imprime la variable `errores` en su lugar, así que `cuenta[0]` queda redundante. Limpieza opcional.
  **Hecho:** `error_lexico()` ya no toca `cuenta[0]`; los errores se cuentan solo en `errores`.

### 3.4 Cargador (dentro de `enlazador.l`)

Revisado y verificado. El cargador es la opción `-x` del `enlazador.l`: toma el `.obj` completo, lo coloca en la imagen de memoria sumando la dirección base `LAD` a cada posición, reubica en una sola pasada las palabras marcadas `R` (les suma `LAD` a sus 32 bits bajos), calcula `CP = LAD + entrada` y escribe la imagen `.hex` con direcciones absolutas. Es el comportamiento esperado (cargar el obj completo en la RAM y producir la imagen de memoria). Sin pendientes.

---

## Cómo verificar los cambios

El script `spl/compilar_y_probar.sh` compila los cuatro analizadores y ejecuta las pruebas de cada fase (preprocesador, ensamblador, enlazador-cargador y el flujo SPL completo). Tras cada corrección, ejecutarlo y confirmar que no se rompe ninguna fase que ya pasaba.

Pruebas relacionadas con estas correcciones:

| Prueba | Qué comprueba |
|---|---|
| 1d | Guarda de inclusión: un archivo pedido tres veces se copia una. |
| 3a–3f | Enlace de varios módulos con `;G`/`;X` (capacidad opcional, fuera del flujo principal). |
| 4 | Léxico: listado con la columna `TABLA`, tabla de símbolos ampliada y tabla de constantes. |
| 5a, 5b | Flujo principal con `spl.sh` para `raiz` y `brun`: `.obj` sin `;G`/`;X`, imagen `.hex` idéntica a la del flujo anterior y misma pantalla. |
| 5c | El `.obj` del flujo principal en el Cargador de `core/dj64` y en la GUI. |
| 5d | Guarda de inclusión en ensamblador (`fpu.asm` pedida dos veces). |

Para ver el flujo principal de un programa: `cd spl && ./spl.sh -e programas/raiz.asm`.
