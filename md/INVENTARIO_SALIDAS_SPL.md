# Inventario de salidas/artefactos/informes del SPL del DJ-64

Solo investigación. No se modificó código. Alimenta el "transformador puro" de la GUI
(no ejecuta en el emulador; eso ya existe aparte). Todo lo de abajo está **verificado
leyendo el código real** de cada `.l`/`.y`/`.c` en `spl/` y los dos orquestadores
(`spl/spl.sh`, `spl/compilar_y_probar.sh`), no el README ni el diseño previo.

Fuentes leídas y referencias de línea:
- `spl/preprocesador.l` (`main` en `:258-290`, informe stderr en `:286-288`).
- `spl/ensamblador.l` (`main` en `:384-443`, `mostrar_tabla` `:369-376`, `escribir_objeto` `:345-367`, informe stderr `:439-442`).
- `spl/enlazador.l` (`main` con `getopt` en `:312-376`, `escribir_enlazado` `:275-294`, `cargar` `:297-328`, resumen stdout `:355-368`).
- `spl/lexico.l` (`main` stand-alone en `:400-418` dentro de `#else`; `#ifdef COMPILADOR` interfaz `lex_listar`/`lex_tablas` `:376-394`; tablas `imprimir_simbolos`/`imprimir_constantes`/`imprimir_resumen` `:300-349`).
- `spl/compilador.y` (`main` con parseo de argv en `:545-607`; `-d`/`-t`/`-o`/`-l`/`-p`; traza `:135-230`; `imprimir_tabla` vive en `semantico.c:1220`; `generar` en `generador.c:822`).
- `spl/spl.sh` (cadena `.djl`→`.hex` y `.asm`→`.hex`, con `-I ejemplos/spl/_lib`).
- `spl/compilar_y_probar.sh` (usos reales de cada flag).

---

## 1. Tabla maestra por etapa (entrada → comando exacto → artefacto → destino)

Convenciones: `S=spl/`, `LIB=spl/../ejemplos/spl/_lib` (ruta real que usa `spl.sh`),
`PROG=spl/programas`, `OUT=`carpeta de salida elegida, `N=`nombre base del archivo.
Toda etapa escribe además un **resumen/informe por `stderr`** salvo donde se indique.

