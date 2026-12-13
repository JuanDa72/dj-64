# Taller 2 — Fase 2 del Sistema de Procesamiento del Lenguaje (SPL) para DJ-64

## 1. Propósito, Alcance y Continuidad con el Taller 1

El **Taller 2** constituye la segunda y última fase de construcción del **Sistema de Procesamiento del Lenguaje (SPL)** orientado al computador de arquitectura John von Neumann **DJ-64** (fabricado por **Hunza DJ Systems**), diseñado e implementado en las Tareas 9 y 10 del curso. Mientras la Fase 1 (Taller 1) resolvió la infraestructura de bajo nivel mediante el **Preprocesador**, el **Analizador Léxico**, el **Ensamblador** y el **Enlazador-Cargador** en FLEX junto con C/C++ (o JFLEX / `lex.py`), el Taller 2 completa el compilador de alto nivel construyendo sus módulos superiores: el **Analizador Sintáctico**, el **Analizador Semántico** y la **Generación de Código**.

El lenguaje fuente objetivo se enmarca en el **paradigma imperativo con Tipos de Datos Abstractos (TDA)**. De acuerdo con la especificación oficial del taller, el compilador debe permitir definir y manipular variables, arreglos unidimensionales (vectores) y matrices, soportar las estructuras de control fundamentales de secuencia, selección, iteración y TDA, e incorporar el procesamiento de **aritmética de coma flotante conforme al estándar IEEE 754**. De este modo, el código escrito en alto nivel atraviesa todo el flujo del SPL hasta convertirse en un módulo objeto reubicable ejecutable directamente sobre el emulador DJ-64.

---

## 2. Arquitectura Objetivo: Computador DJ-64 (Hunza DJ Systems)

El diseño de la fase de generación de código y de las acciones semánticas del Taller 2 depende directamente de las restricciones de hardware y del formato de memoria del computador **DJ-64**. Conocer con precisión la organización de registros, banderas, formatos de instrucción y jerarquía de memoria garantiza que las sentencias de alto nivel se traduzcan sin inconsistencias.

La arquitectura de **64 bits** del DJ-64 se articula en los siguientes subsistemas principales:

* **Unidad Central de Procesamiento (CPU):** Dispone de ocho registros de propósito general de 64 bits (`R0` a `R7`), donde **`R7` actúa físicamente como Puntero de Pila (`SP` / `PE`)** para las instrucciones `Push`, `Pop`, `Llamar` y `Ret`. La Unidad de Control opera con un Contador de Programa (`CP` / `PC`) de 32 bits, un Registro de Instrucción (`IC` / `IR`) de 64 bits, y los registros de interfaz `MAR` (32 bits) y `MDR` (64 bits).
* **Unidad Aritmético-Lógica (ALU) y Banderas:** Ejecuta operaciones aritméticas, lógicas, de desplazamiento y comparación sobre palabras de 64 bits con signo, actualizando de forma mutuamente excluyente tres banderas internas: **`Z`** (Zero), **`N`** (Negative) y **`P`** (Positive). Los saltos condicionales evalúan exclusivamente estas banderas sin alterar su estado.
* **Formatos de Instrucción de Longitud Variable (`F1`–`F5`):** Cada palabra de 64 bits codifica un campo de código de operación de tamaño variable según el número de operandos: `F1` (sin operandos, código de 64 bits), `F2` (registro + dirección de 32 bits), `F3` (registro + inmediato de 32 bits), `F4` (saltos y llamadas con dirección de 32 bits) y `F5` (uno o dos registros `R`, `R'`).
* **Jerarquía de Memoria y E/S Mapeada (MMIO):** Integra una memoria caché de correspondencia directa (16 líneas de 4 palabras de 64 bits, política *write-through* sin asignación en fallo de escritura) conectada a una RAM principal de direccionamiento de 32 bits. Los periféricos de teclado (`0xFFFF0000`–`0xFFFF0001`), pantalla (`0xFFFF0010`–`0xFFFF0011`), disco (`0xFFFF0020`–`0xFFFF0021`) y adaptador de red NIC (`0xFFFF0030`–`0xFFFF0032`) operan mediante mapeo en memoria, desviando los accesos fuera de la caché y la RAM.

