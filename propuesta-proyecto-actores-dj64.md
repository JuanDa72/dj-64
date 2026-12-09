# Propuesta de Proyecto: Modelo de Actores Distribuido y Móvil en SPL sobre Múltiples Instancias de DJ-64

Este documento presenta el enunciado oficial del proyecto de curso y detalla la propuesta técnica para implementar un prototipo del **Modelo de Actores con soporte distribuido y móvil** sobre el ecosistema **DJ-64** y su **Sistema de Procesamiento del Lenguaje (SPL)**. Su propósito es servir como especificación de referencia para que un agente de análisis con acceso completo al repositorio del proyecto evalúe la factibilidad técnica de la propuesta frente al código existente.

---

## 1. Enunciado Oficial del Proyecto

De acuerdo con la nota *Definición proyecto*, el proyecto de curso exige integrar los conceptos del tema asignado en la producción audiovisual sobre la infraestructura de hardware emulado y compilación desarrollada previamente durante la asignatura. En el caso particular del **Tema 2** (*Modelos de actores y ambientes móviles en lenguajes de programación orientados a computación distribuida*), el documento base de referencia es *Programming Distributed Computing Systems: A Foundational Approach* de Carlos A. Varela (2013).

### 1.1 Objetivos y Restricciones Técnicas

La definición oficial establece cuatro ejes obligatorios para el planteamiento, diseño, implementación y validación del prototipo:

* **Planteamiento del problema:** Implementar un prototipo de la funcionalidad esencial planteada en el tema asignado sobre el computador diseñado en la Tarea #09 e implementado en la Tarea #10 (el computador **DJ-64**). La implementación debe realizarse como una **nueva versión del compilador** construido en los Talleres #01 y #02 (el compilador **SPL**).
* **Diseño de la solución:** Elaborar el diseño formal empleando un lenguaje de diseño estándar (como UML, diagramas de flujo o diagramas de bloques).
* **Implementación y herramientas admitidas:** Construir la nueva versión del compilador a partir de los diseños planteados. Se admite el uso de metalenguajes (**LEX/FLEX** y **YACC/Bison**), generadores de diagramas de sintaxis, un lenguaje de alto nivel en su **instalación básica estándar** y una librería de estructuras de datos. Cualquier otra herramienta o librería externa requiere permiso previo indicando su uso específico.
* **Pruebas y análisis de resultados:** Experimentar, obtener y analizar resultados para varios escenarios representativos de prueba.

### 1.2 Entregables Exigidos

Además de los requisitos contemplados en los lineamientos operativos de la asignatura, la entrega formal del proyecto debe incluir los siguientes elementos documentales y de software:

| Categoría | Entregable requerido | Alcance esperado |
| :--- | :--- | :--- |
| **Identificación** | Datos de integrantes y resumen | Datos completos de cada miembro con explicación de su rol, título del proyecto y resumen de máximo 250 palabras. |
| **Fundamentación** | Marco teórico y justificación | Base conceptual del tema (Modelo de Actores, concurrencia, distribución y movilidad) y justificación del problema a resolver. |
| **Ingeniería** | Diseño y código fuente | Diseño de la aplicación en UML y código fuente completo de la herramienta construida (compilador y emulador). |
| **Documentación** | Manuales de usuario y técnico | Guías de uso del lenguaje/compilador extendido y documentación interna de la arquitectura implementada. |
| **Validación** | Escenarios de prueba | Documentación y análisis de resultados de **al menos 3 escenarios de prueba** representativos. |

Con el enunciado y las restricciones claras, la siguiente sección describe la propuesta técnica concreta para materializar el Tema 2 sobre la infraestructura ya existente de DJ-64 y SPL.

---

## 2. Idea Propuesta: Actores Distribuidos y Móviles en Múltiples Instancias de DJ-64

