"""
red.py - Conexion de red entre dos maquinas DJ-64 (proyecto de actores).

El adaptador de red (perifericos.py) trabaja con palabras de 64 bits: el
programa las escribe en RED_ENVIAR y las lee en RED_RECIBIR. Este modulo las
lleva a otra instancia del emulador por un socket TCP de la biblioteca
estandar, 8 bytes por palabra (el mas significativo primero). TCP garantiza
que llegan todas y en orden.

    Maquina 1 (nodo 1): escucha en host:puerto
    Maquina 2 (nodo 2): se conecta a ese host:puerto

Nada bloquea: la conexion, los envios y las llegadas avanzan cada vez que el
programa consulta la red, asi que la interfaz grafica no se congela y el
orden en que se abren las dos maquinas no importa (lo enviado antes de
conectarse queda en cola). El socket solo se usa entre maquinas propias: no
hay cifrado ni autenticacion, y por omision solo acepta este computador.
"""

import select
import socket
import sys
import time

PUERTO = 6464
BYTES_POR_PALABRA = 8

# tipos de paquete de la libreria de actores (spl/programas/actores.asm):
# cada paquete es  tipo, n, n palabras. Aqui solo se usan para mostrarlos.
PAQUETES = {1: 'MENSAJE', 2: 'CREAR', 3: 'MIGRAR', 4: 'FICHA', 5: 'FIN', 6: 'HOLA'}


class ErrorDeRed(Exception):
    """La otra maquina no aparecio o se desconecto."""


class ConexionTCP:
    def __init__(self, nodo, host='127.0.0.1', puerto=PUERTO, paciencia=30.0):
        if nodo not in (1, 2):
            raise ValueError("el nodo debe ser 1 o 2")
        self.nodo, self.host, self.puerto = nodo, host, puerto
        self.paciencia = paciencia          # segundos que se espera a la otra maquina
        self.conectada = False
        self.terminada = False              # la otra maquina cerro la conexion
        self._tx = bytearray()
        self._rx = bytearray()              # bytes de una palabra incompleta
        self._socket = None
        self._escucha = None
        self._inicio = time.monotonic()
        self._proximo_intento = 0.0
        if nodo == 1:
            self._escucha = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            try:
                if not sys.platform.startswith('win'):
                    self._escucha.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
                self._escucha.bind((host, puerto))
                self._escucha.listen(1)
            except OSError:
                self._escucha.close()
                raise
            self._escucha.setblocking(False)
            self.puerto = self._escucha.getsockname()[1]    # el real, si se pidio el 0

    # ---------------- conexion ----------------
    def _adoptar(self, s):
        s.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
        s.setblocking(False)
        self._socket = s
        self.conectada = True

    def _conectar(self, descanso):
        if self._escucha is not None:
            if descanso:
                select.select([self._escucha], [], [], descanso)
            try:
                s, _ = self._escucha.accept()
            except (BlockingIOError, InterruptedError):
                return self._revisar_paciencia()
            self._escucha.close()           # son dos maquinas: no se acepta otra
            self._escucha = None
            self._adoptar(s)
            return None
        ahora = time.monotonic()
        if ahora < self._proximo_intento:
            if descanso:
                time.sleep(descanso)
            return self._revisar_paciencia()
        self._proximo_intento = ahora + 0.05
        try:
            self._adoptar(socket.create_connection((self.host, self.puerto), timeout=0.3))
        except OSError:
            return self._revisar_paciencia()
        return None

    def _revisar_paciencia(self):
        if time.monotonic() - self._inicio > self.paciencia:
            raise ErrorDeRed(f"la maquina {3 - self.nodo} no se conecto en {self.paciencia:g} s "
                             f"({self.host}:{self.puerto})")

    # ---------------- datos ----------------
    def enviar(self, palabra):
        self._tx += palabra.to_bytes(BYTES_POR_PALABRA, 'big')
        if self.conectada and len(self._tx) >= 8192:
            self._transmitir()              # solo envia: lo recibido se lee en sincronizar

    def _transmitir(self):
        while self._tx:
            try:
                n = self._socket.send(self._tx)
            except (BlockingIOError, InterruptedError):
                return
            except OSError:                 # la otra maquina ya no esta
                self.terminada = True
                self._tx.clear()
                return
            del self._tx[:n]

    def sincronizar(self, descanso=0.0):
        """Avanza la conexion y devuelve la lista de palabras que llegaron. Si
        descanso > 0 y no hay nada, espera a lo mas ese tiempo (segundos)."""
        if not self.conectada:
            self._conectar(descanso)
            if not self.conectada:
                return []
        self._transmitir()
        if self.terminada and not self._rx:
            return []
        if descanso:
            select.select([self._socket], [], [], descanso)
        try:
            while True:
                trozo = self._socket.recv(65536)
                if not trozo:
                    self.terminada = True
                    break
                self._rx += trozo
        except (BlockingIOError, InterruptedError):
            pass
        except OSError:
            self.terminada = True
        n = len(self._rx) // BYTES_POR_PALABRA * BYTES_POR_PALABRA
        palabras = [int.from_bytes(self._rx[i:i + BYTES_POR_PALABRA], 'big')
                    for i in range(0, n, BYTES_POR_PALABRA)]
        del self._rx[:n]
        return palabras

    def cerrar(self, espera=2.0):
        """Entrega lo que falte por enviar y cierra. espera: segundos que se da
        a la otra maquina para cerrar tambien."""
        if self._escucha is not None:
            self._escucha.close()
            self._escucha = None
        if self._socket is None:
            return
        try:
            self._socket.settimeout(espera)
            if self._tx and not self.terminada:
                self._socket.sendall(self._tx)
            self._socket.shutdown(socket.SHUT_WR)
            # se lee hasta que la otra cierre: cerrar con datos sin leer haria
            # que TCP descartara lo ultimo que se envio (el paquete FIN)
            limite = time.monotonic() + espera
            while time.monotonic() < limite and self._socket.recv(65536):
                pass
        except OSError:
            pass
        self._socket.close()
        self._socket = None
        self._tx.clear()
        self.conectada = False
        self.terminada = True


