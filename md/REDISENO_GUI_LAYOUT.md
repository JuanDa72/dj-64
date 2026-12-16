# Rediseño del layout de la GUI DJ-64 — análisis y propuestas

> Alcance: **solo análisis y diseño**. No se modifica código. Todas las referencias
> son a `core/gui/app.py` (salvo mención explícita). Líneas según la versión leída.

## 1. Cómo está armado el layout HOY

**Hallazgo central:** la ventana **no** es una rejilla `grid` 2x2 rígida. Es una
jerarquía de **`ttk.Panedwindow` anidados con divisores arrastrables (sashes)**.
Esto cambia por completo la estrategia: el usuario *ya puede* redimensionar cada
cuadrante arrastrando los divisores; el problema es el **reparto inicial (weights +
sashpos) y la altura que pide cada cuadrante**, no una rejilla fija.

Estructura (método `_crear_interfaz`, `app.py:168-209`):

```
root (columnconfigure/rowconfigure weight=1)         app.py:171-172
└── contenedor ttk.Frame  (rowconfigure(1, weight=1))  app.py:170-175
    ├── cabecera (fila 0, "ew")                        app.py:177-188
    └── self.paneles = Panedwindow(orient="vertical")  app.py:190-191   <- divisor horizontal medio
        ├── self.superior = Panedwindow("horizontal")  app.py:192       <- divisor vertical fila de arriba
        │     ├── cpu_panel        weight=5            app.py:201   (01 CPU Y BANDERAS ALU)
        │     └── controles_panel  weight=4            app.py:202   (02 CONTROL Y DECODIFICADOR)
        └── self.inferior = Panedwindow("horizontal")  app.py:193       <- divisor vertical fila de abajo
              ├── memoria_panel   weight=5             app.py:203   (03 RAM Y CACHE)
              └── io_panel        weight=4             app.py:204   (04 CONSOLA Y E/S MMIO)
```

Pesos y reparto que controlan el tamaño de cada cuadrante:

| Divisor | Qué controla | Referencia | Valor hoy |
|---|---|---|---|
| `self.paneles.add(superior/inferior, weight=1)` | Reparto vertical arriba/abajo | `app.py:194-195` | 1 : 1 |
| `self.superior.add(cpu, weight=5)` / `(controles, weight=4)` | Reparto horizontal fila superior (01 vs 02) | `app.py:201-202` | 5 : 4 |
| `self.inferior.add(memoria, weight=5)` / `(io, weight=4)` | Reparto horizontal fila inferior (03 vs 04) | `app.py:203-204` | 5 : 4 |

**Importante sobre los weights de Panedwindow:** en Tk, el `weight` del `.add()`
solo reparte el espacio *sobrante/faltante* al redimensionar; la posición inicial
real de los divisores la fija el código a mano en `_ajustar_sashes_iniciales`
(`app.py:215-230`):

- Divisor vertical medio: `sashpos` entre `0.46` y `0.55` del alto, en función de
  la altura pedida (`winfo_reqheight`) de cada fila (`app.py:218-226`). O sea, hoy
  arriba y abajo quedan **casi al 50/50**.
- Divisores verticales de cada fila: `sashpos(0, int(ancho * 0.55))` fijo
  (`app.py:227-230`). Es decir, columna izquierda = 55%, derecha = 45%, en **ambas**
  filas. Por eso 04 (MMIO) queda estrecho.

`minsize` de la ventana: `app.py:84-86` (`ancho_min`/`alto_min` derivados de la
pantalla). No hay `minsize` por panel en los `.add()` (Tk lo permitiría, pero aquí
no se usa).

### Redimensionado, DPI y scroll

- **Maximizado por defecto:** `pantalla_completa(self.root)` en `__init__`
  (`app.py:126`), implementado en `plataforma.py` (`state("zoomed")` o geometría a
  pantalla completa). F11 / Super+Up re-maximizan.
- **Ventanas pequeñas:** respetadas vía `minsize` (`app.py:84-86`). Los sashes se
  reajustan en `<Configure>` solo la primera vez (`_al_redimensionar_paneles`,
  `app.py:211-214`, con guarda `_sashes_inicializados`). Tras eso, lo que el
  usuario arrastre se conserva.
- **DPI:** `habilitar_dpi_windows()` (`app.py:106` vía `__init__`, impl. en
  `plataforma.py`). Solo actúa en Windows. Cualquier cambio debe seguir usando
  tamaños relativos (weights/sashpos proporcionales), **no píxeles fijos**, para no
  romper el escalado.
- **Scroll existente:** registros (`app.py:289`), RAM (`app.py:420`), caché
  (`app.py:438`), pantalla MMIO (`app.py:457`) y log (vertical + horizontal,
  `app.py:482-483`). Todos los `Text`/`Treeview` ya tienen scrollbar, así que
  agrandar un panel nunca pierde contenido; solo cambia cuánto se ve sin scrollear.