En *Programming Distributed Computing Systems* (Varela, 2013), se establece una distinción fundamental entre **concurrencia** (actividades intercaladas en el tiempo sobre un mismo procesador, o *interleaving*), **ejecución distribuida** (actividades ejecutándose en procesadores o nodos separados) y **ejecución móvil** (actividades cuya ubicación puede cambiar dinámicamente entre nodos). La propuesta busca cubrir estas tres dimensiones sin diseñar una nueva arquitectura de CPU desde cero.

La idea central consiste en **extender el compilador SPL** (FLEX + YACC/Bison) con primitivas mínimas del Modelo de Actores y ejecutar los programas compilados sobre **dos instancias independientes del emulador DJ-64** (denominadas **Máquina 1** y **Máquina 2**). En términos del lenguaje SALSA descrito por Varela (2013), cada instancia del emulador DJ-64 actúa como un ***theater*** (nodo o entorno de ejecución independiente donde residen y se ejecutan actores), y ambas instancias se comunican a través de los puertos de **Red (NIC)** mapeados en memoria (MMIO) que la arquitectura DJ-64 ya define.

| Concepto del Modelo de Actores (Varela, 2013) | Materialización en el Ecosistema DJ-64 / SPL |
| :--- | :--- |
| **Actor y estado encapsulado** | Bloque `actor` en SPL con variables privadas (sin memoria compartida entre actores) y manejadores de mensajes. |
| **Buzón (*Mailbox*)** | Cola de mensajes en RAM gestionada por un planificador cooperativo mediante la pila `R7` y estructuras de datos de la Tarea #29. |
| **Paso de mensajes asíncrono (`send`)** | Encolado local en RAM si el actor destino reside en la misma máquina, o transmisión por `RED_ENVIAR` (`0xFFFF0030`) si reside en la otra máquina. |
| **Nodos de ejecución (*Theaters*)** | Dos instancias simultáneas del mismo emulador DJ-64 en Python, interconectadas mediante la biblioteca estándar. |
| **Migración de actores (`migrate`)** | Serialización del estado interno del actor en la Máquina 1, envío por `RED_ENVIAR` (`0xFFFF0030`), desactivación local y reconstrucción en la Máquina 2 desde `RED_RECIBIR` (`0xFFFF0031`). |

Para que esta arquitectura sea viable dentro de un plazo acotado, la propuesta descarta implementar características avanzadas de SALSA como *tokens* futuros complejos, *join continuations* arbitrarias o recolección de basura distribuida. En su lugar, se concentra en las primitivas esenciales del modelo: creación de actores, encapsulamiento de estado, paso de mensajes asíncrono y migración de estado entre dos nodos.

---

## 3. Diseño Técnico por Capas

La propuesta se articula mediante cambios acotados en tres capas del ecosistema existente, preservando la compatibilidad con el Ensamblador, el Enlazador-Cargador contiguo (`.obj` con secciones `H`, `D`, `C`, `R`, `E`) y el formato de instrucciones de 64 bits (`F1`–`F5`).

### 3.1 Extensiones al Compilador SPL (FLEX, YACC/Bison y E-BNF)

El compilador SPL actual ya procesa un lenguaje imperativo con **Tipos de Datos Abstractos (TDA)**, estructuras de secuencia, selección e iteración, variables escalares, arreglos, matrices y directivas `#define` / `#include` con tabla hash de inclusión única. Aprovechando esa base, se propone extender la especificación E-BNF, el analizador léxico en FLEX y el analizador sintáctico/semántico en YACC/Bison con cuatro construcciones mínimas:

1. **Definición de `actor`:** Una estructura sintáctica análoga a un TDA que declara variables de estado privadas (accesibles únicamente dentro del propio actor) y manejadores de mensajes identificados por un código de operación.
2. **Creación de actor (`crear`):** Primitiva que instancia un actor en la máquina local (o registra su ubicación inicial en el nodo correspondiente) y retorna un identificador entero único de actor.
3. **Envío asíncrono (`enviar(destino, operacion, valor)`):** Sentencia no bloqueante que despacha un mensaje al buzón del actor destino y permite que el actor emisor continúe su ejecución inmediatamente.
4. **Migración (`migrar(nodo_destino)`):** Primitiva que empaqueta el estado privado del actor en curso, lo transmite al nodo remoto por la red MMIO y marca la instancia local como migrada/inactiva.