class Monitor:
    """Reconoce los paquetes de la libreria de actores en un flujo de palabras
    (un monitor por sentido): los cuenta y, si se pide, los describe. No
    interviene en la ejecucion: la maquina solo ve palabras."""

    def __init__(self, sentido, avisar=None):
        self.sentido = sentido              # 'envia' o 'recibe'
        self.avisar = avisar
        self.paquetes = dict.fromkeys(PAQUETES.values(), 0)
        self.palabras = 0
        self._parcial = []

    def ver(self, palabra):
        self.palabras += 1
        p = self._parcial
        p.append(palabra)
        if len(p) < 2 or len(p) < 2 + p[1]:
            return
        tipo, cuerpo = PAQUETES.get(p[0], f'tipo {p[0]}'), p[2:]
        self._parcial = []
        self.paquetes[tipo] = self.paquetes.get(tipo, 0) + 1
        if self.avisar is not None:
            self.avisar(f"{self.sentido} {tipo}{self._detalle(tipo, cuerpo)}")

    @staticmethod
    def _detalle(tipo, c):
        def n(v):
            return v - (1 << 64) if v >> 63 else v
        if tipo == 'MENSAJE' and len(c) >= 3:
            return f" a {c[0]}, operacion {c[1]}, argumentos {[n(v) for v in c[3:]]}"
        if tipo == 'CREAR' and len(c) >= 2:
            return f" {c[0]} de clase {c[1]}, argumentos {[n(v) for v in c[2:]]}"
        if tipo == 'MIGRAR' and len(c) >= 3:
            return f" {c[0]} de clase {c[1]}, estado {[n(v) for v in c[3:]]}"
        if tipo == 'FICHA' and len(c) == 2:
            return f" saldo {n(c[0])}, {'negra' if c[1] else 'blanca'}"
        return ""
