"""
emulador.py - Aplicacion de linea de comandos del emulador del DJ-64.

Cumple lo pedido en la Tarea 10:
  * Permite escribir directamente en la RAM, en cualquier posicion, una
    palabra completa (opcion 6) o un solo bit (opcion 7).
  * Permite cargar codigo binario y datos desde archivos con el submodulo
    Cargador (opciones 3, 4 y 5), o ensamblar un .asm y dejarlo en memoria
    (opcion 1).
  * Con el programa en memoria, se puede correr paso a paso (opcion 11) o
    completo hasta la instruccion Parar (opcion 12).
  * Opcion 13: carga y corre los tres algoritmos de la Tarea 9.

Ejecutar con:  python3 emulador.py
"""
import os

from dj64 import perifericos as P
from dj64.cargador import Cargador, ErrorDeCarga
from dj64.cpu import CPU
from dj64.ensamblador import Ensamblador, ErrorDeEnsamblado
from dj64.isa import decodificar, hexpalabra, a_signed64, InstruccionInvalida
from dj64.memoria import Memoria

AQUI = os.path.dirname(os.path.abspath(__file__))
# Los ejemplos del core viven en ejemplos/core/<nombre>/ (Fase 2).
EJEMPLOS_CORE = os.path.abspath(os.path.join(AQUI, '..', 'ejemplos', 'core'))
BASE_CODIGO, BASE_DATOS = 0x1000, 0x2000

# nombre: (archivo, etiqueta de entrada, etiqueta del resultado, descripcion de la entrada)
EJEMPLOS = {
    '1': ('fibonacci', 'n', 'resultado', "n (que termino de Fibonacci calcular)"),
    '2': ('busqueda', 'clave', 'resultado', "clave a buscar en 2,4,7,10,15,19,23,28,33,40"),
    '3': ('factorial', 'n', 'resultado', "n (se calcula n!)"),
}


def entrada_teclado():
    """Se llama cuando el programa lee del teclado y no hay datos."""
    texto = input("    [Teclado] escriba numeros separados por espacios (o un texto) y Enter: ").strip()
    try:
        return [int(t, 0) for t in texto.split()]
    except ValueError:
        return [ord(c) for c in texto] + [10]


class Sesion:
    def __init__(self):
        self.memoria = Memoria()
        self.perifericos = P.Perifericos(self.memoria, entrada_fn=entrada_teclado)
        self.cpu = CPU(self.memoria)
        self.cargador = Cargador(self.memoria, self.cpu)
        self.simbolos = {}


def pedir_entero(mensaje, por_defecto=None):
    while True:
        texto = input(mensaje).strip()
        if texto == '' and por_defecto is not None:
            return por_defecto
        try:
            return int(texto, 0)
        except ValueError:
            print("  -> valor invalido: escriba un entero (decimal o 0x... en hexadecimal)")


def ruta_programa(texto):
    """Acepta una ruta completa o solo el nombre de un ejemplo del core.
    Los ejemplos viven en ejemplos/core/<nombre>/<nombre>.<ext> (Fase 2)."""
    if os.path.exists(texto):
        return texto
    base = os.path.splitext(os.path.basename(texto))[0]
    candidata = os.path.join(EJEMPLOS_CORE, base, texto)
    return candidata if os.path.exists(candidata) else texto


# ------------------------------------------------------------------ visualizacion
def describir(palabra):
    try:
        mn, ops = decodificar(palabra)
    except InstruccionInvalida:
        return ""
    partes = []
    for nombre in ('R', 'R2', 'M', 'V'):
        if nombre in ops:
            v = ops[nombre]
            partes.append(f"R{v}" if nombre in ('R', 'R2') else (f"0x{v:X}" if nombre == 'M' else str(v)))
    if mn in ('Push', 'Pop', 'Neg', 'Not') and len(partes) > 1:
        partes = partes[:1]
    return f"{mn} {', '.join(partes)}".strip()


def mostrar_estado(s):
    e = s.cpu.estado()
    print(f"\n  CP = 0x{e['CP']:08X}   IC = {hexpalabra(e['IC'])}   pasos = {e['pasos']}"
          f"   {'[DETENIDA]' if e['detenida'] else ''}")
    if e['mensaje']:
        print(f"  {e['mensaje']}")
    b = e['banderas']
    print(f"  Banderas:  Z={b['Z']}  N={b['N']}  P={b['P']}")
    for i in range(0, 8, 4):
        print("  " + "   ".join(f"R{j}={hexpalabra(e['R'][j])} ({a_signed64(e['R'][j])})" for j in range(i, i + 4)))


