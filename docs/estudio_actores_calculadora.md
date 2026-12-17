---
title: "El modelo de actores en DJL y el DJ-64"
subtitle: "Del lenguaje al código máquina, explicado con el ejemplo de la calculadora remota"
author: "Lenguajes de programación — DJ-64 / DJL — Proyecto de actores"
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

El proyecto de curso amplió el lenguaje DJL y el computador DJ-64 para soportar el **modelo de actores distribuido y móvil**: programas que corren a la vez en **dos máquinas DJ-64 unidas por red**, donde unidades de cómputo autónomas (los *actores*) se comunican únicamente enviándose **mensajes**, pueden crearse en una máquina u otra y hasta **migrar** de una máquina a la otra llevándose su estado.

Este documento explica, de arriba abajo y con rigor, qué hizo falta para lograrlo:

1. **A alto nivel (DJL):** las palabras nuevas del lenguaje (`actor`, `recibir`, `crear`, `en`, `enviar`, `migrar`, `yo`, `aqui`) y qué significan.
2. **La gramática:** las reglas de contexto que hubo que añadir para esas construcciones.
3. **El compilador, parte por parte:** cómo se reflejó en el analizador léxico, el sintáctico, el semántico y el generador de código.
4. **El ensamblador y el runtime:** qué hubo que cambiar a nivel de ensamblador y de la máquina (direcciones de red, biblioteca `actores.asm`).

Todo se ilustra con el ejemplo **`calculadora.djl`** (`pruebas/actores/calculadora.djl`): una calculadora remota cliente/servidor repartida en dos máquinas. Todas las salidas citadas son **reales**, obtenidas compilando y ejecutando el ejemplo en las dos máquinas.

## El ejemplo: una calculadora remota

El programa reparte el trabajo entre dos DJ-64:

- El **Servidor** vive en la máquina 1 y sabe calcular factoriales.
- El **Cliente** vive en la máquina 2. Le pide al servidor "calcúlame N!" y, cuando la respuesta llega por la red, la imprime.

```c
actor Servidor {
    recibir calcular(actor Cliente quien, int n) {
        int i;
        int fact = 1;
        for (i = 2; i <= n; i = i + 1) { fact = fact * i; }
        print("servidor (maquina ", aqui, "): calcule ", n, "! = ", fact, "\n");
        enviar(quien, resultado, n, fact);     // responde por la red
    }
}

actor Cliente(actor Servidor s) {
    actor Servidor servidor = s;
    int pendientes;

    recibir pedir(int n) {
        print("cliente (maquina ", aqui, "): pido el factorial de ", n, "\n");
        pendientes = pendientes + 1;
        enviar(servidor, calcular, yo, n);      // peticion por la red
    }
    recibir resultado(int n, int valor) {
        print("cliente (maquina ", aqui, "): el factorial de ", n, " es ", valor, "\n");
        pendientes = pendientes - 1;
        if (pendientes == 0) { print("cliente: no me quedan peticiones pendientes\n"); }
    }
}

int main() {
    actor Servidor s = crear Servidor() en 1;     // servidor en la maquina 1
    actor Cliente c = crear Cliente(s) en 2;      // cliente  en la maquina 2
    enviar(c, pedir, 5);
    enviar(c, pedir, 7);
    return 0;
}
```

Al correrlo con `./spl.sh -r ../pruebas/actores/calculadora.djl` (dos máquinas), la pantalla de cada una es:

```text
### máquina 1 (servidor) ###
servidor (maquina 1): calcule 5! = 120
servidor (maquina 1): calcule 7! = 5040
### máquina 2 (cliente) ###
cliente (maquina 2): pido el factorial de 5
cliente (maquina 2): pido el factorial de 7
cliente (maquina 2): el factorial de 5 es 120
cliente (maquina 2): el factorial de 7 es 5040
cliente: no me quedan peticiones pendientes
```

El cliente delegó dos cálculos a otra máquina y recibió los resultados, sin saber cómo ni dónde se calcularon. Ese es, en una frase, el modelo de actores.

\newpage

# Parte 1 — DJL: las palabras nuevas y qué significan

