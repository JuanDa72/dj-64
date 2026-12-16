# Análisis de factibilidad del merge `gui-carga-djl` ↔ `main`

> Documento de **diagnóstico**. No se modificó código, no se ejecutó ningún
> merge/commit/checkout, y la simulación se hizo con comandos de solo lectura
> (`git merge-base`, `git log`, `git diff`, `git merge-tree --write-tree`), que
> no tocan el working tree ni el índice.
> Rama actual durante el análisis: `gui-carga-djl` (sin cambio de rama).

---

## 1. Divergencia confirmada

Verificado, no asumido:

- **Rama actual:** `gui-carga-djl` ✔
- **merge-base:** `64785f35a28034c2f717f5d8ffbafe1f54014d5c` ✔
  (`git merge-base gui-carga-djl main` lo confirma)

- **`main` tiene 6 commits que `gui-carga-djl` no tiene** ✔ (proyecto de actores + sustentación):
  - `38cebd0` documentación para sustentacion
  - `c4bcc7e` Merge pull request #7 from JuanDa72/proyecto-actores
  - `2db1274` Documentos del proyecto en LaTeX: informe, manual de usuario y manual tecnico
  - `c5f8e3f` Plan del proyecto: estado de los entregables escritos
  - `26e52d9` Une las correcciones del Taller 02 al proyecto de actores
  - `1ff3a9f` Proyecto: modelo de actores distribuido y movil sobre dos DJ-64

- **`gui-carga-djl` tiene 2 commits que `main` no tiene** ✔ (mejoras de GUI):
  - `e95e427` GUI: modo de ejecucion rapida sin animacion
  - `10bc9b8` GUI: cargar y ejecutar programas .djl de alto nivel

Las dos ramas divergen: el merge no es un fast-forward en ninguna dirección.

---

## 2. Simulación del merge: archivos en conflicto **real**

Simulado con:

```
git merge-tree --write-tree gui-carga-djl main
```

(Git 2.47.3; estrategia `ort`, la misma de un `git merge` real. El comando
escribe objetos de árbol en la base de datos pero **no** modifica working tree
ni índice ni HEAD.)

Resultado: la fusión produce **un único archivo en conflicto de contenido**:

| Archivo en conflicto | Tipo |
|---|---|
| `core/gui/app.py` | CONFLICTO (contenido) — git no puede auto-resolverlo |

Todo lo demás auto-fusiona limpiamente.

### Corrección importante al contexto previo

La lista de "candidatos a conflicto" del enunciado (`.gitignore`, `README.md`,
`contexto.md`, `core/dj64/perifericos.py`, `core/programas/suma.asm`,
`spl/compilador.y`, `spl/compilar_y_probar.sh`, `spl/correr_dj64.py`,
`spl/djl.h`, `spl/generador.c`, `spl/gramatica/djl.ebnf`, `spl/lexico.l`,
`spl/semantico.c`, `spl/spl.sh`, `spl/salidas/compilador/euclides.escritorio`)
**no es exacta.** La medición real contra el merge-base muestra que, salvo
`core/gui/app.py`, **todos esos archivos fueron modificados por `main`
solamente**, no por ambas ramas:

- `git diff --stat <merge-base> gui-carga-djl` → **cambia un solo archivo:**
  `core/gui/app.py` (158 inserciones, 12 borrados).
- `git diff --stat <merge-base> main` → cambia 40 archivos (incluye todo
  `spl/`, la red, los entregables, etc.).

Como `gui-carga-djl` solo toca `app.py`, los archivos de `spl/` y los demás
entran al merge tal cual vienen de `main` (cambio de un solo lado → sin
conflicto). El único solapamiento posible es `core/gui/app.py`, que sí fue
editado por las dos ramas.

---

## 3. Naturaleza del choque en `core/gui/app.py`

`app.py` es la ventana principal del emulador. Las dos ramas lo amplían con
funcionalidades distintas y, en dos zonas, editan las **mismas líneas base** o
líneas inmediatamente adyacentes, que es lo que git no puede resolver solo.

**Qué aporta `gui-carga-djl` (nuestro lado / "ours")** — 158+/12-:
- Carga y compilación de programas `.djl` de alto nivel desde la GUI:
  importa `subprocess` y `tempfile`; añade constantes de ruta a `spl/`
  (`DIRECTORIO_SPL`, `PREPROCESADOR_SPL`, `COMPILADOR_SPL`, `PROGRAMAS_SPL`);
  métodos nuevos `_ejecutar_etapa_spl`, `_compilar_djl`,
  `_quitar_directivas_de_enlace`; amplía `cargar_archivo` y los filtros de
  diálogo para aceptar `.djl`.
