"""
correr_red.py - Ejecuta la misma imagen (.hex) en DOS emuladores DJ-64
unidos por la red (proyecto de actores) y muestra las dos pantallas.

Uso:
    python3 correr_red.py [--traza] [--guardar prefijo] imagen.hex

Cada linea sale con la maquina que la mostro (M1 | ... / M2 | ...), en el
orden en que se van completando. Con --guardar, la pantalla de cada maquina
se escribe ademas en prefijo.m1.txt y prefijo.m2.txt. Lo que el programa lea
con read en la maquina 1 sale de la entrada estandar; la 2 no tiene teclado.
Los mensajes del emulador salen por la salida de errores.
"""
import argparse
import os
import socket
import subprocess
import sys
import threading

AQUI = os.path.dirname(os.path.abspath(__file__))
CORRER = os.path.join(AQUI, 'correr_dj64.py')


def puerto_libre():
    with socket.socket() as s:
        s.bind(('127.0.0.1', 0))
        return s.getsockname()[1]


def main():
    a = argparse.ArgumentParser(description="Ejecuta una imagen en dos DJ-64 unidos por la red.")
    a.add_argument('imagen')
    a.add_argument('--traza', action='store_true', help="muestra los paquetes de la red")
    a.add_argument('--guardar', metavar='PREFIJO', help="escribe la pantalla de cada maquina en un archivo")
    op = a.parse_args()

    puerto = str(puerto_libre())
    candado = threading.Lock()
    pantallas = {1: [], 2: []}

    def copiar(nodo, tuberia):
        for linea in tuberia:
            pantallas[nodo].append(linea)
            with candado:
                print(f"M{nodo} | {linea.rstrip(chr(10))}", flush=True)

    procesos, hilos = [], []
    for nodo in (1, 2):
        orden = [sys.executable, CORRER, '--nodo', str(nodo), '--puerto', puerto]
        if op.traza:
            orden.append('--traza')
        p = subprocess.Popen(orden + [op.imagen], stdout=subprocess.PIPE, text=True, encoding='utf-8',
                             stdin=None if nodo == 1 else subprocess.DEVNULL)
        procesos.append(p)
        hilos.append(threading.Thread(target=copiar, args=(nodo, p.stdout)))
        hilos[-1].start()
    try:
        codigos = [p.wait() for p in procesos]
    except KeyboardInterrupt:
        for p in procesos:
            p.terminate()
        codigos = [1]
    for h in hilos:
        h.join()
    if op.guardar:
        for nodo, lineas in pantallas.items():
            with open(f"{op.guardar}.m{nodo}.txt", 'w', encoding='utf-8') as f:
                f.writelines(lineas)
    return max(abs(c) for c in codigos)


if __name__ == '__main__':
    sys.exit(main())
