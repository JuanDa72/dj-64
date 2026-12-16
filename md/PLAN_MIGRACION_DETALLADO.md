# Plan de migración detallado — DJ-64 / SPL / DJL

**Modo:** solo diseño y lectura. No se ha movido, renombrado, creado ni borrado ningún
archivo de código, prueba o salida. Lo único que se escribe es este reporte. Todo lo que
sigue describe el estado **objetivo propuesto** y el **orden de ejecución**; nada está
ejecutado.

**Base de partida:** rama `main` tras el merge reciente, e inventario de
`PROPUESTA_REORGANIZACION.md` (verificado archivo por archivo contra el código actual).

**Decisiones del usuario ya tomadas (no se cuestionan, se diseñan):**
1. **Pruebas reorganizadas por componente/etapa del SPL.** Una carpeta por etapa con sus
   pruebas dentro, unificando las dos convenciones de hoy (`core/pruebas_*.py` y
   `spl/pruebas/<componente>/` + `spl/verificar.py`). Las pruebas del emulador/CPU/FPU/
   tarea9/17/29/red del core se agrupan por el componente que prueban.
2. **Salidas agrupadas por ejemplo, variante TODO-JUNTO-VERSIONADO.** Una carpeta por
   ejemplo que contiene la fuente **y** todos los artefactos generados juntos,
   versionados en git. No se separa fuente de generado y no se gitignoran las salidas.
3. **Regla uniforme core + SPL/DJL.** Los ejemplos del core (fibonacci, factorial, raiz,
   brun, busqueda, perifericos, suma, y todo `.asm` de `core/programas`) también se
   agrupan por ejemplo con la misma regla "un ejemplo = una carpeta con todas sus
   extensiones juntas". No quedan como caso aparte.
4. **Preparación para `.djl` futuro (no implementar ahora).** Cada carpeta-por-ejemplo
   debe quedar lista para albergar más adelante un `<ejemplo>.djl` y su
   `<ejemplo>.pp.djl` junto al `.asm`/`.hex`/`.obj` actuales. No se crean esos `.djl`
   ahora; solo se garantiza que el árbol y la convención de nombres lo admitan sin volver
   a reestructurar.

**Único punto aún a confirmar por el usuario:** el trato de los ~12 `.asm` duplicados
entre `core/programas` y `spl/programas` que difieren por `.incluir` vs `#include`
(ver §B.3 y §F). Todo lo demás está decidido.

---

## A) Árbol objetivo concreto

Dos ideas rectoras, con nombres de carpeta definitivos:

- **`ejemplos/`** (una carpeta por ejemplo, todo junto y versionado). Dentro de cada
  carpeta conviven la fuente y **todos** los artefactos con el mismo prefijo de nombre.
- **`pruebas/`** (una carpeta por componente/etapa, con sus casos de prueba y su runner).

```
lenguajes_repo/
├── core/                                  # núcleo del emulador + GUI (código, igual)
│   ├── dj64/                              # cpu, memoria, isa, ensamblador, cargador,
│   │                                      #   perifericos, red, __init__  (SIN CAMBIOS)
│   ├── gui/                               # app.py y módulos de la GUI (SIN CAMBIOS de ubicación)
│   ├── emulador.py                        # CLI (SIN CAMBIOS de ubicación)
│   └── run_gui.py                         # lanzador (SIN CAMBIOS de ubicación)
│
├── spl/                                   # compilador DJL + SPL (FLEX/Bison/C)
│   ├── preprocesador.l, ensamblador.l, enlazador.l, lexico.l
│   ├── compilador.y, semantico.c, generador.c, djl.h
│   ├── spl.sh, compilar_y_probar.sh       # (se quedan donde están; ver nota*)
│   ├── correr_dj64.py, correr_red.py
│   └── gramatica/ (djl.ebnf, verificar_ebnf.py)
│
├── ejemplos/                              # ⭐ NUEVO — una carpeta por ejemplo, TODO JUNTO
│   ├── core/                              #   ejemplos cuyo origen es el emulador (core)
│   │   ├── fibonacci/   fibonacci.asm  fibonacci.obj  fibonacci.hex   [futuro: .djl .pp.djl .pp.asm]
│   │   ├── factorial/   factorial.asm  factorial.obj  factorial.hex   [futuro: .djl ...]
│   │   ├── busqueda/    busqueda.asm   busqueda.obj   busqueda.hex    [futuro: .djl ...]
│   │   ├── raiz/        raiz.asm       raiz.obj       raiz.hex        [futuro: .djl ...]
│   │   ├── brun/        brun.asm       brun.obj       brun.hex        [futuro: .djl ...]
│   │   ├── perifericos/ perifericos.asm perifericos.obj perifericos.hex
│   │   ├── suma/        suma.asm       suma.bin
│   │   ├── euclides/    euclides.asm
│   │   ├── caminos_grafo/      caminos_grafo.asm
│   │   ├── mergesort/          mergesort.asm
│   │   ├── produccion_matricial/ produccion_matricial.asm
│   │   └── _lib/        fpu.asm  vectores.asm  matrices.asm      (librerías .incluir/#include)
│   │
│   └── spl/                               #   ejemplos cuyo origen es el SPL/DJL
│       ├── hola_mundo/  hola_mundo.djl  hola_mundo.pp.djl  hola_mundo.asm  hola_mundo.pp.asm
│       │                hola_mundo.obj  hola_mundo.hex  hola_mundo.lst
│       ├── euclides/    euclides.djl  euclides.entrada  euclides.pp.djl  euclides.asm
│       │                euclides.pp.asm  euclides.obj  euclides.hex  euclides.lst
│       ├── primos/      primos.djl  primos.pp.djl  primos.asm  primos.pp.asm
│       │                primos.obj  primos.hex  primos.lst
│       ├── estadistica/ estudiantes/ matrices/ mcd/ recursion/ heron/   (misma forma)
│       ├── limites/  sin_pila/  local_enorme/                          (bordes del compilador)
│       └── _lib/       djl.asm  matematicas.djl                        (librerías del SPL/DJL)
│
├── pruebas/                               # ⭐ NUEVO — una carpeta por componente/etapa
│   ├── emulador/        pruebas_componentes.py  (CPU, memoria, ISA, cargador .bin/.hex/.obj)
│   ├── fpu/             pruebas_fpu.py          (FPU: programas/fpu.asm)
│   ├── red/             pruebas_red.py          (red entre dos máquinas)
│   ├── ensamblador/     pruebas_tarea9.py  pruebas_tarea17.py  pruebas_tarea29.py
│   │                    verificar.py            (Python vs FLEX, palabra por palabra)
│   │                    asm/  (doble_inclusion.asm, errores.asm, usa_fpu.asm)
│   ├── preprocesador/   ciclo_a.djl ciclo_b.djl errores.djl guarda.djl usa_matematicas.djl
│   ├── enlazador/       brun_mod.asm raiz_mod.asm   obj/malo.obj
│   ├── lexico/          errores.djl  estudiantes.djl  matrices.djl  heron.djl  (del Taller 01)
│   ├── compilador/      errores_semanticos.djl errores_sintacticos.djl  referencia.py
│   │                    + casos .djl/.entrada/.esperado del compilador (euclides, primos, ...)
│   ├── actores/         anillo.djl celda.djl ... errores_actores.djl  verificar_actores.py
│   ├── gramatica/       verificar_ebnf.py  djl.ebnf      (o se deja en spl/gramatica/)
│   └── compilar_y_probar.sh                (runner integral; ver §E)
│
├── herramientas/        compilar_ejemplos.py  correr_tarea17.py   (ayudantes, opcional)
│
└── docs/ (opcional)     manuales, talleres y planes (fuera del alcance de esta migración)
```

\* **Sobre `spl.sh`/`compilar_y_probar.sh`:** se recomienda **dejarlos en `spl/`** porque
resuelven todo con `AQUI=$(dirname "$0")` y rutas relativas a `spl/` (binarios FLEX,
`programas/`, `pruebas/`). Moverlos obliga a reescribir decenas de rutas relativas sin
beneficio para las dos decisiones tomadas. Si más adelante se centralizan en
`pruebas/`, hay que reajustar todas las rutas de §D. Para esta migración, **no se mueven
los fuentes FLEX/Bison/C ni los binarios**: solo cambia **dónde escriben las salidas** y
**dónde viven las fuentes de los ejemplos y las pruebas**.