def mostrar_siguiente(s):
    if s.cpu.detenida:
        return
    palabra = s.memoria.leer_ram(s.cpu.CP)
    texto = describir(palabra)
    print(f"  Siguiente en 0x{s.cpu.CP:08X}: {hexpalabra(palabra)}  {('->  ' + texto) if texto else '(no es una instruccion)'}")


# ------------------------------------------------------------------ opciones
def op_ensamblar_y_cargar(s):
    ruta = ruta_programa(input("Archivo .asm: ").strip())
    base_c = pedir_entero(f"Direccion base del codigo (Enter = 0x{BASE_CODIGO:X}): ", BASE_CODIGO)
    base_d = pedir_entero(f"Direccion base de los datos (Enter = 0x{BASE_DATOS:X}): ", BASE_DATOS)
    asm = Ensamblador()
    asm.leer_archivo(ruta)
    res = asm.ensamblar(base_c, base_d)
    s.memoria.cargar_palabras(base_c, res.palabras_codigo)
    s.memoria.cargar_palabras(base_d, res.palabras_datos)
    s.simbolos = dict(res.simbolos)
    s.cpu.CP = base_c
    print(f"  {len(res.palabras_codigo)} palabras de codigo en 0x{base_c:X} y "
          f"{len(res.palabras_datos)} de datos en 0x{base_d:X}; CP = 0x{base_c:X}")
    print("  Etiquetas: " + ", ".join(f"{k}=0x{v:X}" for k, v in res.simbolos.items()))


def op_generar_objeto(s):
    ruta = ruta_programa(input("Archivo .asm: ").strip())
    nombre = os.path.splitext(os.path.basename(ruta))[0]
    destino = input(f"Archivo de salida (Enter = ejemplos/core/{nombre}/{nombre}.obj): ").strip() \
        or os.path.join(EJEMPLOS_CORE, nombre, f'{nombre}.obj')
    asm = Ensamblador()
    asm.leer_archivo(ruta)
    texto, res = asm.generar_objeto(nombre)
    os.makedirs(os.path.dirname(os.path.abspath(destino)), exist_ok=True)
    with open(destino, 'w', encoding='utf-8') as f:
        f.write(texto)
    print(f"  Modulo objeto escrito en {destino}: {len(res.palabras_codigo) + len(res.palabras_datos)} palabras, "
          f"{len(res.reubicables)} palabras reubicables")


def op_cargar_objeto(s):
    ruta = ruta_programa(input("Modulo objeto (.obj): ").strip())
    lad = pedir_entero("Direccion de memoria inicial / LAD (ej. 0x1000): ")
    info = s.cargador.cargar_objeto(ruta, lad)
    print(f"  Programa '{info['nombre']}': {info['palabras']} palabras cargadas con LAD = 0x{info['LAD']:X}; "
          f"CP = 0x{info['PC']:X}")
    print("  (los datos quedan en LAD + su direccion relativa; use la opcion 9 para verlos)")


def op_cargar_bin(s):
    ruta = ruta_programa(input("Archivo .bin: ").strip())
    base = pedir_entero("Direccion donde cargarlo (ej. 0x1000): ")
    n = s.cargador.cargar_bin(ruta, base)
    s.cpu.CP = base
    print(f"  {n} palabras cargadas desde 0x{base:X}; CP = 0x{base:X}")


def op_cargar_hex(s):
    ruta = ruta_programa(input("Archivo .hex: ").strip())
    base = pedir_entero("Direccion base (se suma a las direcciones del archivo; Enter = 0): ", 0)
    n = s.cargador.cargar_hex(ruta, base)
    print(f"  {n} palabras cargadas")


def op_escribir_palabra(s):
    direccion = pedir_entero("Direccion (ej. 0x2000): ")
    valor = pedir_entero("Valor de la palabra (decimal o 0x...; puede ser negativo): ")
    s.cargador.escribir_directo(direccion, valor)
    print(f"  RAM[0x{direccion:X}] = {hexpalabra(s.memoria.leer_ram(direccion))}")


