# Proyecto de actores: análisis de factibilidad, diseño y plan por etapas

Responde a la sección 5 de [`propuesta-proyecto-actores-dj64.md`](./propuesta-proyecto-actores-dj64.md)
y explica lo que quedó implementado en la rama `proyecto-actores`.

**Dictamen: es factible, y el prototipo ya funciona.** No hubo que cambiar la CPU, el
repertorio de 41 instrucciones, el formato `.obj`, el ensamblador ni el enlazador-cargador.
Los cambios están en el compilador, en una biblioteca nueva en ensamblador y en el adaptador
de red del emulador. Solo se usa Flex, Bison, C y la biblioteca estándar de Python.

## 1. Los cinco puntos de verificación

| Componente | Qué se encontró | Qué faltaba | Dictamen |
| :--- | :--- | :--- | :--- |
| **Compilador (Flex y Bison)** | DJL tiene `struct`, funciones, parámetros por valor y arreglos. La gramática no tenía conflictos. | No hay bloques con datos y operaciones juntos: `struct` solo guarda datos, así que `actor` no sale de ahí sino de una regla nueva. | Viable. Con las reglas nuevas Bison sigue en 0 conflictos. |
| **Generador de código** | Un número fijo en `Cargar`/`Almacenar` sale sin marca `R`; `djl.asm` ya lo hace con la pantalla. | Llamar a un manejador que se conoce al ejecutar: no hay `Llamar` indirecto. | Viable. Se resuelve con `Push` de la dirección y `Ret`, sin instrucción nueva. |
| **Ensamblador y cargador** | `#include` copia una sola vez y las etiquetas en `.datos` se reubican. | Nada. | Viable sin cambios. El programa incluye `actores.asm` igual que `djl.asm`. |
| **Biblioteca de la Tarea 29** | Vectores y matrices de reales, con manejo de pila por `R7`. | No tiene colas. | No sirve para el buzón. La cola y la tabla de actores se escribieron en `actores.asm`. |
| **Emulador (Python/Tkinter)** | Los registros de red existían, pero lo enviado solo se guardaba en una lista. La interfaz ejecutaba a lo más 100 instrucciones por segundo. | La conexión, saber qué máquina es cada una y una ejecución más rápida. | Viable. Enchufes TCP no bloqueantes, dos registros MMIO nuevos y modo *Turbo*. |

Tres puntos del texto de la propuesta que conviene corregir:

* **El lenguaje se llama DJL.** SPL es el conjunto completo: preprocesador, ensamblador, enlazador y compilador.
* **`enviar` no lleva un código numérico** sino el nombre del mensaje. Así el compilador revisa
  que el actor lo reciba y que los argumentos coincidan.
* **«Movilidad fuerte».** Viajan el estado y los mensajes pendientes. No viaja una ejecución a medias,
  porque un actor solo se muda entre un mensaje y otro y en ese momento no hay pila que llevar.
  En la literatura, «fuerte» suele incluir el estado de ejecución: revisen la definición de
  Varela (2013) antes de usar el término en el informe.

## 2. El lenguaje

```c
actor Celda(int inicial) {              // parámetros de creación (opcionales)
    int valor = inicial;                // estado privado
    recibir fijar(int v) { valor = v; }
    recibir consultar(actor Cliente quien) { enviar(quien, respuesta, valor); }
    recibir mover(int maquina) { migrar(maquina); }
}
actor Cliente {
    recibir respuesta(int v) { print("vale ", v, " en la maquina ", aqui, '\n'); }
}
int main() {
    actor Celda c = crear Celda(5) en 2;    // sin "en": en esta máquina
    enviar(c, fijar, 7);                    // no espera
    enviar(c, consultar, crear Cliente());
    return 0;
}
```

