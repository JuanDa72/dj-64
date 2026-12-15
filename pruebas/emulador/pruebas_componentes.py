"""
pruebas_componentes.py - Verifica cada componente del DJ-64 por separado y
comprueba que las 41 instrucciones se ejecutan al menos una vez.

Ejecutar:  python3 pruebas_componentes.py
"""
import os
import random
import sys
import tempfile

# Esta prueba vive en pruebas/emulador/; el emulador (dj64, gui) sigue en core/
# y los ejemplos del core viven en ejemplos/core/<nombre>/ (Fase 2).
AQUI = os.path.dirname(os.path.abspath(__file__))
CORE = os.path.abspath(os.path.join(AQUI, '..', '..', 'core'))
sys.path.insert(0, CORE)
EJEMPLOS_CORE = os.path.abspath(os.path.join(AQUI, '..', '..', 'ejemplos', 'core'))

from dj64 import perifericos as P  # noqa: E402
from dj64.cargador import Cargador, ErrorDeCarga  # noqa: E402
from dj64.cpu import CPU  # noqa: E402
from dj64.ensamblador import Ensamblador, ErrorDeEnsamblado, guardar_bin  # noqa: E402
from dj64.isa import (INSTRUCCIONES, FORMATOS, UN_REGISTRO, InstruccionInvalida, a_signed64,  # noqa: E402
                      codificar, decodificar)
from dj64.memoria import Memoria  # noqa: E402
fallos = []
EJECUTADAS = set()


def comprobar(condicion, mensaje):
    print(f"  [{'OK' if condicion else 'FALLA'}] {mensaje}")
    if not condicion:
        fallos.append(mensaje)


def programa(nombre):
    with open(os.path.join(EJEMPLOS_CORE, nombre, f'{nombre}.asm'), encoding='utf-8') as f:
        return f.read()


def ensamblar_texto(texto, base_codigo=0x1000, base_datos=0x2000):
    asm = Ensamblador()
    asm.leer_texto(texto)
    return asm.ensamblar(base_codigo, base_datos)


def correr(texto, memoria=None, max_pasos=100000, base_codigo=0x1000, base_datos=0x2000):
    """Ensambla, carga en la RAM, corre hasta Parar y devuelve (cpu, memoria, ensamblado)."""
    res = ensamblar_texto(texto, base_codigo, base_datos)
    memoria = memoria or Memoria()
    memoria.cargar_palabras(base_codigo, res.palabras_codigo)
    memoria.cargar_palabras(base_datos, res.palabras_datos)
    cpu = CPU(memoria)
    cpu.CP = base_codigo
    cpu.correr(max_pasos)
    EJECUTADAS.update(cpu.mnemonicos_ejecutados)
    return cpu, memoria, res


# ------------------------------------------------------------------ ISA
def prueba_isa():
    print("\n=== ISA: 41 instrucciones, 5 formatos, 8 registros ===")
    comprobar(len(INSTRUCCIONES) == 41, f"hay {len(INSTRUCCIONES)} instrucciones (Tarea 9: 41)")
    por_formato = {f: sum(1 for x, _ in INSTRUCCIONES.values() if x == f) for f in FORMATOS}
    comprobar(por_formato == {'F1': 4, 'F2': 3, 'F3': 7, 'F4': 10, 'F5': 17},
              f"instrucciones por formato: {por_formato}")
    comprobar(all(sum(b for _, b in c) + largo == 64 for _, largo, c in FORMATOS.values()),
              "en todos los formatos codigo + operandos suman 64 bits")
    comprobar(sorted(l for _, l, _ in FORMATOS.values()) == [29, 29, 32, 58, 64],
              "longitudes del campo de codigo: 64, 29, 29, 32, 58 (no son todas iguales)")
    rnd = random.Random(1)
    ok = True
    for mn, (fmt, _) in INSTRUCCIONES.items():
        for _ in range(50):
            kw = {}
            for nombre, bits in FORMATOS[fmt][2]:
                kw[nombre] = rnd.randrange(8) if nombre in ('R', 'R2') else rnd.randrange(1 << bits)
            if mn in UN_REGISTRO:
                kw['R2'] = 0
            mn2, ops2 = decodificar(codificar(mn, **kw))
            ok &= (mn2 == mn and ops2 == kw)
    comprobar(ok, "codificar -> decodificar devuelve lo mismo para las 41 instrucciones")
    try:
        codificar('Sumar', R=8, R2=0)
        comprobar(False, "R8 debia rechazarse")
    except ValueError:
        comprobar(True, "un registro fuera de R0-R7 se rechaza")
    for palabra, que in ((0xE000000000000000, "selector de formato inexistente"),
                         (0x3800000000000000, "indice inexistente dentro del formato F2"),
                         (0x000000000000000A, "un dato (10) no es Parar: bits reservados distintos de cero"),
                         (0x2000010000000000, "F2 con un bit reservado encendido (bit 40)")):
        try:
            decodificar(palabra)
            comprobar(False, f"debia fallar: {que}")
        except InstruccionInvalida:
            comprobar(True, f"palabra invalida detectada ({que})")


