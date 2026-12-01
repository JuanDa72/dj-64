"""Utilidades de presentacion: decodificar instrucciones y clasificar direcciones."""

from dj64.isa import UN_REGISTRO, InstruccionInvalida, decodificar


def formatear_instruccion(palabra):
    """Texto legible de una palabra de 64 bits (mnemonico y operandos)."""
    try:
        mnemonico, operandos = decodificar(palabra)
    except InstruccionInvalida as error:
        return f"INSTRUCCION INVALIDA: {error}"
    argumentos = []
    for nombre in ("R", "R2", "M", "V"):
        if nombre not in operandos:
            continue
        valor = operandos[nombre]
        if nombre in ("R", "R2"):
            argumentos.append(f"R{valor}")
        else:
            argumentos.append(f"0x{valor:08X}")
    if mnemonico in UN_REGISTRO:
        argumentos = argumentos[:1]
    return f"{mnemonico} {', '.join(argumentos)}".strip()


def clasificar_direccion(direccion, *, memoria, codigo, datos, sp, sp_inicial):
    """Etiqueta de seccion de una direccion absoluta para mostrarla en la RAM."""
    if memoria.es_dispositivo(direccion):
        return "MMIO"
    if direccion in codigo:
        return "CODIGO"
    if direccion in datos:
        return "DATOS"
    if sp <= direccion < sp_inicial:
        return "PILA"
    return "RAM"