| # | Etapa / binario | Entrada acepta | Comando exacto (flags verificados) | Artefacto principal → destino | Informe/mensaje extra → destino |
|---|---|---|---|---|---|
| 1 | Preprocesador DJL `S/preprocesador` | `.djl` (y `.pp.djl`, idempotente) | `S/preprocesador -I LIB ENTRADA.djl OUT/N.pp.djl` | `OUT/N.pp.djl` texto expandido → **archivo**; si se omite el 2º argumento va a **stdout** | conteo de includes/omitidas/macros/reemplazos/errores → **stderr**; avisos/errores de `#include`/`#define` → **stderr** |
| 2 | Preprocesador ASM `S/preprocesador` | `.asm` (y `.pp.asm`) | `S/preprocesador -I LIB -I PROG ENTRADA.asm OUT/N.pp.asm` | `OUT/N.pp.asm` ASM expandido → **archivo**/stdout | igual que arriba → **stderr** |
| 3 | Ensamblador `S/ensamblador` | `.asm` (ideal `.pp.asm` ya unido) | `S/ensamblador ENTRADA.asm OUT/N.obj` (añadir `-s` para tabla de símbolos) | `OUT/N.obj` módulo objeto H/;G/;X/D/C/R/E → **archivo** | con `-s`: tabla de símbolos → **stderr**; resumen palabras/reubicables/exportados/externas → **stderr**; errores de 2 pasadas → **stderr** |
| 4 | Enlazador `S/enlazador` | uno o varios `.obj` | `S/enlazador -o OUT/N.enlazado.obj ENTRADA1.obj [ENTRADA2.obj ...]` | `OUT/N.enlazado.obj` módulo unido (sin ;G/;X) → **archivo** | mapa de carga (tabla MODULO/BASE_COD/BASE_DAT/…) + nº símbolos globales + nº reubicables → **stdout**; errores → **stderr** |
| 5 | Cargador `S/enlazador` (mismo binario) | uno o varios `.obj` | `S/enlazador -o OUT/N.enlazado.obj -l LAD -x OUT/N.hex ENTRADA.obj [...]` | además del `.obj`: `OUT/N.hex` imagen en memoria desde LAD (con `; CP`) → **archivo** | línea `Cargador: LAD=… CP=… imagen en …` → **stdout** |
| 6 | Léxico (Taller 01) `S/lexico` | `.djl` (ideal `.pp.djl`) | `S/lexico ENTRADA.pp.djl OUT/N.tok` | informe completo (listado de tokens + TABLA DE SÍMBOLOS + TABLA DE CONSTANTES + RESUMEN) → **stdout**; `OUT/N.tok` tokens `codigo linea entrada lexema` → **archivo** (2º argumento opcional) | errores léxicos `linea N, columna C: ...` → **stderr** (y como línea `ERROR` dentro del listado de stdout) |
| 7 | Generación de código (compilador) `S/compilador` | `.djl` (ideal `.pp.djl`) | `S/compilador ENTRADA.pp.djl -o OUT/N.asm [-l OUT/N.lst] [-p 6]` | `OUT/N.asm` ensamblador DJ-64 generado → **archivo** (si falta `-o`, a **stdout**); con `-l`: `OUT/N.lst` → **archivo** | resumen `compilador: X -> Y: n funciones, n globales[, n actores], 0 errores` → **stderr**; si hay errores, no genera y `return 1` |
| 8 | Análisis sintáctico / prueba de escritorio (compilador) `S/compilador` | `.djl` (ideal `.pp.djl`) | `S/compilador -d ENTRADA.pp.djl -o OUT/N.asm` | prueba de escritorio LALR(1): tabla paso/pila/preanálisis/acción, termina en `aceptar`/`rechazar` → **stdout** | errores sintácticos en español con línea (y token encontrado/esperado) → **stderr** |
| 9 | Análisis semántico / tabla de símbolos (compilador) `S/compilador` | `.djl` (ideal `.pp.djl`) | `S/compilador -t ENTRADA.pp.djl -o OUT/N.asm` | TABLA DE SÍMBOLOS DEL COMPILADOR (+ REGISTROS struct + ACTORES si hay) → **stdout** | errores semánticos con línea → **stderr** |
| 10 | Listado completo del compilador `S/compilador` | `.djl` (ideal `.pp.djl`) | `S/compilador ENTRADA.pp.djl -o OUT/N.asm -l OUT/N.lst` | `OUT/N.lst`: listado léxico (tokens) + tablas del léxico + tabla de símbolos del compilador, todo junto → **archivo** | el `.asm` se genera igual → **archivo** |

Notas de exactitud (lo que de verdad hace el código, no el README):

- **`preprocesador`**: parsea `-I carpeta` sólo al principio, en pares, hasta un máximo
  de 16; luego `entrada [salida]`. Sin `salida` escribe a **stdout** (`preprocesador.l:258-267`).
  No acepta `-o`; la salida es un argumento posicional. Siempre imprime el resumen final
  por stderr (`:286-288`), incluso sin errores.
- **`ensamblador`**: firma `entrada.asm salida.obj [-s]`. El `-s` **sólo se reconoce si
  es el 3er argumento** (`argc>3 && !strcmp(argv[3],"-s")`, `ensamblador.l:425`); no es
  getopt. La tabla de símbolos sale por **stderr**, no por stdout. El nombre del módulo
  (`H nombre …`) se deriva del nombre del `.obj` de salida (`:432-435`).
- **`enlazador`**: usa `getopt(argc,argv,"o:l:x:")` (`enlazador.l:316`). `-o` es
  **obligatorio**; `-l LAD` (hex) y `-x imagen.hex` van juntos (si das `-x` sin `-l`,
  error de uso). Los `.obj` de entrada son posicionales tras las opciones. El mapa de
  carga y las líneas `Enlazador:`/`Cargador:` salen por **stdout**. Acepta hasta 32
  módulos.
- **`lexico`**: firma `programa.djl [tokens.txt]`. El informe legible (tokens, 2 tablas,
  resumen) va siempre a **stdout**; el 2º argumento, si se da, recibe el volcado
  `codigo linea entrada lexema` para la fase 2. No tiene más flags.
- **`compilador`**: parseo manual de argv (`compilador.y:549-562`), no getopt. Flags
  reales: `-o salida.asm`, `-l listado.txt`, `-p decimales`, `-d`, `-t`. El primer
  argumento sin `-` es la entrada. `-d` y `-t` **escriben a stdout y pueden coexistir
  con `-o`** (se genera el `.asm` sólo si no hubo errores). Con errores léxicos,
  sintácticos o semánticos: mensaje por stderr y `return 1`, no genera código.