def op_escribir_bit(s):
    direccion = pedir_entero("Direccion (ej. 0x2000): ")
    n_bit = pedir_entero("Numero de bit (0 = menos significativo ... 63 = mas significativo): ")
    valor = pedir_entero("Valor del bit (0 o 1): ")
    s.memoria.escribir_bit(direccion, n_bit, valor)
    print(f"  RAM[0x{direccion:X}] = {hexpalabra(s.memoria.leer_ram(direccion))}")


def op_ver_memoria(s):
    direccion = pedir_entero("Direccion inicial (ej. 0x1000): ")
    cantidad = pedir_entero("Cantidad de palabras: ")
    for d, palabra in s.memoria.volcado(direccion, cantidad):
        texto = describir(palabra)
        print(f"  0x{d:08X}  {hexpalabra(palabra)}   {a_signed64(palabra):>20}   {texto}")


def op_fijar_cp(s):
    s.cpu.CP = pedir_entero("Nuevo valor de CP: ")
    s.cpu.detenida = False


def op_paso(s):
    if s.cpu.detenida:
        print("  La CPU esta detenida (Parar o error). Fije el CP (opcion 10) o reinicie.")
        return
    r = s.cpu.paso()
    if r:
        d, mn, _ = r
        print(f"  Ejecutada en 0x{d:08X}: {describir(s.memoria.leer_ram(d))}")
    mostrar_estado(s)
    mostrar_siguiente(s)


def op_correr(s):
    limite = pedir_entero("Limite de pasos (Enter = 1000000): ", 1_000_000)
    antes = s.cpu.pasos
    s.cpu.correr(limite)
    print(f"  {s.cpu.pasos - antes} instrucciones ejecutadas.")
    mostrar_estado(s)


def op_ejemplo(s):
    print("Programas de la Tarea 9:")
    for k, (nombre, _, _, entrada) in EJEMPLOS.items():
        print(f"  {k}) {nombre}   (entrada: {entrada})")
    eleccion = input("Cual? ").strip()
    if eleccion not in EJEMPLOS:
        print("  opcion invalida")
        return
    nombre, et_entrada, et_resultado, descripcion = EJEMPLOS[eleccion]
    asm = Ensamblador()
    asm.leer_archivo(os.path.join(EJEMPLOS_CORE, nombre, f'{nombre}.asm'))
    res = asm.ensamblar(BASE_CODIGO, BASE_DATOS)
    s.memoria.cargar_palabras(BASE_CODIGO, res.palabras_codigo)
    s.memoria.cargar_palabras(BASE_DATOS, res.palabras_datos)
    s.simbolos = dict(res.simbolos)
    valor = input(f"Valor de {descripcion} (Enter = el del .asm): ").strip()
    if valor:
        s.memoria.escribir_ram(res.simbolos[et_entrada], int(valor, 0))
    s.cpu.reiniciar()
    s.memoria.cache.vaciar()
    s.memoria.cache.reiniciar_estadisticas()
    s.cpu.CP = BASE_CODIGO
    print(f"  {nombre}.asm cargado: codigo en 0x{BASE_CODIGO:X}, datos en 0x{BASE_DATOS:X}")
    modo = input("  Correr (p) paso a paso o (t) todo de una vez? [t]: ").strip().lower() or 't'
    if modo == 'p':
        mostrar_siguiente(s)
        while not s.cpu.detenida:
            orden = input("  Enter = un paso, t = terminar de golpe: ").strip().lower()
            if orden == 't':
                s.cpu.correr()
                mostrar_estado(s)
                break
            op_paso(s)
    else:
        s.cpu.correr()
        mostrar_estado(s)
    r = a_signed64(s.memoria.leer_ram(res.simbolos[et_resultado]))
    print(f"\n  RESULTADO ({et_resultado} en 0x{res.simbolos[et_resultado]:X}) = {r}")


