# Emulador y Consola Gráfica del Computador DJ-64

Este repositorio contiene el núcleo completo del computador simulado de 64 bits **DJ-64** (arquitectura Von Neumann), su unidad de punto flotante IEEE 754 por software (`fpu.asm`), su ensamblador y cargador reubicable con secciones contiguas, la consola interactiva por terminal (CLI) y la **Interfaz Gráfica de Usuario (GUI)** construida con `tkinter` (biblioteca estándar de Python, sin dependencias externas).

---

## 1. Estructura del Proyecto (`core/`)

```text
core/
├── dj64/                        # Núcleo de arquitectura y traducción
│   ├── isa.py                   # Repertorio de 41 instrucciones (formatos F1..F5 de 64 bits)
│   ├── cpu.py                   # Banco R0..R7 (R7=SP), banderas Z/N/P, unidad de control (CP, IC)
│   ├── memoria.py               # Jerarquía: Caché directa write-through + RAM dispersa + MMIO
│   ├── perifericos.py           # Teclado, Pantalla, Disco y Red mapeados en 0xFFFF0000..0xFFFF0032
│   ├── ensamblador.py           # Ensamblador de 2 pasadas (genera .obj contiguo y listados .hex)
│   └── cargador.py              # Cargador reubicable en una pasada (.obj) y cargador .hex / .bin
├── gui/                         # Interfaz Gráfica de Usuario (Tkinter)
│   ├── app.py                   # Ventana principal (4 paneles, carga .obj/.hex/.bin/.asm, edición RAM/PC, MMIO)
│   ├── memoria.py               # MemoriaObservada (instrumenta MAR y MDR en cada acceso al bus)
│   ├── cargador_archivos.py     # Clasificación de direcciones en CODIGO y DATOS al cargar .obj/.hex
│   ├── formato.py               # Desensamblado legible en vivo y etiquetado de regiones de RAM
│   ├── plataforma.py            # Escalado DPI por monitor en Windows y maximizado multiplataforma
│   └── tema.py                  # Paleta de colores oscura y dirección base por defecto (0x1000)
├── programas/                   # Fuentes en ensamblador (.asm): Tarea 9 (fibonacci, busqueda, factorial,
│   │                            # perifericos) y Tarea 17 con FPU IEEE 754 (fpu, raiz, brun)
│   └── compilados/              # Módulos objeto (.obj) y listados hexadecimales (.hex) precompilados
├── documentación/               # Documentación técnica de instrucciones, formatos y arquitectura GUI
├── run_gui.py                   # Punto de entrada directo de la interfaz gráfica
├── emulador.py                  # Aplicación interactiva por consola (menú de 17 opciones)
├── compilar_ejemplos.py         # Script para regenerar programas/compilados/*.obj y *.hex (6 ejemplos)
├── correr_tarea17.py            # Ejecutor rápido por CLI para Raíz de Herón y Constante de Brun (FPU)
├── pruebas_componentes.py       # Pruebas unitarias e integrales de ISA, CPU, Caché, MMIO, .obj y .hex
├── pruebas_tarea9.py            # Pruebas de validación de Fibonacci, Búsqueda binaria y Factorial
├── pruebas_fpu.py               # Verificación IEEE 754 bit a bit de las rutinas de fpu.asm
└── pruebas_tarea17.py           # Verificación numérica de raiz.asm y brun.asm contra Python

spl/                             # Sistema de Procesamiento del Lenguaje en FLEX + C (Fase 3 / Taller 1)
├── preprocesador.l              # Preprocesador (#include anidado con detección de ciclos, guarda de inclusión y #define)
├── ensamblador.l                # Ensamblador de 2 pasadas con formato vigente H/D/C/R/E (sin tabla M)
├── enlazador.l                  # Cargador (flujo principal) y enlazador multi-módulo opcional (.global/.externo) -> .obj y .hex
├── lexico.l                     # Analizador léxico de DJL (11 categorías, tabla de símbolos y tabla de constantes)
├── spl.sh                       # Orquestador del flujo principal: .asm + librerías -> un .obj sin ;G/;X -> .hex -> DJ-64
├── verificar.py                 # Verifica identidad exacta contra core/dj64 y core/gui
├── correr_dj64.py               # Ejecuta .obj o .hex generados por Flex en core/dj64
└── compilar_y_probar.sh         # Compila con flex/gcc y ejecuta los 21 escenarios de prueba
```

