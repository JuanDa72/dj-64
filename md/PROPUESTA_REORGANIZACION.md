# Propuesta de reorganización del repositorio DJ-64 / SPL / DJL

**Alcance de este documento:** diagnóstico y propuesta. No se ha movido, renombrado,
creado ni borrado ningún archivo de código o prueba. Lo único que se escribe es este
reporte. Todo lo que sigue describe cambios *propuestos*; nada está ejecutado.

Rama: `main`, tras el merge `6363609` (actores + red + mejoras de GUI).

---

## 1. Inventario real de la estructura actual

Totales de archivos **versionados** (`git ls-files`): `core/` = 64, `spl/` = 240.
Conteo por extensión (core + spl, solo tracked): 74 `.asm`, 51 `.djl`, 35 `.obj`,
32 `.py`, 28 `.txt`, 28 `.hex`, 13 `.lst`, 10 `.err`, 4 `.lex`, 4 `.l`, 3 `.tok`,
3 `.pdf`, 3 `.entrada`, 2 `.tex`, 2 `.md`, 2 `.sh`, 2 `.c`, 1 `.y`, 1 `.h`,
1 `.ebnf`, 1 `.bin`, 1 `.png`, 1 `.listing`, 1 `.esperado`, 1 `.escritorio`.

### 1.1 Código fuente Python (emulador + GUI)
- `core/dj64/`: `cpu.py`, `memoria.py`, `isa.py`, `ensamblador.py`, `cargador.py`,
  `perifericos.py`, `red.py`, `__init__.py` (núcleo del emulador de 64 bits).
- `core/gui/`: `app.py`, `cargador_archivos.py`, `formato.py`, `memoria.py`,
  `plataforma.py`, `tema.py`, `__init__.py`, `__main__.py` (GUI Tkinter).
- `core/`: `emulador.py` (CLI), `run_gui.py` (lanzador), `compilar_ejemplos.py`,
  `correr_tarea17.py`.
- `spl/`: `correr_dj64.py`, `correr_red.py` (puentes hacia `core/dj64` para ejecutar
  en una o dos máquinas).

### 1.2 Código FLEX / Bison / C (SPL y compilador DJL)
Todo en la raíz de `spl/`, sin subcarpeta:
- FLEX (`.l`): `preprocesador.l`, `ensamblador.l`, `enlazador.l`, `lexico.l`.
- Bison + C del compilador DJL (Taller 02): `compilador.y`, `semantico.c`,
  `generador.c`, `djl.h`.
- Scripts: `spl/spl.sh` (flujo principal djl/asm -> obj/hex), `spl/compilar_y_probar.sh`
  (suite integral). Nota: `spl.sh` y `compilar_y_probar.sh` también compilan/ensucian
  los binarios `preprocesador`, `ensamblador`, `enlazador`, `lexico`, `compilador` y
  los `*.yy.c` / `*.tab.c` / `*.tab.h` en `spl/` (ya ignorados en `.gitignore`).

### 1.3 Fuentes `.asm`
- `core/programas/`: 16 `.asm` (brun, busqueda, caminos_grafo, euclides, factorial,
  fibonacci, fpu, matrices, mergesort, perifericos, produccion_matricial, raiz, suma,
  vectores + otros) y un `suma.bin`.
- `spl/programas/`: 14 `.asm` (incluye `actores.asm` y `djl.asm`, que no están en core).
- `spl/pruebas/asm/`: 5 `.asm` de prueba (`errores.asm`, `usa_fpu.asm`,
  `doble_inclusion.asm`) y `spl/pruebas/enlazador/` (`brun_mod.asm`, `raiz_mod.asm`).

### 1.4 Fuentes `.djl`
- `spl/pruebas/djl/`: 5 (errores, estudiantes, heron, matematicas, matrices).
- `spl/pruebas/compilador/`: 16 `.djl` + 3 `.entrada` + 1 `.esperado`.
- `spl/pruebas/actores/`: 11 `.djl` (anillo, celda, cercania, semaforo, fallas…).
- `spl/pruebas/preprocesador/`: 5 `.djl` (ciclo_a/b, errores, guarda, usa_matematicas).