El modelo de actores se añadió a DJL con **ocho palabras reservadas nuevas** (categorías 120 a 127). Estas son todas, con su significado y su papel en la calculadora.

## `actor` — define una clase de actor y nombra su tipo

`actor` tiene dos usos:

1. **Definir una clase de actor:** `actor Servidor { ... }`. Dentro van las variables de **estado privado** del actor y sus **manejadores** de mensajes. Opcionalmente, un actor puede tener **parámetros de constructor**: `actor Cliente(actor Servidor s) { ... }`.
2. **Nombrar un tipo:** `actor Servidor s` declara que `s` es una referencia a un actor de la clase `Servidor`. Es un tipo más, como `int` o `struct`.

En la calculadora hay dos clases: `Servidor` (sin parámetros) y `Cliente` (con un parámetro de constructor, el servidor al que hablará).

## `recibir` — declara un manejador de mensajes

`recibir nombre(parámetros) { ... }` declara qué mensajes entiende un actor y qué hace al recibirlos. Es parecido a un método, pero con una diferencia esencial del modelo de actores: **un manejador se ejecuta entero, sin interrupción**, atendiendo un mensaje a la vez. Por eso el estado del actor no necesita candados.

El `Servidor` tiene un manejador: `recibir calcular(...)`. El `Cliente` tiene dos: `recibir pedir(int n)` y `recibir resultado(int n, int valor)`.

## `crear ... en` — instancia un actor en una máquina concreta

`crear Clase(argumentos) en maquina` construye un actor nuevo de esa clase, pasando los argumentos a su constructor, y lo **coloca en la máquina indicada** (un entero, 1 o 2). Devuelve una referencia al actor creado. Si se omite el `en`, el actor nace en la máquina actual.

En `main`:

```c
actor Servidor s = crear Servidor() en 1;   // servidor en la maquina 1
actor Cliente c = crear Cliente(s) en 2;    // cliente  en la maquina 2
```

Aquí está la clave de lo "distribuido": el programador decide, con `en`, en qué computador vivirá cada actor.

## `enviar` — manda un mensaje a un actor

`enviar(destino, mensaje, argumentos...)` envía un mensaje asíncrono a un actor. No espera respuesta: deja el mensaje en el buzón del destinatario y sigue. El `destino` es una referencia a actor; el `mensaje` es el nombre de uno de sus `recibir`.

En la calculadora aparece tres veces:

```c
enviar(c, pedir, 5);              // en main: pide al cliente que pida 5!
enviar(servidor, calcular, yo, n);// el cliente pide al servidor
enviar(quien, resultado, n, fact);// el servidor responde al cliente
```

Como el `enviar` no espera, el patrón habitual es "pedir y seguir": el `Cliente` lleva un contador `pendientes` para saber cuándo le han respondido todo.

## `yo` — la referencia al propio actor

`yo` es, dentro de un actor, la referencia a sí mismo (como `this`/`self`). Sirve para decirle a otro actor "respóndeme a mí". En la calculadora:

```c
enviar(servidor, calcular, yo, n);   // "servidor, calcula n! y respóndeme a mí (yo)"
```

El servidor guarda ese `yo` en su parámetro `quien` y luego responde con `enviar(quien, resultado, ...)`.

## `aqui` — en qué máquina se está ejecutando

`aqui` es un entero: el número de la máquina (1 o 2) donde corre el actor en este momento. Se usa sobre todo para mostrarlo o para decidir a dónde migrar. En la calculadora aparece en los `print`:

```c
print("servidor (maquina ", aqui, "): calcule ", n, "! = ", fact, "\n");
```

Por eso en la salida de la máquina 1 se lee "maquina 1" y en la 2, "maquina 2": es el mismo código, pero `aqui` vale distinto en cada una.

## `migrar` — mover el actor a otra máquina

`migrar(maquina)` traslada el actor que se está ejecutando a otra máquina, **llevándose su estado**. Desde la siguiente vez, sus mensajes se atienden allí. Es la parte "móvil" del proyecto. La calculadora no usa `migrar` (es un ejemplo cliente/servidor fijo), pero otros ejemplos del proyecto sí (`celda_movil`, `cercania`). Se menciona aquí para completar las ocho palabras.

