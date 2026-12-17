---
title: "El sistema de procesamiento de lenguaje del DJ-64"
subtitle: "Estudio de las siete etapas, explicadas con el ejemplo `busqueda_binaria`"
author: "Lenguajes de programación — DJ-64 / DJL"
date: ""
lang: es
documentclass: article
papersize: a4
geometry: margin=2.3cm
fontsize: 11pt
toc: true
toc-depth: 2
numbersections: true
header-includes:
  - \usepackage{fvextra}
  - \DefineVerbatimEnvironment{Highlighting}{Verbatim}{breaklines,commandchars=\\\{\}}
  - \usepackage{booktabs}
  - \usepackage{longtable}
---

\newpage

# Introducción

Este documento estudia, una por una, las siete etapas del sistema de procesamiento de lenguaje (SPL) del computador **DJ-64** y su lenguaje de alto nivel **DJL**:

1. Preprocesador
2. Analizador léxico
3. Analizador sintáctico
4. Analizador semántico
5. Generador de código
6. Ensamblador
7. Enlazador / cargador

Para cada etapa se explica **qué hace y cómo funciona**, y luego se muestra **qué produjo exactamente al procesar el ejemplo `busqueda_binaria`**, explicando el porqué de cada detalle de su salida: por qué el preprocesador borró el `#define`, por qué el compilador inventó una etiqueta `inicio:` que no estaba en el código, por qué las variables se vuelven desplazamientos sobre `R6`, por qué el módulo objeto marca ciertas palabras con `R`, etc.

Todas las salidas citadas son **reales**: se obtuvieron ejecutando el pipeline completo sobre el ejemplo, no son reconstruidas a mano.

## El programa de ejemplo

El fuente `busqueda_binaria.djl` implementa la búsqueda binaria sobre un arreglo ordenado de 9 enteros y busca el valor 10:

```c
#define N 9

int busqueda_binaria(int arreglo[], int tam, int valor){
    int izq=0;
    int der=tam-1;
    int medio=tam/2;
    while(izq<=der){
        if(arreglo[medio]==valor){
            return medio;
        }
        else if(arreglo[medio]>valor){
            der=medio-1;
            medio=(izq+der)/2;
        }
        else{
            izq=medio+1;
            medio=(izq+der)/2;
        }
    }
    return -1;
}

int main(){
    int array[N];
    array[1]=1;  array[2]=2;  array[3]=2;
    array[4]=3;  array[5]=4;  array[6]=7;
    array[7]=10; array[8]=11; array[9]=11;
    int posicion=busqueda_binaria(array, N, 10);
    print(posicion);
}
```

Al ejecutarlo, el programa imprime **`7`**: el valor 10 está en `array[7]`.

## El camino completo

El orquestador `spl.sh` encadena las etapas así (los nombres entre paréntesis son los archivos que se van generando):

```text
busqueda_binaria.djl               (alto nivel)
  |  preprocesador                 resuelve #include y #define del DJL
  v
busqueda_binaria.pp.djl            (alto nivel preprocesado)
  |  compilador DJL                léxico + sintáctico + semántico + generación
  v                                (produce .asm y un listado .lst)
busqueda_binaria.asm               (ensamblador, con #include "djl.asm")
  |  preprocesador                 pega djl.asm + fpu.asm; se quitan .global/.externo
  v
busqueda_binaria.pp.asm            (ensamblador autocontenido)
  |  ensamblador (2 pasadas)       traduce a módulo objeto reubicable
  v
busqueda_binaria.obj               (módulo objeto H/D/C/R/E)
  |  enlazador-cargador            reubica en LAD y escribe la imagen
  v
busqueda_binaria.hex               (imagen de memoria) -> emulador DJ-64 -> "7"
```

Un dato numérico que sirve de hilo conductor: el `.asm` que genera el compilador tiene **266 líneas**, pero tras pegar la biblioteca de runtime pasa a **1241 líneas** en el `.pp.asm`; el módulo final tiene **920 palabras de código y 114 de datos**, y el programa ejecuta **311 instrucciones** hasta imprimir el 7.

\newpage

# Etapa 1 — Preprocesador

## Funcionamiento

El preprocesador (`spl/preprocesador.l`, escrito en Flex) recibe un archivo fuente —de DJL o de ensamblador, le da igual, porque solo trabaja a nivel de texto— y devuelve el mismo texto con dos directivas resueltas:

- **`#include "archivo"`**: se reemplaza por el contenido del archivo indicado, que a su vez se preprocesa (inclusiones anidadas). La ruta se busca primero junto al archivo que la incluye y, si no está, en las carpetas pasadas con `-I`.
- **`#define NOMBRE valor`**: desde esa línea en adelante, cada aparición del identificador `NOMBRE` se sustituye por `valor`. El valor se expande al definirlo, de modo que un `#define` puede usar macros anteriores.

Tres reglas importantes de su diseño:

1. **Guarda de inclusión.** Cada archivo se copia **una sola vez** por ejecución, aunque se pida varias veces (directa o indirectamente). Para ello guarda el `realpath` de cada archivo ya incluido. Así, al unir un programa con sus librerías, ninguna rutina ni etiqueta queda duplicada.
2. **No sustituye dentro de cadenas `"..."` ni de comentarios `//`.** Un identificador que coincida con una macro pero esté dentro de una cadena o un comentario se deja intacto.
3. **Preserva la numeración de líneas.** Cuando una directiva desaparece (como un `#define`), su línea no se elimina: queda **en blanco**. Así, si una etapa posterior reporta un error "en la línea 7", esa línea 7 sigue siendo la misma del archivo original.

Detecta como errores: archivo inexistente, inclusión circular, demasiada profundidad de anidamiento y directivas desconocidas.

## En el ejemplo

El preprocesador se ejecuta **dos veces** en el camino del ejemplo. La primera, sobre el `.djl`.

El resumen que imprimió fue:

```text
preprocesador: 0 archivo(s) incluido(s), 0 inclusion(es) repetida(s) omitida(s),
               1 macro(s) definida(s), 2 reemplazo(s), 0 error(es)
```

Es decir: **1 macro definida** (`N`), **2 reemplazos** y **0 includes** (este `.djl` no incluye ninguna librería).

### Por qué desapareció el `#define`

El fuente empezaba con:

```c
#define N 9

int busqueda_binaria(...)
```

y el `.pp.djl` empieza con **dos líneas en blanco** seguidas de la función. La línea `#define N 9` cumplió su cometido —registrar que `N` vale 9— y, como toda directiva ya procesada, se borra de la salida porque el compilador no entiende `#define`. Pero no se elimina físicamente: queda vacía, para no mover la numeración (la función sigue empezando en la línea 3, igual que en el original).

### Por qué solo hubo 2 reemplazos, y no 3

`N` aparece en el fuente en tres sitios: `int array[N]`, `busqueda_binaria(array, N, 10)` y... aparentemente en los comentarios. Veámoslo en el `.pp.djl`:

```c
    //int array[N];          <- NO se reemplazó (está en un comentario)
    ...
    int array[9];            <- reemplazo 1
    ...
    int posicion=busqueda_binaria(array, 9, 10);   <- reemplazo 2
```

El `N` dentro del comentario `//int array[N];` **no se tocó**, porque el preprocesador respeta los comentarios. Por eso el contador dice 2 reemplazos y no 3: solo se sustituyeron las dos apariciones de `N` que estaban en código real. Las dos se volvieron el literal `9`.

### La segunda pasada (sobre el `.asm`)

Más adelante, tras el compilador, el preprocesador vuelve a actuar sobre el `.asm` generado. Ahí su resumen fue:

```text
preprocesador: 2 archivo(s) incluido(s), 0 inclusion(es) repetida(s) omitida(s),
               0 macro(s) definida(s), 0 reemplazo(s), 0 error(es)
```

Esta vez **incluyó 2 archivos**. El `.asm` termina con `#include "djl.asm"`, y `djl.asm` a su vez hace `#include "fpu.asm"`: son los 2 archivos. Así el programa pasa de 266 a 1241 líneas, porque ahora lleva pegada toda la biblioteca de runtime (rutinas de impresión, lectura de teclado y la aritmética de punto flotante). Esto se detalla en la etapa del ensamblador.

\newpage

# Etapa 2 — Analizador léxico

## Funcionamiento

El analizador léxico (`spl/lexico.l`, Flex) lee el texto ya preprocesado carácter a carácter y lo parte en **tokens** (unidades con significado: palabras reservadas, identificadores, números, operadores, delimitadores). Cada token tiene una **categoría** con un código numérico. Las categorías de DJL son:

| Código | Categoría |
|-------:|-----------|
| 101–127 | palabra reservada (`int`, `while`, `return`, ...) |
| 200 | identificador |
| 300 | constante entera |
| 400 | constante real |
| 500 | constante carácter |
| 600 | constante cadena |
| 701–705 | operador aritmético (`+ - * / %`) |
| 801–806 | operador relacional (`== != < <= > >=`) |
| 901–903 | operador lógico (`&& || !`) |
| 1001 | asignación (`=`) |
| 1101–1109 | delimitador (`( ) [ ] { } ; , .`) |

Además de reconocer los tokens, el léxico construye dos tablas:

- **Tabla de símbolos**: una entrada por identificador distinto, con su nombre, longitud, número de usos y las líneas donde aparece. Las columnas tipo, ámbito y dirección quedan vacías en esta etapa: el léxico no las puede saber (las llenan el semántico y el generador).
- **Tabla de constantes**: una entrada por **valor** distinto. Dos literales con el mismo valor comparten entrada.

Valida la longitud de los identificadores (máx. 31) y reporta caracteres no válidos. Cuando funciona dentro del compilador, en lugar de solo listar los tokens se los pasa al analizador sintáctico.