---

## 2. Extras por etapa (informes adicionales que SÍ existen en el código)

Para cada etapa, los informes/salidas auxiliares reales y la **bandera/condición** que
los activa. Nada inventado.

### Preprocesador (`preprocesador.l`)
- **Resumen de preprocesado** (siempre, stderr): `N archivo(s) incluido(s), N repetida(s)
  omitida(s), N macro(s) definida(s), N reemplazo(s), N error(es)` (`:286-288`).
- **Guarda de inclusión** (condición: un `#include` pide un archivo ya copiado): nota
  `"X" ya se incluyó antes: no se vuelve a copiar` → stderr, y cuenta en "omitidas"
  (`incluir()`, rama `ya_incluido`).
- **Detección de inclusión circular** (error): `inclusión circular de "X"` → stderr.
- **Profundidad excesiva** (error): `demasiados #include anidados` (límite 16).
- **Directiva desconocida / archivo inexistente / macro redefinida** → stderr.
- **Numeración de líneas conservada**: el preprocesado mantiene la cuenta de líneas
  (las directivas y omisiones dejan línea en blanco) para que los errores del compilador
  casen con el `.pp`. No hay bandera para "numerar líneas visibles" ni para "listar
  inclusiones" por separado: el listado de inclusiones es sólo el conteo del resumen.
- **No existe** flag `-o` ni modo "listar includes": el único control es `-I` y el 2º
  argumento posicional (archivo vs stdout).

### Ensamblador (`ensamblador.l`)
- **Tabla de símbolos** (bandera `-s` como 3er argumento, stderr): columnas SIMBOLO /
  CLASE (codigo/dato/constante/externo) / VALOR (hex 64 bits) / LINEA, con marca
  `(global)` (`mostrar_tabla`, `:369-376`).
- **Resumen de ensamblado** (siempre, stderr): `nombre: N palabras de código, N de
  datos, N reubicables, N exportados, N referencias externas` (`:439-442`).
- **Módulo objeto con reubicación en línea** (el `.obj`): registros `H`, `;G` (globales
  exportados por `.global`), `;X` (referencias externas por `.externo`), `D`/`C` por
  sección, prefijo `R` en palabras reubicables, `E entrada` (`escribir_objeto`, `:345-367`).
  Las direcciones son relativas en hex.
- **Errores de las dos pasadas** (stderr): `línea N: error: …` (símbolo no definido,
  instrucción desconocida, operandos, registro inválido, etc.); con errores no escribe
  el `.obj` y `return 1`.
- **No hay** listado `.lst` propio del ensamblador ni flag de "listado legible": el
  único informe adicional es `-s` (tabla de símbolos).

### Enlazador / Cargador (`enlazador.l`)
- **Mapa de carga / enlace** (siempre que enlaza OK, stdout): `Enlazador: N módulo(s), N
  palabras (N código + N datos)` y una tabla por módulo con `MODULO BASE_COD BASE_DAT
  CODIGO DATOS ARCHIVO`, más `N símbolos globales, N palabras marcadas con R` (`:355-368`).
- **Módulo objeto enlazado** (`-o`, archivo): un único `.obj` contiguo sin `;G`/`;X`,
  con `R` donde haya que reubicar al cargar (`escribir_enlazado`, `:275-294`).
- **Imagen de carga `.hex`** (bandera `-x imagen.hex` + `-l LAD`, archivo): cabecera
  `; imagen cargada en LAD=…`, `; CP …`, luego secciones `D` y `C` con direcciones
  absolutas `LAD+dir` (`cargar`, `:297-328`). Reubica sumando LAD a los 32 bits bajos
  de cada palabra marcada `R`.
- **Línea del cargador** (con `-x`, stdout): `Cargador: LAD=… CP=… imagen en …`.
- **Errores de lectura/enlace** (stderr): encabezado H faltante, falta E, tamaños que no
  cuadran, símbolo global duplicado, **referencia externa no resuelta**, módulo mal
  formado; con errores `return 1`.
- **Reubicación**: tanto las palabras `R` locales como las referencias `;X` se
  reescriben con la dirección enlazada y salen marcadas `R` en el enlazado final.