## 2. Panel 01 (CPU Y BANDERAS ALU) — dónde se desperdicia espacio

Construcción en `_crear_panel_cpu` (`app.py:232-291`). Dos columnas con `pack`:

- **`indicadores`** (izquierda, `side="left", fill="y"`, `app.py:236`):
  - Banda de banderas Z/N/P (3 tarjetas, `app.py:242-251`).
  - 5 celdas especiales PC / IR / SP / MAR / MDR, cada una `pack(fill="x", pady=2)`
    (`app.py:253-275`). `registros_especiales` usa `fill="both", expand=True`
    (`app.py:254`), lo que **estira el bloque para rellenar todo el alto del panel**
    aunque las 5 celdas no necesiten tanto → aquí está el principal **espacio
    vertical desperdiciado** que reporta el usuario.
- **`banco`** (derecha, `app.py:238`): Treeview R0-R7 con `height=5`
  (`app.py:282`). Son 8 registros pero solo muestra 5 filas visibles → o scrollea o
  se le exige más alto del necesario. `height=8` lo mostraría completo sin scroll;
  o `height=4` lo haría más compacto confiando en el scroll.

Causa de "demasiado alto": el panel 01 comparte fila con 02, y la fila superior
ocupa ~50% del alto por `_ajustar_sashes_iniciales`. El contenido de 01 pide poco,
pero el `expand=True` del bloque de especiales llena el hueco con aire.

## 3. Panel 02 (CONTROL Y DECODIFICADOR) — altura de la pila de botones

Construcción en `_crear_panel_controles` (`app.py:293-390`). Es un `grid` de 6
filas apiladas verticalmente (`panel.rowconfigure(5, weight=1)`, `app.py:295`):

- fila 0 `acciones_carga` (`app.py:297-311`): **4 botones apilados** — "Cargar…"
  (ancho completo), "Fijar PC", "Transformador SPL…" (fila propia, columnspan=2),
  "Escenarios de actores…" (fila propia, columnspan=2). Los dos últimos ocupan una
  fila entera cada uno → mucho alto.
- fila 1 `selector_ejemplos` (`app.py:313-324`): etiqueta + combo + "Cargar ejemplo".
- fila 2 `botones` (`app.py:326-345`): STEP/RUN Rápido/RUN Animado/PAUSE/RESET en
  rejilla 3x2 (2 columnas) → 3 filas de alto.
- fila 3 `velocidad` (`app.py:347-359`): etiqueta + slider + ms + Turbo.
- fila 4 separador (`app.py:361`).
- fila 5 `caja_ir` (`app.py:363-388`): etiqueta "INSTRUCCION EN IR/RI" + ciclos +
  panel azul con el IR decodificado (`wraplength` dinámico, `app.py:385-388`).
  Esta es la única fila con `weight=1`, así que absorbe el espacio libre.

**Oportunidades de compactar (sin tocar lógica):**
- Mover "Transformador SPL…" y "Escenarios de actores…" de dos filas enteras a
  **una sola fila de dos botones lado a lado** (o a una barra/menú superior).
  Recupera ~1 fila de botón de alto.
- La rejilla de acción 3x2 (`app.py:336-343`) podría ser **una sola fila horizontal
  de 5 botones** (iconos/etiquetas cortas) → recupera ~2 filas.

## 4. Panel 04 (CONSOLA Y E/S MMIO) — por qué la pantalla es pequeña

Construcción en `_crear_panel_io` (`app.py:440-485`). `grid` con pesos de fila:
`panel.rowconfigure(2, weight=2)` (pantalla MMIO) y `panel.rowconfigure(5, weight=3)`
(log) → `app.py:444-446`.

- **PANTALLA MMIO** = `tk.Text` `self.pantalla_text`, **`width=28, height=2`**
  (`app.py:454-457`), `wrap="word"`, con scroll vertical (`app.py:457-462`). El
  `height=2` es la altura *pedida*; con `fill="both", expand=True` crece si el panel
  da espacio, pero el panel 04:
  1. está en la columna estrecha (45% por el sashpos 0.55, `app.py:230`), y
  2. dentro del panel, la pantalla tiene peso 2 frente a 3 del log (`app.py:445-446`),
     y además compite con la fila de botones MMIO (fila 3, `app.py:464-473`).
  Resultado: con ejemplos que imprimen varias líneas (actores `banco.djl`,
  `saludo.djl`) hay que scrollear en una caja diminuta.
- **LOG DE EJECUCION** = `tk.Text` `self.log_text`, `width=28, height=3`
  (`app.py:479-483`), scroll vertical + horizontal.