### 1.5 Salidas generadas versionadas (el mayor foco de desorden)
- **`spl/salidas/` = 166 archivos versionados**, de ellos **103 en
  `spl/salidas/compilador/`** (+ `taller01/`). Extensiones: `.asm`, `.pp.asm`,
  `.pp.djl`, `.obj`, `.hex`, `.lst`, `.err`, `.txt`, `.lex`, `.tok`, `.python.txt`,
  `.escritorio`. Son el resultado de ejecutar las suites; se regeneran en cada corrida.
- **`core/programas/compilados/` = 14 archivos versionados**: `.obj` y `.hex` de 6
  programas (brun, busqueda, factorial, fibonacci, perifericos, raiz) + un par de
  `.asm` sueltos (`euclides.asm`, `prueba.asm`).

### 1.6 Documentación
- `core/documentación/`: manuales `.tex`/`.pdf`, `tabla-instrucciones-dj64.md/.pdf`,
  `cambios-formatos-y-gui.md`, imagen de arquitectura (acento en el nombre de carpeta).
- Raíz del repo: `README.md`, `ROADMAP_PROYECTO_DJ64.md`, `PLAN_PROYECTO_ACTORES.md`,
  `TALLER_1_DJ64_SPL.md`, `TALLER_2_DJ64_SPL.md`, `CORRECCIONES_TALLER1.md`,
  `contexto.md`, `ANALISIS_MERGE_gui-carga-djl_main.md` (este último **untracked**).
- `spl/gramatica/`: `djl.ebnf` + `verificar_ebnf.py`.

### 1.7 Suites de prueba (dispersas en dos lugares distintos)
- **En `core/`, como archivos sueltos:** `pruebas_componentes.py`, `pruebas_fpu.py`,
  `pruebas_red.py`, `pruebas_tarea9.py`, `pruebas_tarea17.py`, `pruebas_tarea29.py`,
  y los ayudantes `correr_tarea17.py`, `compilar_ejemplos.py`.
- **En `spl/`:** `verificar.py` (raíz), `spl/gramatica/verificar_ebnf.py`,
  `spl/pruebas/compilador/referencia.py`, `spl/pruebas/actores/verificar_actores.py`,
  más los datos de prueba organizados por componente bajo
  `spl/pruebas/{asm,djl,compilador,actores,preprocesador,enlazador,obj}/`.
- No hay runner único; `spl/compilar_y_probar.sh` orquesta casi todo e invoca además
  `../core/pruebas_red.py`.

### 1.8 Untracked acumulados (40 entradas de `git status`)
- `spl/salidas/*` nuevos de 7 programas (estadistica, euclides, f1, f2, mcd, primos):
  36 archivos `.asm/.hex/.lst/.obj/.pp.asm/.pp.djl` sueltos en la raíz de `spl/salidas/`.
- `spl/hola_mundo/` (6 archivos regenerables) y `spl/hola_mundo.djl.pp`.
- `preparacion_sustentacion_2/` (8 archivos `.tex/.pdf` de sustentación).
- `ANALISIS_MERGE_gui-carga-djl_main.md`.

---

## 2. Diagnóstico de los problemas de organización

1. **Salidas generadas versionadas y mezcladas con fuentes.** 166 archivos en
   `spl/salidas/` y 14 en `core/programas/compilados/` están en git aunque se
   regeneran en cada corrida de `spl.sh` / `compilar_y_probar.sh` /
   `compilar_ejemplos.py`. El `.gitignore` solo ignora `spl/salidas/actores/`; el
   resto de `spl/salidas/` y todo `core/programas/compilados/` **sí** están trackeados
   (verificado con `git check-ignore`, que no los marca). Esto ensucia los diffs y hace
   que `git status` muestre constantemente salidas nuevas (los 36 untracked de
   estadistica/euclides/f1/f2/mcd/primos).

2. **Pruebas dispersas en dos convenciones.** El emulador usa `core/pruebas_*.py`
   sueltos (6 suites + 2 ayudantes), mientras el SPL usa `spl/verificar.py` +
   `spl/pruebas/<componente>/` + scripts `.sh`. No hay una carpeta `tests/`/`pruebas/`
   única por proyecto ni un runner común; `compilar_y_probar.sh` cruza la frontera e
   invoca `../core/pruebas_red.py`.

