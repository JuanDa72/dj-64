# Especificación Técnica y Desarrollo del Taller 1: Sistema de Procesamiento del Lenguaje (Fase 1) para DJ-64

El **Taller 1** constituye la primera fase en el análisis, diseño e implementación del **Sistema de Procesamiento del Lenguaje (SPL)** destinado al computador **DJ-64** (desarrollado por *Hunza DJ Systems* en las Tareas 9 y 10). Mientras que la segunda fase del proyecto (Taller 2) completa el compilador mediante el análisis sintáctico, semántico y la generación de código en YACC, el Taller 1 establece toda la infraestructura léxica, de preprocesamiento, ensamblado y enlazado-carga sobre la cual opera el ecosistema de software de la máquina.

---

## 1. Marco General del Taller 1 y Plataforma Objetivo (DJ-64)

De acuerdo con el enunciado oficial del **Taller 1**, el SPL completo se concibe bajo el **paradigma imperativo con Tipos de Datos Abstractos (TDA)**. El lenguaje objetivo debe soportar estructuras de secuencia, selección e iteración, definición y manipulación de variables, arreglos y matrices, así como operaciones aritméticas en punto flotante conforme al estándar IEEE 754. Para cumplir con esta meta en dos etapas, el Taller 1 concentra el desarrollo de cuatro módulos independientes implementados en el metalenguaje **FLEX**: el Preprocesador, el Analizador Léxico del Compilador, el Ensamblador y el Enlazador-Cargador.

Toda traducción y gestión de memoria ejecutada por estos módulos apunta directamente a la arquitectura **John von Neumann de 64 bits** del computador **DJ-64**, cuyas características de hardware determinan las reglas de generación de código y reubicación.

| Subsistema de DJ-64 | Especificación Técnica en el Modelo Emulado | Impacto Directo en el Taller 1 |
| :--- | :--- | :--- |
| **Unidad Central de Proceso (CPU)** | 8 registros de propósito general de 64 bits (`R0`–`R7`), con `R7` asignado como Puntero de Pila (`SP`/`PE`). Registros de control `CP`/`PC` (32 bits), `IC`/`IR` (64 bits), `MAR` (32 bits) y `MDR` (64 bits). | El ensamblador y el compilador deben reservar `R7` para operaciones de pila (`Push`, `Pop`, `Llamar`, `Ret`) y respetar los desplazamientos de bits por registro (`3 bits`). |
| **Banderas de la ALU** | Tres banderas mutuamente excluyentes: `Z` (Zero), `N` (Negative) y `P` (Positive), evaluadas con signo en 64 bits. | Las comparaciones (`Comparar`, `CmpInm`) y operaciones ALU actualizan `Z`, `N` y `P`, permitiendo a los saltos condicionales (F4) evaluar el flujo de control. |
| **Jerarquía de Memoria** | RAM principal de palabras de 64 bits con bus de direcciones de 32 bits; Caché de correspondencia directa de 16 líneas por 4 palabras (512 bytes) con política *write-through* sin asignación en fallo de escritura. | Al montar un programa en RAM mediante `escribir_ram`, el cargador debe mantener la coherencia de caché mediante `actualizar_si_presente()` o invalidación (`vaciar()`). |
| **Entrada/Salida (MMIO)** | Mapeada en memoria en el rango `0xFFFF0000`–`0xFFFF0032` (Teclado, Pantalla, Disco y Adaptador de Red NIC), desviando los accesos sin pasar por la caché ni la RAM. | El ensamblador expone constantes simbólicas (`TECLADO_DATO`, `PANTALLA_CARACTER`, `PANTALLA_NUMERO`, etc.) que no deben marcarse como reubicables. |

---

## 2. Módulo 1: Preprocesador en FLEX

El primer componente exigido por el enunciado del Taller 1 es el **Preprocesador**, construido mediante el metalenguaje **FLEX**. Su función dentro del flujo del SPL consiste en transformar el código fuente antes de que ingrese al analizador léxico del compilador, resolviendo directivas de alto nivel a nivel textual o estructural.

Según los requerimientos establecidos en el enunciado, el preprocesador debe estar en capacidad de analizar, diseñar e implementar el soporte mínimo para las siguientes directivas:

1. **Macro de inclusión (`#include`):** Permite incorporar archivos externos, declaraciones de constantes o librerías (como las de estructuras de datos de la Tarea 29) dentro de la unidad de compilación principal.
2. **Macro de definición (`#define`):** Permite declarar identificadores simbólicos o constantes macro para su sustitución previa al análisis léxico del compilador.

El diseño modular en FLEX separa estas tareas de preprocesamiento del resto de la cadena de compilación, entregando un flujo depurado de directivas para las fases posteriores del compilador.

---

## 3. Módulo 2: Analizador Léxico del Compilador en FLEX

