"""Lectura de las secciones (codigo / datos) de archivos .obj y .hex.

El Cargador del nucleo (dj64.cargador) ya monta el programa en la RAM; estas
funciones solo recorren el archivo para saber que direcciones son codigo y
cuales son datos, de modo que la GUI pueda colorearlas y etiquetarlas.
"""

from dj64.cargador import ErrorDeCarga
from dj64.isa import MASCARA_DIR


def leer_cp_hex(ruta):
    """Punto de entrada declarado en un .hex del SPL (linea '; CP xxxxxxxx').

    El enlazador-cargador del SPL escribe el CP como comentario con la direccion
    absoluta de inicio. Devuelve el entero, o None si el archivo no la trae
    (p. ej. un .hex suelto sin cabecera)."""
    import re
    with open(ruta, "r", encoding="utf-8") as archivo:
        m = re.search(r'^;\s*CP\s+([0-9A-Fa-f]+)', archivo.read(), re.M)
    return int(m.group(1), 16) if m else None


def leer_secciones_objeto(ruta, lad):
    """Direcciones absolutas de codigo y datos de un .obj cargado en `lad`."""
    codigo, datos = set(), set()
    seccion = None
    with open(ruta, "r", encoding="utf-8") as archivo:
        for numero, linea in enumerate(archivo, 1):
            partes = linea.split(";", 1)[0].split()
            if not partes:
                continue
            tipo = partes[0].upper()
            if tipo in ("D", "C"):
                seccion = tipo
                continue
            if tipo in ("H", "E"):
                continue
            if tipo == "R":
                if len(partes) != 3:
                    raise ErrorDeCarga(f"linea {numero}: registro R invalido")
                relativo = int(partes[1], 16)
            else:
                if len(partes) != 2:
                    raise ErrorDeCarga(f"linea {numero}: palabra de objeto invalida")
                relativo = int(partes[0], 16)
            destino = (lad + relativo) & MASCARA_DIR
            if seccion == "D":
                datos.add(destino)
            elif seccion == "C":
                codigo.add(destino)
    return codigo, datos


def leer_secciones_hex(ruta):
    """Direcciones de codigo y datos de un .hex y si usa lineas direccionadas."""
    codigo, datos = set(), set()
    seccion = None
    siguiente = 0
    direccionado = None
    vistos = 0
    with open(ruta, "r", encoding="utf-8") as archivo:
        for numero, linea in enumerate(archivo, 1):
            linea = linea.split(";", 1)[0].split("#", 1)[0].strip()
            if not linea:
                continue
            partes = linea.split()
            if len(partes) == 1 and partes[0].upper() in ("D", "C"):
                seccion = partes[0].upper()
                continue
            if len(partes) >= 2:
                tiene_direccion = True
                direccion = int(partes[0], 16)
                int(partes[1], 16)
            elif len(partes) == 1:
                tiene_direccion = False
                direccion = siguiente
                int(partes[0], 16)
            else:
                raise ErrorDeCarga(f"linea {numero}: registro hexadecimal vacio")
            if direccionado is not None and direccionado != tiene_direccion:
                raise ErrorDeCarga("el .hex no puede mezclar lineas secuenciales y direccionadas")
            direccionado = tiene_direccion
            direccion &= MASCARA_DIR
            if seccion == "D":
                datos.add(direccion)
            else:
                codigo.add(direccion)
            siguiente = (direccion + 1) & MASCARA_DIR
            vistos += 1
    if not vistos:
        raise ErrorDeCarga("el archivo .hex no contiene palabras")
    return codigo, datos, bool(direccionado)