## Resumen de las palabras nuevas

| Palabra | Código | Qué es | En la calculadora |
|---------|-------:|--------|-------------------|
| `actor`   | 120 | define clase de actor / nombra su tipo | `actor Servidor { }`, `actor Cliente c` |
| `recibir` | 121 | declara un manejador de mensaje | `recibir calcular(...)` |
| `crear`   | 122 | instancia un actor | `crear Servidor()` |
| `en`      | 123 | elige la máquina donde nace | `... en 1` |
| `enviar`  | 124 | manda un mensaje asíncrono | `enviar(quien, resultado, n, fact)` |
| `migrar`  | 125 | mueve el actor a otra máquina | (no usada aquí) |
| `yo`      | 126 | referencia al propio actor | `enviar(servidor, calcular, yo, n)` |
| `aqui`    | 127 | número de la máquina actual | `print(..., aqui, ...)` |

\newpage

# Parte 2 — La gramática: reglas de contexto nuevas

Para que el analizador sintáctico reconociera estas construcciones, hubo que añadir **reglas a la gramática libre de contexto** de DJL (en `compilador.y`). Estas son las principales, con la forma en que están escritas en el analizador.

## Definición de un actor

Un programa DJL ahora admite, además de `struct` y funciones, **definiciones de actor**:

```text
definicion_actor
    : "actor" identificador parametros_actor "{" miembros "}"

parametros_actor
    : (vacío)                                 // sin parámetros de constructor
    | "(" parametros_opc ")"            // con parámetros

miembros
    : (vacío)
    | miembros miembro

miembro
    : declaracion                       // una variable de estado
    | "recibir" identificador "(" parametros_opc ")" cuerpo   // un manejador
```

Esta regla dice: un actor es la palabra `actor`, un nombre, unos parámetros opcionales de constructor, y entre llaves una lista de miembros, donde cada miembro es o bien una **declaración** (variable de estado privado) o bien un **`recibir`** (manejador). En la calculadora, `Cliente` tiene dos declaraciones de estado (`servidor`, `pendientes`) y dos manejadores (`pedir`, `resultado`).

## El tipo "actor"

Se añadió `actor Nombre` como un **tipo** más, al lado de `int`, `struct`, etc.:

```text
tipo
    : "int" | "float" | "bool" | "char" | "void"
    | "struct" identificador
    | "actor" identificador            // NUEVO: referencia a un actor
```

Gracias a esta regla, `actor Servidor s` y `actor Cliente quien` son declaraciones de variables válidas, cuyo tipo es "referencia a actor de esa clase".

## Crear un actor

`crear` es una nueva forma de expresión/sentencia:

```text
creacion
    : "crear" identificador "(" argumentos_opc ")"              // en esta máquina
    | "crear" identificador "(" argumentos_opc ")" "en" suma   // en otra máquina
```

Un detalle de diseño: la máquina tras `en` se reduce con la regla `suma`, no con una expresión completa, para que una expresión como `crear Contador() en i % 2 + 1` tome `i % 2 + 1` entera como la máquina.

## Enviar y migrar

Son nuevas sentencias:

```text
sentencia
    : ...
    | "enviar" "(" expresion "," identificador carga ")" ";"
    | "migrar" "(" expresion ")" ";"

carga                               // los argumentos del mensaje
    : (vacío)
    | "," argumentos
```

`enviar` toma primero el destino (una expresión que da un actor), luego el nombre del mensaje (un identificador), y luego su carga (cero o más argumentos). `migrar` toma solo la máquina destino.

## `yo` y `aqui` como expresiones primarias

Se añadieron a las expresiones básicas:

```text
primario
    : ... | "true" | "false"
    | "yo"      // referencia al propio actor
    | "aqui"    // número de la máquina actual
    | variable
```

Así `yo` puede usarse donde se espera un valor (p. ej. como argumento de `enviar`) y `aqui` donde se espera un entero (p. ej. dentro de un `print`).

\newpage

# Parte 3 — El compilador, parte por parte

## 3.1 Analizador léxico