## En el ejemplo

El compilador generó un listado (`busqueda_binaria.lst`) con la secuencia de tokens y las dos tablas. El resumen final fue:

```text
RESUMEN
  PALABRA_RESERVADA       18      OP_RELACIONAL            3
  IDENTIFICADOR           43      ASIGNACION              17
  CONSTANTE_ENTERA        29      DELIMITADOR             81
  OP_ARITMETICO            9      TOTAL DE TOKENS        200
  ERRORES LEXICOS          0
```

El programa son **200 tokens**, sin errores léxicos y sin ninguna constante real, de carácter ni de cadena (todo son enteros).

### Lectura de las primeras líneas

Las primeras filas del listado muestran cómo se parte la cabecera de la función:

```text
LINEA  COL  LEXEMA             CATEGORIA          CODIGO  TABLA
    3    1  int                PALABRA_RESERVADA     101
    3    5  busqueda_binaria   IDENTIFICADOR         200  S1
    3   21  (                  DELIMITADOR          1101
    3   22  int                PALABRA_RESERVADA     101
    3   26  arreglo            IDENTIFICADOR         200  S2
    3   33  [                  DELIMITADOR          1103
    3   34  ]                  DELIMITADOR          1104
```

Cada token lleva su **línea y columna** (para los mensajes de error) y, si es identificador o constante, el **índice en su tabla** (`S1`, `S2`, ... para símbolos; `C1`, `C2`, ... para constantes). Así `busqueda_binaria` es el símbolo `S1`, `arreglo` es `S2`, etc.

### La tabla de símbolos del léxico

```text
  #  NOMBRE              CATEGORIA      LONG USOS  TIPO AMBITO DIR  LINEAS
  1  busqueda_binaria    IDENTIFICADOR   16    2   -    -      -    3, 49
  2  arreglo             IDENTIFICADOR    7    3   -    -      -    3, 11, 15
  3  tam                 IDENTIFICADOR    3    3   -    -      -    3, 6, 7
  ...
  7  medio               IDENTIFICADOR    5    8   -    -      -    7, 11, 12, 15, 16, 17, 21, 22
  9  array               IDENTIFICADOR    5   11   -    -      -    37..49
 10  posicion            IDENTIFICADOR    8    2   -    -      -    49, 50
```

Hay **10 identificadores distintos**. Nótese que el léxico cuenta usos y líneas (p. ej. `medio` aparece 8 veces), pero las columnas **TIPO, ÁMBITO y DIR están en `-`**: en esta fase el analizador aún no sabe que `medio` es un `int` local de `busqueda_binaria` que vivirá en `R6-3`. Eso lo decidirán las etapas 4 y 5. El propio listado lo advierte: *"(TIPO, ÁMBITO y DIR los llenan el análisis semántico y la generación de código)"*.

### La tabla de constantes

```text
  #  TIPO    LEXEMA  VALOR  PALABRA DJ-64      USOS  LINEAS
  1  ENTERA  0       0      0000000000000000     1   5
  2  ENTERA  1       1      0000000000000001     6   6, 16, 21, 27, 38
  3  ENTERA  2       2      0000000000000002     6   7, 17, 22, 39, 40
  ...
 10  ENTERA  10      10     000000000000000A     2   44, 49
```

Hay **12 constantes distintas por valor**. Un detalle clave: la constante `1` aparece **6 veces** (en las líneas 6, 16, 21, 27, 38) pero ocupa **una sola entrada** (`C2`), porque la tabla guarda una fila por valor distinto, no por aparición. La columna "PALABRA DJ-64" ya muestra cómo quedará ese valor como palabra de 64 bits (`10` en decimal es `0A` en hexadecimal).

\newpage

# Etapa 3 — Analizador sintáctico

## Funcionamiento

El analizador sintáctico (`spl/compilador.y`, GNU Bison) recibe el flujo de tokens del léxico y comprueba que respeten la **gramática** de DJL. Es un analizador **LALR(1)**: lee los tokens de izquierda a derecha y, con un solo token de anticipación, va **desplazando** (apilando tokens) y **reduciendo** (reconociendo que una secuencia encaja con una regla de la gramática). Si en algún punto ningún movimiento es posible, hay un error sintáctico.

La gramática describe la estructura de un programa DJL: declaraciones, funciones con sus parámetros, sentencias (`if`, `while`, `for`, `return`, asignaciones, `read`, `print`), y expresiones con su precedencia (`||`, `&&`, relacionales, `+ -`, `* / %`, unarios). La versión legible de la gramática está en `gramatica/djl.ebnf`.

A medida que reconoce las reglas, el sintáctico **no se limita a validar**: cada regla lleva una **acción semántica** que llama a `semantico.c` para construir, nodo a nodo, el **árbol sintáctico** del programa. Es decir, las etapas 3, 4 y 5 están entrelazadas: el sintáctico guía, el semántico comprueba y anota, y al final el generador recorre el árbol resultante.