### Léxico del Taller 01 (`lexico.l`, binario `lexico`)
- **Listado de tokens** (siempre, stdout): `LINEA COL LEXEMA CATEGORIA CODIGO TABLA`
  (`main` del `#else`, `:405-412`). La columna TABLA liga el token a su entrada:
  `S<n>` = símbolo n, `C<n>` = constante n.
- **Las 11 categorías** (verificadas en el `enum` y `nombre_categoria`, `:296-302`):
  100 PALABRA_RESERVADA, 200 IDENTIFICADOR, 300 CONSTANTE_ENTERA, 400 CONSTANTE_REAL,
  500 CONSTANTE_CARACTER, 600 CONSTANTE_CADENA, 700 OP_ARITMETICO, 800 OP_RELACIONAL,
  900 OP_LOGICO, 1000 ASIGNACION, 1100 DELIMITADOR (más 0 = ERROR léxico).
- **TABLA DE SÍMBOLOS (identificadores)** (siempre, stdout): `# NOMBRE CATEGORIA LONG
  USOS TIPO AMBITO DIR LINEAS`; TIPO/AMBITO/DIR salen como `-` (reservados a fases
  posteriores) (`imprimir_simbolos`, `:316-331`).
- **TABLA DE CONSTANTES (literales)** (siempre, stdout): `# TIPO LEXEMA VALOR
  PALABRA_DJ-64 USOS LINEAS`, una entrada por valor distinto; para cadenas, nº de
  palabras (`imprimir_constantes`, `:333-349`).
- **RESUMEN por categoría** (siempre, stdout): conteo por categoría + TOTAL DE TOKENS +
  ERRORES LEXICOS (`imprimir_resumen`, `:352-360`).
- **Volcado de tokens para la fase 2** (2º argumento `tokens.txt`, archivo): una línea
  `codigo linea entrada lexema` por token.
- **Errores léxicos** (stderr): `línea N, columna C: error léxico: msg: lexema`; además
  cada error aparece como línea `ERROR` dentro del listado de stdout. `return 1` si hubo
  errores.

### Compilador DJL (`compilador.y` + `semantico.c` + `generador.c`, binario `compilador`)
- **Código ensamblador generado** (`-o salida.asm`, archivo; sin `-o` → stdout):
  cabecera de comentarios + `inicio:` + funciones + `.datos` con globales/constantes/
  cadenas/tablas de actores (`generar`, `generador.c:822+`).
- **Listado completo** (`-l listado.txt`, archivo): junta el listado léxico (tokens),
  las tablas del léxico (`lex_tablas`) y la tabla de símbolos del compilador
  (`imprimir_tabla`) en un solo archivo (`compilador.y:590-595`).
- **Prueba de escritorio LALR(1)** (`-d`, stdout): activa `yydebug` y reescribe la traza
  de Bison como pasos `paso | pila (cima a la derecha) | preanálisis | acción`, con
  acciones `desplazar <token>`, `reducir A -> α`, `recuperar …`, y cierre
  `aceptar`/`rechazar` (`compilador.y:135-230`, `:574-585`). Esto es lo más cercano a
  "ver la pila y las acciones de la gramática"; **no** hay volcado de AST independiente.
- **Tabla de símbolos del compilador (semántica)** (`-t`, stdout): `# NOMBRE CLASE TIPO
  AMBITO NIV DIRECCION LINEA USOS LEXICO`, con clases variable/constante/parametro/
  funcion/actor/manejador/estado; además secciones REGISTROS (struct, con offsets de
  campos) y ACTORES (estado y operaciones) si existen (`imprimir_tabla`, `semantico.c:1220`).
  La columna LEXICO (`S<n>`) liga cada símbolo con la entrada del léxico.
- **Decimales de `print`** (`-p N`, afecta al `.asm` generado): por omisión 6
  (`compilador.y:548`, pasado a `generar(..., decimales)`).
- **Errores con línea**: léxicos (`línea N, columna C`, vienen del léxico embebido),
  sintácticos (`línea N: error sintáctico: se encontró X y se esperaba …`, en español,
  con token encontrado y lista de esperados; recuperación de errores con `error ";"` /
  `error bloque`), semánticos (`error_semantico(linea, …)`). Todo por **stderr**. Resumen
  final `compilador: … N errores léxicos, N sintácticos y N semánticos; no se genera
  código` y `return 1` (`compilador.y:597-607`). Las columnas de error son
  **línea** (y columna sólo en los léxicos); los sintácticos/semánticos dan línea, no
  columna.