El cambio en el léxico (`lexico.l`) fue **añadir las ocho palabras a la lista de reservadas**, con sus códigos 120–127:

```c
static const char *RESERVADAS[] = {
    "int", "float", "bool", "char", "void", "struct", "const",
    "if", "else", "while", "do", "for", "break", "continue", "return",
    "read", "print", "true", "false",
    "actor", "recibir", "crear", "en", "enviar", "migrar", "yo", "aqui" };
```

A partir de ahí, el léxico reconoce `actor`, `recibir`, etc. como **palabras reservadas** (categoría 100), no como identificadores. En el listado de tokens de la calculadora, `actor` sale con código 120, `recibir` con 121, `crear` con 122, y así. Sin este cambio, el léxico habría tomado `actor` como un nombre de variable cualquiera y el sintáctico no habría sabido qué hacer con `actor Servidor {`.

## 3.2 Analizador sintáctico

El sintáctico (`compilador.y`, Bison) aplica las reglas de la Parte 2. Al compilar la calculadora, el resumen fue:

```text
compilador: ... 1 funcion(es), 0 variable(s) global(es), 2 actor(es), 0 errores
```

Reconoció **2 actores** (`Servidor` y `Cliente`) y 1 función (`main`), sin errores. Es decir, toda la estructura nueva —las dos definiciones de actor con sus manejadores, los `crear ... en`, los `enviar`, el uso de `yo` y `aqui`— encajó con la gramática ampliada. Cada regla, al reducirse, llama a una función del semántico (las de la sección siguiente) que va construyendo el árbol y las tablas.

## 3.3 Analizador semántico

El semántico (`semantico.c`) es donde el modelo de actores cobra sus **reglas de sentido**. Se añadieron funciones específicas, llamadas desde la gramática: `empezar_actor`, `agregar_estado`, `empezar_manejador`, `terminar_manejador`, `crear_actor`, `enviar`, `migrar`, `yo`, `aqui`, `tipo_actor`.

### La tabla de símbolos del compilador para la calculadora

El semántico produjo esta tabla (extracto), que muestra cómo quedó cada nombre:

```text
  #  NOMBRE      CLASE      TIPO            AMBITO     NIV DIRECCION
  1  Servidor    actor      void            global      0  c1_Servidor (marco 0)
  2  calcular    manejador  void            Servidor    1  m1_calcular (marco 2)
  3  n           parametro  int             calcular    2  R6+2
  4  quien       parametro  actor Cliente   calcular    2  R6+3
  5  i           variable   int             calcular    2  R6-1
  6  fact        variable   int             calcular    2  R6-2
  7  Cliente     actor      void            global      0  c2_Cliente (marco 0)
  8  s           parametro  actor Servidor  Cliente     1  R6+2
  9  servidor    estado     actor Servidor  Cliente     1  estado+3
 10  pendientes  estado     int             Cliente     1  estado+4
 11  pedir       manejador  void            Cliente     1  m2_pedir (marco 0)
 ... (manejadores resultado, sus parametros, main, s, c)
```

De aquí se leen las comprobaciones y decisiones nuevas:

**Clases nuevas de símbolo.** Aparecen categorías que antes no existían: `actor`, `manejador` y `estado`. El semántico distingue una variable normal de una **variable de estado** de un actor.

**El estado privado tiene su propio espacio.** `servidor` y `pendientes` no son `R6+/-k` como las locales: son `estado+3` y `estado+4`. El estado de un actor **no vive en la pila**, porque debe **sobrevivir entre mensajes** (cuando un manejador termina, el estado sigue existiendo para el siguiente). Las tres primeras palabras del estado (`+0..+2`) son un encabezado (id, clase, máquina); por eso el primer campo del programador cae en `estado+3`.

**El tipo "actor Clase".** `quien` es de tipo `actor Cliente`, `s` de tipo `actor Servidor`. El semántico verifica que a `enviar` se le pase un actor como destino y que el mensaje exista en esa clase.

### Reglas que impone el semántico (comprobaciones)

El código del semántico aplica, entre otras, estas reglas propias de actores:

- **`enviar` exige un actor como destino.** Si el destino no es de tipo actor: *"el destino de 'enviar' debe ser un actor, no ..."*.
- **El mensaje debe existir.** Al resolver `enviar(quien, resultado, ...)`, el semántico busca `resultado` entre los manejadores de la clase de `quien`; si no está: *"el actor '...' no recibe el mensaje '...'"*. Como un actor puede enviarse a otro definido más abajo, estas comprobaciones que no se pueden hacer al vuelo se **aplazan** y se revisan al final.
- **`yo` solo dentro de un actor.** Fuera de un actor: *"'yo' solo puede usarse dentro de un actor"*. Su tipo es "actor de la clase actual".
- **`aqui` solo en programas con actores**, y su tipo es `int`.
- **`migrar` solo dentro de un manejador** (no en el constructor ni en una función normal): *"'migrar' solo puede usarse dentro de un manejador (recibir)"*.
- **`crear` solo dentro de una función o actor**, y la máquina de `crear`/`migrar` debe ser un entero.
- **Aislamiento de los actores.** Una regla central del modelo: un actor **no puede tocar variables globales**, ni directamente ni a través de una función que llame. Solo comparte datos por mensajes. El semántico lleva un grafo de llamadas para detectar si un actor llega, indirectamente, a una global, y lo rechaza. En la calculadora esto se cumple: los actores solo se comunican por `enviar`.

### Numeración de operaciones

El semántico numera los manejadores de cada actor desde 0. El listado lo muestra:

```text
ACTORES
  1. actor Servidor: 0 palabra(s) de estado, 3 con el encabezado
      operacion 0   calcular
  2. actor Cliente: 2 palabra(s) de estado, 5 con el encabezado
      operacion 0   pedir
      operacion 1   resultado
```

Ese número de operación (0 para `pedir`, 1 para `resultado`) es el que viajará por la red en cada mensaje, en lugar del nombre: es más compacto y no depende de cadenas.

## 3.4 Generador de código

El generador (`generador.c`) traduce los actores a ensamblador del DJ-64 usando un esquema de etiquetas propio:

- `c<n>_<actor>`: el **constructor** de la clase n (p. ej. `c1_Servidor`, `c2_Cliente`).
- `m<n>_<mensaje>`: un **manejador** (p. ej. `m1_calcular`, `m2_pedir`, `m2_resultado`).
- `x...`: la **salida** (epílogo) de un manejador o constructor.
- `t<n>_<actor>`: la **tabla de manejadores** de la clase.

Los constructores y manejadores se compilan como **funciones normales con un argumento extra, el primero**: la dirección del estado del actor. Así el código de un manejador puede leer y escribir el estado privado.

### El arranque cambia: `main` solo en la máquina 1

En un programa normal, `inicio:` llama a `f_main` y hace `Parar`. En un programa con actores, el generador emite algo distinto (tomado del `.asm` real de la calculadora):

```asm
inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        act_inicio        ; prepara la biblioteca de actores
            Cargar        R0, act_nodo
            CmpInm        R0, 1
            SaltarSiNoCero L1
            Llamar        f_main            ; main SOLO corre en la maquina 1
L1:
            Saltar        act_despachador   ; las dos maquinas entran al despachador
```

La **misma imagen** se carga en las dos máquinas, pero el arranque consulta `act_nodo` (qué máquina soy): solo la **máquina 1 ejecuta `main`**; luego ambas entran al **despachador**, el bucle que atiende mensajes. Por eso en la calculadora `main` (que crea los actores y envía los dos `pedir`) se ejecuta una sola vez, en la máquina 1.

### Cómo se traduce `aqui`

`aqui` se compila como una simple lectura de la variable que guarda el número de máquina:

```asm
Cargar  R0, act_nodo
```

En el manejador `calcular`, el `print("servidor (maquina ", aqui, ...)` genera exactamente esa instrucción antes de llamar a `imprimir_entero`.

### Cómo se traduce `enviar`

El `enviar(quien, resultado, n, fact)` del servidor se compila así (del `.asm` real):

