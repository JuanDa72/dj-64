"""Pruebas de la red entre dos maquinas DJ-64 (dj64/red.py y los registros
RED_* de perifericos.py). Uso: python pruebas_red.py"""

import os
import random
import sys
import time

# Esta prueba vive en pruebas/red/; el emulador (dj64) sigue en core/.
CORE = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'core'))
sys.path.insert(0, CORE)

from dj64 import perifericos as P  # noqa: E402
from dj64.memoria import Memoria  # noqa: E402
from dj64.red import ConexionTCP, ErrorDeRed, Monitor  # noqa: E402

fallos = 0


def comprobar(condicion, texto):
    global fallos
    print(f"  [{'OK' if condicion else 'FALLA'}] {texto}")
    fallos += not condicion


def maquina(conexion=None):
    memoria = Memoria()
    per = P.Perifericos(memoria, salida=lambda s: None)
    per.red.unir(conexion)
    return memoria, per.red


def recibir(memoria, n, limite=5.0):
    fin, palabras = time.monotonic() + limite, []
    while len(palabras) < n and time.monotonic() < fin:
        if memoria.leer_palabra(P.RED_ESPERA):
            palabras.append(memoria.leer_palabra(P.RED_RECIBIR))
    return palabras


def prueba_sin_red():
    print("\n=== Maquina sin red ===")
    m, red = maquina()
    comprobar([m.leer_palabra(d) for d in (P.RED_NODO, P.RED_ESTADO, P.RED_ESPERA, P.RED_RECIBIR)] == [0] * 4,
              "RED_NODO, RED_ESTADO, RED_ESPERA y RED_RECIBIR valen 0")
    red.inyectar([7])
    comprobar((m.leer_palabra(P.RED_ESPERA), m.leer_palabra(P.RED_RECIBIR)) == (1, 7),
              "lo inyectado se lee igual que antes")


def prueba_dos_maquinas():
    print("\n=== Dos maquinas unidas por TCP ===")
    c1 = ConexionTCP(1, puerto=0)
    m1, _ = maquina(c1)
    m1.escribir_palabra(P.RED_ENVIAR, 11)              # antes de que exista la maquina 2
    c2 = ConexionTCP(2, puerto=c1.puerto)
    m2, _ = maquina(c2)
    comprobar((m1.leer_palabra(P.RED_NODO), m2.leer_palabra(P.RED_NODO)) == (1, 2), "cada maquina sabe su numero")
    for _ in range(50):
        m2.leer_palabra(P.RED_ESPERA)
        m1.leer_palabra(P.RED_ESPERA)
    comprobar(recibir(m2, 1) == [11], "lo enviado antes de conectarse llega")

    azar = random.Random(64)
    ida = [azar.getrandbits(64) for _ in range(20000)] + [0, 2**64 - 1, 2**63]
    vuelta = [azar.getrandbits(64) for _ in range(20000)]
    for a, b in zip(ida, vuelta + [0, 0, 0]):
        m1.escribir_palabra(P.RED_ENVIAR, a)
        m2.escribir_palabra(P.RED_ENVIAR, b)
    llegan2, llegan1, fin = [], [], time.monotonic() + 10
    while (len(llegan2) < len(ida) or len(llegan1) < len(ida)) and time.monotonic() < fin:
        for m, l in ((m1, llegan1), (m2, llegan2)):
            for _ in range(m.leer_palabra(P.RED_ESTADO)):
                l.append(m.leer_palabra(P.RED_RECIBIR))
    comprobar(llegan2 == ida, f"{len(ida)} palabras al azar de la 1 a la 2: todas y en orden")
    comprobar(llegan1 == vuelta + [0, 0, 0], "lo mismo de la 2 a la 1, a la vez")

    for v in range(100):
        m1.escribir_palabra(P.RED_ENVIAR, v)
    m2.escribir_palabra(P.RED_ENVIAR, 99)              # la 1 cierra sin leer esta
    m2.leer_palabra(P.RED_ESTADO)
    c2_antes = c2.conectada
    import threading
    hilo = threading.Thread(target=c1.cerrar)
    hilo.start()
    comprobar(c2_antes and recibir(m2, 100) == list(range(100)), "al cerrar, lo pendiente se entrega")
    try:
        for _ in range(100):
            m2.leer_palabra(P.RED_ESPERA)
        comprobar(False, "la desconexion se informa")
    except ErrorDeRed as e:
        comprobar(True, f"la desconexion se informa: {e}")
    c2.cerrar()
    hilo.join()


def prueba_sin_companera():
    print("\n=== La otra maquina no aparece ===")
    for nodo in (1, 2):
        c = ConexionTCP(nodo, puerto=0 if nodo == 1 else 1, paciencia=0.3)
        m, _ = maquina(c)
        try:
            for _ in range(1000):
                m.leer_palabra(P.RED_ESPERA)
            comprobar(False, f"maquina {nodo}: se agota la espera")
        except ErrorDeRed as e:
            comprobar(True, f"maquina {nodo}: {e}")
        c.cerrar()


def prueba_monitor():
    print("\n=== Monitor de paquetes ===")
    vistos = []
    monitor = Monitor('envia', vistos.append)
    for p in (1, 4, 1000001, 0, 1, 2**64 - 5, 4, 2, 2**64 - 1, 1, 5, 1, 0):
        monitor.ver(p)
    comprobar(vistos == ["envia MENSAJE a 1000001, operacion 0, argumentos [-5]",
                         "envia FICHA saldo -1, negra", "envia FIN"], f"{vistos}")
    comprobar(monitor.palabras == 13 and monitor.paquetes['MENSAJE'] == 1, "cuenta palabras y paquetes")


if __name__ == '__main__':
    prueba_sin_red()
    prueba_dos_maquinas()
    prueba_sin_companera()
    prueba_monitor()
    print(f"\nPruebas que fallaron: {fallos}")
    sys.exit(1 if fallos else 0)