---

## 3. Grafo de transformaciones alcanzables

Desde cada extensión, a qué se puede llegar y con qué cadena (flags reales). `LIB` y
`PROG` como arriba; LAD por defecto `1000`.

```
.djl ──preprocesador──────────────> .pp.djl
      S/preprocesador -I LIB in.djl out.pp.djl

.pp.djl ──compilador (generación)─> .asm   (+ .lst con -l, + informes con -d/-t)
         S/compilador in.pp.djl -o out.asm -l out.lst -p 6

.djl / .pp.djl ──lexico───────────> informe de tokens (stdout) + .tok (archivo)
                S/lexico in.pp.djl out.tok

.asm ──preprocesador──────────────> .pp.asm
      S/preprocesador -I LIB -I PROG in.asm out.pp.asm
      (para una cadena autocontenida como spl.sh, hay que vaciar .global/.externo
       del .pp.asm antes de ensamblar; spl.sh lo hace con sed, paso "2. Unión")

.pp.asm ──ensamblador─────────────> .obj   (+ tabla de símbolos con -s)
         S/ensamblador in.pp.asm out.obj -s

.obj ──enlazador──────────────────> .enlazado.obj
      S/enlazador -o out.enlazado.obj in.obj [in2.obj ...]

.obj ──enlazador (cargador)───────> .enlazado.obj + .hex
      S/enlazador -o out.enlazado.obj -l LAD -x out.hex in.obj [...]
```

Cadena completa `.djl → .hex` (la de `spl.sh`, encadenando los pasos de arriba):

```
1. S/preprocesador -I LIB            prog.djl        N.pp.djl
2. S/compilador                      N.pp.djl  -o N.asm -l N.lst -p 6
3. S/preprocesador -I LIB -I PROG    N.asm           N.pp.asm      (el .asm trae #include "djl.asm")
4. (unión) vaciar líneas .global/.externo de N.pp.asm                (sed en spl.sh)
5. S/ensamblador                     N.pp.asm        N.obj
6. S/enlazador -o N.obj -l LAD -x    N.hex           N.obj          (OJO: spl.sh reusa N.obj como -o)
```

Cadena `.asm → .hex`: igual desde el paso 3 (sin pasos 1-2).

Alcanzabilidad resumida:
- `.djl` → `.pp.djl`, `.asm`, `.lst`, `.tok`, informes léxico/sintáctico/semántico; y
  encadenando, `.pp.asm` → `.obj` → `.hex`.
- `.pp.djl` → `.asm`, `.lst`, `.tok`, informes (y luego la cadena ASM).
- `.asm` → `.pp.asm` → `.obj` → (`.enlazado.obj`, `.hex`).
- `.pp.asm` → `.obj` → (`.enlazado.obj`, `.hex`).
- `.obj` → `.enlazado.obj`, `.hex`.
- `.hex` es terminal para el transformador (de ahí, ejecutar, que es otra parte).

---

## 4. Recomendación: qué exponer en el diálogo transformador de la GUI

Separado en **transformaciones de pipeline** (producen el siguiente artefacto) e
**informes de análisis** (inspección, no avanzan el pipeline). Comando concreto por
opción. El transformador debería, igual que `spl.sh`, **preprocesar un `.djl` crudo a
`.pp.djl` antes** de pasarlo al `lexico`/`compilador` (salvo que ya sea `.pp.djl`).

### Transformaciones de pipeline (avanzan .djl → … → .hex)

| Desde | Opción visible | Comando | Produce |
|---|---|---|---|
| `.djl` | Preprocesar (DJL) | `S/preprocesador -I LIB in.djl out.pp.djl` | `.pp.djl` |
| `.djl`/`.pp.djl` | Compilar a ensamblador | `S/compilador in.pp.djl -o out.asm -p 6` | `.asm` |
| `.asm` | Preprocesar (ASM) | `S/preprocesador -I LIB -I PROG in.asm out.pp.asm` | `.pp.asm` |
| `.asm`/`.pp.asm` | Ensamblar | `S/ensamblador in.pp.asm out.obj` | `.obj` |
| `.obj` | Enlazar | `S/enlazador -o out.enlazado.obj in.obj` | `.enlazado.obj` |
| `.obj` | Cargar a imagen (.hex) | `S/enlazador -o out.enlazado.obj -l LAD -x out.hex in.obj` | `.hex` (+ `.enlazado.obj`) |