En el nivel de código objeto, la evolución del emulador y del ensamblador hacia el **formato contiguo con reubicación en línea** elimina el antiguo desplazamiento fijo de `0x1000` entre código y datos y reemplaza los registros separados `T` y `M` por una estructura unificada. En consecuencia, todo código generado por el compilador del Taller 2 debe acoplarse a la secuencia `H nombre num_codigo num_datos`, seguida por la sección de datos **`D`**, la sección de código **`C`** con prefijo **`R`** en las palabras que referencian memoria relativa para sumar la dirección base de carga (`LAD`) en una sola pasada, y el registro de cierre **`E entrada`**.

---

## 3. Alcance Técnico y Módulos del Compilador (Fase 2)

El Taller 2 exige la construcción integrada de cuatro frentes técnicos que conectan la definición formal del lenguaje con su ejecución real en el computador DJ-64.

| Módulo / Frente | Responsabilidad en el Taller 2 | Herramienta / Notación Exigida |
| :--- | :--- | :--- |
| **Analizador Léxico (Ajuste)** | Revisar, ajustar e incorporar el lexer del Taller 1 para cubrir nuevos tokens (TDA, arreglos, matrices y literales/tipos flotantes). | FLEX (`C` / `C++`), JFLEX (`Java`) o `lex.py` (`Python`). |
| **Analizador Sintáctico** | Especificar una gramática libre de contexto completa, generar sus diagramas de sintaxis y construir el parser. | Notación **E-BNF**, `bottlecaps.de/rr/ui` (`.ebnf`) y **YACC** (o equivalente). |
| **Analizador Semántico** | Validar tipos, ámbitos, dimensiones y aritmética IEEE 754, ejecutando acciones semánticas por cada producción. | Lenguaje natural + diseños detallados en **UML** + acciones en YACC. |
| **Generador de Código** | Traducir las estructuras imperativas, TDA y operaciones flotantes a código ensamblador / objeto DJ-64. | Acciones semánticas en YACC acopladas al Ensamblador y Enlazador-Cargador. |

Como exige el **literal b** del enunciado, el analizador léxico heredado del Taller 1 debe revisarse para confirmar que sus categorías gramaticales, palabras reservadas (`KW`), identificadores (`ID`), literales numéricos enteros y de coma flotante, operadores relacionales, cadenas (`STRING`) y delimitadores cubren por completo los símbolos terminales de la gramática diseñada en el Taller 2. Tanto si requiere ajustes como si permanece intacto, debe entregarse integrado dentro de la solución completa del sistema.

---

## 4. Gramática E-BNF y Diagramas de Sintaxis

El **literal a** establece que la gramática libre de contexto del lenguaje debe ser lo más genérica y flexible posible para permitir al desarrollador escribir programas válidos de propósito general. Toda la especificación debe redactarse estrictamente en notación **E-BNF** y cumplir la condición de **completitud**: ningún símbolo no terminal puede quedar sin definición dentro de la gramática.

Para cubrir los requerimientos del paradigma imperativo y las capacidades de la máquina DJ-64, la estructura gramatical debe contemplar al menos los siguientes bloques de producciones:

1. **Estructura de Programa y Preprocesamiento:** Declaraciones globales, inclusión de librerías (como la librería de estructuras de datos de la Tarea 29), definición de constantes y punto de entrada principal.
2. **Declaración de Variables, Arreglos, Matrices y TDA:** Definición de tipos primitivos (enteros de 64 bits y reales IEEE 754), arreglos unidimensionales, matrices bidimensionales con indexación por fila y columna, y definición de Tipos de Datos Abstractos con sus campos y operaciones asociadas.
3. **Sentencias Imperativas:** Bloques de secuencia, asignación simple y sobre elementos indexados, estructuras de selección (condicional simple/compuesta y selección múltiple), estructuras de iteración (ciclos condicionales y controlados), además de llamadas a subrutinas y retorno de funciones.
4. **Expresiones Aritméticas, Relacionales y Booleanas:** Jerarquía de precedencia de operadores para operaciones enteras, aritmética de punto flotante IEEE 754, comparaciones relacionales y conectores lógicos (`and`, `or`, `not`).

En cumplimiento del **literal c**, el manual técnico del compilador debe integrar los **diagramas de sintaxis** tanto del análisis léxico como del análisis sintáctico. Estos diagramas ferroviarios deben generarse mediante la herramienta en línea `https://www.bottlecaps.de/rr/ui`, acompañados de la entrega del archivo fuente con extensión **`.ebnf`** verificado para que pueda ser leído y procesado directamente en dicha plataforma sin errores de sintaxis.

---

## 5. Análisis Semántico y Soporte de Punto Flotante (IEEE 754)

El **literal d** y el **literal e** enfatizan que el compilador no puede limitarse a ser un reconocedor sintáctico pasivo; debe implementar acciones semánticas reales por medio de las cuales el lenguaje ejecute lo que el programador describe en el código fuente. Para lograrlo, el diseño técnico exige una doble documentación por cada producción gramatical:

* **Interpretación semántica en lenguaje natural:** Explicación explícita de lo que el compilador realiza internamente al reconocer cada patrón o producción (registro en tabla de símbolos, verificación de tipos, cálculo de desplazamientos de memoria, validación de rangos y emisión de instrucciones).
* **Diseño detallado en UML:** Modelado en diagramas UML de la lógica de cada acción semántica, detallando el flujo de datos entre la tabla de símbolos, los atributos sintetizados/heredados y el generador de código.

Un eje obligatorio del análisis semántico y de la ejecución es el soporte para **aritmética de coma flotante bajo el estándar IEEE 754**. Dado que el computador DJ-64 posee una palabra nativa de 64 bits, los valores reales corresponden al formato de **doble precisión (64 bits)** (1 bit de signo, 11 bits de exponente y 52 bits de mantisa), articulándose con las rutinas de la Unidad de Punto Flotante (FPU) desarrolladas en ensamblador durante la Tarea 17. El analizador semántico debe distinguir entre operandos enteros y flotantes para invocar las operaciones correspondientes o gestionar las conversiones necesarias sin corromper la representación binaria en los registros `R0`–`R7`.

---

## 6. Generación de Código e Integración con el Pipeline SPL

La fase de generación de código en **YACC** (o su equivalente implementado en C++, Java o Python) cierra el puente entre las producciones del lenguaje de alto nivel y el código ejecutable sobre el computador DJ-64. Para mantener coherencia total con los módulos construidos en el Taller 1 y las actualizaciones de la máquina emulada de la Tarea 10, la emisión de código debe respetar tres principios arquitectónicos:

1. **Gestión de Pila y Subrutinas en `R7`:** Toda llamada a función o procedimiento generada por el compilador debe apilar y desapilar argumentos y direcciones de retorno respetando el registro `R7` como `SP`, garantizando que al finalizar la ejecución de un programa correcto `R7` recupere su valor inicial.
2. **Alineación con los Formatos `.obj` Contiguo y `.hex` Absoluto:** Las variables globales, constantes flotantes IEEE 754, arreglos y matrices declarados en alto nivel se asignan a la sección de datos contigua inmediatamente posterior a las instrucciones de código, eliminando saltos artificiales de memoria. Esto permite que el Ensamblador emita el formato reubicable actualizado (`H nombre num_codigo num_datos`, `D`, `C`, `R` y `E`) y que, una vez resueltas las direcciones absolutas para pruebas directas en el emulador, pueda volcarse en archivos **`.hex`** (mediante pares `DIRECCIÓN PALABRA` o secuencia continua de palabras sin reubicación) o **`.bin`** listos para cargarse en `LAD`.
3. **Integración con el Preprocesador y la Librería de Estructuras de Datos:** Los programas compilados que importen estructuras de datos (vectores, matrices o listas encadenadas de las Tareas 29 y 30) deben pasar previamente por el preprocesador con control de inclusión única y delegar la resolución de símbolos externos al Enlazador-Cargador mediante las tablas `TSI`, `TSE` y `TGSE` antes de montarse en RAM en la dirección base `LAD`.