Con la opción `-d`, el compilador puede imprimir una **prueba de escritorio**: la lista de todos los desplazamientos y reducciones, que es justamente la traza del autómata LALR(1).

## En el ejemplo

El resumen del compilador fue:

```text
compilador: ... 2 funcion(es), 0 variable(s) global(es), 0 errores
```

El analizador reconoció un programa bien formado: **2 funciones** (`busqueda_binaria` y `main`) y ninguna variable global. Cero errores sintácticos significa que toda la estructura (las cabeceras de función, el `while`, la cadena `if / else if / else`, las asignaciones, la llamada y el `print`) encajó con la gramática.

Algunos puntos de la estructura del ejemplo que el sintáctico tuvo que resolver:

- **`else if` encadenado.** DJL no tiene una palabra `elif`: el `else if` funciona porque la gramática permite que el cuerpo de un `else` sea, a su vez, una sentencia `if`. El analizador lo reconoce como un `if` anidado dentro del `else` del primero.
- **Precedencia en `(izq+der)/2`.** La gramática coloca `/` en un nivel de mayor prioridad que `+`, pero los paréntesis fuerzan a reducir primero `izq+der`. El árbol resultante divide la suma entre 2, no suma `izq` con `der/2`.
- **`arreglo[medio]` como acceso indexado.** El analizador reconoce el patrón `identificador [ expresión ]` como un acceso a un elemento de arreglo, distinto de una variable simple.
- **La llamada `busqueda_binaria(array, N, 10)`** se reconoce como una invocación de función con tres argumentos, que luego el semántico contrastará contra la firma declarada.

El árbol que se construye en esta etapa es lo que las etapas 4 y 5 anotan y traducen.

\newpage

# Etapa 4 — Analizador semántico

## Funcionamiento

El analizador semántico (`spl/semantico.c`) es llamado por las acciones del sintáctico, una vez por regla reconocida. Comprueba que el programa, además de estar bien **escrito**, tenga **sentido**. Sus responsabilidades:

- **Tabla de símbolos con ámbitos anidados.** Mantiene una pila: cada bloque `{ }` abre un ámbito; al cerrarlo, sus nombres dejan de verse. Así una variable local no se confunde con otra del mismo nombre en otra función.
- **Tipos.** Conoce `int`, `float`, `bool`, `char`, `struct` y arreglos de cualquiera de ellos. Calcula el tipo de cada expresión.
- **Comprobaciones:** que los nombres estén declarados y sin repetir en el mismo ámbito; que los tipos sean compatibles; que los índices de arreglo sean enteros; que las llamadas lleven el número y tipo de argumentos correctos; que `break`/`continue` estén dentro de un ciclo; que `return` concuerde con el tipo de la función; que las constantes no se modifiquen; que exista `main`.
- **Conversiones implícitas.** Inserta conversiones `int/char/bool -> float` (con la FPU) y `float -> int` truncando (con un aviso).
- **Asignación de direcciones.** Aquí se decide **dónde vivirá cada variable**: las globales reciben una etiqueta `g_nombre`; las locales y los parámetros se ubican como un **desplazamiento respecto a `R6`** (el puntero de marco de la función). Esta decisión es la que llena las columnas que el léxico había dejado vacías.

## En el ejemplo

El semántico produjo su propia tabla de símbolos, mucho más rica que la del léxico porque ya incluye tipo, ámbito y dirección:

```text
  #  NOMBRE            CLASE      TIPO    AMBITO            NIV DIRECCION            USOS
  1  busqueda_binaria  funcion    int     global             0  f_busqueda_binaria (marco 3)
  2  valor             parametro  int     busqueda_binaria   1  R6+2
  3  tam               parametro  int     busqueda_binaria   1  R6+3
  4  arreglo           parametro  int[]   busqueda_binaria   1  R6+4 (ref)
  5  izq               variable   int     busqueda_binaria   1  R6-1
  6  der               variable   int     busqueda_binaria   1  R6-2
  7  medio             variable   int     busqueda_binaria   1  R6-3
  8  main              funcion    int     global             0  f_main (marco 10)
  9  array             variable   int[9]  main               1  R6-9
 10  posicion          variable   int     main               1  R6-10
```

Comparemos esta tabla con la del léxico para ver qué **añadió** el semántico:

### Resolvió los tipos

El léxico solo sabía que `medio` era un identificador; el semántico determinó que es un `int`, que `arreglo` es `int[]` (arreglo de enteros) y que `array` es `int[9]` (arreglo de 9 enteros). Nótese que `array` tiene tipo `int[9]`: el `9` salió del `#define N 9` que el preprocesador ya había sustituido, y que el semántico exige que sea una **constante entera** conocida en compilación.

### Resolvió los ámbitos

Cada nombre lleva su ámbito y su nivel. `izq`, `der`, `medio` pertenecen a `busqueda_binaria` (nivel 1); `array` y `posicion` pertenecen a `main`. Son ámbitos separados: si `main` tuviera una variable `medio`, no chocaría con la de `busqueda_binaria`.

