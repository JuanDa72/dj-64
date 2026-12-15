"""
correr_tarea17.py - Corre en el emulador del DJ-64 los programas de la Tarea 17
y muestra lo que salen en la pantalla de la maquina.

    python3 correr_tarea17.py raiz [x] [y0] [decimales]   (por omision: 125 10 12, el ejemplo del libro)
    python3 correr_tarea17.py brun [N]                      (por omision: 100000)

Con y0 = 0 el programa elige la aproximacion inicial.
"""
import os
import struct
import sys
import time

# Esta herramienta vive en herramientas/; el emulador (dj64) sigue en core/ y
# los ejemplos del core viven en ejemplos/core/<nombre>/ (Fase 2).
AQUI = os.path.dirname(os.path.abspath(__file__))
CORE = os.path.abspath(os.path.join(AQUI, '..', 'core'))
sys.path.insert(0, CORE)
EJEMPLOS_CORE = os.path.abspath(os.path.join(AQUI, '..', 'ejemplos', 'core'))

from dj64.cpu import CPU  # noqa: E402
from dj64.ensamblador import Ensamblador  # noqa: E402
from dj64.memoria import Memoria  # noqa: E402
from dj64.perifericos import Perifericos  # noqa: E402


def bits(x):
    return struct.unpack('>Q', struct.pack('>d', x))[0]


def doble(b):
    return struct.unpack('>d', struct.pack('>Q', b))[0]


def _preparar(programa, mostrar):
    asm = Ensamblador()
    asm.leer_archivo(os.path.join(EJEMPLOS_CORE, programa, f'{programa}.asm'))
    res = asm.ensamblar(0x1000, 0x2000)
    memoria = Memoria()
    per = Perifericos(memoria, salida=(sys.stdout.write if mostrar else (lambda s: None)))
    memoria.cargar_palabras(0x1000, res.palabras_codigo)
    memoria.cargar_palabras(0x2000, res.palabras_datos)
    cpu = CPU(memoria)
    cpu.CP = 0x1000
    return memoria, cpu, per, res.simbolos


def _correr(cpu):
    inicio = time.time()
    cpu.correr(10 ** 10)
    if cpu.mensaje:
        raise RuntimeError(cpu.mensaje)
    return time.time() - inicio


def correr_raiz(x, y0=10.0, decimales=12, mostrar=False):
    memoria, cpu, per, s = _preparar('raiz', mostrar)
    memoria.escribir_ram(s['x'], bits(x))
    memoria.escribir_ram(s['y0'], bits(y0))
    memoria.escribir_ram(s['decimales'], decimales)
    segundos = _correr(cpu)
    return {'resultado': doble(memoria.leer_ram(s['resultado'])),
            'iteraciones': memoria.leer_ram(s['iteraciones']),
            'pantalla': per.pantalla.contenido, 'instrucciones': cpu.pasos, 'segundos': segundos}


def correr_brun(n, mostrar=False):
    memoria, cpu, per, s = _preparar('brun', mostrar)
    memoria.escribir_ram(s['N'], n)
    segundos = _correr(cpu)
    return {'pares': memoria.leer_ram(s['pares']), 'suma': doble(memoria.leer_ram(s['suma'])),
            'estimacion': doble(memoria.leer_ram(s['estimacion'])),
            'pantalla': per.pantalla.contenido, 'instrucciones': cpu.pasos, 'segundos': segundos}


if __name__ == '__main__':
    orden = sys.argv[1] if len(sys.argv) > 1 else ''
    args = sys.argv[2:]
    if orden == 'raiz':
        x = float(args[0]) if len(args) > 0 else 125.0
        y0 = float(args[1]) if len(args) > 1 else 10.0
        dec = int(args[2]) if len(args) > 2 else 12
        r = correr_raiz(x, y0, dec, mostrar=True)
    elif orden == 'brun':
        n = int(float(args[0])) if args else 100000
        if n < 5:
            sys.exit("N debe ser al menos 5")
        r = correr_brun(n, mostrar=True)
    else:
        sys.exit(__doc__)
    print(f"\n[{r['instrucciones']:,} instrucciones del DJ-64 en {r['segundos']:.1f} s]")