El cuarto literal del Taller 1 exige el análisis, diseño e implementación del **Módulo de Análisis Léxico del Compilador** en FLEX. A diferencia de los traductores de bajo nivel, este módulo define la interfaz léxica completa del lenguaje de alto nivel que será consumida posteriormente por el analizador sintáctico en YACC durante el Taller 2.

Para cumplir con la especificación, el desarrollo del analizador léxico se estructura en tres actividades fundamentales:

* **Determinación del vocabulario completo:** Identificación de todas las palabras clave, operadores, delimitadores, literales y símbolos aceptados por el lenguaje imperativo propuesto.
* **Definición de categorías gramaticales (léxicas):** Agrupación formal de los lexemas en tokens representativos (palabras reservadas, identificadores, constantes numéricas, operadores relacionales, cadenas, etc.).
* **Especificación de patrones formales:** Construcción de reglas mediante **expresiones regulares**, **definiciones regulares** y **extensiones regulares** en el archivo de especificación FLEX.

La metodología técnica para este módulo se apoya directamente en la progresión de las **Tareas 24, 25 y 26** de la Lista Oficial de Tareas, basadas en el ejemplo de la Figura 3.23 (página 166) del texto guía de Aho, Lam, Sethi y Ullman. De dichas especificaciones se derivan prácticas concretas de implementación en FLEX:

| Componente Léxico | Convención Técnica Derivada de las Tareas 25 y 26 | Propósito en el Compilador |
| :--- | :--- | :--- |
| **Palabras Reservadas (`KW`)** | Agrupación en una única categoría léxica (`KW`) con constantes manifiestas para cada elemento constitutivo (como estructuras de selección `if` y `Switch-Case`). | Simplifica el retorno de tokens hacia el analizador sintáctico y unifica la gestión de palabras clave. |
| **Retorno de Atributos (`yylval`)** | Uso de la variable `yylval` junto con constantes manifiestas numéricas (por ejemplo, asignar `400` a `relop` y `3` al operador `"Igual a"`) para identificar el elemento constitutivo exacto. | Permite que el analizador sintáctico distinga entre variantes dentro de una misma categoría léxica (como operadores relacionales estilo C). |
| **Identificadores y Números** | Reconocimiento de identificadores permitiendo el carácter guion bajo (`_`) y registro mediante funciones dedicadas `InstallID` e `InstallNum` en sus respectivas tablas de símbolos. | Centraliza el almacenamiento de lexemas únicos y prepara las tablas para la etapa semántica. |
| **Cadenas de Caracteres (`STRING`)** | Patrón delimitado por comillas dobles (`"`) con soporte de escape mediante barra invertida (`\"` y `\\`), almacenando en una tabla de cadenas el lexema limpio sin comillas circundantes ni barras de escape. | Habilita el manejo de literales de texto para mensajes y operaciones de E/S en el lenguaje. |

---

## 4. Módulo 3: Ensamblador en FLEX y Repertorio de Instrucciones

El **Ensamblador**, implementado también en **FLEX**, tiene la responsabilidad de traducir programas escritos en el lenguaje ensamblador de **DJ-64** a módulos objeto reubicables (`.obj`). Este proceso implica reconocer los mnemónicos en notación *CamelCase* en español, resolver etiquetas de código y datos, codificar los cinco formatos de instrucción de longitud variable (`F1`–`F5`) y emitir las palabras de 64 bits correspondientes.

### 4.1. Formatos de Instrucción (F1–F5) y Repertorio

Tal como exige el diseño de la Tarea 9, los códigos de operación (*OpCodes*) de DJ-64 no tienen una longitud fija en bits: a medida que una instrucción requiere más operandos dentro de la palabra de 64 bits, se reducen los bits disponibles para el código de operación.

| Formato | Estructura de Campos en 64 bits | Bits de OpCode | Propósito y Mnemónicos Implementados |
| :--- | :--- | :--- | :--- |
| **F1** | `Código (64)` | 64 bits | Instrucciones sin operandos: `Parar` (`0000...`), `Nop` (`0800...`), `Ret` (`1000...`), `IRet` (`1800...`). |
| **F2** | `Código (29)` · `R (3)` · `Dirección M (32)` | 29 bits | Acceso a memoria con registro (`R` en `7<<32`, `M` en `FFFFFFFF<<0`): `Cargar`, `Almacenar`, `Lea`. |
| **F3** | `Código (29)` · `R (3)` · `Valor V (32)` | 29 bits | Registro e inmediato de 32 bits: `CargarValor`, `SumarInm`, `RestarInm`, `DespInm`, `AndInm`, `OrInm`, `CmpInm`. |
| **F4** | `Código (32)` · `Dirección M (32)` | 32 bits | Saltos y llamadas a subrutina: `Saltar`, `SaltarSiCero`, `SaltarSiNoCero`, `SaltarSiNeg`, `SaltarSiPos`, `SaltarSiMayor`, `SaltarSiMenor`, `SaltarSiMayorIgual`, `SaltarSiMenorIgual`, `Llamar`. |
| **F5** | `Código (58)` · `R (3)` · `R' (3)` | 58 bits | Operaciones entre registros (`R` en `7<<3`, `R'` en `7<<0`): `Copiar`, `Sumar`, `Restar`, `Mult`, `Div`, `And`, `Or`, `Xor`, `Comparar`, `DespIzq`, `DespDer`, `CargarIndR`, `AlmacenarIndR`, `Push`, `Pop`, `Neg`, `Not`. |