Opción compuesta útil: **"Compilar y preparar .pp.asm autocontenido"** que replique los
pasos 2-4 de `spl.sh` (compilar, preprocesar el `.asm`, vaciar `.global`/`.externo`),
porque sin el vaciado el `.obj` queda con `;G`/`;X` y el cargador de un solo módulo no es
el camino normal.

### Informes de análisis (no avanzan el pipeline)

| Desde | Informe | Comando | Dónde leerlo |
|---|---|---|---|
| `.djl`/`.pp.djl` | Tokens + tabla de símbolos + tabla de constantes + resumen (léxico Taller 01) | `S/lexico in.pp.djl out.tok` | **stdout** (informe) + `out.tok` (tokens para fase 2) |
| `.djl`/`.pp.djl` | Prueba de escritorio LALR(1) (pila/acciones) | `S/compilador -d in.pp.djl -o /tmp/descartar.asm` | **stdout** |
| `.djl`/`.pp.djl` | Tabla de símbolos del compilador (semántica: struct, actores) | `S/compilador -t in.pp.djl -o /tmp/descartar.asm` | **stdout** |
| `.djl`/`.pp.djl` | Listado completo (tokens + tablas léxico + tabla semántica) | `S/compilador in.pp.djl -o /tmp/descartar.asm -l out.lst` | `out.lst` |
| `.asm`/`.pp.asm` | Tabla de símbolos del ensamblador | `S/ensamblador in.asm out.obj -s` | **stderr** (capturar y mostrar) |
| `.obj` | Mapa de enlace/carga | `S/enlazador -o out.enlazado.obj in.obj` | **stdout** |
| cualquiera preprocesable | Resumen de preprocesado (includes/macros/omitidas/errores) | el `stderr` de cualquier `preprocesador …` | **stderr** |

Detalles para la GUI:
- Para `-d`/`-t` hay que dar un `-o` a un archivo temporal descartable (el compilador
  quiere entrada; `-o` no es obligatorio pero evita volcar el `.asm` a stdout mezclado).
  `-d`/`-t` imprimen aunque el programa tenga errores, y el returncode puede ser ≠0:
  **mostrar siempre stdout y stderr**, no abortar sólo por el código de salida.
- `lexico` y la tabla del ensamblador (`-s`) y el resumen del preprocesador salen por
  **stderr**/stdout distintos; el visor debe mostrar ambos canales.
- El enlazador `-o` **sobrescribe** el archivo que se le pase; si en la GUI el input y el
  `-o` coinciden (como hace `spl.sh`), se pisa el `.obj`. Usar un nombre `.enlazado.obj`
  distinto en la carpeta temporal.

---

## 5. Riesgos y notas

- **Flags que NO existen aunque el README/diseño los sugiera o se asuman:**
  - `preprocesador` **no** tiene `-o`: la salida es el 2º argumento posicional (sin él,
    stdout). El diseño previo escribió `preprocesador -I … in out.pp` (correcto) pero no
    hay opción con nombre.
  - `ensamblador` **no** usa getopt: `-s` sólo se reconoce si es **literalmente el 3er
    argumento** (`argv[3]`). Ponerlo en otra posición lo ignora. No hay `-l`/listado
    `.lst` ni `-o` en el ensamblador.
  - La tabla de símbolos del ensamblador (`-s`) sale por **stderr**, no por stdout (el
    diseño previo decía "a stdout"; es stderr).
  - `enlazador`: `-o` es **obligatorio**; `-x` exige `-l`. No hay flag para elegir
    formato de salida ni verbosidad; el mapa de carga siempre va a stdout cuando enlaza
    bien.
  - `compilador`: no hay getopt; `-d` y `-t` van a **stdout** (no a archivo). No existe
    volcado de AST ni de la pila fuera de lo que `-d` reconstruye de la traza de Bison.
    No hay flag para emitir sólo el análisis léxico (para eso está el binario `lexico`).