# ------------------------------------------------------------------ memoria, bits y cache
def prueba_memoria_y_bits():
    print("\n=== Memoria: escritura directa por palabra y por bit ===")
    m = Memoria()
    m.escribir_ram(0x3000, 0xABCD)
    comprobar(m.leer_ram(0x3000) == 0xABCD, "escribir/leer una palabra en cualquier direccion")
    m.escribir_ram(0x3001, 0)
    m.escribir_bit(0x3001, 0, 1)
    m.escribir_bit(0x3001, 63, 1)
    m.escribir_bit(0x3001, 31, 1)
    comprobar(m.leer_ram(0x3001) == (1 << 63) | (1 << 31) | 1, "poner los bits 0, 31 y 63")
    m.escribir_bit(0x3001, 31, 0)
    comprobar(m.leer_bit(0x3001, 31) == 0 and m.leer_bit(0x3001, 63) == 1, "apagar un bit sin tocar los demas")
    try:
        m.escribir_bit(0x3001, 64, 1)
        comprobar(False, "el bit 64 debia rechazarse")
    except ValueError:
        comprobar(True, "un numero de bit fuera de 0-63 se rechaza")
    comprobar(m.leer_ram(0x1_0000_3000) == 0xABCD, "el bus de direcciones es de 32 bits (0x1_0000_3000 -> 0x3000)")


def prueba_cache():
    print("\n=== Jerarquia: cache entre la CPU y la RAM ===")
    m = Memoria(lineas_cache=4, palabras_por_linea=4)
    m.escribir_ram(100, 7)
    comprobar(m.leer_palabra(100) == 7, "primera lectura: fallo, pero devuelve el dato de la RAM")
    m.leer_palabra(100)
    m.leer_palabra(101)
    e = m.cache.estadisticas()
    comprobar((e['fallos_lectura'], e['aciertos_lectura']) == (1, 2),
              "releer y leer la palabra vecina (mismo bloque) son aciertos")
    m.leer_palabra(116)      # mismo indice de linea que 100 -> lo desaloja
    m.leer_palabra(100)
    comprobar(m.cache.estadisticas()['fallos_lectura'] == 3, "dos direcciones que comparten linea se desalojan (conflicto)")
    m.escribir_palabra(100, 99)
    comprobar(m.leer_ram(100) == 99 and m.leer_palabra(100) == 99, "escritura write-through: RAM y cache coinciden")
    m.escribir_ram(100, 55)
    comprobar(m.leer_palabra(100) == 55, "una escritura directa a la RAM mantiene la cache coherente")
    cpu, memoria, res = correr(programa('fibonacci'))
    e = memoria.cache.estadisticas()
    comprobar(e['tasa_aciertos_lectura'] > 0.8,
              f"Fibonacci con cache: {e['aciertos_lectura']} aciertos / {e['lecturas']} lecturas "
              f"({e['tasa_aciertos_lectura']:.0%}) gracias a los bucles")