### Asignó las direcciones de marco

Esta es la parte más instructiva. Cada variable local y cada parámetro recibió una dirección **relativa a `R6`**:

- Los **parámetros** quedan en direcciones **positivas**: `valor` en `R6+2`, `tam` en `R6+3`, `arreglo` en `R6+4`. Esto refleja la convención de llamada: los argumentos se apilan antes de llamar, así que quedan "por encima" del marco.
- `arreglo` lleva la marca **`(ref)`**: un arreglo pasado como parámetro se pasa **por referencia**. En `R6+4` no está el arreglo entero, sino la **dirección** de su primer elemento. Por eso, como vimos en otras partes del proyecto, dentro de la función `arreglo` no conoce su tamaño; por eso el programador pasa `tam` aparte.
- Las **variables locales** quedan en direcciones **negativas**: `izq` en `R6-1`, `der` en `R6-2`, `medio` en `R6-3`. Crecen hacia abajo porque la pila del DJ-64 crece hacia direcciones menores.

También anotó que `busqueda_binaria` tiene un **marco de 3** palabras (sus tres locales) y `main` un marco de 10 (el arreglo de 9 ocupa 9 palabras, más `posicion`). Estos números reaparecen tal cual en el `.asm` (`RestarInm R7, 3` y `RestarInm R7, 10`).

Como no hubo ningún error semántico, se confirma que: todos los nombres estaban declarados, la llamada `busqueda_binaria(array, 9, 10)` encaja con la firma `(int[], int, int)`, los `return` devuelven enteros (como exige `int busqueda_binaria`), y existe `main`.

\newpage

# Etapa 5 — Generador de código

## Funcionamiento

El generador (`spl/generador.c`) recorre el árbol ya anotado y escribe un programa en **ensamblador del DJ-64**. Sus convenciones:

- **`R0`** es el acumulador: toda expresión deja su resultado en `R0`.
- **`R1`–`R5`** son temporales (`R1` suele ser el segundo operando).
- **`R6`** es el puntero de marco (FP) de la función en ejecución.
- **`R7`** es el puntero de pila (SP); la pila crece hacia direcciones menores.

El marco de una función, tras el prólogo, se organiza así:

```text
   R6+2 ...   parámetros (el último argumento queda en R6+2)
   R6+1       dirección de retorno (la apila "Llamar")
   R6+0       R6 de quien llamó
   R6-1 ...   variables locales
```

La convención de llamada es: `Push arg1 ... Push argN; Llamar f_nombre; SumarInm R7, N` (quien llama limpia los argumentos de la pila); el valor de retorno vuelve en `R0`.

Las **etiquetas** que inventa siguen un esquema fijo para no chocar con las de las librerías: `f_<función>` (entrada), `r_<función>` (salida/epílogo), `g_<global>`, `L<n>` (saltos de `if`/`while`), `k<n>` (constantes de 64 bits) y `s<n>` (cadenas).

Al final emite un `#include "djl.asm"` para traer la biblioteca de runtime, y una sección `.datos` con la variable `limite_pila`.

## En el ejemplo

El `.asm` generado tiene 266 líneas. Vamos a explicar sus piezas, que es justo lo que preguntabas: **de dónde salen cosas que no estaban en el código original**.

### El `inicio:` que no estaba en el código

El `.asm` empieza con algo que no escribiste:

```asm
inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar
```

Esto es el **punto de arranque del programa**. En C uno "empieza por `main`", pero una máquina necesita un primer bloque de instrucciones concreto. El generador crea la etiqueta `inicio:` como ese arranque, y hace tres cosas:

1. **Fija el límite de la pila.** `limite_pila` guarda la dirección mínima a la que puede bajar la pila. Toma su dirección, le suma un **margen de 64 palabras** (`MARGEN_PILA`, reservado para temporales y para la biblioteca) y lo guarda. Este margen es el origen del `SumarInm R0, 64`.
2. **Llama a `main`** con `Llamar f_main`.
3. **`Parar`** cuando `main` regresa: ahí termina el programa.

O sea, `inicio:` es el equivalente del "código de arranque" que en un sistema real pone el runtime antes de `main`.

### El prólogo y epílogo de cada función

La función `busqueda_binaria` no empieza directamente con tu `int izq=0`. Antes hay un **prólogo**:

```asm
f_busqueda_binaria:
            Push          R6             ; guarda el marco de quien llamó
            Copiar        R6, R7         ; R6 = nuevo marco (apunta a la cima)
            RestarInm     R7, 3          ; reserva 3 palabras de locales
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila   ; si la pila se agotó, aborta
```