3. **Duplicación de fuentes `.asm` entre `core/programas` y `spl/programas`.** 12
   nombres coinciden (brun, busqueda, caminos_grafo, factorial, fibonacci, fpu,
   matrices, mergesort, perifericos, produccion_matricial, raiz, vectores). Las copias
   difieren en la directiva de inclusión: core usa `.incluir "fpu.asm"` (sintaxis vieja
   del ensamblador Python) y spl usa `#include "fpu.asm"` (preprocesador FLEX). Mantener
   dos juegos obliga a editar cambios dos veces y pueden divergir.

4. **Raíz de `spl/` saturada.** Fuentes FLEX/Bison/C, scripts, puentes Python y
   binarios generados conviven en el mismo nivel, sin separar "código del compilador"
   de "scripts" ni de "salidas".

5. **Untracked de documentación/sustentación sin ubicación clara**
   (`preparacion_sustentacion_2/`, `ANALISIS_MERGE_*.md`): no está decidido si entran a
   git ni dónde.

---

## 3. Propuesta de estructura nueva (conservadora)

Objetivo: separar **fuentes** de **salidas generadas** (estas gitignored), agrupar
**pruebas por componente**, y centralizar la **documentación**, sin tocar nombres de
archivo ni el formato `.obj`.

```
lenguajes_repo/
├── docs/                         # (nuevo) toda la documentación .md/.tex/.pdf
│   ├── talleres/                 # TALLER_*, CORRECCIONES_TALLER1
│   ├── planes/                   # ROADMAP, PLAN_PROYECTO_ACTORES, contexto, analisis
│   └── manuales/                 # ex core/documentación (sin el acento)
├── core/
│   ├── dj64/                     # (igual) núcleo del emulador
│   ├── gui/                      # (igual) GUI Tkinter
│   ├── emulador.py, run_gui.py   # (igual) CLI y lanzador
│   ├── herramientas/             # (nuevo) compilar_ejemplos.py, correr_tarea17.py
│   ├── programas/                # SOLO fuentes .asm + sus librerías (fpu, vectores…)
│   └── pruebas/                  # (nuevo) pruebas_componentes/fpu/red/tarea9/17/29.py
├── spl/
│   ├── compilador/               # (nuevo) *.l, compilador.y, semantico.c, generador.c, djl.h
│   ├── scripts/                  # (nuevo) spl.sh, compilar_y_probar.sh
│   ├── puentes/                  # (nuevo, opcional) correr_dj64.py, correr_red.py
│   ├── programas/                # (igual) fuentes .asm/.djl + librerías
│   ├── gramatica/                # (igual) djl.ebnf, verificar_ebnf.py
│   └── pruebas/                  # (igual) asm/ djl/ compilador/ actores/ preprocesador/
│                                 #          enlazador/ obj/ + verificar.py
├── build/  (o salidas/)          # (nuevo, GITIGNORED) TODAS las salidas generadas
│   ├── core/                     # ex core/programas/compilados/
│   └── spl/                      # ex spl/salidas/ (incl. compilador/, taller01/, actores/)
└── .gitignore                    # añade build/ (o salidas/) y binarios ya listados
```

Variante mínima (si se quiere menos movimiento): dejar `core/` y `spl/` casi como
están, pero (a) **dejar de versionar** `spl/salidas/` y `core/programas/compilados/`
añadiéndolos a `.gitignore` y sacándolos del índice, y (b) mover solo las pruebas a
`core/pruebas/` y `spl/pruebas/`. Esto resuelve los problemas 1 y 2 con el menor riesgo.

---

## 4. CRÍTICO — Referencias de ruta en el código a actualizar

Mapeo "si se mueve X, hay que editar estas líneas". Convención de resolución a tener en
cuenta: el ensamblador Python (`core/dj64/ensamblador.py:131` y `:168`) resuelve
`.incluir` **relativo al directorio del archivo fuente**; el preprocesador FLEX resuelve
`#include` relativo al archivo y a las carpetas `-I`. Por eso **las librerías
(`fpu.asm`, `vectores.asm`, `matrices.asm`, `djl.asm`, `matematicas.djl`) deben quedar
en la misma carpeta que los fuentes que las incluyen**, o habrá que ajustar las rutas de
inclusión.