# ------------------------------------------------------------------ CPU: instrucciones sueltas
COBERTURA = """
inicio:  Nop
         CargarValor R0, 12
         CargarValor R1, 10
         Copiar  R2, R0
         And     R2, R1              ; 12 AND 10 = 8
         Copiar  R3, R0
         Or      R3, R1              ; 12 OR 10 = 14
         Copiar  R4, R0
         Xor     R4, R1              ; 12 XOR 10 = 6
         Lea     R5, res
         AlmacenarIndR R2, R5
         SumarInm R5, 1
         AlmacenarIndR R3, R5
         SumarInm R5, 1
         AlmacenarIndR R4, R5
         SumarInm R5, 1
         CargarValor R0, 100
         CargarValor R1, 7
         Copiar  R2, R0
         Div     R2, R1              ; 100 / 7 = 14
         AlmacenarIndR R2, R5
         SumarInm R5, 1
         Copiar  R2, R0
         Restar  R2, R1              ; 100 - 7 = 93
         AlmacenarIndR R2, R5
         SumarInm R5, 1
         CargarValor R0, 3
         CargarValor R1, 4
         DespIzq R0, R1              ; 3 << 4 = 48
         AlmacenarIndR R0, R5
         SumarInm R5, 1
         DespDer R0, R1              ; 48 >> 4 = 3
         AlmacenarIndR R0, R5
         SumarInm R5, 1
         CargarValor R0, 5
         Neg     R0                  ; -5
         AlmacenarIndR R0, R5
         SumarInm R5, 1
         Not     R0                  ; ~(-5) = 4
         AlmacenarIndR R0, R5
         SumarInm R5, 1
         CargarValor R0, 0x1234
         AndInm  R0, 0xFF            ; 0x34
         AlmacenarIndR R0, R5
         SumarInm R5, 1
         OrInm   R0, 0x100           ; 0x134
         AlmacenarIndR R0, R5
         CargarValor R6, 0
         CargarValor R0, -3
         CmpInm  R0, 0               ; N
         SaltarSiNeg a1
         Saltar  fallo
a1:      SumarInm R6, 1
         CargarValor R0, 3
         CmpInm  R0, 0               ; P
         SaltarSiPos a2
         Saltar  fallo
a2:      SumarInm R6, 1
         CmpInm  R0, 3               ; Z
         SaltarSiNoCero fallo
         CmpInm  R0, 4               ; N
         SaltarSiNoCero a3
         Saltar  fallo
a3:      SumarInm R6, 1
         Almacenar R6, contador
         Parar
fallo:   CargarValor R6, -99
         Almacenar R6, contador
         Parar
.datos
contador: 0
res:      0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
"""


def prueba_instrucciones_restantes():
    print("\n=== CPU: instrucciones logicas, de desplazamiento, indirectas y de salto ===")
    cpu, memoria, res = correr(COBERTURA)
    valores = [a_signed64(memoria.leer_ram(res.simbolos['res'] + i)) for i in range(11)]
    comprobar(valores == [8, 14, 6, 14, 93, 48, 3, -5, 4, 0x34, 0x134],
              f"And, Or, Xor, Div, Restar, DespIzq, DespDer, Neg, Not, AndInm, OrInm -> {valores}")
    comprobar(a_signed64(memoria.leer_ram(res.simbolos['contador'])) == 3,
              "SaltarSiNeg, SaltarSiPos y SaltarSiNoCero saltan segun las banderas N, P y Z")

    print("\n=== CPU: banderas Z, N, P ===")
    cpu, _, _ = correr("CargarValor R0, 5\nCargarValor R1, 5\nRestar R0, R1\nParar")
    comprobar(cpu.banderas == {'Z': 1, 'N': 0, 'P': 0}, "5 - 5 = 0  ->  Z=1, N=0, P=0")
    cpu, _, _ = correr("CargarValor R0, 3\nCargarValor R1, 5\nRestar R0, R1\nParar")
    comprobar(cpu.banderas == {'Z': 0, 'N': 1, 'P': 0}, "3 - 5 = -2  ->  Z=0, N=1, P=0")
    cpu, _, _ = correr("CargarValor R0, 5\nCargarValor R1, 3\nRestar R0, R1\nParar")
    comprobar(cpu.banderas == {'Z': 0, 'N': 0, 'P': 1}, "5 - 3 = 2  ->  Z=0, N=0, P=1")
    cpu, _, _ = correr("CargarValor R0, 7\nCargarValor R1, 2\nCopiar R2, R0\nParar")
    comprobar(cpu.banderas == {'Z': 0, 'N': 0, 'P': 0}, "Copiar no modifica las banderas")

    print("\n=== CPU: errores de ejecucion ===")
    cpu, _, _ = correr("CargarValor R0, 10\nCargarValor R1, 0\nDiv R0, R1\nParar")
    comprobar(cpu.detenida and 'DIVISION POR CERO' in cpu.mensaje, "dividir por cero detiene la maquina con un mensaje")
    memoria = Memoria()
    memoria.escribir_ram(0x1000, 0xE000000000000000)
    cpu = CPU(memoria)
    cpu.CP = 0x1000
    cpu.correr()
    comprobar(cpu.detenida and 'INVALIDA' in cpu.mensaje, "una palabra que no es instruccion detiene la maquina con un mensaje")
    cpu, _, _ = correr("Saltar inicio\ninicio: Saltar inicio", max_pasos=500)
    comprobar(not cpu.detenida and cpu.pasos == 500, "el limite de pasos corta un programa que nunca termina")