**Cómo crecería:** subir el peso de la fila de la pantalla (p. ej. `weight=4` vs log
`weight=2`), subir `height` de `pantalla_text` (p. ej. 6-8), y dar más ancho a la
columna derecha de la fila inferior (sashpos de `self.inferior` a ~0.40 en vez de
0.55) haría la consola MMIO notablemente más grande sin tocar ningún otro panel.

## 5. Interdependencias y qué NO romper

- **No es una rejilla rígida:** todo cuelga de `Panedwindow` anidados, así que el
  reparto se cambia tocando **weights (`app.py:194-204`) + los `sashpos` iniciales
  (`app.py:217-230`) + alturas/pesos internos**, sin reestructurar la jerarquía.
- Los weights del `.add()` solo mandan en el *resize*; el reparto que ve el usuario
  al abrir lo fija `_ajustar_sashes_iniciales`. **Para que un cambio se note al
  arrancar hay que tocar ese método, no solo los weights.**
- No tocar: la lógica de ejecución/paso (`_paso`, `_ejecutar_rapido`,
  `_iniciar_ejecucion`, `_pausar`, `_reiniciar`), la red (`_configurar_red`,
  `_enviar_red`), el transformador (`_abrir_transformador_spl` →
  `transformador_spl.py`) y los escenarios de actores (`_abrir_escenarios_actores`
  → `escenarios_actores.py`): son *comandos* de los botones; se pueden reagrupar/
  mover los widgets siempre que se conserven los nombres de atributo
  (`self.boton_cargar`, `self.boton_paso`, `self.boton_red`, etc., referenciados por
  `actualizar_gui` y el habilitado/deshabilitado de botones).
- Mantener el **tema oscuro** (estilos `Panel.TLabelframe`, `Accent.TButton`,
  `Run.TButton`, colores de `tema.py`) y el **escalado DPI**: usar tamaños
  relativos, no píxeles fijos.
- `self.pantalla_text` y `self.log_text` los usan `_salida_pantalla`
  (`app.py:~600`) y `_agregar_log`; no renombrarlos.

---

## 6. OPCIONES DE REDISEÑO

### Opción A — Mínimo riesgo: solo reajustar pesos/sashpos/alturas (sin mover widgets)

Rebalancea el reparto para que 04 (MMIO) sea más alto y ancho, 01 más compacto, y
la pantalla MMIO pida más líneas. **No se mueve ni un botón.**

```
┌──────────────────────────────┬───────────────────────────┐
│ 01 CPU Y BANDERAS ALU        │ 02 CONTROL Y DECODIFICADOR │   fila superior
│ (más baja: ~42% del alto)    │                            │   ~42% alto
├──────────────────────────────┼───────────────────────────┤
│ 03 RAM Y CACHE               │ 04 CONSOLA Y E/S MMIO      │   fila inferior
│ (col. izq. ~55%)             │  ┌──────────────────────┐  │   ~58% alto
│                              │  │ PANTALLA MMIO (alta)  │  │   col. der. ~50%
│                              │  └──────────────────────┘  │
│                              │  LOG (más corto)           │
└──────────────────────────────┴───────────────────────────┘
```

Cambios de código (todos numéricos):
- Divisor medio: en `_ajustar_sashes_iniciales` bajar el rango `max(0.46, min(0.55,…))`
  a algo como `0.38–0.44` (`app.py:220-221`) → fila inferior más alta.
- Sashpos de `self.inferior`: distinguir de `self.superior` para darle ~0.45–0.50 a
  la columna izquierda (04 más ancho). Hoy ambas usan `0.55` (`app.py:227-230`).
- Pesos internos de 04: pantalla `weight=4`, log `weight=2` (`app.py:445-446`).
- `pantalla_text`: `height=2 → 6`-`8` (`app.py:455`).
- Panel 01: quitar `expand=True` del bloque de especiales (`app.py:254`) o bajar el
  Treeview a `height=4` (`app.py:282`) para quitar el aire vertical.

- **Pros:** cambio localizado, reversible, cero riesgo para la lógica; resuelve MMIO
  grande + CPU compacto directamente.
- **Cons:** 02 no se compacta de verdad (sus botones siguen apilados); solo gana
  algo de alto indirectamente. El usuario aún puede re-arrastrar todo.
- **Riesgo:** Bajo. **Esfuerzo:** Bajo (≈6 líneas numéricas).

### Opción B — Reagrupar el panel 02 (barra de acciones compacta)

Sobre la Opción A, además compacta 02: fila horizontal única de acciones
STEP/RUN/PAUSE/RESET, y Transformador/Escenarios a una sola fila de 2 botones (o a
un menú superior en la cabecera).