---

## 2. Requisitos y Cómo Ejecutarlo

* **Python 3.8 o superior** con `tkinter` incluido (viene por defecto en los instaladores oficiales de Python para Windows y macOS; en Ubuntu/Debian: `sudo apt install python3-tk`).
* **Cero dependencias externas** (`pip install` no es necesario).

Todos los comandos se ejecutan ubicados dentro de la carpeta `core/`:

```bash
cd core
```

### A. Iniciar la Interfaz Gráfica (GUI)
```bash
python run_gui.py
# o de forma equivalente como módulo:
python -m gui
```

### B. Iniciar el Emulador por Consola (CLI tradicional)
```bash
python emulador.py
```

### C. Ejecutar directamente los algoritmos de punto flotante IEEE 754 (Tarea 17)
```bash
python correr_tarea17.py raiz 125 10 12
python correr_tarea17.py brun 10000
```

### D. Recompilar los 6 programas de ejemplo (`.asm` → `.obj` y `.hex`)
```bash
python compilar_ejemplos.py
```

### E. Ejecutar las 4 suites de pruebas automatizadas (Python)
```bash
python pruebas_componentes.py
python pruebas_tarea9.py
python pruebas_tarea17.py
python pruebas_fpu.py
```

### F. Compilar y probar el SPL y el compilador de DJL (Linux / WSL Ubuntu)
Requiere `flex`, `bison` (3.6 o posterior), `gcc` y `python3`.
```bash
cd ../spl
./compilar_y_probar.sh          # compila todo y corre las pruebas de los Talleres 1 y 2
# programa en ensamblador: preprocesar, unir, ensamblar, cargar (LAD 1000) y ejecutar
./spl.sh -e programas/raiz.asm
# programa en DJL (Taller 2): preprocesar, compilar y seguir el mismo camino
./spl.sh -e pruebas/compilador/euclides.djl < pruebas/compilador/euclides.entrada
# opciones del compilador: -d prueba de escritorio, -t tabla de simbolos, -l listado
./compilador -d pruebas/compilador/mcd.djl -o mcd.asm
```
El compilador está en `spl/compilador.y` (Bison), `spl/semantico.c`, `spl/generador.c` y `spl/djl.h`; la gramática E-BNF, en `spl/gramatica/djl.ebnf`; la biblioteca de tiempo de ejecución, en `spl/programas/djl.asm`.

### G. Proyecto: actores distribuidos y móviles (dos DJ-64 en red)
```bash
cd spl
./spl.sh -r -t pruebas/actores/celda_movil.djl   # dos máquinas; -t muestra cada paquete
```
El análisis, el lenguaje, el diseño, los resultados y lo pendiente están en [`PLAN_PROYECTO_ACTORES.md`](./PLAN_PROYECTO_ACTORES.md).

---

## 3. Documentación Detallada Adicional

En la carpeta [`core/documentación/`](./core/documentación/) encontrarás:

1. **[`tabla-instrucciones-dj64.md`](./core/documentación/tabla-instrucciones-dj64.md)**: Especificación bit a bit de los 5 formatos (`F1`–`F5`) y las 41 instrucciones de 64 bits.
2. **[`cambios-formatos-y-gui.md`](./core/documentación/cambios-formatos-y-gui.md)**: Documento técnico detallado que explica:
   * El **nuevo formato de módulo objeto (`.obj`)** con secciones `D`/`C` contiguas y marca `R` en línea (comparado con el formato anterior `H/T/M/E`).
   * El **nuevo formato hexadecimal (`.hex`)** con secciones contiguas y marcadores `D`/`C`.
   * La integración de la **FPU IEEE 754 (`fpu.asm`, `raiz.asm`, `brun.asm`)**.
   * La **arquitectura y controles completos de la GUI** (carga de `.obj`/`.hex`/`.bin`/`.asm`, selector integrado de ejemplos de Tareas 9 y 17, edición de palabra/bit en RAM, modificación de `PC`, simulación de periféricos MMIO y ajustes de escalado DPI), indicando con exactitud qué detalles siguen siendo propios de la consola.