# ------------------------------------------------------------------ interrupciones
INTERRUPCION = """
inicio: CargarValor R0, 0
        CargarValor R1, 0
bucle:  SumarInm R0, 1
        CmpInm   R0, 5
        SaltarSiMenor bucle
        Parar
rutina: SumarInm R1, 1
        CmpInm   R1, 0         ; deja P=1: distinto de las banderas del programa interrumpido
        IRet
"""


def prueba_interrupciones():
    print("\n=== Unidad de control: interrupciones e IRet ===")
    res = ensamblar_texto(INTERRUPCION)
    memoria = Memoria()
    memoria.cargar_palabras(0x1000, res.palabras_codigo)
    cpu = CPU(memoria)
    cpu.CP = 0x1000
    for _ in range(4):
        cpu.paso()                       # R0=1 y las banderas dicen N (1 < 5)
    antes = (cpu.CP, dict(cpu.banderas))
    comprobar(cpu.generar_interrupcion(res.simbolos['rutina']) and cpu.CP == res.simbolos['rutina'],
              "la interrupcion salta a la rutina de atencion")
    comprobar(cpu.R[7] == CPU.SP_INICIAL - 2, "el estado (banderas y CP) queda guardado en la pila")
    cpu.correr()
    EJECUTADAS.update(cpu.mnemonicos_ejecutados)
    comprobar(cpu.R[1] == 1 and cpu.R[0] == 5,
              f"IRet restaura banderas y CP (el bucle siguio hasta R0={cpu.R[0]}; la rutina corrio R1={cpu.R[1]} vez)")
    comprobar(cpu.R[7] == CPU.SP_INICIAL, "al terminar, R7 recupera su valor inicial")
    comprobar(not cpu.generar_interrupcion(0x1000), "una CPU detenida ignora las interrupciones")
    print(f"      (interrumpida en CP=0x{antes[0]:X} con banderas {antes[1]})")


# ------------------------------------------------------------------ perifericos mapeados en memoria
def prueba_perifericos():
    print("\n=== E/S mapeada en memoria: teclado, pantalla, disco y red ===")
    memoria = Memoria()
    salida = []
    per = P.Perifericos(memoria, salida=salida.append, red_bucle_local=True)
    per.teclado.teclear([21])
    texto = programa('perifericos')
    cpu, memoria, _ = correr(texto, memoria)
    comprobar(per.pantalla.contenido == "21\n42\nHi\n", f"pantalla: {per.pantalla.contenido!r}")
    comprobar(per.disco.datos == {0: 21, 1: 42}, f"disco: {per.disco.datos}")
    comprobar(per.red.enviados == [21, 42], f"red, enviado: {per.red.enviados}")
    comprobar((cpu.R[3], cpu.R[4], cpu.R[5], cpu.R[6]) == (21, 42, 2, 21),
              "R3, R4 leidos del disco; R5 = palabras recibidas; R6 = primera recibida por la red")
    comprobar(list(per.red.rx) == [42], "en la red queda pendiente la segunda palabra")
    comprobar(memoria.leer_ram(P.PANTALLA_NUMERO) == 0 and per.disco.lecturas == 2 and per.disco.escrituras == 2,
              "las direcciones reservadas no guardan datos en la RAM: son dispositivos")

    m2 = Memoria()
    per2 = P.Perifericos(m2, salida=lambda s: None)
    per2.teclado.teclear("ab")
    comprobar((m2.leer_palabra(P.TECLADO_ESTADO), m2.leer_palabra(P.TECLADO_DATO),
               m2.leer_palabra(P.TECLADO_DATO), m2.leer_palabra(P.TECLADO_ESTADO),
               m2.leer_palabra(P.TECLADO_DATO)) == (1, 97, 98, 0, 0),
              "teclado: estado 1 con datos, entrega 'a' y 'b', estado 0 y luego 0")
    per2.red.inyectar([7, 8])
    comprobar((m2.leer_palabra(P.RED_ESTADO), m2.leer_palabra(P.RED_RECIBIR)) == (2, 7),
              "red: datos que llegan desde afuera se leen por RED_RECIBIR")
    m2.escribir_ram(P.PANTALLA_NUMERO, 5)
    comprobar(per2.pantalla.contenido == "", "escribir directo en la RAM no dispara el periferico")
    m3 = Memoria()
    per3 = P.Perifericos(m3, entrada_fn=lambda: [5])
    comprobar(m3.leer_palabra(P.TECLADO_DATO) == 5, "teclado interactivo: si no hay datos, pide entrada")