def op_jerarquia(s):
    c = s.memoria.cache.estadisticas()
    d = s.perifericos.disco
    print("\n  JERARQUIA DE MEMORIA")
    print("  1. Registros : 8 x 64 bits (R0-R7; R7 = pila)")
    print(f"  2. Cache     : {c['lineas']} lineas x {c['palabras_por_linea']} palabras "
          f"= {c['capacidad_palabras']} palabras (correspondencia directa, write-through)")
    print(f"       lecturas {c['lecturas']}: {c['aciertos_lectura']} aciertos, {c['fallos_lectura']} fallos "
          f"({c['tasa_aciertos_lectura']:.1%} de aciertos)")
    print(f"       escrituras {c['escrituras']}: {c['aciertos_escritura']} en cache, {c['fallos_escritura']} solo en RAM")
    print(f"  3. RAM       : {s.memoria.ram.celdas_usadas()} palabras con contenido (de 2^32 direccionables)")
    print(f"  4. Disco     : {len(d.datos)} palabras guardadas, {d.lecturas} lecturas, {d.escrituras} escrituras "
          f"(puntero en {d.puntero})")


def op_perifericos(s):
    per = s.perifericos
    print("  t) teclear datos   r) hacer llegar datos por la red   v) ver estado de los perifericos")
    op = input("  Que desea hacer? ").strip().lower()
    if op == 't':
        per.teclado.teclear(entrada_teclado())
    elif op == 'r':
        texto = input("    Numeros que llegan por la red (separados por espacios): ")
        per.red.inyectar([int(t, 0) for t in texto.split()])
    elif op == 'v':
        print(f"  Teclado: {list(per.teclado.cola)} pendientes")
        print(f"  Pantalla: {per.pantalla.contenido!r}")
        print(f"  Red: enviado {per.red.enviados}, por recibir {list(per.red.rx)}")
        print(f"  Disco: {dict(sorted(per.disco.datos.items()))}")
    print("  Direcciones reservadas: " + ", ".join(f"{n}=0x{v:X}" for n, v in P.CONSTANTES.items()))


def op_interrupcion(s):
    direccion = pedir_entero("Direccion de la rutina de atencion (ej. 0x1010): ")
    if s.cpu.generar_interrupcion(direccion):
        print("  Interrupcion aceptada: se guardaron banderas y CP en la pila. La rutina debe terminar con IRet.")
        mostrar_estado(s)
    else:
        print("  La CPU esta detenida: la interrupcion se ignora.")


def op_reiniciar(s):
    s.__init__()
    print("  Maquina reiniciada (memoria, registros, cache y perifericos limpios).")


MENU = """
================ Emulador DJ-64 (Hunza DJ Systems) ================
  1) Ensamblar un .asm y cargarlo directo en memoria
  2) Ensamblar un .asm y generar su modulo objeto reubicable (.obj)
  3) Cargar un modulo objeto (.obj) con el Cargador
  4) Cargar un archivo .bin
  5) Cargar un archivo .hex
  6) Escribir una palabra directamente en la RAM
  7) Escribir un bit directamente en la RAM
  8) Ver registros y banderas
  9) Ver un rango de memoria
 10) Fijar el contador de programa (CP)
 11) Ejecutar UN paso
 12) Ejecutar TODO hasta Parar
 13) Cargar y correr un programa de la Tarea 9
 14) Ver la jerarquia de memoria (registros, cache, RAM, disco)
 15) Perifericos (teclear, red, disco)
 16) Generar una interrupcion
 17) Reiniciar la maquina
  0) Salir
====================================================================
"""

ACCIONES = {
    '1': op_ensamblar_y_cargar, '2': op_generar_objeto, '3': op_cargar_objeto,
    '4': op_cargar_bin, '5': op_cargar_hex, '6': op_escribir_palabra, '7': op_escribir_bit,
    '8': lambda s: (mostrar_estado(s), mostrar_siguiente(s)), '9': op_ver_memoria,
    '10': op_fijar_cp, '11': op_paso, '12': op_correr, '13': op_ejemplo,
    '14': op_jerarquia, '15': op_perifericos, '16': op_interrupcion, '17': op_reiniciar,
}


def main():
    sesion = Sesion()
    while True:
        print(MENU)
        eleccion = input("Elija una opcion: ").strip()
        if eleccion == '0':
            print("Hasta luego.")
            break
        accion = ACCIONES.get(eleccion)
        if accion is None:
            print("Opcion invalida.")
            continue
        try:
            accion(sesion)
        except (ErrorDeEnsamblado, ErrorDeCarga, OSError, ValueError, KeyError) as e:
            print(f"  ERROR: {e}")
        except (EOFError, KeyboardInterrupt):
            print("\nHasta luego.")
            break


if __name__ == '__main__':
    main()