### 4.1 Si se mueven las salidas generadas (riesgo bajo, pero toca scripts/código)
| Archivo:línea | Ruta que apunta | Qué es |
|---|---|---|
| `core/compilar_ejemplos.py:15` | `AQUI/'programas'/'compilados'` (DESTINO) | destino de `.obj`/`.hex` |
| `core/emulador.py:130` | `AQUI/'programas'/'compilados'/<n>.obj` | busca el `.obj` por defecto |
| `core/pruebas_tarea9.py:144` | `AQUI/'programas'/'compilados'/<p>.hex` | lee `.hex` generado |
| `spl/spl.sh:48` | `SALIDA="$AQUI/salidas"` | carpeta de salida (raíz de todas las salidas del script) |
| `spl/spl.sh:106-108` | `$SALIDA/$NOMBRE.pp.asm /.obj /.hex` | artefactos |
| `spl/spl.sh:111-112` | `$SALIDA/$NOMBRE.pp.djl /.asm` | artefactos djl |
| `spl/spl.sh:144` | `$SALIDA/$NOMBRE` (prefijo para correr_red) | salida de red |
| `spl/compilar_y_probar.sh:30` | `S=salidas` | base de salidas de la suite |
| `spl/compilar_y_probar.sh:189` | `./spl.sh -o $SC/taller01 …` (`SC` deriva de `$S`) | subcarpeta taller01 |
| `spl/verificar.py:41` | `AQUI/'salidas'` (SALIDAS) | lee `.pp.asm`/`.obj` ya generados |
| `spl/verificar.py:57,62` | `SALIDAS/<p>.pp.asm`, `SALIDAS/<p>.obj` | lectura |
| `spl/pruebas/actores/verificar_actores.py:17` | `SPL/'salidas'/'actores'` (SALIDA) | salida de escenarios |
| `spl/pruebas/actores/verificar_actores.py:30,36,135,143,161` | `SALIDA/...` y `-o carpeta` | artefactos de actores |

> Nota: si se centraliza en `build/`, basta con redefinir `SALIDA`/`SALIDAS`/`DESTINO`/
> `SALIDA (actores)` en esos puntos; el resto son derivados.

### 4.2 Si se mueven las fuentes `.asm` de `core/programas/`
| Archivo:línea | Ruta que apunta |
|---|---|
| `core/compilar_ejemplos.py:20` | `AQUI/'programas'/<n>.asm` |
| `core/correr_tarea17.py:33` | `AQUI/'programas'/<p>.asm` |
| `core/emulador.py:69` | `AQUI/'programas'/<texto>` |
| `core/emulador.py:223` | `AQUI/'programas'/<nombre>.asm` |
| `core/pruebas_componentes.py:32` | `AQUI/'programas'/<n>.asm` |
| `core/pruebas_fpu.py:48,194` | `AQUI/'programas'` (dir base para `.incluir`) |
| `core/pruebas_tarea9.py:60` | `AQUI/'programas'/<p>.asm` |
| `core/pruebas_tarea29.py:62` | `DIR_PROGRAMAS = AQUI/'programas'` (usado en :95, :149, :525, :689, :742) |
| `core/gui/app.py:776` | `DIRECTORIO_CORE/'programas'/EJEMPLOS[...]` (menú de ejemplos de la GUI) |
| `core/gui/app.py:44-48` | nombres `factorial.asm`, `fibonacci.asm`, `busqueda.asm`, `raiz.asm`, `brun.asm` |

**Includes internos a respetar** (deben seguir junto a su librería):
- `core/programas/brun.asm:234` y `core/programas/raiz.asm:139`: `.incluir "fpu.asm"`.
- `core/programas/caminos_grafo.asm:138` y `produccion_matricial.asm:148`: `#include "matrices.asm"`.
- `core/programas/caminos_grafo.asm:139`, `mergesort.asm:111`, `produccion_matricial.asm:149`: `#include "vectores.asm"`.