- Modo de **ejecución rápida sin animación**: botón "Rápido", método
  `_ejecutar_rapido`, constante `MAX_PASOS_RAPIDO`, y reacomodo de la rejilla de
  botones (STEP / Rápido / Animado / Pause / Reset).

**Qué aporta `main` (el otro lado / "theirs")** — 118+/6-:
- Soporte del **proyecto de actores en red entre dos DJ-64**: importa
  `argparse`, `time` y `dj64.red` (`PUERTO`, `ConexionTCP`, `ErrorDeRed`);
  estado de red (`_red_config`, `_conexion`); botón "Conectar con otra
  maquina"; métodos `_configurar_red`, `conectar_red`, `_abrir_red`,
  `_cerrar_red`, `_estado_red`; casilla **"Turbo"** (`turbo_var`) y un modo de
  ejecución por lotes (`_ejecutar_lote`, `_paso_cpu`) que reescribe
  `_tick_ejecucion` y `_ejecutar_un_paso`; y una función `main()` con argumentos
  de línea de comandos (`--nodo`, `--host`, `--puerto`, archivo inicial).

**Por qué chocan (zonas de solapamiento):**

1. **Bloque de imports (líneas base 3-6).** Ambas ramas insertan imports nuevos
   justo después de `import os`:
   - ours: `import subprocess` / `import tempfile`
   - theirs: `import argparse` / `import time` (y más abajo `from dj64.red import ...`)

   Son inserciones en el **mismo punto de anclaje**, así que git marca
   conflicto aunque el contenido sea complementario. Resolución trivial:
   conservar los cuatro imports.

2. **Zona de ejecución (líneas base ~766-811).** Aquí está el choque de fondo,
   no solo textual:
   - ours inserta `_ejecutar_rapido` (+ `MAX_PASOS_RAPIDO`) **justo antes** de
     `_iniciar_ejecucion`.
   - theirs **reescribe** `_ejecutar_un_paso` y `_tick_ejecucion`, e **inserta**
     en esa misma vecindad `_paso_cpu`, `_ejecutar_lote` y todo el bloque de
     métodos de red.

   Las dos ramas introducen, sobre la misma región base, **dos mecanismos
   distintos de "ejecutar sin ir paso a paso"**: el modo "Rápido" (ours,
   corre de un tirón con `cpu.correr`) y el modo "Turbo" por lotes (theirs,
   `_ejecutar_lote` con ventana de tiempo, pensado para los programas largos de
   actores). Conviven, pero git no sabe entrelazarlos y el solape de líneas
   produce el conflicto.

> La función `main()` al final del archivo la cambia **solo** `main` (ours la
> deja intacta), así que esa parte auto-fusiona; no es parte del conflicto.

---

## 4. Dictamen de factibilidad

**El merge es FACTIBLE.** No hay incompatibilidad estructural ni cambios
irreconciliables de diseño; las dos ramas amplían zonas en su mayoría
distintas del mismo archivo.

- **Clasificación:** **semi-automático.** 39 de los 40 archivos involucrados
  entran solos; queda **un solo archivo** (`core/gui/app.py`) con conflicto, y
  dentro de él, dos regiones: una trivial (imports) y una que exige criterio
  (la zona de ejecución, donde conviven "Rápido" y "Turbo").
- **Esfuerzo estimado:** bajo-medio. Orden de **30-60 min** para una persona
  que conozca `app.py`: ~5 min la fusión mecánica de los conflictos + el resto
  en revisar que los dos modos de ejecución, la red y la carga de `.djl`
  coexistan y en probar la GUI. No es una resolución compleja ni masiva.

---

## 5. Riesgos concretos

1. **Doble camino de ejecución en `app.py` (riesgo principal).** Tras resolver
   el conflicto hay que verificar que "Rápido" (ours) y "Turbo" (theirs)
   coexistan de forma coherente: ambos reconfiguran botones/estado durante la
   corrida. Decidir si se mantienen los dos, se unifican, o uno absorbe al otro.
   Revisar en especial `actualizar_gui`, los `state` de los botones y los flags
   `_ejecutando` / `_after_id`.
2. **Dependencia nueva de ejecución:** `_paso_cpu` (theirs) envuelve
   `cpu.paso()` con manejo de `ErrorDeRed`. `_ejecutar_rapido` (ours) llama a
   `self.cpu.correr(...)` directamente, **sin** pasar por `_paso_cpu`. Tras el
   merge, el modo Rápido ejecutaría programas de red **sin** el cierre de
   conexión ni el manejo de `ErrorDeRed` que añadió `main`. Es una colisión
   semántica que el merge textual no detecta: conviene que el modo Rápido
   también respete la lógica de red, o documentar que es incompatible con red.
