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

Red (proyecto de actores): la misma imagen se ejecuta en dos maquinas
    python3 correr_dj64.py --nodo 1 [--host H] [--puerto P] imagen.hex
    python3 correr_dj64.py --nodo 2 [--host H] [--puerto P] imagen.hex
La maquina 1 escucha en H:P y la 2 se conecta (por omision 127.0.0.1:6464,
en este computador). Con --traza se muestra cada paquete que pasa por la red.
correr_red.py lanza las dos a la vez.
"""
import argparse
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
from dj64.red import PUERTO, ConexionTCP, ErrorDeRed  # noqa: E402

MAX_PASOS = 200_000_000


def opciones():
    a = argparse.ArgumentParser(description="Ejecuta una imagen .hex u .obj en el emulador del DJ-64.")
    a.add_argument('ruta', help="imagen .hex o modulo .obj")
    a.add_argument('lad', nargs='?', default='1000', help="direccion de carga de un .obj, en hexadecimal")
    a.add_argument('--nodo', type=int, choices=(1, 2), help="numero de esta maquina en la red")
    a.add_argument('--host', default='127.0.0.1', help="direccion donde escucha la maquina 1")
    a.add_argument('--puerto', type=int, default=PUERTO)
    a.add_argument('--traza', action='store_true', help="muestra los paquetes de la red")
    return a.parse_args()


def main():
    op = opciones()
    ruta = op.ruta
    marca = f"[DJ-64 M{op.nodo}]" if op.nodo else "[DJ-64]"

    def informar(texto):
        print(f"{marca} {texto}", file=sys.stderr, flush=True)

    memoria = Memoria()
    def leer_linea():
        sys.stdout.flush()              # que se vea lo que el programa ya mostro
        return sys.stdin.readline()     # '' al final de la entrada
    def mostrar(texto):
        sys.stdout.write(texto)
        if op.nodo and texto == '\n':   # dos maquinas: cada linea se ve al terminarla
            sys.stdout.flush()
    perifericos = Perifericos(memoria, salida=mostrar, entrada_fn=leer_linea)
    cpu = CPU(memoria)
    cargador = Cargador(memoria, cpu)

    if ruta.lower().endswith('.obj'):
        info = cargador.cargar_objeto(ruta, int(op.lad, 16))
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

    conexion = None
    error = None
    if op.nodo:
        try:
            conexion = ConexionTCP(op.nodo, op.host, op.puerto)
        except OSError as e:
            informar(f"no se pudo abrir {op.host}:{op.puerto}: {e}")
            return 2
        perifericos.red.unir(conexion, informar if op.traza else None)
    try:
        cpu.correr(MAX_PASOS)
    except ErrorDeRed as e:
        error = f"ERROR DE RED: {e}"
    finally:
        if conexion is not None:
            conexion.cerrar()
    sys.stdout.flush()

    informar(f"{palabras} palabras cargadas, CP inicial {cp_hex}, instrucciones ejecutadas: {cpu.pasos}")
    if conexion is not None:
        envio = perifericos.red.monitores[0]
        detalle = ", ".join(f"{n} {tipo}" for tipo, n in envio.paquetes.items() if n)
        informar(f"red: {envio.palabras} palabras enviadas ({detalle or 'ningun paquete'})")
    if error or cpu.mensaje:
        informar(error or cpu.mensaje)
        return 1
    if not cpu.detenida:
        informar(f"no termino en {MAX_PASOS} pasos")
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