### 4.3 Si se mueven las fuentes `.asm`/`.djl` de `spl/programas/`
| Archivo:línea | Ruta que apunta |
|---|---|
| `spl/spl.sh:122` | `"$AQUI/programas"` como carpeta `-I` del preprocesador |
| `spl/compilar_y_probar.sh:78` | `./preprocesador programas/$p.asm …` |
| `core/gui/app.py:42` | `PROGRAMAS_SPL = DIRECTORIO_SPL/'programas'` (usado en :673 como `-I`) |

**Includes internos (spl/programas):**
- `brun.asm:235`, `raiz.asm:140`, `djl.asm:23`: `#include "fpu.asm"`.
- `caminos_grafo.asm:138`, `produccion_matricial.asm:148`: `#include "matrices.asm"`.
- `caminos_grafo.asm:139`, `mergesort.asm:111`, `produccion_matricial.asm:149`: `#include "vectores.asm"`.

### 4.4 Si se mueven las fuentes de prueba (`spl/pruebas/...`)
Referencias por ruta relativa en `spl/compilar_y_probar.sh` (desde `spl/`):
- `:59` `pruebas/djl/heron.djl`  · `:63` `pruebas/preprocesador/ciclo_a.djl` ·
  `:66` `pruebas/preprocesador/errores.djl` · `:70` `pruebas/preprocesador/guarda.djl`
- `:82` `pruebas/enlazador/$p.asm` (raiz_mod, brun_mod) · `:90` `pruebas/asm/errores.asm`
- `:124` `pruebas/obj/malo.obj` · `:130,:135` `pruebas/djl/$p.djl` ·
  `:189` `pruebas/djl/$p.djl` · `:202,:209,:216` `pruebas/compilador/...`,
  `pruebas/djl/errores.djl` · `:217` `pruebas/compilador/...`
- `:222` `gramatica/verificar_ebnf.py gramatica/djl.ebnf`
- `:236` `../core/pruebas_red.py` · `:238,:239` `pruebas/actores/verificar_actores.py`

Referencias en Python:
- `core/pruebas_tarea29.py:63` `DIR_SPL = AQUI/'..'/'spl'`; `:78` `DIR_SPL/'preprocesador'`;
  `:83` `DIR_SPL/'preprocesador.l'`; `:86` `DIR_SPL/'preprocesador.yy.c'`;
  `:760` `DIR_SPL/'pruebas'/'preprocesador'/'ciclo_a.djl'`.
- `spl/correr_dj64.py:28` y `spl/verificar.py:27` y
  `spl/pruebas/actores/verificar_actores.py:16`: calculan `CORE`/`SPL` como `AQUI/..`;
  cualquier cambio de profundidad de carpeta rompe estos `..`.
- `spl/correr_red.py:22` `AQUI/'correr_dj64.py'` (si se mueven los puentes juntos, OK).
- `spl/verificar.py:35` carga `CORE/'gui'/'cargador_archivos.py'` por ruta.
- `spl/pruebas/actores/verificar_actores.py:30` invoca `SPL/'spl.sh'`; `:159` `SPL/'compilador'`.

**Includes internos de prueba (rutas relativas frágiles):**
- `spl/pruebas/asm/doble_inclusion.asm:25` y `usa_fpu.asm:3`: `#include "../../programas/fpu.asm"`.
- `spl/pruebas/asm/doble_inclusion.asm:26`: `#include "usa_fpu.asm"`.
- `spl/pruebas/preprocesador/guarda.djl:5,7` y `usa_matematicas.djl:2`: `#include "../djl/matematicas.djl"`.
- `spl/pruebas/djl/heron.djl:2`: `#include "matematicas.djl"`.
- `spl/pruebas/preprocesador/ciclo_a.djl:2` ↔ `ciclo_b.djl:2` (incluyen entre sí).

### 4.5 Si se mueven las fuentes FLEX/Bison/C del compilador
Los binarios se invocan por ruta relativa desde los scripts:
- `spl/spl.sh:81-84` compila `$AQUI/$m.l` -> `$AQUI/$m`; `:122` usa `$AQUI/preprocesador`;
  `:95-97` bison/flex/gcc sobre `compilador.y`, `lexico.l`, `semantico.c`, `generador.c`.