# ------------------------------------------------------------------ Cargador
def prueba_cargador():
    print("\n=== Cargador: .bin, .hex y modulo objeto ===")
    res = ensamblar_texto(programa('fibonacci'))
    with tempfile.TemporaryDirectory() as d:
        ruta_bin = os.path.join(d, 'fib.bin')
        guardar_bin(res.palabras_codigo, ruta_bin)
        m = Memoria()
        n = Cargador(m).cargar_bin(ruta_bin, 0x1000)
        comprobar(n == 14 and all(m.leer_ram(0x1000 + i) == p for i, p in enumerate(res.palabras_codigo)),
                  "cargar_bin: 14 palabras de 64 bits en 0x1000")

        ruta_hex = os.path.join(d, 'solo_palabras.hex')
        with open(ruta_hex, 'w') as f:
            f.write("# sin direcciones\n" + "\n".join(f"{p:016X}" for p in res.palabras_codigo))
        m = Memoria()
        Cargador(m).cargar_hex(ruta_hex, 0x3000)
        comprobar(all(m.leer_ram(0x3000 + i) == p for i, p in enumerate(res.palabras_codigo)),
                  "cargar_hex sin direcciones: se colocan seguidas desde la base")

        ruta_hex2 = os.path.join(d, 'con_direcciones.hex')
        with open(ruta_hex2, 'w') as f:
            f.write("\n".join(res.lineas_hex()))
        comprobar(res.lineas_hex()[0] == "D"
                  and res.lineas_hex()[len(res.palabras_datos) + 1] == "C",
                  "lineas_hex separa los datos y el codigo con marcadores D y C")
        m = Memoria()
        Cargador(m).cargar_hex(ruta_hex2)
        comprobar(all(m.leer_ram(0x1000 + i) == p for i, p in enumerate(res.palabras_codigo))
                  and m.leer_ram(0x2000) == 10,
                  "cargar_hex con direcciones: codigo en 0x1000 y datos en 0x2000")

        d_ruta = os.path.join(d, 'malo.bin')
        with open(d_ruta, 'wb') as f:
            f.write(b'123')
        try:
            Cargador(Memoria()).cargar_bin(d_ruta, 0)
            comprobar(False, "un .bin con tamaño raro debia rechazarse")
        except ErrorDeCarga:
            comprobar(True, "un .bin que no es multiplo de 8 bytes se rechaza")

    memoria = Memoria()
    cpu = CPU(memoria)
    c = Cargador(memoria, cpu)
    info = c.cargar_objeto_texto(
        "H demo 1 1\nD\n  00000001 0000000000000005\nC\n"
        "R 00000000 6000000000000000\nE 00000000\n",
        0x500,
    )
    comprobar(info['PC'] == 0x500 and cpu.CP == 0x500 and c.LAD == 0x500 and c.contador_palabras == 0,
              "cargar_objeto: LAD, PC y CP quedan bien; el contador de palabras llega a 0")
    comprobar(decodificar(memoria.leer_ram(0x500)) == ('Saltar', {'M': 0x500})
              and memoria.leer_ram(0x501) == 5,
              "R suma LAD al campo de direccion y los datos normales no se modifican")
    for texto, que in (("H x 1 0\nC\n  00000000 0\n", "falta el registro E"),
                       ("H x 2 0\nC\n  00000000 0\nE 0\n", "el encabezado declara mas palabras de las que hay"),
                       ("00000000 0\nE 0\n", "palabra antes del encabezado"),
                       ("H x 1 0\nC\nZ 0\nE 0\n", "palabra de seccion invalida")):
        try:
            Cargador(Memoria()).cargar_objeto_texto(texto, 0)
            comprobar(False, f"debia fallar: {que}")
        except ErrorDeCarga:
            comprobar(True, f"modulo objeto defectuoso rechazado ({que})")

    asm = Ensamblador()
    asm.leer_texto("Lea R0, valor\nParar\n.datos\nvalor: 1\npuntero: valor")
    objeto, res = asm.generar_objeto("contiguo")
    comprobar(objeto.splitlines() == [
        "H contiguo 2 2", "D", "  00000002 0000000000000001",
        "R 00000003 0000000000000002", "C", "R 00000000 3000000000000002",
        "  00000001 0000000000000000", "E 00000000",
    ] and res.base_datos == len(res.palabras_codigo),
        "generar_objeto usa secciones contiguas y marca relocaciones con R sin registros M")
    memoria_objeto = Memoria()
    Cargador(memoria_objeto).cargar_objeto_texto(objeto, 0x600)
    comprobar(memoria_objeto.leer_ram(0x600) == 0x3000000000000602
              and memoria_objeto.leer_ram(0x603) == 0x602,
              "el cargador reubica con R tanto instrucciones como punteros de datos")


