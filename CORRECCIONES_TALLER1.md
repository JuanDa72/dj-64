# CORRECCIONES PENDIENTES: TALLER 1 (SPL del DJ-64)

Este documento recoge las correcciones que faltan por aplicar al Sistema de Procesamiento de Lenguaje (SPL) del Taller 1, ubicado en la carpeta `spl/`. Está dirigido a la persona encargada de arreglar estos detalles. Para cada componente se indica **qué está correcto y no se debe tocar**, **qué está mal hoy** y **qué se espera** tras la corrección.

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
| Preprocesador (`preprocesador.l`) | Correcciones pendientes | Alta | Ver secciones 1 y 2 |
| Reutilización de librerías en `#include` | Decidido, por implementar | Alta | Unir los `.asm`, `.obj` simple sin `;G`/`;X`, ver sección 2 |
| Ensamblador (`ensamblador.l`) | Verificado, sin pendientes | — | Traduce asm→obj con el nuevo estándar, ver sección 3.1 |
| Enlazador (`enlazador.l`) | Ajuste acorde a la decisión | Media | Mantener cargador; el enlace `;G`/`;X` deja de ser el camino principal, ver sección 3.2 |
| Cargador (dentro de `enlazador.l`) | Verificado, sin pendientes | — | Carga el obj completo y genera el `.hex`, ver sección 3.4 |
| Léxico DJL (`lexico.l`) | Correcciones pendientes | Alta | Ampliar tabla de símbolos + agregar tabla de constantes, ver sección 3.3 |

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

### Correcciones pendientes

- [ ] **Eliminar el comentario huérfano sobre asm/djl.** En el bloque `%{ ... %}` hay un comentario que no corresponde a ningún código y que ya no aplica según la decisión de alcance:
  ```c
  /* si ya esta en ensamblador saltar directamente al ensamblador para evitar
     que el compilador lea algo que no deberia estar */
  ```
  Simplemente borrarlo.

- [ ] **Implementar la reutilización de `#include` ya resueltos** (ver sección 2, que es la corrección principal).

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

- Una librería de alto nivel incluida por dos programas debe compilarse (`.djl → .asm`) **una sola vez**; la segunda vez se reutiliza su `.asm`.
- El `.obj` final de un programa que use librerías debe ser **autocontenido y sin registros `;G` ni `;X`**.
- Confirmar que `raiz` y `brun` siguen ensamblando y corriendo igual que antes.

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

- [ ] **Mantener el cargador** (lo que hace la opción `-x`: `LAD`, reubicación de las `R`, generación del `.hex`). Es imprescindible para el flujo actual y no se toca su comportamiento.
- [ ] **El enlace de múltiples módulos (`;G`/`;X`) no se usa en el flujo normal.** Como los `.asm` se unen antes de ensamblar, el `.obj` resultante no lleva `;G`/`;X`. No es obligatorio eliminar esa lógica del código (puede quedar como capacidad disponible), pero el camino principal no la usa.
- [ ] **Retirar los ejemplos `raiz_mod.asm` / `brun_mod.asm` del flujo principal.** Existen para probar el enlace por separado (usan `.externo` + enlazar contra `fpu.obj`), que es el modelo que se descarta. Conservarlos únicamente como prueba del cargador/enlazador si se quiere, pero el camino recomendado es unir los `.asm` y ensamblar un solo `.obj` (como `raiz.asm` / `brun.asm`).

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
- [ ] Ajustar la impresión de la tabla para mostrar las columnas nuevas.

#### Corrección 2 — Agregar una tabla de constantes (tabla de números)

- [ ] **Crear una tabla de constantes** (nombre técnico habitual: *tabla de constantes* o *tabla de literales*; a veces *tabla de constantes numéricas*). Es una tabla **separada** de la de símbolos, que recoge las constantes literales del programa.
  - Alcance mínimo: las **constantes numéricas** (enteras y reales). Incluir también caracteres (`CONSTANTE_CARACTER`) y cadenas (`CONSTANTE_CADENA`), que también son literales.
  - Campos sugeridos por entrada: **índice**, **valor/lexema**, **tipo de constante** (entera / real / carácter / cadena) y **línea(s) de aparición** (o conteo de usos, igual que los identificadores).
  - Decidir si se guardan **sin repetir** (una entrada por valor distinto, contando usos, como la tabla de símbolos) o todas las apariciones. Lo habitual y coherente con la tabla de símbolos actual es **sin repetir**.
- [ ] **Modificar el código** para llenarla: hoy `entero()` y la regla `{REAL}` solo llaman a `token()`; deben además insertar la constante en la nueva tabla (una función análoga a `identificador()`, p. ej. `constante()`).
- [ ] **Imprimir la nueva tabla** al final, junto a la tabla de símbolos y el resumen.

La tabla de constantes es **separada** de la tabla de símbolos: los identificadores van en la de símbolos y los literales en la de constantes.

#### Observaciones menores detectadas (opcionales)

- [ ] En el resumen, `TOTAL DE TOKENS` suma solo las categorías 1–11 y **excluye** los errores léxicos (se reportan aparte en `ERRORES LEXICOS`). Dejar ese criterio.
- [ ] `cuenta[0]` se incrementa en `error_lexico()` pero el resumen imprime la variable `errores` en su lugar, así que `cuenta[0]` queda redundante. Limpieza opcional.

### 3.4 Cargador (dentro de `enlazador.l`)

Revisado y verificado. El cargador es la opción `-x` del `enlazador.l`: toma el `.obj` completo, lo coloca en la imagen de memoria sumando la dirección base `LAD` a cada posición, reubica en una sola pasada las palabras marcadas `R` (les suma `LAD` a sus 32 bits bajos), calcula `CP = LAD + entrada` y escribe la imagen `.hex` con direcciones absolutas. Es el comportamiento esperado (cargar el obj completo en la RAM y producir la imagen de memoria). Sin pendientes.

---

## Cómo verificar los cambios

El script `spl/compilar_y_probar.sh` compila los cuatro analizadores y ejecuta las pruebas de cada fase (preprocesador, ensamblador, enlazador-cargador y el flujo SPL completo). Tras cada corrección, ejecutarlo y confirmar que no se rompe ninguna fase que ya pasaba.