- `Push R6` / `Copiar R6, R7` montan el nuevo marco (guardan el `R6` anterior y ponen `R6` en la cima actual). Esto corresponde al `R6+0` de la tabla del semántico.
- `RestarInm R7, 3` reserva las **3 palabras** de locales (`izq`, `der`, `medio`) — justo el "marco 3" que anotó el semántico.
- Las tres últimas instrucciones comprueban que la pila no se haya pasado del `limite_pila`; si se pasó, salta a `djl_sin_pila`, una rutina de la biblioteca que avisa del desbordamiento.

Al final de la función está el **epílogo**, bajo la etiqueta `r_busqueda_binaria`:

```asm
r_busqueda_binaria:
            Copiar        R7, R6         ; descarta los locales
            Pop           R6             ; restaura el marco de quien llamó
            Ret
```

Todos los `return` del cuerpo saltan aquí (p. ej. `Saltar r_busqueda_binaria`), en vez de duplicar el epílogo en cada salida.

### Cómo se traduce una variable local

Tu línea `int izq=0;` se convirtió en:

```asm
            ; linea 5: izq = ...
            CargarValor   R0, 0          ; R0 = 0 (el valor)
            Copiar        R2, R6
            SumarInm      R2, -1         ; R2 = dirección de izq (R6-1)
            AlmacenarIndR R0, R2         ; guarda R0 en [R6-1]
```

El generador tradujo la dirección simbólica `R6-1` (que decidió el semántico) en instrucciones reales: calcula `R6-1` en `R2` y almacena ahí el valor. Cada vez que el código usa `izq`, repite este patrón de "calcular `R6-1` y leer/escribir".

### Cómo se traduce `arreglo[medio]`

El acceso indexado `arreglo[medio]` (en la condición del `if`) se traduce sumando el índice a la base del arreglo. Como `arreglo` es un parámetro por referencia (en `R6+4` está su dirección), el código carga esa dirección, le suma `medio` y lee ahí:

```asm
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0         ; R0 = dirección base de arreglo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0         ; R0 = medio
            Pop           R1
            Sumar         R0, R1         ; R0 = base + medio
            CargarIndR    R0, R0         ; R0 = arreglo[medio]
```

El uso de `Push`/`Pop` para guardar la base mientras se calcula `medio` es la forma en que el generador evita que un cálculo intermedio destruya otro: los resultados parciales van a la pila.

### El `while` y la cadena `if / else if / else`

El `while` se compiló con la condición **al final** (un patrón común y eficiente):

```asm
            Saltar  L2        ; salta directo a evaluar la condición
L1:
            ... cuerpo del while ...
L2:
            ... evalúa izq <= der ...
            SaltarSiMenorIgual L1   ; si se cumple, repite el cuerpo
L3:
```

Las etiquetas `L1`, `L2`, `L3`, `L4`... son las que inventó el generador para los saltos; no existen en tu código. La cadena `if / else if / else` usa `L4` (salto al segundo `if`), `L6` (salto al `else`) y `L5`/`L7` (puntos de reunión tras cada rama).

### El `return -1`

Tu `return -1;` final se volvió:

```asm
            CargarValor   R0, 1
            Neg           R0            ; R0 = -1
            Saltar        r_busqueda_binaria
```

El `-1` no se carga directo: se carga `1` y se niega. Luego salta al epílogo común.

### El `print(posicion)`

La última línea de `main` llama a una rutina de la biblioteca:

```asm
            Copiar        R0, R6
            SumarInm      R0, -10
            CargarIndR    R0, R0         ; R0 = posicion (R6-10)
            Llamar        imprimir_entero
```

`print` de un entero se traduce como "poner el valor en `R0` y llamar a `imprimir_entero`", que es una rutina definida en `djl.asm` (de ahí la necesidad del `#include`).

### El final del `.asm`

El archivo termina con la sección de datos y el include de la biblioteca:

```asm
.datos

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0      ; la pila no puede bajar de aqui
```

El generador **no** escribe las rutinas de impresión ni la FPU: las delega con el `#include "djl.asm"`. Ese include es el que la etapa 1 (preprocesador, segunda pasada) resolverá, pegando `djl.asm` y `fpu.asm` y llevando el archivo a 1241 líneas.

\newpage

# Etapa 6 — Ensamblador

## Funcionamiento

El ensamblador (`spl/ensamblador.l`, Flex) traduce el programa en ensamblador (ya autocontenido, tras el preprocesado) a un **módulo objeto reubicable**. Es de **dos pasadas**:

- **1ª pasada:** parte cada línea en tokens, guarda las instrucciones y los datos, y asigna una dirección a cada etiqueta.
- **2ª pasada:** codifica cada instrucción en su palabra de 64 bits, resolviendo las etiquetas con la tabla de símbolos construida en la primera pasada.

Dos pasadas son necesarias porque una instrucción puede saltar a una etiqueta que aparece **más adelante** en el texto (p. ej. `Saltar L2` cuando `L2:` está después): en la primera pasada se averigua la dirección de cada etiqueta, en la segunda ya se pueden resolver todas.

El módulo objeto es texto, una línea por registro:

```text
H nombre n_cod n_dat   encabezado: tamaño de código y de datos
;G simbolo dir         símbolo global exportado (.global)
;X simbolo dir         referencia externa (.externo)
D                      inicio de la sección de datos
  dir palabra          palabra fija de datos
R dir palabra          palabra reubicable de datos (hay que sumarle la base)
C                      inicio de la sección de código
  dir palabra          instrucción fija
R dir palabra          instrucción reubicable
E entrada              fin y punto de entrada relativo
```

La idea de **reubicable** es central: las direcciones del módulo son **relativas** (empiezan en 0). Una palabra que contiene una dirección (p. ej. la instrucción `Lea R0, limite_pila`) lleva el prefijo **`R`** para avisar que, al cargarla en una dirección base `LAD`, hay que **sumarle esa base** a sus 32 bits inferiores. Una instrucción que no contiene direcciones (p. ej. `SumarInm R0, 64`) no se marca, porque vale igual en cualquier posición de memoria.

## En el ejemplo

Antes del ensamblador, el paso 2 del `spl.sh` quitó las directivas de enlace, como anota el log:

```text
== 2. Union: ... se quitan .global y .externo
==    3 linea(s) .global/.externo quitada(s)
```

Se quitaron **3 líneas** `.global` (las de `fpu.asm`, que exportan las rutinas de la FPU). Al tener todo en un único módulo, no hace falta exportar nada; por eso el módulo quedará sin registros `;G` ni `;X`. (En el camino de la GUI, el paso "ensamblar" hace lo mismo.)

El resumen del ensamblador fue:

```text
busqueda_binaria: 920 palabras de codigo, 114 de datos, 311 reubicables,
                  0 exportados, 0 referencias externas
```

### La cabecera

El módulo empieza con:

```text
H busqueda_binaria 920 114
```

`H` es el encabezado: el módulo se llama `busqueda_binaria`, tiene **920 palabras de código** y **114 de datos**. Nótese que de las 266 líneas del `.asm` original pasamos a 920 palabras de código: la diferencia son las rutinas de biblioteca (`djl.asm` + `fpu.asm`) que el preprocesador pegó.

### Las secciones D y C

Tras la cabecera viene la sección `D` (datos) y luego `C` (código). El orden es datos primero, código después. La zona de datos arranca con la tabla de constantes de la FPU:

```text
D
  00000398 0000000000000000
  ...
  000003A2 8000000000000000      ; constantes IEEE 754 de la FPU
  000003A3 7FFFFFFFFFFFFFFF
```

Las direcciones son **relativas**: la sección de datos empieza en `0x398` (= 920 en decimal, justo después de las 920 palabras de código, que van de `0x000` a `0x397`).

### Por qué ciertas palabras llevan `R`

En la sección de código vemos la primera instrucción:

```text
C
R 00000000 3000000000000409
```

Esta es `Lea R0, limite_pila`. Lleva el prefijo **`R`** porque codifica una **dirección** (la de `limite_pila`): sus 32 bits bajos (`0x00000409`) son una dirección relativa que, al cargar el programa, habrá que ajustar sumándole la base. En cambio, la siguiente:

```text
  00000001 4400000000000040
```

es `SumarInm R0, 64` (`0x40 = 64`), y **no** lleva `R`: es un valor inmediato, no una dirección, así que vale igual en cualquier posición.

El resumen lo cuantifica: **311 palabras reubicables**. Son todas las instrucciones y datos que contienen una dirección (saltos, `Lea`, `Llamar`, punteros...). Ese mismo número 311 reaparecerá en el cargador.

### El punto de entrada

El módulo termina con:

```text
E 00000000
```

`E` marca el fin y el **punto de entrada relativo**: `0x00000000`. Es la dirección (relativa) de la etiqueta `inicio:`, que quedó en la primera palabra de código. Al cargar, el PC se pondrá en `LAD + 0`.

Como se quitaron los `.global`/`.externo`, el módulo tiene **0 exportados y 0 referencias externas**: es autocontenido, sin ningún `;G` ni `;X`.

\newpage

# Etapa 7 — Enlazador / cargador

## Funcionamiento

El último programa (`spl/enlazador.l`, Flex) tiene dos papeles:

- **Enlazador:** une uno o varios módulos objeto en un único módulo contiguo. Coloca todas las secciones de código primero y todas las de datos después, ajusta las direcciones relativas de cada módulo a su nueva posición, y resuelve las referencias externas (`;X`) con las definiciones globales (`;G`) de los otros módulos. El resultado sale sin `;G`/`;X` pendientes.
- **Cargador:** dada una dirección de carga `LAD`, copia cada palabra del módulo en `RAM[LAD + dir]`. Si la palabra lleva prefijo `R`, le **suma `LAD`** a sus 32 bits inferiores (esto es la *reubicación*). Fija el contador de programa en `CP = LAD + entrada` y escribe la imagen `.hex` con secciones `D` y `C`, lista para el emulador.