```
┌──────────────────────────────┬───────────────────────────┐
│ 01 CPU (compacto)            │ 02 CONTROL (compacto)      │
│ Z N P | PC IR SP MAR MDR     │ [Cargar][Fijar PC]         │
│ R0..R7                       │ [Transf.][Escenarios]      │
│                              │ [STEP][>>|][>>][||][RST]   │  <- 1 fila
│                              │ Vel [====] Turbo           │
│                              │ IR: 0x… (decodificado)     │
├──────────────────────────────┼───────────────────────────┤
│ 03 RAM Y CACHE               │ 04 CONSOLA MMIO (grande)   │
└──────────────────────────────┴───────────────────────────┘
```

Cambios de código:
- Todo lo de la Opción A, **más**:
- En `_crear_panel_controles`: pasar la rejilla 3x2 de acción (`app.py:336-343`) a
  una fila horizontal de 5 columnas (etiquetas cortas tipo "STEP ▸", ">>|", ">>",
  "||", "RST"); y fusionar las filas de Transformador/Escenarios (`app.py:303-311`)
  en una sola fila de 2 columnas. Conservar nombres `self.boton_*`.
- El alto liberado se cede a `caja_ir` o permite subir aún más la fila inferior.

- **Pros:** resuelve las **3 quejas** de forma directa (MMIO grande + 02 compacto +
  01 pequeño).
- **Cons:** toca disposición de widgets en 02 (más superficie de prueba); hay que
  verificar que los `command` y estados de habilitado siguen bien; etiquetas más
  cortas pueden perder algo de claridad.
- **Riesgo:** Medio-bajo. **Esfuerzo:** Medio (reescribir una función de layout).

### Opción C — Botón/ventana "Agrandar consola" (pantalla MMIO emergente)

Dejar el layout casi como está, pero añadir en 04 un botón "Agrandar consola" que
abra un `Toplevel` (tema oscuro) con un `Text` grande espejando `self.pantalla_text`
(o moviéndolo a esa ventana). Útil sobre todo para demos de actores multilínea.

```
Panel 04:  PANTALLA MMIO  [ Agrandar ⤢ ]   →   ┌─ Ventana consola MMIO ──┐
           ...log...                            │  salida grande,         │
                                                │  redimensionable        │
                                                └─────────────────────────┘
```

Cambios de código: nuevo método `_abrir_consola_ampliada` + un `ttk.Button` en
`_crear_panel_io`; sincronizar texto en `_salida_pantalla` (`app.py:~600`).

- **Pros:** la consola puede ser enorme bajo demanda sin recortar el resto.
- **Cons:** no resuelve 01 ni 02; introduce estado/ventana nueva que mantener en
  sync (más lógica y más que probar); el divisor arrastrable ya cubre buena parte
  de la necesidad.
- **Riesgo:** Medio. **Esfuerzo:** Medio-alto.

---

## 7. RECOMENDACIÓN

**Opción B** (= A + reagrupar 02), implementada en dos pasos: primero **A** (puro
rebalanceo numérico, riesgo casi nulo, ya resuelve "MMIO más grande" y "CPU más
pequeño"); luego la reagrupación de botones de 02 para cerrar la queja de "botones
ocupan demasiado".

Por qué:
- Es la única que resuelve las **tres** quejas a la vez.
- Aprovecha que ya hay `Panedwindow` con divisores: el reparto inicial mejora y el
  usuario conserva la capacidad de arrastrar.
- No toca lógica de ejecución/red/transformador/actores ni el tema/DPI: solo
  weights, sashpos, alturas de `Text`/`Treeview` y la disposición (no los comandos)
  de los botones de 02.

Si se quiere el cambio más barato y seguro posible para esta iteración, entregar
**solo la Opción A** ya satisface 2 de 3 quejas y es ~6 líneas.

## 8. Referencias de código clave a cambiar

| Qué | Referencia | Cambio propuesto |
|---|---|---|
| Reparto vertical arriba/abajo | `app.py:220-221` (`_ajustar_sashes_iniciales`) | bajar rango a ~0.38–0.44 → fila inferior más alta |
| Sashpos columnas de cada fila | `app.py:227-230` | separar `self.inferior` → ~0.45–0.50 (04 más ancho) |
| Pesos 04: pantalla vs log | `app.py:445-446` | pantalla `weight=4`, log `weight=2` |
| Alto pedido pantalla MMIO | `app.py:455` (`height=2`) | `height=6`-`8` |
| Aire vertical en CPU | `app.py:254` (`expand=True`) / `app.py:282` (`height=5`) | quitar expand / bajar a `height=4` |
| (B) Botones acción apilados | `app.py:336-343` | fila horizontal de 5 |
| (B) Transformador/Escenarios | `app.py:303-311` | fusionar en 1 fila de 2 columnas o menú |
| Weights `.add()` (secundario) | `app.py:194-204` | ajustar solo si se quiere cambiar el resize |
| No tocar: nombres de widget | `self.boton_*`, `self.pantalla_text`, `self.log_text` | conservar (usados por lógica) |