3. **Rejilla de botones:** ours reordena la grilla (añade "Rápido" y renombra
   "Ejecutar"→"Animado"). Verificar que el botón de red de theirs
   ("Conectar con otra maquina", en `controles_mmio`) y la casilla "Turbo" no
   queden descolocados tras resolver.
4. **`spl/` (compilador DJL):** aunque `spl/compilador.y`, `spl/semantico.c`,
   `spl/generador.c`, `spl/lexico.l`, `spl/djl.h`, etc. aparecían como
   "modificados por ambos" en el contexto previo, **solo los cambió `main`**;
   entran sin conflicto. El riesgo aquí no es de merge sino de **integración
   funcional**: la carga de `.djl` de ours invoca `spl/preprocesador` y
   `spl/compilador` (ver `_compilar_djl`). Esos binarios y el flujo
   djl→pp→asm vienen de la versión de `main` tras el merge, así que hay que
   **recompilar `spl/` y reprobar** que `_compilar_djl` siga funcionando contra
   el compilador DJL actualizado (cambios en `.global`/`.externo`, enlace de
   módulos, gramática).
5. **`core/dj64/perifericos.py`** lo cambió solo `main` (soporte de red);
   auto-fusiona, pero la GUI de ours lo usa. Verificar que `self.perifericos.red`
   exista y se comporte como espera el código fusionado.

---

## 6. Recomendación de estrategia de integración (sin ejecutarla)

1. **Dirección:** integrar `gui-carga-djl` **sobre `main`** (traer las 2
   mejoras de GUI al tronco que ya tiene actores + sustentación), porque `main`
   es la línea con más trabajo y la que concentra documentación y el proyecto
   de actores. En la práctica: `git merge gui-carga-djl` estando en `main`
   (o PR de `gui-carga-djl` hacia `main`). **No ejecutar aún.**
2. **Antes de fusionar:** confirmar que los archivos **sin seguimiento
   (untracked)** del working tree no estorben la fusión y **no tocarlos**; hacer
   la resolución en una copia/worktree limpia si se quiere aislar el entorno.
3. **Resolver `core/gui/app.py` a mano, en dos tandas:**
   - *Imports:* conservar los de ambos lados (`subprocess`, `tempfile`,
     `argparse`, `time`, `dj64.red`).
   - *Zona de ejecución:* mantener los dos modos pero **unificar la ruta de
     paso**: que `_ejecutar_rapido` use `_paso_cpu` (o replique su manejo de
     `ErrorDeRed`/cierre de red) para no romper lo que añadió `main`
     (ver Riesgo 2). Conservar métodos de red, `_ejecutar_lote`, el `main()` con
     argparse, el botón de red, la casilla "Turbo", el botón "Rápido" y la
     rejilla reordenada.
4. **Revisar a mano después de resolver:**
   - Estados de botones y flags en `actualizar_gui`, `_pausar`, `_reiniciar`.
   - Que `_compilar_djl` siga apuntando a `spl/preprocesador` y `spl/compilador`
     y funcione con el compilador DJL de `main`.
5. **Verificación (post-merge, en entorno de prueba):**
   - Recompilar `spl/` (p. ej. con `spl/compilar_y_probar.sh`) y probar carga de
     un `.djl` desde la GUI.
   - Correr un programa de actores en red con "Turbo" y comprobar que sigue
     cerrando conexiones y reportando `ErrorDeRed`.
   - Probar el modo "Rápido" con un `.asm`/`.djl` normal.
   - Ejecutar las pruebas del repo (`core/pruebas_*.py`, `spl/pruebas/...`).
6. **Orden sugerido:** una sola fusión basta (no hace falta encadenar). Si se
   prefiere minimizar riesgo, resolver el conflicto de `app.py` en una rama de
   integración temporal, validar ahí, y solo entonces integrar a `main`.

---

### Comandos de solo lectura usados (reproducibles, no alteran estado)

```
git rev-parse --abbrev-ref HEAD
git merge-base gui-carga-djl main
git log --oneline gui-carga-djl..main
git log --oneline main..gui-carga-djl
git diff --stat <merge-base> gui-carga-djl
git diff --stat <merge-base> main
git diff <merge-base> gui-carga-djl -- core/gui/app.py
git diff <merge-base> main        -- core/gui/app.py
git merge-tree --write-tree gui-carga-djl main      # simulación del merge
```