En la traducción, el ensamblador distingue entre etiquetas reales del programa —que producen referencias relativas sujetas a reubicación— y constantes fijas definidas para periféricos MMIO (`0xFFFF0000`–`0xFFFF0032` mediante `.equ` o `CONSTANTES`), las cuales nunca se marcan como reubicables.

### 4.2. Evolución del Formato Objeto Reubicable (`.obj`)

Durante el desarrollo del proyecto, el formato del archivo objeto emitido por el ensamblador y consumido por el cargador experimentó una refactorización clave para optimizar el uso de la memoria y simplificar la reubicación.

En la **versión inicial (formato clásico `H`/`T`/`M`/`E`)**, el ensamblador ubicaba el código desde la dirección relativa `0x00000000` y los datos con un desplazamiento fijo en `0x00001000`, generando un espacio vacío innecesario entre ambos segmentos. Cada palabra se emitía bajo un registro genérico `T dir palabra`, seguida al final del archivo por una lista separada de registros de modificación `M dir` y el cierre `E entrada`.

Para corregir esta ineficiencia y diferenciar explícitamente las secciones de datos y código, se adoptó el **nuevo formato contiguo optimizado (`H`/`D`/`C`/`R`/`E`)**:

1. **Cálculo dinámico y contigüidad:** El ensamblador calcula el desplazamiento de la sección de datos inmediatamente después de contar el número real de instrucciones de código, eliminando por completo el salto fijo a `0x1000`.
2. **Encabezado extendido (`H`):** La primera línea declara `H nombre num_codigo num_datos`, especificando explícitamente cuántas palabras pertenecen al segmento de código y cuántas al de datos.
3. **Separación explícita de secciones (`D` y `C`):** Los marcadores `D` y `C` delimitan el inicio de la sección de datos y la sección de código, respectivamente, reemplazando los registros genéricos `T`.
4. **Reubicación en línea (`R`):** Se eliminaron los registros `M` del final del archivo. En su lugar, cualquier línea cuya palabra contenga una dirección absoluta sujeta a ajuste lleva el prefijo `R`, permitiendo aplicar la reubicación en una sola pasada durante la lectura.
5. **Punto de entrada (`E`):** La línea final `E entrada` conserva la dirección relativa de inicio de ejecución y marca el término del archivo objeto.

---

## 5. Módulo 4: Enlazador-Cargador en FLEX y Reubicación en Memoria

El tercer literal del Taller 1 corresponde al **Enlazador-Cargador**, responsable de unir múltiples módulos objeto generados por el ensamblador, resolver símbolos externos entre ellos y ubicar el programa resultante en la memoria RAM del computador DJ-64 a partir de una dirección base de carga (`LAD`).

### 5.1. Diseño del Enlazador: Tablas de Símbolos

Conforme a la especificación diseñada en la Tarea 9, el ensamblador deja las direcciones en forma relativa y una tabla de reubicación incompleta cuando existen referencias entre distintos módulos. El Enlazador resuelve estas dependencias mediante tres estructuras tabulares:

* **TSI (Tabla de Símbolos Importados):** Contiene una fila por cada aparición de un símbolo importado en un módulo, registrando los campos `Nombre`, `dirección relativa en el módulo` y `Tipo`.
* **TSE (Tabla de Símbolos Exportados):** Registra los símbolos definidos dentro de un módulo que pueden ser consultados por otros, con los campos `Nombre`, `Valor dirección` y `Tipo`.
* **TGSE (Tabla Global de Símbolos Exportados):** Se construye sumando los tamaños de los distintos módulos para determinar la dirección de inicio relativa de cada uno y unificando todas las tablas `TSE`. Luego, por cada módulo, el enlazador recorre las entradas de su `TSI`, busca su dirección definitiva en la `TGSE` y copia los módulos en un único bloque continuo.

### 5.2. Algoritmo del Cargador, Validaciones y Pruebas de Integración