- `spl/compilar_y_probar.sh:45-55` idem (`./preprocesador`, `./ensamblador`,
  `./enlazador`, `./lexico`, `./compilador`).
- `core/gui/app.py:40-41` `PREPROCESADOR_SPL = DIRECTORIO_SPL/'preprocesador'`,
  `COMPILADOR_SPL = DIRECTORIO_SPL/'compilador'` (la GUI ejecuta esos binarios, :673, :628).
- `core/pruebas_tarea29.py:78,83,86-88` compila y usa `preprocesador` dentro de `DIR_SPL`.
- `spl/correr_dj64.py:28`, `spl/verificar.py:27`: localizan `core/dj64` relativo a `AQUI`.
- Dentro de C: `spl/compilador.y:29,41` hacen `#include "djl.h"` (basename, quedan juntos).
  No hay rutas de datos hardcodeadas en `.l/.y/.c`: todas las entradas/salidas llegan por
  `argv`/`fopen` (`preprocesador.l:191,276-283`, `ensamblador.l:416,448`,
  `lexico.l:419,420`, `enlazador.l:301,329,365`, `compilador.y:610,612,644`).

### 4.6 Constantes raíz que todo lo anclan (editar primero)
- `core/gui/app.py:37-42` (`DIRECTORIO_CORE`, `DIRECTORIO_RAIZ`, `DIRECTORIO_SPL`,
  `PREPROCESADOR_SPL`, `COMPILADOR_SPL`, `PROGRAMAS_SPL`).
- `core/pruebas_tarea29.py:61-63` (`AQUI`, `DIR_PROGRAMAS`, `DIR_SPL`).
- `spl/verificar.py:24,27,41`, `spl/correr_dj64.py:25-28`, `spl/correr_red.py:21-22`,
  `spl/pruebas/actores/verificar_actores.py:15-17`.
- `spl/spl.sh:45,48`; `spl/compilar_y_probar.sh:28,30`.

**Recuento de puntos de ruta en el código a revisar/actualizar si se hace la
reorganización completa: ~55** (desglosados en §4.1–§4.6; los más sensibles son las
27 líneas de inclusión relativa `#include`/`.incluir` en fuentes no generadas). Para la variante mínima
(solo sacar salidas de git + agrupar pruebas) bastan **~14** puntos, casi todos en §4.1
más las constantes raíz.

---

## 5. Plan de migración por fases (de menor a mayor riesgo) — NO ejecutado

Usar siempre `git mv` para preservar historial. Ejecutar la suite
(`core/pruebas_*.py` y `spl/compilar_y_probar.sh`) al final de cada fase.

**Fase 0 — Limpieza sin mover código (riesgo nulo).**
- Decidir destino de untracked: `preparacion_sustentacion_2/` y
  `ANALISIS_MERGE_gui-carga-djl_main.md` -> `docs/` o `.gitignore`.
- No tocar nada ejecutable.

**Fase 1 — Dejar de versionar salidas generadas (riesgo bajo).**
- Añadir a `.gitignore`: `build/` (o `spl/salidas/` completo y
  `core/programas/compilados/`), más `spl/hola_mundo/` y `*.djl.pp`.
- `git rm -r --cached spl/salidas core/programas/compilados` (quita del índice, **no**
  borra del disco). Verificar que `spl.sh`/`compilar_y_probar.sh`/`compilar_ejemplos.py`
  los regeneran. Esto por sí solo limpia 180 archivos del repo y los 36 untracked.

**Fase 2 — Centralizar salidas en `build/` (riesgo bajo-medio).**
- Editar solo las constantes de salida de §4.1 para apuntar a `build/spl` y `build/core`.
- No se mueven fuentes; solo cambian destinos de escritura.

**Fase 3 — Agrupar pruebas por proyecto (riesgo medio).**
- `git mv core/pruebas_*.py core/pruebas/`; mover `compilar_ejemplos.py`,
  `correr_tarea17.py` a `core/herramientas/`.
- Ajustar `AQUI = dirname(...)` y los `../` en los archivos movidos (§4.4) para que
  `programas/` y `spl/` sigan resolviéndose; actualizar invocaciones en
  `spl/compilar_y_probar.sh:236` (`../core/pruebas_red.py`).