### 3.2 Modelo de Ejecución en Ensamblador DJ-64 y Red MMIO

El compilador SPL continúa emitiendo código ensamblador `.asm` estándar de DJ-64, apoyándose en la pila física `R7` (`Push`, `Pop`, `Llamar`, `Ret`) y en las rutinas de la librería de estructuras de datos de la Tarea #29 (incorporadas vía `#include`).

En cada instancia de DJ-64 se ejecuta un **bucle despachador (*scheduler* cooperativo)** que realiza dos tareas por iteración:

1. **Atención al buzón local:** Extrae el siguiente mensaje pendiente de la cola en RAM y llama al manejador del actor correspondiente en esa máquina.
2. **Sondeo de red MMIO:** Lee el registro `RED_ESTADO` (`0xFFFF0032`) mediante la instrucción `Cargar`, que retorna la cantidad de palabras en la cola de recepción. Si el valor es mayor que cero, extrae las palabras leyendo `RED_RECIBIR` (`0xFFFF0031`, la cual retorna `0` cuando la cola queda vacía) y las encola en el buzón local (o instancia el actor si se trata de un paquete de migración).

Para la comunicación entre máquinas se aprovechan tres propiedades documentadas en la especificación de DJ-64: las instrucciones `Cargar` y `Almacenar` pertenecen al formato `F2` (con campo de dirección explícito de 32 bits), el controlador de memoria realiza un ***bypass* directo de la caché** para las direcciones MMIO (`0xFFFF0000`–`0xFFFF0032`), y en el formato objeto reubicable `.obj` las instrucciones que apuntan a direcciones fijas (`0xFFFF00xx`) **no llevan prefijo `R`**. En consecuencia, el Enlazador-Cargador contiguo monta el código sin alterar las direcciones de red, independientemente de la Dirección Base de Carga (`LAD`). Cada mensaje remoto o paquete de migración puede codificarse en una o más palabras de 64 bits empaquetando tipo de paquete, identificador de actor, código de operación y dato.

### 3.3 Interconexión Multimáquina en el Emulador DJ-64

El emulador gráfico está implementado en **Python 3** utilizando exclusivamente la **biblioteca estándar** (`tkinter` y `tkinter.ttk`), y ya contempla controles de simulación de red en su panel de consola y salida MMIO. Para habilitar la ejecución distribuida entre dos máquinas sin introducir dependencias externas (cumpliendo los lineamientos del curso), se propone conectar el puerto `RED_ENVIAR` (`0xFFFF0030`) de la Máquina 1 con la cola `RED_RECIBIR` (`0xFFFF0031`) de la Máquina 2 —y viceversa— utilizando el módulo estándar `socket` de Python dentro del emulador.

De este modo, el flujo completo de compilación se mantiene unificado: el compilador traduce programas SPL a ensamblador DJ-64 y los ejecutables `.obj` resultantes se cargan en dos ventanas del mismo emulador configuradas con puertos locales complementarios.

---

## 4. Escenarios de Prueba Propuestos

Para cumplir con la exigencia de documentar y analizar **al menos 3 escenarios representativos de prueba**, la propuesta adopta los ejemplos clásicos definidos en la Sección 1.4 y desarrollados en los Capítulos 4 y 9 de *Programming Distributed Computing Systems* (Varela, 2013), adaptados a dos instancias de DJ-64:

1. **Escenario 1 — Celda de referencia distribuida (Encapsulamiento y comunicación remota):** Un actor *Celda* reside en la Máquina 1 manteniendo un valor entero privado. Un actor *Cliente* en la Máquina 2 envía mensajes asíncronos de actualización (`set`) y consulta (`get`) a través de `RED_ENVIAR` (`0xFFFF0030`). La Máquina 1 procesa los mensajes en orden de llegada (evidenciando el no determinismo propio de la concurrencia) y devuelve el valor consultado hacia la Máquina 2, que lo despliega en `PANTALLA_NUMERO` (`0xFFFF0011`).
2. **Escenario 2 — Exclusión mutua con actor semáforo distribuido:** Un actor *Semáforo* en la Máquina 1 controla el acceso exclusivo a un recurso compartido. Dos actores clientes —uno ejecutándose en la Máquina 1 y otro en la Máquina 2— compiten por adquirir el permiso del semáforo, ejecutan su sección crítica (por ejemplo, escritura ordenada en pantalla MMIO) y liberan el semáforo, verificando que nunca accedan simultáneamente.
3. **Escenario 3 — Celda de referencia móvil (*Strong Mobility* entre Máquina 1 y Máquina 2):** Un actor *Celda* es creado en la Máquina 1, recibe actualizaciones de estado y responde consultas locales. Posteriormente recibe una orden de migración hacia la Máquina 2: la Máquina 1 serializa su estado actual y lo transmite por `RED_ENVIAR` (`0xFFFF0030`), desactivando la celda localmente; la Máquina 2 recibe el paquete por `RED_RECIBIR` (`0xFFFF0031`), reconstruye el actor con su estado intacto y atiende nuevas operaciones `get`/`set` directamente en la Máquina 2.

---

## 5. Puntos de Verificación de Factibilidad para el Agente de Repositorio

Para que un agente con acceso al repositorio completo emita un dictamen técnico de factibilidad sobre esta propuesta, debe inspeccionar los cinco puntos de integración descritos en la siguiente tabla y reportar el estado actual, brechas o restricciones encontradas en el código fuente:

| Componente en el repositorio | Qué verificar para determinar factibilidad | Criterio de viabilidad |
| :--- | :--- | :--- |
| **Compilador SPL (FLEX y YACC/Bison)** | Estructura de la gramática `.ebnf`, analizador léxico en FLEX y analizador sintáctico en YACC/Bison; soporte actual para TDAs, subrutinas y paso de parámetros. | Existencia de reglas limpias para TDAs/estructuras que permitan derivar el bloque `actor` y las primitivas `crear`, `enviar` y `migrar` sin conflictos sintácticos o ambigüedades en YACC/Bison. |
| **Generador de código DJ-64** | Mecanismo de emisión de `.asm`, manejo de etiquetas, convención de pila en `R7` y soporte para direcciones absolutas de 32 bits en instrucciones `F2` (`0xFFFF0030`–`0xFFFF0032`). | Capacidad de emitir `Cargar`/`Almacenar` hacia direcciones MMIO fijas sin marcarlas como reubicables (`R`) en el `.obj`. |
| **Ensamblador y Enlazador-Cargador** | Manejo de `#include` único, tablas `TSI`/`TSE`/`TGSE` y generación del formato contiguo `H, D, C, R, E`. | Posibilidad de enlazar una librería de tiempo de ejecución de actores (planificador y buzón) junto con el programa compilado en SPL. |
| **Librería de Estructuras de Datos (Tarea #29)** | Operaciones disponibles en ensamblador DJ-64 (vectores, colas o listas) y su uso de `R7` (`Push`/`Pop`/`Llamar`/`Ret`). | Reutilización directa para implementar el buzón (cola de mensajes) y la tabla local de actores en RAM. |
| **Emulador DJ-64 en Python/Tkinter** | Implementación actual del controlador MMIO para `0xFFFF0030`–`0xFFFF0032` y bucle principal de eventos en Tkinter. | Factibilidad de acoplar un canal no bloqueante con la biblioteca estándar de Python para interconectar `RED_ENVIAR` y `RED_RECIBIR` entre dos instancias sin congelar la interfaz gráfica. |