```asm
            ; linea 29: enviar resultado
            ... apila la dirección del destino (quien) ...
            ... apila n ...
            ... apila fact ...
            CargarValor   R0, 1          ; operacion 1 = "resultado"
            CargarValor   R1, 2          ; 2 argumentos
            Llamar        act_enviar
            SumarInm      R7, 3          ; limpia la pila
```

El patrón es: apilar el destino y los argumentos, poner en `R0` el **número de operación** (1, que es `resultado`) y en `R1` **cuántos argumentos** hay (2), y llamar a la rutina `act_enviar` de la biblioteca. El nombre del mensaje ya no aparece: se volvió el número 1 que calculó el semántico.

### `yo`, `crear` y `migrar`

- **`yo`** se traduce como la dirección del estado del propio actor (su primera palabra es su identificador).
- **`crear`** apila los argumentos del constructor y llama a `act_crear`, pasándole la clase y la máquina destino.
- **`migrar`** carga la máquina destino, toma la dirección del estado y llama a `act_migrar`.

### Las tablas que genera en `.datos`

Al final, el generador escribe en la sección de datos unos descriptores que la biblioteca necesita para despachar mensajes (del `.asm` real de la calculadora):

```asm
.datos
act_firma:  0x865EB779302633F9           ; identifica este programa
; palabras de estado, constructor, tabla de manejadores, cuantos
act_clases:
            3, c1_Servidor, t1_Servidor, 1
            5, c2_Cliente, t2_Cliente, 2
t1_Servidor:
            m1_calcular                   ; operacion 0
t2_Cliente:
            m2_pedir                      ; operacion 0
            m2_resultado                  ; operacion 1
```

- **`act_firma`** es un número que identifica el programa; las dos máquinas comprueban que corren el mismo (al conectarse se mandan un paquete HOLA con esta firma).
- **`act_clases`** describe cada clase: palabras de estado (3 para Servidor contando encabezado, 5 para Cliente), su constructor, su tabla de manejadores y cuántos tiene.
- **`t1_Servidor` / `t2_Cliente`** son las **tablas de manejadores**: dado un número de operación, la biblioteca busca aquí a qué etiqueta saltar. La operación 1 del Cliente lleva a `m2_resultado`, que es justo lo que invoca un mensaje `resultado`.

Así se cierra el círculo: el `enviar` manda "operación 1" por la red; al llegar, la biblioteca mira la tabla `t2_Cliente`, encuentra `m2_resultado` y lo ejecuta.

\newpage

# Parte 4 — El ensamblador y la máquina

## 4.1 Qué cambió a nivel de ensamblador

El **lenguaje ensamblador y el ensamblador en sí no cambiaron** para los actores: siguen siendo los mismos 41 mnemónicos y el mismo formato de módulo objeto que para cualquier programa. La diferencia está en **qué código se ensambla**: ahora, además de `djl.asm` y `fpu.asm`, se incluye una tercera biblioteca, **`actores.asm`**, que implementa todo el soporte del modelo.

Esto se ve en el preprocesado del `.asm` de la calculadora:

```text
== 1. Preprocesador: ... 3 archivo(s) incluido(s)
```

Tres includes (frente a los dos de un programa sin actores): `djl.asm`, `fpu.asm` y `actores.asm`. Por eso el módulo de la calculadora es grande: **1489 palabras de código y 697 de datos** (contra las ~920/114 de la búsqueda binaria), casi todo biblioteca de actores y runtime.

El resto del camino es idéntico al de cualquier programa: el ensamblador produce el módulo objeto con sus secciones `H`/`D`/`C`, marca las palabras reubicables (544 en la calculadora) y el cargador lo monta en `LAD = 0x1000`.

## 4.2 Qué cambió en la máquina (el emulador)

El modelo distribuido necesita que un programa pueda **hablar por la red** y **saber en qué máquina está**. La E/S del DJ-64 es mapeada en memoria (MMIO): se lee y escribe en direcciones reservadas. Para la red ya existían tres direcciones; para el proyecto de actores se **añadieron dos**:

| Dirección | Nombre | Para qué | ¿Nueva? |
|-----------|--------|----------|---------|
| `0xFFFF0030` | `RED_ENVIAR` | escribir: envía una palabra por la red | existía |
| `0xFFFF0031` | `RED_RECIBIR` | leer: siguiente palabra recibida | existía |
| `0xFFFF0032` | `RED_ESTADO` | leer: cuántas palabras hay esperando | existía |
| `0xFFFF0033` | `RED_NODO` | leer: número de esta máquina (1 o 2) | **nueva** |
| `0xFFFF0034` | `RED_ESPERA` | leer: como `RED_ESTADO`, pero descansa si no hay nada | **nueva** |

- **`RED_NODO`** es lo que hace posible que la misma imagen se comporte distinto en cada máquina: `act_inicio` la lee y guarda el resultado en `act_nodo`, que es lo que luego consulta el arranque para decidir si corre `main`, y lo que devuelve `aqui`.
- **`RED_ESPERA`** permite al despachador quedarse esperando un mensaje sin consumir CPU inútilmente: si no hay nada, la máquina descansa un instante por si llega algo.

## 4.3 La biblioteca `actores.asm` y el protocolo de red

`actores.asm` es el runtime del modelo. Sus piezas:

- **Despachador cooperativo.** Un bucle que repite: atender un paquete que llegó de la red y, si hay un mensaje en el buzón, ejecutar su manejador **hasta el final** (sin interrumpir). Como un manejador nunca se corta a la mitad, el estado no necesita candados.
- **Identificador de actor.** Cada actor se identifica con `maquina_donde_se_creo * 1000000 + numero`. Así el id es único sin tener que preguntarle a la otra máquina. En la traza de la calculadora se ve `1000001` (actor 1 de la máquina 1, el servidor) y `1000002` (actor 2 de la máquina 2, el cliente).
- **El buzón** (`ACT_COLA`): una cola de mensajes pendientes de atender.
- **La tabla de actores** (`ACT_TABLA`): dónde está cada actor; si uno migró, guarda a qué máquina para reenviarle sus mensajes.

El **protocolo de red** son seis tipos de paquete:

| Tipo | Nombre | Contenido |
|-----:|--------|-----------|
| 1 | MENSAJE | id destino, operación, n, argumentos |
| 2 | CREAR | id, clase, argumentos del constructor |
| 3 | MIGRAR | id, clase, variables de estado |
| 4 | FICHA | detección de terminación (algoritmo de Safra) |
| 5 | FIN | fin del programa |
| 6 | HOLA | firma del programa (al conectarse) |

### La terminación: el algoritmo de Safra

Un problema sutil de un sistema distribuido: ¿cuándo ha terminado el programa? No basta con que una máquina se quede sin trabajo, porque puede haber un mensaje viajando hacia ella. El runtime usa el **algoritmo de Safra (EWD 998)**: cada máquina lleva el saldo de paquetes enviados menos recibidos, y una **ficha** recorre las máquinas desocupadas sumando saldos; solo cuando el total cuadra y nadie tiene trabajo, el programa termina y se manda FIN.

## 4.4 La ejecución real de la calculadora, paquete a paquete

Con la traza de red activada (`-t`), esta es la secuencia **real** de paquetes que intercambiaron las dos máquinas (ligeramente abreviada):

```text
M1 envia HOLA              ;  las dos se presentan y comparan la firma
M2 envia HOLA
M1 envia CREAR 1000002 de clase 2, argumentos [1000001]   ; main crea el Cliente en M2
M1 envia MENSAJE a 1000002, operacion 0, argumentos [5]   ; enviar(c, pedir, 5)
M1 envia MENSAJE a 1000002, operacion 0, argumentos [7]   ; enviar(c, pedir, 7)
M2 recibe CREAR ...                                        ; M2 construye el Cliente
M2 recibe MENSAJE ... operacion 0 [5]                      ; Cliente.pedir(5)
M2 envia MENSAJE a 1000001, operacion 0, argumentos [1000002, 5]  ; pide al servidor
M1 recibe MENSAJE ... [1000002, 5]                         ; Servidor.calcular(cliente, 5)
M1 envia MENSAJE a 1000002, operacion 1, argumentos [5, 120]      ; responde 5! = 120
M2 recibe MENSAJE ... operacion 1 [5, 120]                 ; Cliente.resultado(5, 120)
...  (lo mismo con 7! = 5040)
M1 envia FICHA saldo 0, blanca     ;  arranca la deteccion de terminacion (Safra)
M2 envia FICHA saldo -3, negra
...
M1 envia FIN                       ;  el programa termina ordenadamente
```