- **`lexico` (Taller 01) vs. léxico embebido en `compilador`:** es el **mismo
  `lexico.l`**, compilado dos veces (`compilar_y_probar.sh:54-64`):
  - `./lexico` (sin `-DCOMPILADOR`): modo **stand-alone**, cada regla sólo **lista** el
    token; `main` propio; informe y tablas a stdout; `.tok` opcional.
  - dentro de `./compilador` (`-DCOMPILADOR`, enlazado con `compilador.tab.c`): cada
    regla **devuelve** el token a Bison (`DEVOLVER`), rellena `yylval`, y las tablas se
    exponen vía `lex_listar`/`lex_tablas` que el compilador invoca para el listado `-l`.
    Los códigos de token son idénticos. Consecuencia para la GUI: los informes de tokens
    "sueltos" se obtienen con `./lexico`; dentro del compilador los mismos datos sólo
    aparecen en el listado `-l` (y las tablas, en `-t`/`-l`), no por separado.
  - Diferencia práctica: `./lexico` sobre un `.djl` sin preprocesar marcará `#include`/
    `#define` como **error léxico** ("directiva sin preprocesar"); por eso conviene
    preprocesar a `.pp.djl` antes de tokenizar, igual que hace `compilar_y_probar.sh`.
- **Recompilación de binarios:** los informes dependen de que el binario esté compilado y
  **al día** con su fuente. `spl.sh` recompila `preprocesador/ensamblador/enlazador` si el
  `.l` es más nuevo que el binario, y el `compilador` si cualquiera de
  `compilador.y lexico.l semantico.c generador.c djl.h` cambió; **también hace falta
  `lexico` compilado aparte** (sólo `compilar_y_probar.sh` lo compila; `spl.sh` no lo
  necesita y no lo compila). La GUI (transformador) no compila nada: si falta `lexico`,
  el informe de tokens stand-alone no estará disponible aunque exista `compilador`.
  Ninguna salida nueva requiere recompilar con banderas distintas: todas las flags viven
  en los binarios tal cual se compilan hoy.
- **Rutas de librerías (Fase 3):** `spl.sh` usa `-I ejemplos/spl/_lib` (DJL y ASM) y
  además `-I spl/programas` para el `.asm`. El transformador debe reproducir esas `-I`
  para que `#include "matematicas.djl"` / `#include "djl.asm"` resuelvan. Si `_lib` se
  mueve otra vez, estas rutas se rompen.
- **Unión `.global`/`.externo`:** un `.pp.asm` recién preprocesado conserva `.global`/
  `.externo`; `spl.sh` los vacía con `sed` (paso 2) antes de ensamblar para obtener un
  `.obj` autocontenido sin `;G`/`;X`. Si el transformador ofrece "Ensamblar" directo
  sobre un `.pp.asm` con esas directivas, el `.obj` tendrá `;G`/`;X` (válido para
  enlazar varios módulos, pero no es el camino de un solo módulo→cargador).

---

## Resumen (tabla maestra condensada)

| Etapa | Comando mínimo | Artefacto/informe → destino |
|---|---|---|
| Preproc. DJL | `preprocesador -I LIB in.djl out.pp.djl` | `.pp.djl` → archivo; resumen → stderr |
| Preproc. ASM | `preprocesador -I LIB -I PROG in.asm out.pp.asm` | `.pp.asm` → archivo; resumen → stderr |
| Ensamblador | `ensamblador in.pp.asm out.obj [-s]` | `.obj` → archivo; `-s`→tabla símbolos + resumen → stderr |
| Enlazador | `enlazador -o out.enlazado.obj in.obj` | `.enlazado.obj` → archivo; mapa de enlace → stdout |
| Cargador | `enlazador -o out.enlazado.obj -l LAD -x out.hex in.obj` | `.hex` (+ `.enlazado.obj`) → archivo; línea Cargador → stdout |
| Léxico | `lexico in.pp.djl out.tok` | informe tokens+2 tablas+resumen → stdout; `.tok` → archivo; errores → stderr |
| Compilar (gen) | `compilador in.pp.djl -o out.asm [-l out.lst] [-p 6]` | `.asm` (+ `.lst`) → archivo; resumen → stderr |
| Sintáctico | `compilador -d in.pp.djl -o out.asm` | prueba de escritorio LALR(1) → stdout |
| Semántico | `compilador -t in.pp.djl -o out.asm` | tabla de símbolos compilador → stdout |
| Listado | `compilador in.pp.djl -o out.asm -l out.lst` | tokens+tablas léxico+tabla semántica → `.lst` |
