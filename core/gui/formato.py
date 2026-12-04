"""Utilidades de presentacion: decodificar instrucciones y clasificar direcciones."""

from dj64.isa import (
    MASCARA_DIR,
    MASCARA_PALABRA,
    UN_REGISTRO,
    InstruccionInvalida,
    a_signed64,
    decodificar,
)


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


def formatear_resumen_parada(estado):
    """Resumen final legible del estado del CPU tras ejecutar Parar."""
    r0 = estado["R"][0] & MASCARA_PALABRA
    sp = estado["R"][7] & MASCARA_PALABRA
    pc = estado["CP"] & MASCARA_DIR
    b = estado["banderas"]
    return (
        "CPU detenida por instruccion Parar.\n"
        f"  Resumen final -> R0: 0x{r0:016X} ({a_signed64(r0)})  |  "
        f"PC: 0x{pc:08X}  |  SP: 0x{sp:016X}  |  "
        f"Banderas: Z={b['Z']} N={b['N']} P={b['P']}  |  "
        f"Ciclos: {estado['pasos']}"
    )