El Cargador recibe como parámetros el programa objeto y la **Dirección de Memoria Inicial (`LAD`)** de 32 bits (`direccion_inicial & MASCARA_DIR`), haciendo uso del Contador de Programa (`PC`/`CP`) y de un contador de palabras o bytes que verifica el tamaño declarado en el encabezado `H`.

Con el nuevo formato contiguo (`H`/`D`/`C`/`R`/`E`), el algoritmo de carga realiza la inserción en RAM y el ajuste de direcciones en una sola pasada:

1. **Lectura de `H`, `D` y `C`:** Registra los contadores esperados (`num_codigo` y `num_datos`) y establece la sección activa (`D` para datos, `C` para código).
2. **Escritura contigua en RAM:** Para cada palabra en la dirección relativa `dir`, calcula la dirección física `destino = (LAD + dir) & MASCARA_DIR` y escribe la palabra de 64 bits mediante `memoria.escribir_ram(destino, palabra)`, actualizando la caché si el bloque ya se encontraba cacheado (`actualizar_si_presente`).
3. **Reubicación en línea con prefijo `R`:** Cuando la línea posee el prefijo `R` (instrucciones de formatos F2 o F4 que referencian memoria del programa), el cargador suma `LAD` exclusivamente a los 32 bits bajos de la instrucción sin alterar el código de operación mediante la operación `nuevo = (actual & ~MASCARA_DIR) | ((actual + LAD) & MASCARA_DIR)`.
4. **Fijación del Punto de Entrada (`E`):** Al alcanzar el registro `E entrada`, calcula `CP = (LAD + entrada) & MASCARA_DIR`, actualiza el Contador de Programa de la CPU y finaliza el bucle de lectura.

Adicionalmente, el cargador contempla soporte auxiliar para archivos absolutos sin reubicación en formato `.hex` (pares `DIRECCION PALABRA` o palabras secuenciales con comentarios `;` o `#`) y `.bin` (secuencia cruda de palabras de 64 bits en *big-endian*).

En la revisión técnica de `cargador.py` tras la adopción del nuevo formato se identificaron tres observaciones de diseño para tener presentes en archivos editados manualmente: el parser evalúa `partes[0].upper()` (por lo que una dirección de un solo carácter como `C` en lugar de `0000000C` se interpretaría como cambio de sección si no se respeta el formato `%08X`), cualquier registro `R` previo a un marcador `D` o `C` se contabilizaría por defecto como dato, y cualquier información posterior al registro `E` se ignora al finalizar el bucle. Las pruebas de integración ejecutadas con `pruebas_tarea9.py` validaron el esquema completo cargando `factorial` en `LAD=0x8123` (7 casos correctos) y verificando coincidencia exacta entre ejecución paso a paso y completa para `fibonacci(10)` (88 pasos, resultado `55`), `busqueda(19)` (47 pasos, resultado `5`) y `factorial(5)` (45 pasos, resultado `120`).

---

## 6. Stack Tecnológico, Lineamientos Operativos y Puente hacia el Taller 2

Para la entrega oficial del Taller 1, el enunciado y las observaciones generales del curso (`LP02 Lista Oficial de tareas.pdf`, secciones 3.3.1 y 3.3.2) fijan restricciones estrictas de implementación y herramientas:

* **Metalenguaje, lenguaje anfitrión y entregables:** Todos los módulos del Taller 1 (Preprocesador, Analizador Léxico, Ensamblador y Enlazador-Cargador) deben construirse empleando **FLEX** junto con **C y C++** (aceptándose como alternativas JFLEX con Java o `lex.py` con Python). Los demás entregables corresponden, como mínimo, a los exigidos para una tarea automatizada del proyecto del curso.
* **Restricción de librerías externas:** Únicamente está permitido utilizar el lenguaje de programación elegido y las librerías incluidas en su instalación estándar (más una librería especializada de estructuras de datos si se requiere). El uso de cualquier otra herramienta o librería externa requiere permiso previo y no debe resolver el 50% o más del problema.
* **Política sobre herramientas de IA:** Los motores de inteligencia artificial generativa no están permitidos de forma ordinaria en talleres y tareas, salvo solicitud formal de excepción debidamente argumentada para ampliar el alcance del proyecto.

Finalmente, los artefactos construidos en el **Taller 1** se integran directamente con la segunda fase del SPL en el **Taller 2**: el analizador léxico en FLEX se acopla (con los ajustes necesarios) al analizador sintáctico y semántico en **YACC** bajo una gramática libre de contexto completa en notación **E-BNF** (con diagramas de sintaxis en `https://www.bottlecaps.de/rr/ui` mediante un archivo `.ebnf` y acciones semánticas diseñadas en UML), mientras que el ensamblador y el enlazador-cargador permiten ensamblar, enlazar y ejecutar sobre el emulador DJ-64 los programas de prueba generados por el compilador completo.