En el flujo principal, cada programa ya llega unido a sus librerías en un solo `.obj` autocontenido, así que el enlazador trabaja solo como **cargador** (`-l LAD -x imagen.hex`). El enlace de varios módulos sigue disponible, pero no es el camino habitual.

## En el ejemplo

El resumen fue:

```text
Enlazador: 1 modulo(s), 1034 palabras (920 codigo + 114 datos)
  MODULO          BASE_COD  BASE_DAT  CODIGO DATOS
  busqueda_binaria 00000000  00000398  920    114
  0 simbolos globales, 311 palabras marcadas con R para reubicar al cargar
Cargador: LAD = 00001000, CP = 00001000, imagen en busqueda_binaria.hex
```

### Un solo módulo

Como el `.obj` ya era autocontenido, el enlazador trata **1 módulo**, con base de código en `0x000` y base de datos en `0x398` (las 920 palabras de código, de `0x000` a `0x397`, y luego los datos). No hay nada que resolver entre módulos: **0 símbolos globales**.

### La reubicación

El cargador usó **`LAD = 0x1000`** (la dirección de carga por defecto). Las **311 palabras marcadas con `R`** (el mismo número que contó el ensamblador) recibieron esa base sumada a sus 32 bits bajos. Por ejemplo, la primera instrucción `Lea R0, limite_pila`, que apuntaba a la dirección relativa `0x409`, al cargarse en `0x1000` pasa a apuntar a `0x1000 + 0x409 = 0x1409`. Las palabras sin `R` se copiaron tal cual.

### El punto de entrada

`CP = LAD + entrada = 0x1000 + 0x0 = 0x1000`. El contador de programa queda en `0x1000`, que es donde se cargó `inicio:`. La imagen `.hex` lo deja escrito en su cabecera:

```text
; imagen cargada en LAD = 00001000, 1034 palabras (920 codigo, 114 datos)
; CP 00001000
```

Esa línea `; CP 00001000` es la que el emulador (y la GUI) leen para saber dónde empezar a ejecutar. Como las direcciones del `.hex` ya son **absolutas** (incluyen el `LAD`), se carga tal cual sin volver a sumar ninguna base.

### La ejecución

Finalmente, el emulador cargó las **1034 palabras** y ejecutó:

```text
[DJ-64] 1034 palabras cargadas, CP inicial 00001000, instrucciones ejecutadas: 311
```

Partió de `inicio:` en `0x1000`, fijó el límite de pila, llamó a `main`, que precargó el arreglo, llamó a `busqueda_binaria(array, 9, 10)`, encontró el 10 en la posición 7 y lo imprimió con `imprimir_entero`. El programa completo fueron **311 instrucciones** y la salida en pantalla fue:

```text
7
```

\newpage

# Resumen: el recorrido completo del ejemplo

La siguiente tabla reúne lo que hizo cada etapa sobre `busqueda_binaria`, con el dato concreto que lo evidencia:

| Etapa | Qué hizo en el ejemplo | Evidencia |
|-------|------------------------|-----------|
| Preprocesador (DJL) | Sustituyó `N`->`9` (2 veces, no en el comentario) y borró el `#define` dejando la línea vacía | 1 macro, 2 reemplazos |
| Léxico | Partió el programa en 200 tokens; 10 identificadores y 12 constantes distintas | tablas del `.lst` |
| Sintáctico | Reconoció 2 funciones bien formadas (`while`, `if/else if/else`, llamada) | 0 errores sintácticos |
| Semántico | Asignó tipos (`int[9]`), ámbitos y direcciones de marco (`R6+2`, `R6-1`...) | tabla de símbolos del compilador |
| Generador | Creó `inicio:`, prólogos/epílogos, etiquetas `L1..L7`, tradujo accesos a arreglo y la llamada a `imprimir_entero`; delegó la biblioteca con `#include` | `.asm` de 266 líneas |
| Preprocesador (ASM) | Pegó `djl.asm` + `fpu.asm` (2 includes); se quitaron 3 `.global` | 1241 líneas; `.obj` sin `;G`/`;X` |
| Ensamblador | Tradujo a 920 palabras de código + 114 de datos; marcó 311 reubicables | cabecera `H ... 920 114`, registros `R` |
| Enlazador/cargador | Cargó en `LAD=0x1000`, reubicó las 311 palabras, fijó `CP=0x1000` | `; CP 00001000`, 1034 palabras |
| Emulador | Ejecutó 311 instrucciones e imprimió el resultado | salida `7` |

El hilo conductor es claro: cada etapa toma la salida de la anterior, le añade exactamente una capa de resolución —macros, tokens, estructura, significado y direcciones, código máquina, tamaños y reubicación— y nada de lo que aparece "de más" en una salida es arbitrario: el `inicio:`, las etiquetas `L<n>`, los `R6+/-k`, los prefijos `R` y el `; CP` son, cada uno, la huella de una decisión concreta de su etapa.
