"""
cargador.py - Submodulo "Cargador" del Enlazador-Cargador del DJ-64.

Implementa el pseudocodigo entregado en la Tarea 9:

    LAD = Direccion de Memoria Inicial
    Leer una vez cada linea del modulo objeto.
    Las palabras marcadas con R reciben LAD en sus 32 bits inferiores.
    Actualizar_PC(LAD + Registro_E.Punto_Entrada)

Registros del modulo objeto (texto plano, uno por linea):
    H nombre num_codigo num_datos   encabezado con cantidad de palabras por seccion
    D                               inicio de la seccion de datos
    [R] dir palabra                 palabra de datos, relativa y hexadecimal
    C                               inicio de la seccion de codigo
    [R] dir palabra                 instruccion, relativa y hexadecimal
    E entrada                      punto de entrada relativo (hex)

El "Contador Bytes" del diseño (tamaño del programa, que se decrementa con cada
carga) es aqui `contador_palabras`, porque la memoria se direcciona por palabras.
La suma de LAD se hace sobre el campo de direccion (32 bits menos significativos)
de la palabra, que es donde estan las direcciones en los formatos F2 y F4.

Ademas se admiten dos formas simples de cargar codigo ya en binario:
    cargar_bin  archivo con palabras de 64 bits (8 bytes cada una, big-endian)
    cargar_hex  archivo de texto: 'DIRECCION PALABRA' o solo 'PALABRA' por linea
"""

from .isa import MASCARA_PALABRA, MASCARA_DIR


class ErrorDeCarga(ValueError):
    pass


class Cargador:
    def __init__(self, memoria, cpu=None):
        self.memoria = memoria
        self.cpu = cpu               # si se da, el cargador actualiza su CP al terminar
        self.LAD = 0                 # Direccion Base de Carga
        self.PC = 0                  # PC con el que quedo el programa cargado
        self.contador_palabras = 0   # "Contador Bytes" del diseño

    # ---------------- modulo objeto reubicable ----------------
    def cargar_objeto(self, ruta, direccion_inicial):
        with open(ruta, 'r', encoding='utf-8') as f:
            return self.cargar_objeto_texto(f.read(), direccion_inicial)

    def cargar_objeto_texto(self, texto, direccion_inicial):
        self.LAD = direccion_inicial & MASCARA_DIR
        self.contador_palabras = 0
        nombre, tamano_codigo, tamano_datos, entrada = None, None, None, None
        seccion = None
        palabras_codigo = palabras_datos = 0
        for n, linea in enumerate(texto.splitlines(), 1):
            linea = linea.split(';')[0].strip()
            if not linea:
                continue
            partes = linea.split()
            tipo = partes[0].upper()
            try:
                if tipo == 'H':
                    if len(partes) != 4:
                        raise ErrorDeCarga("el encabezado H requiere nombre, codigo y datos")
                    nombre = partes[1]
                    tamano_codigo, tamano_datos = int(partes[2]), int(partes[3])
                    if tamano_codigo < 0 or tamano_datos < 0:
                        raise ErrorDeCarga("los tamaños de las secciones no pueden ser negativos")
                    self.contador_palabras = tamano_codigo + tamano_datos
                elif tipo in ('D', 'C'):
                    if len(partes) != 1:
                        raise ErrorDeCarga(f"la seccion {tipo} no admite argumentos")
                    if tamano_codigo is None:
                        raise ErrorDeCarga(f"seccion {tipo} antes del encabezado H")
                    seccion = tipo
                elif tipo == 'E':
                    if len(partes) != 2:
                        raise ErrorDeCarga("el registro E requiere una direccion")
                    entrada = int(partes[1], 16)
                    break
                elif tipo == 'R' or seccion in ('D', 'C'):
                    if tamano_codigo is None:
                        raise ErrorDeCarga("palabra antes del encabezado H")
                    reubicable = tipo == 'R'
                    indice = 1 if reubicable else 0
                    if len(partes) != indice + 2:
                        raise ErrorDeCarga("palabra de seccion invalida")
                    direccion = int(partes[indice], 16)
                    palabra = int(partes[indice + 1], 16) & MASCARA_PALABRA
                    if reubicable:
                        palabra = ((palabra & ~MASCARA_DIR)
                                   | ((palabra + self.LAD) & MASCARA_DIR))
                    destino = (self.LAD + direccion) & MASCARA_DIR
                    self.memoria.escribir_ram(destino, palabra)
                    if seccion == 'C':
                        palabras_codigo += 1
                    else:
                        palabras_datos += 1
                    self.contador_palabras -= 1
                else:
                    raise ErrorDeCarga(f"tipo de registro desconocido '{partes[0]}'")
            except (IndexError, ValueError) as e:
                raise ErrorDeCarga(f"linea {n} del modulo objeto: {e}") from e
        if tamano_codigo is None:
            raise ErrorDeCarga("el modulo no contiene un encabezado H")
        if entrada is None:
            raise ErrorDeCarga("el modulo no termina con un registro E (fin de programa)")
        if palabras_codigo != tamano_codigo or palabras_datos != tamano_datos:
            raise ErrorDeCarga(
                f"el encabezado declara {tamano_codigo} palabras de codigo y {tamano_datos} "
                f"de datos, pero el modulo trae {palabras_codigo} y {palabras_datos}")
        self.PC = (self.LAD + entrada) & MASCARA_DIR
        if self.cpu is not None:
            self.cpu.CP = self.PC
        return {
            'nombre': nombre,
            'palabras': tamano_codigo + tamano_datos,
            'LAD': self.LAD,
            'PC': self.PC,
        }

    # ---------------- archivos con codigo ya en binario ----------------
    def cargar_bin(self, ruta, direccion_base):
        with open(ruta, 'rb') as f:
            datos = f.read()
        if len(datos) % 8:
            raise ErrorDeCarga("el .bin no contiene un numero entero de palabras de 64 bits")
        palabras = [int.from_bytes(datos[i:i + 8], 'big') for i in range(0, len(datos), 8)]
        self.memoria.cargar_palabras(direccion_base, palabras)
        return len(palabras)

    def cargar_hex(self, ruta, direccion_base=0):
        """Carga palabras hexadecimales con direcciones o secuenciales.

        Se aceptan los marcadores de seccion D y C; las direcciones se suman a
        `direccion_base`.
        """
        siguiente = direccion_base
        cargadas = 0
        with open(ruta, 'r', encoding='utf-8') as f:
            for n, linea in enumerate(f, 1):
                linea = linea.split(';')[0].split('#')[0].strip()
                if not linea:
                    continue
                partes = linea.split()
                if len(partes) == 1 and partes[0].upper() in ('D', 'C'):
                    continue
                try:
                    if len(partes) >= 2:
                        destino = direccion_base + int(partes[0], 16)
                        palabra = int(partes[1], 16)
                    else:
                        destino, palabra = siguiente, int(partes[0], 16)
                except ValueError as e:
                    raise ErrorDeCarga(f"linea {n} del .hex: {e}") from e
                self.memoria.escribir_ram(destino, palabra & MASCARA_PALABRA)
                siguiente = destino + 1
                cargadas += 1
        return cargadas

    # ---------------- escritura manual ----------------
    def escribir_directo(self, direccion, valor):
        """Pone una palabra a mano en la RAM (sin pasar por ningun archivo)."""
        self.memoria.escribir_ram(direccion, valor)