| Palabra | Significado |
| :--- | :--- |
| `actor`, `recibir` | Definen un actor y los mensajes que atiende. `actor X` también es un tipo: la referencia a un actor. |
| `crear X(...) en m` | Crea el actor en la máquina `m` y devuelve su referencia de inmediato. |
| `enviar(a, mensaje, ...)` | Deja el mensaje en el buzón de `a`, esté donde esté, y sigue. |
| `migrar(m)` | El actor se muda a `m` cuando termina el manejador actual. |
| `yo`, `aqui` | Referencia al propio actor y número de la máquina donde está. |

El compilador hace cumplir el encapsulamiento. Un actor no puede usar variables globales, ni
directamente ni por medio de una función que las use; un mensaje no puede llevar arreglos; y nadie
lee el estado de otro actor. `pruebas/actores/errores_actores.djl` reúne 27 errores que detecta.

## 3. Cómo funciona

**La misma imagen en las dos máquinas.** Ambas tienen el código de todos los actores, así que por la
red solo viajan datos. `main` corre en la máquina 1; la 2 pasa directo al despachador. Al empezar
se intercambian una firma del programa, para detectar que se cargaron programas distintos.

**Despachador cooperativo.** Cada máquina repite: atender un paquete de la red, sacar un mensaje
del buzón y ejecutar su manejador completo. Como un manejador nunca se interrumpe, el estado no
necesita candados. Hay una cola por máquina, no una por actor.

**Identificador único.** Es la máquina de nacimiento por 1 000 000 más un número consecutivo. No
hay que consultar a la otra máquina y no cambia al migrar.

**Migración.** La referencia sigue sirviendo porque la entrada vieja reenvía:

```mermaid
sequenceDiagram
    participant G as Cliente en M1
    participant M1 as Maquina 1
    participant M2 as Maquina 2
    G->>M1: enviar(celda, mover, 2)
    M1->>M1: ejecuta mover hasta el final
    M1->>M2: MIGRAR id, clase, estado
    M1->>M2: MENSAJE (los que esperaban en el buzon)
    Note over M1: la entrada queda apuntando a M2
    G->>M1: enviar(celda, fijar, 40)
    M1->>M2: MENSAJE reenviado
    M2->>M2: ejecuta fijar con el estado recibido
```

**Terminación.** El programa acaba solo cuando nadie tiene trabajo y no hay mensajes en camino.
Lo decide el algoritmo de Safra (EWD 998): cada máquina cuenta los paquetes enviados menos los
recibidos y una ficha recorre las máquinas desocupadas sumando los saldos.

**Paquetes** (`tipo, n, n palabras`): 1 MENSAJE, 2 CREAR, 3 MIGRAR, 4 FICHA, 5 FIN, 6 HOLA.

**Registros MMIO nuevos.** `0xFFFF0033 RED_NODO` da el número de la máquina (0 sin red) y
`0xFFFF0034 RED_ESPERA` es como `RED_ESTADO` pero descansa un instante si no hay nada, para no
gastar el procesador real.

| Archivo | Papel |
| :--- | :--- |
| `spl/programas/actores.asm` | Biblioteca de tiempo de ejecución: tabla, buzón, despachador, red, migración y terminación |
| `spl/lexico.l`, `compilador.y`, `semantico.c`, `generador.c`, `djl.h` | Extensión del compilador |
| `spl/gramatica/djl.ebnf` | E-BNF con las construcciones nuevas |
| `core/dj64/red.py`, `perifericos.py` | Conexión TCP, registros de red y traza de paquetes |
| `core/gui/app.py` | Botón **Conectar con otra maquina** y modo **Turbo** |
| `spl/correr_red.py`, `spl.sh -r` | Ejecutan las dos máquinas con una sola orden |

## 4. Cómo se usa

```bash
cd spl
./spl.sh -r pruebas/actores/celda.djl                 # dos máquinas
./spl.sh -r -t pruebas/actores/celda_movil.djl        # y además cada paquete que viaja
echo 1 | ./spl.sh -r pruebas/actores/semaforo.djl     # 0: sin semáforo
./spl.sh -e pruebas/actores/anillo.djl                # una sola máquina
python3 pruebas/actores/verificar_actores.py          # todos los escenarios
```

Con la interfaz gráfica, en dos terminales (después de correr `celda_movil` como arriba), y luego
**RUN** en las dos ventanas:

```bash
cd core
python3 run_gui.py ../spl/salidas/celda_movil.hex --nodo 1
python3 run_gui.py ../spl/salidas/celda_movil.hex --nodo 2
```

En dos computadores se agrega `--host` con la dirección de la máquina 1 en ambos. La conexión no
tiene clave ni cifrado: úsenla solo en una red de confianza.

## 5. Escenarios y resultados

| Escenario | Qué demuestra | Resultado |
| :--- | :--- | :--- |
| 1. `celda.djl` | Encapsulamiento y mensajes remotos | 24 sumas desde dos máquinas: el orden de llegada cambia entre ejecuciones y el total siempre es 36. |
| 2. `semaforo.djl` | Exclusión mutua | Con semáforo, máximo 1 cliente adentro. El control sin semáforo llega a 2, así que la prueba sí detecta el cruce. |
| 3. `celda_movil.djl` | Movilidad | La celda va a la 2 y vuelve a la 1 con arreglo, real y registro intactos y el mismo identificador. |
| 4. `cercania.djl` | Para qué migrar | 100 consultas: 1320 palabras por la red sin migrar y 103 mudando la tabla junto al cliente (sin contar la ficha). |
| Estrés. `estres.djl` | Que no se pierda nada | 960 mensajes a 6 actores que se mudan 132 veces: ninguno perdido ni repetido. |

Dos observaciones útiles para el análisis:

* **El orden no se garantiza cuando el destino se muda.** En el estrés, entre 41 y 60 de los 960
  mensajes llegaron después de otro más nuevo del mismo emisor: uno tomó el camino viejo y el
  siguiente el nuevo. Si el destino no se mueve, el orden entre dos actores sí se conserva.
* **Migrar mucho cuesta.** En el estrés, los 960 mensajes produjeron unos 9500 envíos por la red,
  porque los pendientes viajan con el actor en cada mudanza.

También se prueban los errores: referencia sin crear, máquina inexistente, buzón lleno, programas
distintos y caída de una de las máquinas. La otra se entera y se detiene.

## 6. Límites del prototipo

* Solo dos máquinas. Hasta 256 actores por máquina (contando los que se fueron), 1024 mensajes en
  espera, 13 palabras por mensaje y 4093 de estado por actor.
* Los actores no se destruyen y no hay recolección de basura.
* No hay respuestas futuras ni continuaciones: se responde con otro mensaje, como descartaba la propuesta.
* Si a un actor se le acaba la pila, el programa se detiene con un mensaje y la otra máquina se entera.
* Un manejador que no termina detiene toda su máquina, por ser cooperativo.
* Si una máquina se cae, el programa termina: no hay recuperación.

## 7. Plan por etapas

| Etapa | Contenido | Estado |
| :--- | :--- | :--- |
| 0 | Análisis de factibilidad | Hecha |
| 1 | Red entre dos emuladores (`core/pruebas_red.py`) | Hecha |
| 2 | Biblioteca de ejecución en ensamblador | Hecha |
| 3 | Compilador: léxico, sintaxis, semántica, generación y E-BNF | Hecha |
| 4 | Escenarios y verificación automática (sección 7 de `compilar_y_probar.sh`) | Hecha |
| 5 | Interfaz gráfica: conexión y modo Turbo | Hecha |
| 6 | Entregables escritos | Borrador completo; faltan los datos de abajo |

El informe, el manual de usuario y el manual técnico ya están escritos en LaTeX. Se
entregan aparte y no están en este repositorio porque la portada lleva los correos del
equipo. Lo que falta:

1. El rol de cada integrante y la fecha de entrega.
2. Los diagramas de sintaxis de las reglas nuevas, con el Railroad Diagram Generator, a
   partir de `spl/gramatica/djl.ebnf`.
3. Compilar los tres documentos en Overleaf y revisar las figuras.
4. Contrastar el marco teórico con el libro de Varela (2013).
5. Probar la conexión entre dos computadores distintos: solo se ha probado en uno.