---

## 7. Batería de Pruebas y Validación (Literal f)

El **literal f** establece que la validación del compilador requiere diseñar, documentar y ejecutar al menos **cinco (5) programas representativos y complejos**. La validación no se limita a la ejecución final, sino que exige un proceso riguroso en tres etapas:

1. **Pruebas de escritorio sobre la gramática:** Demostrar paso a paso que las cadenas de entrada de los cinco programas son derivadas y aceptadas correctamente por la gramática E-BNF propuesta.
2. **Compilación y ejecución en la máquina DJ-64:** Traducir los cinco programas a través del SPL completo y correr los ejecutables resultantes sobre el emulador de la Tarea 10 (verificando registros, banderas `Z`, `N`, `P`, contenido de RAM/caché y salidas por MMIO en pantalla).
3. **Análisis de resultados:** Contrastar las salidas obtenidas en el emulador frente a los resultados esperados en cada caso.

Dentro de este conjunto de cinco pruebas obligatorias debe incluirse explícitamente el **algoritmo de Euclides**, complementado con programas que ejerciten la totalidad de las capacidades exigidas al compilador: manipulación de arreglos y matrices, uso de Tipos de Datos Abstractos (TDA), estructuras de selección e iteración anidadas y cálculos en aritmética de punto flotante IEEE 754.

---

## 8. Matriz de Entregables y Cumplimiento Operativo

Para verificar el cumplimiento integral del Taller 2 frente al enunciado oficial y a los lineamientos operativos del curso, la siguiente matriz consolida los entregables técnicos requeridos:

| Requisito | Entregable Técnico | Criterio de Verificación |
| :--- | :--- | :--- |
| **Literal a** | Especificación de la gramática libre de contexto | Notación **E-BNF** completa (sin no terminales sin definir) y apta para lenguaje de propósito general. |
| **Literal b** | Analizador Léxico ajustado e integrado | Compatibilidad total de tokens (incluyendo TDA, arreglos, matrices y flotantes) con el parser del Taller 2. |
| **Literal c** | Archivo `.ebnf` y Manual Técnico con diagramas | Diagramas léxicos y sintácticos generados en `bottlecaps.de/rr/ui` a partir del archivo `.ebnf` entregado. |
| **Literal d** | Especificación semántica y diseños UML | Descripción en lenguaje natural + diagramas **UML** de cada acción semántica, con soporte IEEE 754. |
| **Literal e** | Implementación del Compilador en YACC (o eq.) | Parser con acciones semánticas operativas y generación de código funcional para DJ-64. |
| **Literal f** | Conjunto de 5 programas de prueba y análisis | Pruebas de escritorio contra la gramática + ejecución en DJ-64 (incluyendo **algoritmo de Euclides**). |

Finalmente, el desarrollo de todos los módulos del Taller 2 debe ajustarse a las **observaciones generales de la Lista Oficial de Tareas** (secciones 3.3.1 y 3.3.2 de los lineamientos operativos): utilizar exclusivamente el lenguaje de programación y sus librerías de instalación estándar (con la única excepción de una librería especializada de estructuras de datos si se requiere, o previa solicitud formal de permiso), y documentar cualquier solicitud de excepción en caso de emplear herramientas de inteligencia artificial generativa bajo el principio de promover la ambición intelectual.