Cada línea del programa DJL se puede seguir aquí:

- El `crear Cliente(s) en 2` de `main` generó el paquete **CREAR 1000002 de clase 2**, con el id del servidor (`1000001`) como argumento del constructor.
- Cada `enviar(c, pedir, 5)` generó un **MENSAJE a 1000002, operación 0** (0 = `pedir`), con el 5 de argumento.
- El `enviar(servidor, calcular, yo, n)` del cliente generó **MENSAJE a 1000001, operación 0** (el `calcular` del servidor), con `yo` convertido en el id del cliente (`1000002`) y el `n`.
- El `enviar(quien, resultado, n, fact)` del servidor generó **MENSAJE a 1000002, operación 1** (1 = `resultado`), con `[5, 120]` y luego `[7, 5040]`.
- Al final, las **FICHA** (algoritmo de Safra) confirmaron que nadie tenía trabajo ni mensajes en camino, y la máquina 1 mandó **FIN**.

El número de operación que viaja (0 o 1) es exactamente el que numeró el semántico y escribió el generador en las tablas `t1_Servidor`/`t2_Cliente`: el círculo completo, del `recibir` en DJL al paquete en la red.

\newpage

# Resumen

El modelo de actores atraviesa todas las capas del sistema. La siguiente tabla reúne qué aportó cada una, con el ejemplo de la calculadora:

| Capa | Qué se añadió | En la calculadora |
|------|---------------|-------------------|
| Lenguaje DJL | 8 palabras: `actor`, `recibir`, `crear`, `en`, `enviar`, `migrar`, `yo`, `aqui` | `actor Servidor`, `recibir calcular`, `crear ... en`, `enviar`, `yo`, `aqui` |
| Gramática | reglas de definición de actor, tipo actor, `crear`/`enviar`/`migrar`, `yo`/`aqui` | 2 actores reconocidos sin error |
| Léxico | las 8 palabras como reservadas (120–127) | `actor`=120, `recibir`=121, ... |
| Sintáctico | reconoce la estructura nueva y la pasa al semántico | "2 actor(es), 0 errores" |
| Semántico | clases `actor`/`manejador`/`estado`; estado fuera de la pila; numeración de mensajes; aislamiento de globales; reglas de `yo`/`aqui`/`migrar` | `pendientes` en `estado+4`, `pedir`=op 0, `resultado`=op 1 |
| Generador | etiquetas `c/m/x/t`; arranque según `act_nodo`; `enviar`->`act_enviar`; tablas `act_clases`/`t_<actor>` | `main` solo en M1; `enviar` con op 1 y 2 args |
| Ensamblador | sin cambios; se incluye `actores.asm` (3er include) | 1489 cód + 697 datos, 544 reubicables |
| Máquina | 2 direcciones MMIO nuevas: `RED_NODO`, `RED_ESPERA` | `aqui` lee `act_nodo`; el despachador espera con `RED_ESPERA` |
| Runtime | `actores.asm`: despachador, buzón, 6 paquetes, ids únicos, terminación de Safra | HOLA, CREAR, MENSAJE, FICHA, FIN en la traza real |

La idea de fondo: el programador escribe actores y mensajes en DJL de forma declarativa y natural (`crear ... en`, `enviar`, `yo`, `aqui`); el compilador traduce cada construcción a llamadas a una biblioteca de runtime y a unas tablas de descriptores; y esa biblioteca, apoyada en dos direcciones de red nuevas de la máquina, se encarga de lo difícil —repartir los actores entre las dos máquinas, llevar los mensajes por la red, despacharlos sin interrupciones y detectar cuándo todo ha terminado—. En la calculadora, eso significa que escribir `enviar(servidor, calcular, yo, n)` en una máquina acaba ejecutando `recibir calcular` en la otra, y la respuesta vuelve sola.