# ------------------------------------------------------------------ Ensamblador
def prueba_ensamblador():
    print("\n=== Ensamblador: errores utiles ===")
    for texto, que in (("Sumar R0, R9", "registro R9"), ("Sumar R0", "faltan operandos"),
                       ("Push R0, R1", "sobran operandos"), ("Volar R0", "instruccion inexistente"),
                       ("Saltar nada", "etiqueta no definida"), ("a: Nop\na: Nop", "etiqueta repetida"),
                       ("CargarValor R0, dato\n.datos\ndato: 1", "etiqueta como valor inmediato")):
        try:
            ensamblar_texto(texto)
            comprobar(False, f"debia fallar: {que}")
        except ErrorDeEnsamblado as e:
            comprobar('linea' in str(e), f"{que}: {e}")


def prueba_cobertura():
    print("\n=== Cobertura: las 41 instrucciones se ejecutan ===")
    for nombre_prog in ('fibonacci', 'busqueda', 'factorial'):
        correr(programa(nombre_prog))
    faltan = sorted(set(INSTRUCCIONES) - EJECUTADAS)
    comprobar(not faltan, f"instrucciones ejecutadas: {len(EJECUTADAS)} de {len(INSTRUCCIONES)}"
                          + (f"; faltan {faltan}" if faltan else ""))


def prueba_resumen_parada_gui():
    print("\n=== GUI: resumen final al ejecutar Parar ===")
    from gui.formato import formatear_resumen_parada

    cpu, _, _ = correr("CargarValor R0, -7\nSumarInm R0, 0\nParar\n")
    resumen = formatear_resumen_parada(cpu.estado())
    comprobar(
        "R0: 0xFFFFFFFFFFFFFFF9 (-7)" in resumen
        and f"PC: 0x{cpu.CP:08X}" in resumen
        and "Banderas: Z=0 N=1 P=0" in resumen
        and "Ciclos: 3" in resumen,
        "formatear_resumen_parada incluye R0 (hex y decimal), PC, SP, banderas Z/N/P y ciclos",
    )


if __name__ == '__main__':
    prueba_isa()
    prueba_memoria_y_bits()
    prueba_cache()
    prueba_instrucciones_restantes()
    prueba_interrupciones()
    prueba_perifericos()
    prueba_cargador()
    prueba_ensamblador()
    prueba_resumen_parada_gui()
    prueba_cobertura()
    print("\n" + "=" * 60)
    if fallos:
        print(f"HAY {len(fallos)} PRUEBA(S) FALLIDA(S)")
        sys.exit(1)
    print("TODAS LAS PRUEBAS DE COMPONENTES PASARON")
