"""
correr_dj64.py - Ejecuta en el emulador oficial de core/dj64 la imagen de
memoria (.hex) o el modulo objeto (.obj) que produce el enlazador-cargador.

Uso:
    python3 correr_dj64.py imagen.hex
    python3 correr_dj64.py enlazado.obj [LAD_hex]
Teclado (Taller 02, sentencia read de DJL): cuando el programa lee el
teclado y no hay datos, se toma una linea de la entrada estandar (la
terminal, un archivo con < o una tuberia). Al final de la entrada el
teclado entrega 0. Un programa que no lee nunca toca la entrada estandar.
"""
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
# el emulador oficial esta en ../core/dj64; en la carpeta codigo/ de una
# entrega, el paquete dj64 se copia junto a este archivo
CORE = AQUI if os.path.isdir(os.path.join(AQUI, 'dj64')) else os.path.abspath(os.path.join(AQUI, '..', 'core'))
sys.path.insert(0, CORE)

from dj64.cargador import Cargador  # noqa: E402
from dj64.cpu import CPU  # noqa: E402
from dj64.memoria import Memoria  # noqa: E402
from dj64.perifericos import Perifericos  # noqa: E402

MAX_PASOS = 200_000_000


def main():
    if len(sys.argv) not in (2, 3):
        print(__doc__, file=sys.stderr)
        return 2
    ruta = sys.argv[1]
    memoria = Memoria()
    def leer_linea():
        sys.stdout.flush()              # que se vea lo que el programa ya mostro
        return sys.stdin.readline()     # '' al final de la entrada
    Perifericos(memoria, salida=sys.stdout.write, entrada_fn=leer_linea)
    cpu = CPU(memoria)
    cargador = Cargador(memoria, cpu)

    if ruta.lower().endswith('.obj'):
        lad = int(sys.argv[2], 16) if len(sys.argv) == 3 else 0x1000
        info = cargador.cargar_objeto(ruta, lad)
        palabras = info['palabras']
        cp_hex = f"{info['PC']:08X}"
    else:
        with open(ruta, encoding='utf-8') as f:
            m = re.search(r'^;\s*CP\s+([0-9A-Fa-f]+)', f.read(), re.M)
        if not m:
            print(f"{ruta}: falta la linea '; CP ...' con el punto de entrada", file=sys.stderr)
            return 2
        palabras = cargador.cargar_hex(ruta, 0)
        cpu.CP = int(m.group(1), 16)
        cp_hex = m.group(1)

    cpu.correr(MAX_PASOS)
    sys.stdout.flush()

    print(f"[DJ-64] {palabras} palabras cargadas, CP inicial {cp_hex}, "
          f"instrucciones ejecutadas: {cpu.pasos}", file=sys.stderr)
    if cpu.mensaje:
        print(f"[DJ-64] {cpu.mensaje}", file=sys.stderr)
        return 1
    if not cpu.detenida:
        print(f"[DJ-64] no termino en {MAX_PASOS} pasos", file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