### Convención de nombres de la carpeta-por-ejemplo (clave para el futuro `.djl`)

Carpeta `ejemplos/<origen>/<nombre>/` con prefijo de archivo = `<nombre>`:

| Extensión | Significado | ¿Existe hoy? |
|---|---|---|
| `<nombre>.djl` | fuente DJL (alto nivel) | futuro (core); hoy sí en SPL |
| `<nombre>.entrada` | entrada estándar del programa DJL | algunos SPL |
| `<nombre>.pp.djl` | DJL preprocesado (#include/#define) | futuro (core); hoy sí en SPL |
| `<nombre>.asm` | ensamblador (fuente o generado por el compilador) | sí |
| `<nombre>.pp.asm` | ensamblador preprocesado y unido (sin .global/.externo) | sí (SPL/salidas) |
| `<nombre>.obj` | módulo objeto autocontenido | sí |
| `<nombre>.hex` | imagen en memoria | sí |
| `<nombre>.lst` | listado del compilador | sí (SPL) |
| `<nombre>.m1.txt`, `.m2.txt` | pantallas de dos máquinas (actores) | sí (SPL/actores) |

Esta tabla es idéntica para `ejemplos/core/<nombre>/` y `ejemplos/spl/<nombre>/`. Un
ejemplo del core que hoy solo tiene `.asm/.obj/.hex` queda listo para recibir mañana su
`<nombre>.djl` y `<nombre>.pp.djl` **sin reestructurar**: se escriben en la misma
carpeta con el mismo prefijo.

---

## B) Inventario de ejemplos y agrupación por carpeta

### B.1 Ejemplos del core — `ejemplos/core/<nombre>/`

Origen de fuentes: `core/programas/`. Origen de artefactos: `core/programas/compilados/`.

| Ejemplo | Archivos hoy (ruta actual) | Carpeta nueva | Nota |
|---|---|---|---|
| fibonacci | `core/programas/fibonacci.asm`; `core/programas/compilados/fibonacci.obj`,`.hex` | `ejemplos/core/fibonacci/` | |
| factorial | `core/programas/factorial.asm`; `…/compilados/factorial.obj`,`.hex` | `ejemplos/core/factorial/` | |
| busqueda | `core/programas/busqueda.asm`; `…/compilados/busqueda.obj`,`.hex` | `ejemplos/core/busqueda/` | |
| raiz | `core/programas/raiz.asm`; `…/compilados/raiz.obj`,`.hex` | `ejemplos/core/raiz/` | incluye `fpu.asm` (.incluir) |
| brun | `core/programas/brun.asm`; `…/compilados/brun.obj`,`.hex` | `ejemplos/core/brun/` | incluye `fpu.asm` (.incluir) |
| perifericos | `core/programas/perifericos.asm`; `…/compilados/perifericos.obj`,`.hex` | `ejemplos/core/perifericos/` | |
| suma | `core/programas/suma.asm`, `suma.bin` | `ejemplos/core/suma/` | tiene `.bin`, no `.obj/.hex` |
| euclides | `core/programas/euclides.asm` (+ copia suelta en `…/compilados/euclides.asm`) | `ejemplos/core/euclides/` | ver dup. abajo |
| caminos_grafo | `core/programas/caminos_grafo.asm` | `ejemplos/core/caminos_grafo/` | incluye `matrices.asm`,`vectores.asm` |
| mergesort | `core/programas/mergesort.asm` | `ejemplos/core/mergesort/` | incluye `vectores.asm` |
| produccion_matricial | `core/programas/produccion_matricial.asm` | `ejemplos/core/produccion_matricial/` | incluye `matrices.asm`,`vectores.asm` |
| (librerías) | `core/programas/fpu.asm`,`vectores.asm`,`matrices.asm` | `ejemplos/core/_lib/` **o** junto a cada consumidor | ver §D.2 (crítico) |

**Sueltos a decidir (no son ejemplos propios):**
- `core/programas/compilados/euclides.asm` y `core/programas/compilados/prueba.asm`: son
  fuentes `.asm` metidas por error en la carpeta de compilados. `euclides.asm` parece
  duplicado del de `core/programas/euclides.asm` (confirmar con `diff`). `prueba.asm` no
  tiene ejemplo asociado: proponer `ejemplos/core/prueba/prueba.asm` o descartarlo
  (confirmar). **No se decide aquí; se marca.**

**Total ejemplos del core:** 11 ejemplos con carpeta propia (fibonacci, factorial,
busqueda, raiz, brun, perifericos, suma, euclides, caminos_grafo, mergesort,
produccion_matricial) + `_lib/` + posible `prueba/`.

### B.2 Ejemplos del SPL/DJL — `ejemplos/spl/<nombre>/`

Fuentes DJL de hoy están repartidas en `spl/pruebas/compilador/`, `spl/pruebas/djl/`,
`spl/pruebas/actores/` y `spl/hola_mundo/`. Sus artefactos están en `spl/salidas/` (y
subcarpetas). Para la **variante todo-junto** cada ejemplo reúne su `.djl` + `.entrada` +
todos los `.pp.djl/.asm/.pp.asm/.obj/.hex/.lst` que hoy viven en `spl/salidas/`.

Ejemplos del compilador DJL (fuente en `spl/pruebas/compilador/`, salidas en
`spl/salidas/compilador/`):

| Ejemplo | Fuente(s) hoy | Artefactos hoy | Carpeta nueva |
|---|---|---|---|
| euclides | `spl/pruebas/compilador/euclides.djl`, `euclides.entrada` | `spl/salidas/compilador/euclides.{pp.djl,asm,pp.asm,obj,hex,lst,txt,err,python.txt,escritorio}` | `ejemplos/spl/euclides/` |
| estadistica | `…/estadistica.djl`, `.entrada` | `…/compilador/estadistica.*` | `ejemplos/spl/estadistica/` |
| estudiantes | `…/estudiantes.djl`, `.entrada` | `…/compilador/estudiantes.*` | `ejemplos/spl/estudiantes/` |
| primos | `…/primos.djl` | `…/compilador/primos.*` | `ejemplos/spl/primos/` |
| recursion | `…/recursion.djl` | `…/compilador/recursion.*` | `ejemplos/spl/recursion/` |
| mcd | `…/mcd.djl` | `…/compilador/mcd.*` | `ejemplos/spl/mcd/` |
| matrices | `…/matrices.djl` | `…/compilador/matrices.*` | `ejemplos/spl/matrices/` |
| limites | `…/limites.djl`, `limites.esperado` | `…/compilador/limites.*` | `ejemplos/spl/limites/` |
| sin_pila | `…/sin_pila.djl` | `…/compilador/sin_pila.*` | `ejemplos/spl/sin_pila/` |
| local_enorme | `…/local_enorme.djl` | `…/compilador/local_enorme.*` | `ejemplos/spl/local_enorme/` |
| heron | `spl/pruebas/djl/heron.djl` (+ `#include matematicas.djl`) | `spl/salidas/compilador/taller01/heron.*` y `spl/salidas/heron.*` | `ejemplos/spl/heron/` |
| hola_mundo | `spl/hola_mundo/hola_mundo.djl` | `spl/hola_mundo/hola_mundo.{pp.djl,asm,pp.asm,obj,hex,lst}` | `ejemplos/spl/hola_mundo/` |

**Nota (duplicado matrices core vs SPL):** hay `matrices.djl` (ejemplo DJL del
compilador) y `matrices.asm` (librería del core/SPL). Son cosas distintas: el `.djl` es
un ejemplo, los `.asm` son librerías. No colisionan si el DJL va a `ejemplos/spl/matrices/`
y la librería a `ejemplos/core/_lib/matrices.asm`.

Ejemplos de actores (fuente en `spl/pruebas/actores/`, salidas en `spl/salidas/actores/`,
hoy **gitignored**):

| Ejemplo | Fuente | Artefactos hoy | Carpeta nueva |
|---|---|---|---|
| anillo, celda, celda_movil, cercania, semaforo, estres | `spl/pruebas/actores/<n>.djl` | `spl/salidas/actores/<n>.*` (`.asm,.pp.asm,.pp.djl,.obj,.hex,.lst,.m1.txt,.m2.txt`) | `ejemplos/spl/actores/<n>/` |
| falla_* (buzon, maquina, pila, referencia) | `spl/pruebas/actores/falla_*.djl` | `spl/salidas/actores/fallas/falla_*.*` | `ejemplos/spl/actores/fallas/` o carpeta por falla |
| errores_actores | `spl/pruebas/actores/errores_actores.djl` | `spl/salidas/actores/errores_actores.txt` | `ejemplos/spl/actores/errores_actores/` |

> Decisión de forma a confirmar en §E: los actores generan variantes con sufijo
> (`cercania_0`, `cercania_1`, `semaforo_0`, `semaforo_1`) y escenarios `fallas/`. La
> carpeta-por-ejemplo puede anidar esas variantes como subcarpetas
> (`ejemplos/spl/actores/cercania/{0,1}/`). **No decidido aquí; se marca como forma.**

**Nota importante sobre las fuentes DJL de prueba:** varias de estas fuentes `.djl` son
**a la vez** ejemplos (van a `ejemplos/spl/`) **y** casos de prueba del compilador/léxico
(los consume `compilar_y_probar.sh` y `referencia.py`). Dos opciones (confirmar en §E):
- (a) **La fuente vive en `ejemplos/spl/<n>/<n>.djl`** y las pruebas la referencian ahí
  (cambian las rutas de §D.4). Es lo coherente con "la fuente va en la carpeta del
  ejemplo".
- (b) **La fuente se duplica**: una copia canónica en `pruebas/compilador/` y otra en
  `ejemplos/spl/`. Peor (divergen). Se recomienda (a).

### B.3 Duplicados `.asm` entre core y SPL (ÚNICO punto a confirmar)

12 nombres coinciden entre `core/programas/` y `spl/programas/` y difieren **solo** en la
directiva de inclusión (verificado con grep):

| Nombre | core (`.incluir`) | spl (`#include`) |
|---|---|---|
| brun.asm | `:234 .incluir "fpu.asm"` | `:235 #include "fpu.asm"` |
| raiz.asm | `:139 .incluir "fpu.asm"` | `:140 #include "fpu.asm"` |
| caminos_grafo.asm | `:138/:139 #include matrices/vectores` | `:138/:139 #include matrices/vectores` (iguales) |
| mergesort.asm | `:111 #include "vectores.asm"` | `:111 #include "vectores.asm"` (iguales) |
| produccion_matricial.asm | `:148/:149 #include` | `:148/:149 #include` (iguales) |
| vectores, matrices, busqueda, factorial, fibonacci, perifericos, caminos_grafo, mergesort, produccion_matricial | **IDÉNTICOS** core==spl | (verificado con `diff`) |

Observación **verificada con `diff core/programas/<n>.asm spl/programas/<n>.asm`**:
- **9 de 12 son byte a byte idénticos** entre core y spl: `busqueda, factorial,
  fibonacci, perifericos, caminos_grafo, mergesort, produccion_matricial, vectores,
  matrices`. Para estos **no hay ambigüedad**: una sola copia sirve para ambos orígenes
  (el `#include` que ya usan lo resuelve el preprocesador por `-I`). Si se quiere, se
  puede tener una única copia compartida en lugar de duplicarla en `ejemplos/core` y
  `ejemplos/spl`.
- **3 difieren de verdad:** `brun.asm` (5 líneas), `raiz.asm` (7 líneas) y **`fpu.asm`
  (10 líneas)**. `brun`/`raiz` cambian la directiva de inclusión (`.incluir` en core vs
  `#include` en spl) y algo más alrededor; `fpu.asm` también difiere (p. ej. `.global`
  para el enlace por módulos del lado SPL). Para estos **sí hay dos variantes reales que
  conservar**.

`spl/programas` tiene además `actores.asm` y `djl.asm` que no están en core.

**Opciones a confirmar (NO se decide aquí):**
- **(O1) Conservar ambas variantes con sufijo distintivo** dentro de la carpeta del
  ejemplo: `ejemplos/core/raiz/raiz.asm` (con `.incluir`) y
  `ejemplos/spl/raiz/raiz.asm` (con `#include`). Como las carpetas por origen ya separan
  core y spl, **no hace falta sufijo**: cada variante vive en su rama (`ejemplos/core/`
  vs `ejemplos/spl/`) con su nombre natural. Esta es la opción que encaja con la regla
  uniforme y no pierde ninguna variante.
- **(O2) Unificar en una sola copia** adoptando `#include` en todo y ajustando el
  ensamblador de Python para que entienda `#include` (o preprocesando antes). Es la
  Fase 5 de riesgo alto de la propuesta previa; **no se recomienda en esta migración**.

**Recomendación de diseño:** O1 (cada origen mantiene su variante en su rama de
`ejemplos/`), que no pierde nada. Por el `diff` verificado, solo **3 archivos**
(`brun.asm`, `raiz.asm`, `fpu.asm`) tienen dos variantes reales a conservar; los otros 9
son idénticos. Confirmar con el usuario que acepta tener esos 3 en dos ramas
(`ejemplos/core/` y `ejemplos/spl/`) con sus diferencias, o si prefiere para los 9
idénticos una sola copia compartida.

### B.4 Recuento

- **Ejemplos del core:** 11 carpetas (+ `_lib/`, + posible `prueba/`).
- **Ejemplos del SPL/DJL:** 12 del compilador/léxico + actores (6 base + 4 fallas +
  errores_actores ≈ 11) = **~23** carpetas de ejemplo SPL.
- **Total carpetas-por-ejemplo:** **~34** (11 core + ~23 spl), más 2 `_lib/`.

---

## C) Mapeo exacto "de dónde a dónde" (usar `git mv`)

> Regla general: `git mv <ruta_actual> <ruta_nueva>` preserva historial. Para las salidas
> de `spl/salidas/` que hoy no se versionan (actores) o que son untracked, se **añaden**
> (`git add`) en su carpeta nueva tras regenerarlas (§E), no se `git mv`.

### C.1 Fuentes `.asm` del core → `ejemplos/core/<n>/`

| Ruta actual | Ruta nueva |
|---|---|
| `core/programas/fibonacci.asm` | `ejemplos/core/fibonacci/fibonacci.asm` |
| `core/programas/factorial.asm` | `ejemplos/core/factorial/factorial.asm` |
| `core/programas/busqueda.asm` | `ejemplos/core/busqueda/busqueda.asm` |
| `core/programas/raiz.asm` | `ejemplos/core/raiz/raiz.asm` |
| `core/programas/brun.asm` | `ejemplos/core/brun/brun.asm` |
| `core/programas/perifericos.asm` | `ejemplos/core/perifericos/perifericos.asm` |
| `core/programas/suma.asm` | `ejemplos/core/suma/suma.asm` |
| `core/programas/suma.bin` | `ejemplos/core/suma/suma.bin` |
| `core/programas/euclides.asm` | `ejemplos/core/euclides/euclides.asm` |
| `core/programas/caminos_grafo.asm` | `ejemplos/core/caminos_grafo/caminos_grafo.asm` |
| `core/programas/mergesort.asm` | `ejemplos/core/mergesort/mergesort.asm` |
| `core/programas/produccion_matricial.asm` | `ejemplos/core/produccion_matricial/produccion_matricial.asm` |
| `core/programas/fpu.asm` | `ejemplos/core/_lib/fpu.asm` (**ver §D.2: afecta includes**) |
| `core/programas/vectores.asm` | `ejemplos/core/_lib/vectores.asm` (**ver §D.2**) |
| `core/programas/matrices.asm` | `ejemplos/core/_lib/matrices.asm` (**ver §D.2**) |

### C.2 Artefactos del core `core/programas/compilados/` → `ejemplos/core/<n>/`

| Ruta actual | Ruta nueva |
|---|---|
| `core/programas/compilados/fibonacci.obj` | `ejemplos/core/fibonacci/fibonacci.obj` |
| `core/programas/compilados/fibonacci.hex` | `ejemplos/core/fibonacci/fibonacci.hex` |
| `core/programas/compilados/factorial.{obj,hex}` | `ejemplos/core/factorial/factorial.{obj,hex}` |
| `core/programas/compilados/busqueda.{obj,hex}` | `ejemplos/core/busqueda/busqueda.{obj,hex}` |
| `core/programas/compilados/raiz.{obj,hex}` | `ejemplos/core/raiz/raiz.{obj,hex}` |
| `core/programas/compilados/brun.{obj,hex}` | `ejemplos/core/brun/brun.{obj,hex}` |
| `core/programas/compilados/perifericos.{obj,hex}` | `ejemplos/core/perifericos/perifericos.{obj,hex}` |
| `core/programas/compilados/euclides.asm` | **a confirmar** (dup de euclides) → `ejemplos/core/euclides/` o descartar |
| `core/programas/compilados/prueba.asm` | **a confirmar** → `ejemplos/core/prueba/prueba.asm` o descartar |

### C.3 Fuentes `.asm` del SPL `spl/programas/` → `ejemplos/spl/<n>/` y `_lib/`

| Ruta actual | Ruta nueva |
|---|---|
| `spl/programas/brun.asm` | `ejemplos/spl/brun/brun.asm` |
| `spl/programas/raiz.asm` | `ejemplos/spl/raiz/raiz.asm` |
| `spl/programas/busqueda.asm` | `ejemplos/spl/busqueda/busqueda.asm` |
| `spl/programas/factorial.asm` | `ejemplos/spl/factorial/factorial.asm` |
| `spl/programas/fibonacci.asm` | `ejemplos/spl/fibonacci/fibonacci.asm` |
| `spl/programas/perifericos.asm` | `ejemplos/spl/perifericos/perifericos.asm` |
| `spl/programas/caminos_grafo.asm` | `ejemplos/spl/caminos_grafo/caminos_grafo.asm` |
| `spl/programas/mergesort.asm` | `ejemplos/spl/mergesort/mergesort.asm` |
| `spl/programas/produccion_matricial.asm` | `ejemplos/spl/produccion_matricial/produccion_matricial.asm` |
| `spl/programas/actores.asm` | `ejemplos/spl/actores/actores.asm` (librería base de actores) |
| `spl/programas/fpu.asm` | `ejemplos/spl/_lib/fpu.asm` (**#include; ver §D.3**) |
| `spl/programas/vectores.asm` | `ejemplos/spl/_lib/vectores.asm` (**ver §D.3**) |
| `spl/programas/matrices.asm` | `ejemplos/spl/_lib/matrices.asm` (**ver §D.3**) |
| `spl/programas/djl.asm` | `ejemplos/spl/_lib/djl.asm` (**lo incluye todo .asm generado por el compilador; ver §D.3**) |

> **ALTERNATIVA simétrica (recomendada):** en lugar de `ejemplos/core/_lib` y
> `ejemplos/spl/_lib`, mantener las librerías **junto a cada consumidor** en su carpeta de
> ejemplo (copia por ejemplo). Es más fiel a "todo junto" pero duplica `fpu.asm` en
> `brun/` y `raiz/`. `_lib/` evita la duplicación pero obliga a ajustar los `#include`
> (§D). **Punto de forma a confirmar.** Ver §D.2/§D.3 por el impacto exacto en includes.

### C.4 Fuentes DJL del compilador `spl/pruebas/compilador/` → `ejemplos/spl/<n>/`

| Ruta actual | Ruta nueva |
|---|---|
| `spl/pruebas/compilador/euclides.djl` + `euclides.entrada` | `ejemplos/spl/euclides/euclides.djl` + `.entrada` |
| `spl/pruebas/compilador/estadistica.djl` + `.entrada` | `ejemplos/spl/estadistica/estadistica.{djl,entrada}` |
| `spl/pruebas/compilador/estudiantes.djl` + `.entrada` | `ejemplos/spl/estudiantes/estudiantes.{djl,entrada}` |
| `spl/pruebas/compilador/primos.djl` | `ejemplos/spl/primos/primos.djl` |
| `spl/pruebas/compilador/recursion.djl` | `ejemplos/spl/recursion/recursion.djl` |
| `spl/pruebas/compilador/mcd.djl` | `ejemplos/spl/mcd/mcd.djl` |
| `spl/pruebas/compilador/matrices.djl` | `ejemplos/spl/matrices/matrices.djl` |
| `spl/pruebas/compilador/limites.djl` + `limites.esperado` | `ejemplos/spl/limites/limites.{djl,esperado}` |
| `spl/pruebas/compilador/sin_pila.djl` | `ejemplos/spl/sin_pila/sin_pila.djl` |
| `spl/pruebas/compilador/local_enorme.djl` | `ejemplos/spl/local_enorme/local_enorme.djl` |
| `spl/pruebas/djl/heron.djl` | `ejemplos/spl/heron/heron.djl` |
| `spl/pruebas/djl/matematicas.djl` | `ejemplos/spl/_lib/matematicas.djl` (lib incluida por heron) |
| `spl/hola_mundo/hola_mundo.djl` (+ artefactos) | `ejemplos/spl/hola_mundo/hola_mundo.*` |

> `errores_semanticos.djl`, `errores_sintacticos.djl`, `referencia.py` NO son ejemplos:
> son **casos de prueba** → van a `pruebas/compilador/` (§C.6). `estudiantes.djl` y
> `matrices.djl` existen a la vez en `pruebas/djl/` (léxico, Taller 01) y
> `pruebas/compilador/`: confirmar si es el mismo ejemplo reutilizado o dos fuentes
> distintas (`diff`), para no duplicar.

### C.5 Salidas del SPL `spl/salidas/**` → `ejemplos/spl/<n>/`

Todas las salidas por ejemplo (`<n>.pp.djl`, `<n>.asm`, `<n>.pp.asm`, `<n>.obj`,
`<n>.hex`, `<n>.lst`, `<n>.txt`, `<n>.err`, `<n>.python.txt`, `<n>.escritorio`,
`<n>.m1.txt`, `<n>.m2.txt`) se regeneran (§E) en la carpeta del ejemplo. Para preservar
historial donde hoy están versionadas (todo `spl/salidas/` salvo `actores/`), se puede
`git mv` las existentes; las untracked (estadistica, euclides, f1, f2, mcd, primos
sueltas en raíz de `spl/salidas/`) se regeneran y se `git add`.

> `spl/salidas/f1.*`, `f2.*`, `brun_1000.*`, `raiz_1000/5000/3000.*`, `brun_enlazado.obj`,
> `raiz_enlazado.obj`, `enlace_errores.txt`, `*.lex`, `*.tok`: son **salidas de pruebas de
> etapa** (enlazador, léxico), no de un ejemplo de usuario. Confirmar si van a
> `ejemplos/spl/<n>/` o a una carpeta de artefactos de prueba (p. ej.
> `pruebas/<etapa>/salidas/`). **Marcado como forma.**

### C.6 Pruebas → `pruebas/<componente>/`

| Ruta actual | Ruta nueva |
|---|---|
| `core/pruebas_componentes.py` | `pruebas/emulador/pruebas_componentes.py` |
| `core/pruebas_fpu.py` | `pruebas/fpu/pruebas_fpu.py` |
| `core/pruebas_red.py` | `pruebas/red/pruebas_red.py` |
| `core/pruebas_tarea9.py` | `pruebas/ensamblador/pruebas_tarea9.py` |
| `core/pruebas_tarea17.py` | `pruebas/ensamblador/pruebas_tarea17.py` |
| `core/pruebas_tarea29.py` | `pruebas/ensamblador/pruebas_tarea29.py` |
| `spl/verificar.py` | `pruebas/ensamblador/verificar.py` |
| `core/correr_tarea17.py` | `herramientas/correr_tarea17.py` |
| `core/compilar_ejemplos.py` | `herramientas/compilar_ejemplos.py` |
| `spl/pruebas/asm/{doble_inclusion,errores,usa_fpu}.asm` | `pruebas/ensamblador/asm/` |
| `spl/pruebas/preprocesador/*.djl` | `pruebas/preprocesador/` |
| `spl/pruebas/enlazador/{brun_mod,raiz_mod}.asm` | `pruebas/enlazador/` |
| `spl/pruebas/obj/malo.obj` | `pruebas/enlazador/obj/malo.obj` |
| `spl/pruebas/djl/errores.djl` | `pruebas/lexico/errores.djl` |
| `spl/pruebas/compilador/{errores_semanticos,errores_sintacticos}.djl` | `pruebas/compilador/` |
| `spl/pruebas/compilador/referencia.py` | `pruebas/compilador/referencia.py` |
| `spl/pruebas/actores/*.djl` + `verificar_actores.py` | `pruebas/actores/` (fuentes de ejemplo a `ejemplos/spl/actores/`; ver nota B.2) |
| `spl/gramatica/{djl.ebnf,verificar_ebnf.py}` | `pruebas/gramatica/` (o se deja en `spl/gramatica/`) |
| `spl/compilar_y_probar.sh` | `pruebas/compilar_y_probar.sh` (o se deja en `spl/`; §A nota) |

---

## D) Referencias de código a actualizar (por archivo:línea)

Verificadas contra el código actual. Convención crítica: el ensamblador de Python
(`core/dj64/ensamblador.py`) resuelve `.incluir` **relativo al directorio del archivo
fuente** (o al dir que se le pasa en `leer_texto(texto, dir)`), y el preprocesador FLEX
resuelve `#include` relativo al archivo y a las carpetas `-I`. Por eso **las librerías
deben quedar junto a los fuentes que las incluyen, o hay que ajustar cada ruta**.

### D.1 Salidas (pasan a carpeta-por-ejemplo)

`spl/spl.sh` escribe hoy a `SALIDA="$AQUI/salidas"` con nombres `<SALIDA>/<NOMBRE>.ext`.
Para la variante todo-junto, la salida de un ejemplo debe ir a la carpeta del ejemplo. Dos
caminos:
- **(camino simple, recomendado)** no cambiar `spl.sh` por dentro; **invocarlo con `-o`**
  apuntando a la carpeta del ejemplo: `./spl.sh -o ejemplos/spl/<n> ejemplos/spl/<n>/<n>.djl`.
  `spl.sh` ya acepta `-o carpeta` (líneas 47, `SALIDA=$OPTARG`) y escribe todos los
  artefactos con `$NOMBRE` = basename de la fuente. Quien cambia es el **runner**
  (`compilar_y_probar.sh`) y las herramientas, no `spl.sh`.

| Archivo:línea | Qué apunta hoy | Cambio |
|---|---|---|
| `spl/spl.sh:48` | `SALIDA="$AQUI/salidas"` (valor por defecto) | opcional: cambiar default o dejarlo y pasar siempre `-o` |
| `spl/spl.sh:106-108` | `$SALIDA/$NOMBRE.pp.asm /.obj /.hex` | sin cambio si se usa `-o` |
| `spl/spl.sh:111-112` | `$SALIDA/$NOMBRE.pp.djl /.asm` | sin cambio si se usa `-o` |
| `spl/spl.sh:144` | `$SALIDA/$NOMBRE` prefijo para `correr_red` (.m1/.m2) | sin cambio si se usa `-o` |
| `spl/compilar_y_probar.sh:30` | `S=salidas` | cambiar a escribir en `ejemplos/spl/<n>/` por ejemplo (ver §E) |
| `spl/compilar_y_probar.sh:78` | `./preprocesador programas/$p.asm $S/$p.pp.asm` | ruta de fuente → `ejemplos/.../<p>.asm`; salida → carpeta del ejemplo |
| `spl/compilar_y_probar.sh:132,142,146…` | `$S/<p>.*`, `$SC=$S/compilador` | reescribir destinos a `ejemplos/spl/<p>/` |
| `spl/compilar_y_probar.sh:189` | `./spl.sh -o $SC/taller01 …` | `-o ejemplos/spl/<p>` |
| `core/compilar_ejemplos.py:15` | `DESTINO = AQUI/'programas'/'compilados'` | `ejemplos/core/<n>/` (una carpeta por nombre) |
| `core/compilar_ejemplos.py:22,25` | `DESTINO/<nombre>.obj /.hex` | `ejemplos/core/<nombre>/<nombre>.{obj,hex}` |
| `core/emulador.py:130` | default `AQUI/'programas'/'compilados'/<n>.obj` | `ejemplos/core/<n>/<n>.obj` |
| `core/pruebas_tarea9.py:144` | `AQUI/'programas'/'compilados'/<p>.hex` | `ejemplos/core/<p>/<p>.hex` (nueva ruta tras mover la prueba) |
| `spl/verificar.py:41` | `SALIDAS = AQUI/'salidas'` | leer de `ejemplos/spl/<p>/` (ver §D.4) |
| `spl/verificar.py:57,62` | `SALIDAS/<p>.pp.asm`, `<p>.obj` | `ejemplos/spl/<p>/<p>.{pp.asm,obj}` |
| `spl/pruebas/actores/verificar_actores.py:17` | `SPL/'salidas'/'actores'` | `ejemplos/spl/actores/` |
| `verificar_actores.py:30,36,135,143,161` | `SALIDA/...`, `-o carpeta` | carpeta del ejemplo de actores |

### D.2 Fuentes `.asm` del core (al mover a `ejemplos/core/`)

| Archivo:línea | Apunta hoy | Cambio |
|---|---|---|
| `core/compilar_ejemplos.py:20` | `AQUI/'programas'/<n>.asm` | `ejemplos/core/<n>/<n>.asm` |
| `core/correr_tarea17.py:33` | `AQUI/'programas'/<p>.asm` | `ejemplos/core/<p>/<p>.asm` |
| `core/emulador.py:69` | `AQUI/'programas'/<texto>` | nueva base `ejemplos/core/` (ruta por ejemplo) |
| `core/emulador.py:223` | `AQUI/'programas'/<nombre>.asm` | `ejemplos/core/<nombre>/<nombre>.asm` |
| `core/pruebas_componentes.py:32` | `AQUI/'programas'/<n>.asm` | `ejemplos/core/<n>/<n>.asm` (y `AQUI` cambia al mover la prueba) |
| `core/pruebas_fpu.py:48,194` | `AQUI/'programas'` como dir base para `.incluir "fpu.asm"` | debe apuntar al dir que contenga `fpu.asm` (ver §D.2-includes) |
| `core/pruebas_tarea9.py:60` | `AQUI/'programas'/<p>.asm` | `ejemplos/core/<p>/<p>.asm` |
| `core/pruebas_tarea29.py:62` | `DIR_PROGRAMAS = AQUI/'programas'` (usado :95,:149,:525,:689,:742) | base `ejemplos/core/` + dir de `_lib` para `.incluir` |
| `core/gui/app.py:776` | `DIRECTORIO_CORE/'programas'/EJEMPLOS[...]` | `ejemplos/core/<n>/<n>.asm` (el menú de ejemplos) |
| `core/gui/app.py:44-48` | nombres `factorial.asm`… | el valor del dict pasa a ruta relativa `fibonacci/fibonacci.asm` o se arma con join |

**Includes internos del core (lo más frágil — documentado por ejemplo):**
- `ejemplos/core/brun/brun.asm:234` → `.incluir "fpu.asm"`: el ensamblador de Python busca
  `fpu.asm` en el **dir de brun.asm**. Si `fpu.asm` va a `ejemplos/core/_lib/`, **se
  rompe** salvo que: (a) se copie `fpu.asm` a `ejemplos/core/brun/`, o (b) se cambie la
  línea a `.incluir "../_lib/fpu.asm"`, o (c) la prueba pase el dir `_lib` como base.
- `ejemplos/core/raiz/raiz.asm:139` → `.incluir "fpu.asm"`: idéntico a brun.
- `ejemplos/core/caminos_grafo/caminos_grafo.asm:138,139` → `#include "matrices.asm"`,
  `"vectores.asm"`: mismas tres opciones (copiar a la carpeta, `../_lib/…`, o `-I`).
- `ejemplos/core/mergesort/mergesort.asm:111` → `#include "vectores.asm"`: ídem.
- `ejemplos/core/produccion_matricial/produccion_matricial.asm:148,149` → `matrices.asm`,
  `vectores.asm`: ídem.

**Recomendación:** para el core, **copiar cada librería a la carpeta del ejemplo que la
usa** (fpu.asm en `brun/` y `raiz/`; vectores/matrices en los tres consumidores). Es la
opción más fiel a "todo junto" y **no toca ninguna línea `.incluir/#include`**; el costo
es duplicar 3 librerías pequeñas. Si se prefiere `_lib/`, hay que editar las 7 líneas de
inclusión y/o el dir base que pasan `pruebas_fpu.py` y `pruebas_tarea29.py`.

### D.3 Fuentes `.asm`/`.djl` del SPL (al mover a `ejemplos/spl/`)

| Archivo:línea | Apunta hoy | Cambio |
|---|---|---|
| `spl/spl.sh:122` | `-I "$AQUI/programas"` (carpeta de includes del preprocesador) | `-I ejemplos/spl/_lib` (y/o la carpeta del ejemplo) |
| `spl/compilar_y_probar.sh:78` | `./preprocesador programas/$p.asm …` | `ejemplos/spl/<p>/<p>.asm` |
| `core/gui/app.py:42` | `PROGRAMAS_SPL = DIRECTORIO_SPL/'programas'` (usado :673 como `-I`) | `ejemplos/spl/_lib` (o donde queden las libs del SPL) |

**Includes internos del SPL:**
- `ejemplos/spl/brun/brun.asm:235`, `ejemplos/spl/raiz/raiz.asm:140`,
  `ejemplos/spl/_lib/djl.asm:23` → `#include "fpu.asm"`.
- `caminos_grafo.asm:138`, `produccion_matricial.asm:148` → `#include "matrices.asm"`.
- `caminos_grafo.asm:139`, `mergesort.asm:111`, `produccion_matricial.asm:149` →
  `#include "vectores.asm"`.
- **`djl.asm` lo incluye TODO `.asm` que genera el compilador** (trae la FPU). `spl.sh`
  resuelve ese `#include "djl.asm"` con `-I "$AQUI/programas"` (línea 122). Si `djl.asm`
  va a `ejemplos/spl/_lib/`, hay que cambiar ese `-I` a `ejemplos/spl/_lib` **o se rompe
  la compilación de todos los `.djl`**. Igual en `core/gui/app.py:673` (la GUI pasa
  `PROGRAMAS_SPL` como `-I` justo para resolver `djl.asm`).

**Recomendación SPL:** como el `#include` del preprocesador FLEX **sí** respeta `-I`,
aquí **sí conviene `ejemplos/spl/_lib/`** (fpu, vectores, matrices, djl, matematicas) y
apuntar los dos `-I` (`spl.sh:122`, `app.py:673`) y el `-I` interno a esa carpeta. No hay
que editar las líneas `#include` de los fuentes (el `-I` las resuelve). Esto es más limpio
que en el core (donde `.incluir` no tiene `-I`).

### D.4 Fuentes de prueba (al mover a `pruebas/<componente>/`)

Rutas relativas en `spl/compilar_y_probar.sh` (ejecuta desde `spl/`):

| Línea | Apunta hoy | Cambio |
|---|---|---|
| `:59` | `pruebas/djl/heron.djl` | `ejemplos/spl/heron/heron.djl` (fuente es ejemplo) o `pruebas/lexico/` |
| `:63,66,70` | `pruebas/preprocesador/{ciclo_a,errores,guarda}.djl` | `pruebas/preprocesador/...` (si runner queda en `spl/`, ajustar ruta relativa) |
| `:82` | `pruebas/enlazador/$p.asm` | `pruebas/enlazador/...` |
| `:90` | `pruebas/asm/errores.asm` | `pruebas/ensamblador/asm/errores.asm` |
| `:124` | `pruebas/obj/malo.obj` | `pruebas/enlazador/obj/malo.obj` |
| `:130,135,189` | `pruebas/djl/$p.djl` | `ejemplos/spl/<p>/<p>.djl` |
| `:202,209,216,217` | `pruebas/compilador/...`, `pruebas/djl/errores.djl` | `pruebas/compilador/...`, `pruebas/lexico/errores.djl` |
| `:222` | `gramatica/verificar_ebnf.py gramatica/djl.ebnf` | `pruebas/gramatica/...` (o dejar `spl/gramatica/`) |
| `:236` | `../core/pruebas_red.py` | `../pruebas/red/pruebas_red.py` |
| `:238,239` | `pruebas/actores/verificar_actores.py` | `../pruebas/actores/verificar_actores.py` |

Referencias en Python (cambian porque cambia la profundidad de carpeta → cambia `AQUI`/`..`):

| Archivo:línea | Apunta hoy | Nota |
|---|---|---|
| `core/pruebas_tarea29.py:63` | `DIR_SPL = AQUI/'..'/'spl'` | tras mover a `pruebas/ensamblador/`, `AQUI` baja 2 niveles: recalcular `DIR_SPL` y `DIR_PROGRAMAS` |
| `core/pruebas_tarea29.py:78,83,86` | `DIR_SPL/'preprocesador'`, `.l`, `.yy.c` | `spl/` no se mueve: solo recalcular la base |
| `core/pruebas_tarea29.py:760` | `DIR_SPL/'pruebas'/'preprocesador'/'ciclo_a.djl'` | → `pruebas/preprocesador/ciclo_a.djl` |
| `spl/verificar.py:24,27` | `AQUI`, `CORE = AQUI/'..'/'core'` | tras mover a `pruebas/ensamblador/`, recalcular `CORE` (sube a raíz y entra a `core`) |
| `spl/verificar.py:35` | `CORE/'gui'/'cargador_archivos.py'` | sin cambio si `core/gui` no se mueve, solo recalcular `CORE` |
| `spl/correr_dj64.py:25-28` | `AQUI`, `CORE = AQUI/'..'/'core'` | `correr_dj64.py` **se queda en `spl/`** → sin cambio |
| `spl/correr_red.py:21-22` | `AQUI/'correr_dj64.py'` | se queda en `spl/` → sin cambio |
| `verificar_actores.py:15-17` | `AQUI`, `SPL = AQUI/'..'/'..'`, `SALIDA=SPL/'salidas'/'actores'` | tras mover a `pruebas/actores/`, recalcular `SPL` (sube a raíz, entra a `spl`) y `SALIDA` → `ejemplos/spl/actores/` |
| `verificar_actores.py:30` | invoca `SPL/'spl.sh'` | `spl.sh` se queda en `spl/` → ruta OK si `SPL` bien recalculado |
| `verificar_actores.py:159` (aprox) | `SPL/'compilador'` (binario) | binario se queda en `spl/` → OK |

**Includes internos de prueba (rutas relativas frágiles):**
- `pruebas/ensamblador/asm/doble_inclusion.asm:25`, `usa_fpu.asm:3`:
  `#include "../../programas/fpu.asm"` → cambia a la nueva ubicación de `fpu.asm`
  (`ejemplos/spl/_lib/fpu.asm`): editar el `#include` o pasar `-I`.
- `doble_inclusion.asm:26`: `#include "usa_fpu.asm"` (mismo dir) → OK si viajan juntos.
- `pruebas/preprocesador/guarda.djl:5,7`, `usa_matematicas.djl:2`:
  `#include "../djl/matematicas.djl"` → `matematicas.djl` se mueve a `ejemplos/spl/_lib/`;
  ajustar a `../../ejemplos/spl/_lib/matematicas.djl` o pasar `-I`.
- `ejemplos/spl/heron/heron.djl:2`: `#include "matematicas.djl"` → necesita `matematicas.djl`
  en el mismo dir o por `-I ejemplos/spl/_lib`.
- `pruebas/preprocesador/ciclo_a.djl:2` ↔ `ciclo_b.djl:2` se incluyen entre sí (mismo dir) → OK si viajan juntos.

### D.5 Binarios / fuentes FLEX-Bison-C: **NO se mueven**

Se deja `spl/*.l`, `compilador.y`, `semantico.c`, `generador.c`, `djl.h` en `spl/`.
Por eso **no cambian** `spl/spl.sh:81-97,122`, `compilar_y_probar.sh:45-55`,
`core/gui/app.py:40-41` (`PREPROCESADOR_SPL`, `COMPILADOR_SPL`),
`core/pruebas_tarea29.py:78-88` ni los `#include "djl.h"` de `compilador.y:29,41`.
Esto reduce mucho el riesgo. (Si en el futuro se mueven a `spl/compilador/`, aplica la §4.5
de `PROPUESTA_REORGANIZACION.md`.)

### D.6 Constantes raíz a editar primero

- `core/gui/app.py:37-48`: `DIRECTORIO_CORE/RAIZ/SPL`, `PROGRAMAS_SPL`, `EJEMPLOS`
  (apuntar a `ejemplos/`). `PREPROCESADOR_SPL`/`COMPILADOR_SPL` no cambian.
- `core/pruebas_tarea29.py:61-63`, `spl/verificar.py:24-27,41`, `verificar_actores.py:15-17`.
- `core/compilar_ejemplos.py:14-15`, `core/emulador.py:25` (base `AQUI` + nueva base de ejemplos).
- `spl/spl.sh:48,122`, `spl/compilar_y_probar.sh:30` (+ todas las de §D.1/§D.4).

**Recuento de puntos de ruta a actualizar:** ~**50–55** en total (coincide con el orden
de magnitud del reporte previo), de los cuales ~**12** son líneas de inclusión relativa
`#include`/`.incluir` que solo se tocan si se usa `_lib/` en el core (se evitan copiando
las libs del core a cada carpeta). Si se adopta la recomendación (core = copiar libs a
cada carpeta; SPL = `_lib` resuelto por `-I`), los puntos de edición bajan a ~**40** y
**ninguna** línea `.incluir` del core se toca.

---

## E) Plan de ejecución por fases (menor a mayor riesgo)

Siempre `git mv` para preservar historial. Al final de cada fase, correr la suite y
confirmar que está verde antes de seguir.

**Fase 0 — Preparar (riesgo nulo, sin mover código).**
- Crear el esqueleto de carpetas vacías de `ejemplos/` y `pruebas/` (con `.gitkeep`).
- `diff -r core/programas spl/programas` para confirmar qué `.asm` difieren de verdad
  (solo `brun`/`raiz` por `.incluir` vs `#include`, según grep) y resolver el único punto
  a confirmar (§B.3).
- Verificación: `git status` limpio salvo las carpetas nuevas.

**Fase 1 — Mover las PRUEBAS por componente (riesgo medio).**
- `git mv` de §C.6 (core/pruebas_*.py, verificar.py, datos de prueba por componente).
- Recalcular `AQUI`/`CORE`/`DIR_SPL`/`SPL` en los archivos movidos (§D.4, §D.6).
- Actualizar `compilar_y_probar.sh:236,238,239` (`../pruebas/red/…`, `../pruebas/actores/…`).
- **Verificación:** correr cada suite movida de forma aislada:
  `python3 pruebas/emulador/pruebas_componentes.py`, `…/fpu/pruebas_fpu.py`,
  `…/red/pruebas_red.py`, `…/ensamblador/pruebas_tarea9.py`, `…tarea17.py`, `…tarea29.py`.
  Todas deben pasar. (Aún leen de `core/programas/` porque los ejemplos no se han movido.)

**Fase 2 — Mover los EJEMPLOS del core a `ejemplos/core/<n>/` (riesgo medio-alto por includes).**
- `git mv` de §C.1 y §C.2. Copiar las librerías (`fpu/vectores/matrices`) a cada carpeta
  de ejemplo que las incluye (recomendación §D.2) **o** a `ejemplos/core/_lib/` y editar
  las 7 líneas de inclusión.
- Actualizar `core/compilar_ejemplos.py`, `core/emulador.py`, `core/gui/app.py:44-48,776`,
  y las pruebas del ensamblador/FPU que leen `programas/` (§D.2).
- **REGENERAR salidas del core:** `python3 herramientas/compilar_ejemplos.py` (tras
  ajustar `DESTINO` a `ejemplos/core/<n>/`). Esto repuebla los `.obj/.hex` junto a cada
  `.asm`. `git add ejemplos/core`.
- **Verificación:** `pruebas/ensamblador/pruebas_tarea9.py` (lee `.hex` regenerado),
  `pruebas_tarea17.py`, `pruebas_tarea29.py`, `pruebas/fpu/pruebas_fpu.py`,
  `pruebas/emulador/pruebas_componentes.py`. Abrir la GUI y cargar un ejemplo del menú.

**Fase 3 — Mover los EJEMPLOS del SPL/DJL a `ejemplos/spl/<n>/` (riesgo medio-alto).**
- `git mv` de §C.3 (fuentes .asm SPL → ejemplos + `_lib`), §C.4 (fuentes .djl),
  §C.5 (salidas versionadas que convenga preservar).
- Mover las libs del SPL a `ejemplos/spl/_lib/` y apuntar `-I`: `spl/spl.sh:122`,
  `core/gui/app.py:42/673`, y los includes de prueba (§D.3, §D.4).
- Reescribir en `compilar_y_probar.sh` las rutas de fuente y los destinos `-o` para que
  cada ejemplo escriba en `ejemplos/spl/<n>/` (§D.1, §D.4).
- Actualizar `spl/verificar.py` (`SALIDAS` → `ejemplos/spl/<p>/`) y `verificar_actores.py`
  (`SALIDA` → `ejemplos/spl/actores/`).
- **REGENERAR salidas del SPL:** `cd spl && ./compilar_y_probar.sh` (o invocar `spl.sh -o
  ejemplos/spl/<n> ejemplos/spl/<n>/<n>.djl` por ejemplo). Esto puebla cada carpeta con
  `.pp.djl/.asm/.pp.asm/.obj/.hex/.lst` (+ `.m1/.m2.txt` para actores). `git add ejemplos/spl`.
- **Verificación:** `./compilar_y_probar.sh` debe terminar con "Pruebas que fallaron: 0".
  En especial §2b (verificar.py ensamblador palabra por palabra) y §6a (pantalla idéntica
  a Python) no deben romperse.

**Fase 4 — Limpieza (riesgo bajo).**
- Borrar carpetas vacías `core/programas/`, `core/programas/compilados/`, `spl/programas/`,
  `spl/salidas/`, `spl/pruebas/` (solo si quedaron vacías tras los `git mv`).
- Ajustar `.gitignore`: **quitar** la exclusión de `spl/salidas/actores/` (ahora las
  salidas de actores se versionan dentro de `ejemplos/spl/actores/`), ya que la decisión
  es versionar todo junto.
- **Verificación final:** correr TODA la batería:
  - `for s in emulador/pruebas_componentes fpu/pruebas_fpu red/pruebas_red \
     ensamblador/pruebas_tarea9 ensamblador/pruebas_tarea17 ensamblador/pruebas_tarea29; \
     do python3 pruebas/$s.py; done`
  - `cd spl && ./compilar_y_probar.sh`
  - `git status` debe mostrar solo cambios esperados; `git log --follow` sobre un par de
    archivos movidos debe conservar el historial.

**Regla de regeneración (resumen):** tras mover, las salidas se repueblan corriendo
`herramientas/compilar_ejemplos.py` (core) y `spl/compilar_y_probar.sh` / `spl.sh -o`
(SPL). Como la decisión es versionarlas, se hace `git add` de las carpetas de ejemplo y se
confirma que coinciden con lo que verifican las suites.

---

## F) Riesgos y qué NO mover

- **NO cambiar el formato ni el contenido de los `.obj` del Taller 1.**
  `pruebas/ensamblador/verificar.py` compara el `.obj` del ensamblador FLEX palabra por
  palabra contra el de Python (`lineas_canonicas`, `generar_objeto`). Mover archivos está
  bien; alterar su contenido/formato rompería la verificación. Al regenerar, el `.obj`
  debe salir idéntico.
- **`fpu.asm` y sus consumidores (brun, raiz, djl.asm).** Es lo más frágil: el
  ensamblador de Python resuelve `.incluir "fpu.asm"` relativo al dir del fuente (no tiene
  `-I`). Si se mueve a `_lib/` sin ajustar, el ensamblado de `brun`/`raiz` del core
  **falla silenciosamente** al no encontrar `fpu.asm`. Mitigación: copiar `fpu.asm` a
  `ejemplos/core/brun/` y `ejemplos/core/raiz/` (no editar `.incluir`). En el SPL,
  `fpu.asm`/`djl.asm` sí se resuelven por `-I`, así que `_lib` + `-I` basta.
- **`fpu.asm` conserva sus `.global`** (lo usa la prueba del enlazador de varios módulos,
  `pruebas/enlazador/`). No quitar esas directivas al mover.
- **Nombres que la GUI espera.** `core/gui/app.py:44-48` referencia `factorial.asm`,
  `fibonacci.asm`, `busqueda.asm`, `raiz.asm`, `brun.asm`. Mover de carpeta exige
  actualizar el dict y `:776`; **no renombrar** los archivos.
- **`spl.sh`, `compilar_y_probar.sh`, `correr_dj64.py`, `correr_red.py`, binarios FLEX/
  Bison/C: NO se mueven** en esta migración (reduce ~15 puntos de riesgo). Solo cambian
  las rutas de salida y de fuentes de ejemplo.
- **Actores ya gitignored.** Hoy `.gitignore` excluye `spl/salidas/actores/`. Con la
  decisión todo-junto-versionado, hay que **dejar de ignorarlas** para que entren a git en
  `ejemplos/spl/actores/`. Confirmar que esto es lo querido (son salidas no deterministas
  entre corridas: las pantallas intercaladas de dos máquinas varían; versionarlas hará
  ruido en los diffs). **Punto de forma a vigilar**, aunque la decisión general es
  versionar.
- **Fuentes DJL que son a la vez ejemplo y caso de prueba.** Si la fuente vive en
  `ejemplos/spl/<n>/` (recomendado), las pruebas la referencian desde ahí; no duplicar.

---

## G) Acoplamiento con la GUI (futuro: probar etapas del SPL)

Según `DISENO_GUI_ETAPAS_SPL.md`, la GUI ejecutará las etapas del SPL por subprocess con
rutas derivadas de `__file__` (`core/gui/app.py:38-42`) y escribirá intermedios en una
carpeta temporal. El propio diseño señala (§Riesgos, "Acoplamiento con las rutas") que si
`spl/` se reorganiza, hay **un solo lugar** que ajustar: las constantes de ruta. Para que
la extensión futura **no haya que rehacerla**, la GUI debe conocer estas rutas nuevas:

| Constante GUI (hoy) | Valor hoy | Valor tras la migración |
|---|---|---|
| `PREPROCESADOR_SPL` (`app.py:40`) | `spl/preprocesador` | **sin cambio** (binarios se quedan en `spl/`) |
| `COMPILADOR_SPL` (`app.py:41`) | `spl/compilador` | **sin cambio** |
| `PROGRAMAS_SPL` (`app.py:42`, usado como `-I` en `:673`) | `spl/programas` | **`ejemplos/spl/_lib`** (donde quedan `djl.asm`, `fpu.asm`, …) |
| `EJEMPLOS` (`app.py:44-48`) + `:776` | `core/programas/<n>.asm` | **`ejemplos/core/<n>/<n>.asm`** |
| (nuevas, aún no existen) `ENSAMBLADOR_SPL`, `ENLAZADOR_SPL`, `LEXICO_SPL` | — | `spl/ensamblador`, `spl/enlazador`, `spl/lexico` (binarios, sin cambio de ubicación) |
| (nueva) base de ejemplos para el selector de la GUI | — | **`DIRECTORIO_RAIZ/'ejemplos'`** (core y spl) |

Recomendaciones para dejar el terreno listo:
1. **Centralizar todas las rutas del SPL/ejemplos en un bloque de constantes** (ya están
   juntas en `app.py:37-42`): añadir `DIRECTORIO_EJEMPLOS = DIRECTORIO_RAIZ/'ejemplos'`,
   `LIB_SPL = DIRECTORIO_EJEMPLOS/'spl'/'_lib'`, y los binarios faltantes. Así la futura
   "Probar etapa SPL" reutiliza estas constantes sin rutas sueltas.
2. **El `-I` del preprocesador** (`app.py:673`) debe apuntar a `ejemplos/spl/_lib` para
   seguir resolviendo `#include "djl.asm"` al cargar `.djl`. Es el único punto funcional
   que cambia para la GUI actual.
3. **Selector de ejemplos por carpeta:** como cada ejemplo ya es una carpeta con todas sus
   extensiones, la futura GUI puede listar `ejemplos/{core,spl}/*/` y ofrecer, por ejemplo,
   abrir el `.djl`, el `.asm` o el `.obj` del mismo ejemplo, y mostrar el artefacto de cada
   etapa leyéndolo de la propia carpeta. La convención de nombres de §A hace esto trivial.
4. **Preparado para `.djl` del core:** cuando en el futuro `ejemplos/core/<n>/` tenga su
   `<n>.djl`, la GUI podrá ofrecer la cadena completa (djl→pp.djl→asm→…) sobre el mismo
   ejemplo sin cambios estructurales, porque la carpeta ya admite esos nombres.

---

## Resumen

- **Árbol objetivo:** dos raíces nuevas, `ejemplos/` (una carpeta por ejemplo, fuente +
  todos los artefactos juntos y versionados, dividida en `ejemplos/core/` y
  `ejemplos/spl/` con `_lib/` para librerías compartidas) y `pruebas/` (una carpeta por
  componente/etapa: emulador, fpu, red, ensamblador, preprocesador, enlazador, lexico,
  compilador, actores, gramatica, + el runner). El código del emulador (`core/dj64`,
  `core/gui`, `emulador.py`) y del compilador (`spl/*.l/.y/.c/.h`, `spl.sh`,
  `compilar_y_probar.sh`, `correr_dj64.py`, `correr_red.py`) **no cambia de ubicación**.
  Convención de nombres uniforme core+SPL, lista para recibir `<ejemplo>.djl` /
  `<ejemplo>.pp.djl` en el futuro sin reestructurar.
- **Cuántos ejemplos / carpetas-por-ejemplo:** ~**34** carpetas de ejemplo (**11** del
  core + ~**23** del SPL/DJL), más **2** carpetas `_lib/`.
- **Referencias de código a actualizar:** ~**50–55** puntos en total; ~**40** si se adopta
  la recomendación (copiar las libs del core a cada carpeta de ejemplo para no tocar
  ninguna línea `.incluir`, y usar `ejemplos/spl/_lib` + `-I` para el SPL). Reparto:
  salidas (§D.1, ~14), fuentes core (§D.2, ~10 + includes), fuentes SPL (§D.3, ~3 +
  includes), pruebas (§D.4, ~20), constantes raíz (§D.6). Los binarios FLEX/Bison/C y sus
  scripts no se mueven, lo que evita ~15 puntos frágiles.
- **Puntos que el usuario aún debe confirmar:**
  1. **(único realmente abierto)** Trato de los `.asm` duplicados entre
     `core/programas` y `spl/programas`. Verificado con `diff`: **9 de 12 son idénticos**
     (busqueda, factorial, fibonacci, perifericos, caminos_grafo, mergesort,
     produccion_matricial, vectores, matrices) y **3 difieren de verdad** (`brun`,
     `raiz`, `fpu`). Recomendación: **conservar las 3 variantes reales**, cada una en su
     rama (`ejemplos/core/` y `ejemplos/spl/`); para las 9 idénticas, una sola copia
     compartida o duplicarlas (indiferente). ¿Se acepta, o se quiere unificar también las
     3 que difieren en una sola copia (riesgo alto)?
  2. **Forma de las librerías compartidas:** core = copiar `fpu/vectores/matrices` a cada
     carpeta de ejemplo (fiel a "todo junto", no toca `.incluir`) vs. `ejemplos/core/_lib`
     (editar 7 includes). ¿Cuál se prefiere?
  3. **Salidas de actores versionadas:** hoy están gitignored y son no deterministas
     (pantallas intercaladas de dos máquinas). La decisión general es versionar todo
     junto; ¿se confirma versionar también las de actores pese al ruido en los diffs?
     Relacionado: forma de las variantes `cercania_0/1`, `semaforo_0/1`, `fallas/`.
  4. **Sueltos a ubicar:** `core/programas/compilados/{euclides.asm, prueba.asm}` y las
     salidas de prueba de etapa (`f1/f2`, `*_1000/5000/3000`, `*_enlazado.obj`, `*.lex`,
     `*.tok`): ¿van a una carpeta de ejemplo o a `pruebas/<etapa>/salidas/`?

*Reporte generado en modo solo-lectura; no se movió, creó ni borró ningún archivo de
código, prueba o salida.*