**Fase 4 — Reorganizar `spl/` (código del compilador, scripts, puentes) (riesgo medio).**
- `git mv spl/*.l spl/*.y spl/*.c spl/*.h spl/compilador/`; scripts a `spl/scripts/`.
- Actualizar en los scripts las rutas de compilación (`$AQUI/$m.l`, bison/flex) y las
  rutas de invocación de binarios (§4.5), más las constantes `AQUI`/`$0` por el cambio
  de profundidad.

**Fase 5 — Unificar fuentes `.asm` duplicadas (riesgo alto, requiere decisión).**
- Solo si el usuario lo aprueba: elegir una sola copia. Complicación real: core usa
  `.incluir` y spl usa `#include`; no son intercambiables sin tocar el ensamblador o
  el preprocesador. Mantener los includes junto a sus librerías (§4.2, §4.3).

---

## 6. Qué NO conviene mover / decisiones a confirmar

- **No tocar el formato ni los `.obj` del Taller 1.** `spl/verificar.py` compara el
  `.obj` del ensamblador FLEX palabra por palabra contra el de Python; el enlazador
  y el cargador dependen del formato textual del `.obj`. Mover archivos está bien,
  cambiar su contenido/formato no.
- **Mantener `fpu.asm`, `vectores.asm`, `matrices.asm`, `djl.asm`, `matematicas.djl`
  en la misma carpeta que los fuentes que las incluyen** (o actualizar cada `#include`/
  `.incluir` de §4.2–§4.4). El ensamblador Python resuelve `.incluir` relativo al dir
  del fuente (`core/dj64/ensamblador.py:131,168`), así que separarlas rompería el
  ensamblado sin editar rutas.
- **No cambiar nombres de archivo que las pruebas y la GUI esperan** (p. ej. los de
  `core/gui/app.py:44-48`, los `programas/<nombre>.asm` que arman las suites). Mover de
  carpeta sí, renombrar no, salvo que se actualicen todas las referencias de §4.
- **`spl/salidas/actores/` ya está gitignored**; al centralizar en `build/`, conservar
  esa exclusión.
- **No borrar `preparacion_sustentacion_2/` ni `ANALISIS_MERGE_*.md`** sin preguntar:
  son material de sustentación/notas que quizá el usuario quiere conservar.
- **Decisiones que debe confirmar el usuario:** (a) ¿`build/` nuevo o conservar los
  nombres `salidas/`/`compilados/` ya gitignored? (b) ¿Unificar las copias `.asm`
  duplicadas (Fase 5) o dejarlas como están por la diferencia `.incluir` vs `#include`?
  (c) ¿Qué documentación/untracked entra a git y en qué carpeta?

---

## Resumen ejecutivo

**Problemas principales (4):**
1. 180 salidas generadas versionadas (166 en `spl/salidas/` + 14 en
   `core/programas/compilados/`), con solo `spl/salidas/actores/` ignorado; ensucia
   diffs y `git status` (36 untracked actuales).
2. Pruebas dispersas en dos convenciones: `core/pruebas_*.py` sueltos vs.
   `spl/verificar.py` + `spl/pruebas/<componente>/`, sin runner único.
3. 12 fuentes `.asm` duplicadas entre `core/programas` y `spl/programas` (difieren solo
   en `.incluir` vs `#include`).
4. Raíz de `spl/` saturada (FLEX/Bison/C + scripts + puentes + binarios en un nivel).

**Árbol objetivo (resumen):** `docs/` (toda la documentación) · `core/{dj64,gui,
programas,pruebas,herramientas}` · `spl/{compilador,scripts,puentes,programas,gramatica,
pruebas}` · `build/` **gitignored** para TODAS las salidas (`build/core`, `build/spl`).

**Referencias de ruta a actualizar:** ~55 puntos en total para la reorganización
completa (ver §4.1–§4.6), de los cuales 27 son líneas de inclusión relativa
`#include`/`.incluir` en fuentes no generadas. La variante mínima (sacar salidas de git + agrupar
pruebas) requiere ~14 puntos.

*Reporte generado en modo solo-lectura; no se modificó ningún archivo de código.*
