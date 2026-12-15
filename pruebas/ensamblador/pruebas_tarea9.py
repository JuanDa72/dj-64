"""
pruebas_tarea9.py - Verifica el emulador con las mismas pruebas de la Tarea 9:
Fibonacci iterativo, busqueda binaria y factorial recursivo.

  1. El codigo maquina que entrego el equipo (transcrito del documento de la
     Tarea 9) debe ser IDENTICO al que produce el ensamblador.
  2. Cada programa se carga desde ese listado hexadecimal, se ponen los datos
     directamente en la RAM y se corre completo hasta Parar.
  3. Cada programa se carga como modulo objeto reubicable con el Cargador, en
     la direccion 0x1000 y en otra distinta, y se corre.
  4. Se corre paso a paso y se comprueba que da lo mismo que correr completo.

Ejecutar:  python3 pruebas_tarea9.py
"""
import math
import os
import sys

# Esta prueba vive en pruebas/ensamblador/; el emulador (dj64) sigue en core/
# y los ejemplos del core viven en ejemplos/core/<nombre>/ (Fase 2).
AQUI = os.path.dirname(os.path.abspath(__file__))
CORE = os.path.abspath(os.path.join(AQUI, '..', '..', 'core'))
sys.path.insert(0, CORE)
EJEMPLOS_CORE = os.path.abspath(os.path.join(AQUI, '..', '..', 'ejemplos', 'core'))

from dj64.cargador import Cargador  # noqa: E402
from dj64.cpu import CPU  # noqa: E402
from dj64.ensamblador import Ensamblador  # noqa: E402
from dj64.isa import a_signed64  # noqa: E402
from dj64.memoria import Memoria  # noqa: E402

BASE_CODIGO, BASE_DATOS = 0x1000, 0x2000

# ---- Codigo maquina entregado en la Tarea 9 (direccion 0x1000 en adelante) ----
ENTREGADO = {
    'fibonacci': [
        '2000000000002000', '4000000100000000', '4000000200000001', '4000000400000000',
        '8800000000000020', '6E0000000000100C', '8000000000000019', '810000000000001A',
        '800000000000000A', '8000000000000013', '4400000400000001', '6000000000001004',
        '2800000100002001', '0000000000000000'],
    'busqueda': [
        '4000000000000000', '2000000100002000', '4800000100000001', '2000000400002001',
        '40000006FFFFFFFF', '3000000500002003', '8800000000000001', '6A00000000001018',
        '8000000000000010', '8100000000000011', '4C00000200000001', '800000000000001D',
        '810000000000001A', '8B0000000000001B', '880000000000001C', '6200000000001017',
        '6C00000000001014', '800000000000000A', '4800000100000001',
        '6000000000002006',      # 0x1013: asi aparece en el documento entregado
        '8000000000000002', '4400000000000001', '6000000000001006', '8000000000000032',
        '2800000600002002', '0000000000000000'],
    'factorial': [
        '2000000000002000', '7200000000001004', '2800000000002001', '0000000000000000',
        '4000000100000001', '8800000000000001', '700000000000100D', '8D00000000000000',
        '4800000000000001', '7200000000001004', '8E00000000000008', '8300000000000001',
        '1000000000000000', '4000000000000001', '1000000000000000'],
}
# Correcciones al documento entregado: (programa, direccion) -> valor correcto.
# En la busqueda binaria, 0x1013 es "Saltar bucle" y 'bucle' esta en 0x1006,
# asi que la palabra correcta termina en 1006 (como la de 0x1016), no en 2006.
CORRECCIONES = {('busqueda', 0x1013): '6000000000001006'}

ARREGLO = [2, 4, 7, 10, 15, 19, 23, 28, 33, 40]


def ensamblar(programa):
    asm = Ensamblador()
    asm.leer_archivo(os.path.join(EJEMPLOS_CORE, programa, f'{programa}.asm'))
    return asm


def listado_correcto(programa):
    lista = list(ENTREGADO[programa])
    for (prog, direccion), valor in CORRECCIONES.items():
        if prog == programa:
            lista[direccion - BASE_CODIGO] = valor
    return lista


def poner_datos(memoria, programa, direcciones, entrada):
    """Escribe directamente en la RAM los datos de entrada del programa."""
    if programa == 'fibonacci':
        memoria.escribir_ram(direcciones['n'], entrada)
    elif programa == 'busqueda':
        memoria.escribir_ram(direcciones['n'], len(ARREGLO))
        memoria.escribir_ram(direcciones['clave'], entrada)
        for i, v in enumerate(ARREGLO):
            memoria.escribir_ram(direcciones['arreglo'] + i, v)
    elif programa == 'factorial':
        memoria.escribir_ram(direcciones['n'], entrada)


def esperado(programa, entrada):
    if programa == 'fibonacci':
        a, b = 0, 1
        for _ in range(entrada):
            a, b = b, a + b
        return a
    if programa == 'busqueda':
        return ARREGLO.index(entrada) if entrada in ARREGLO else -1
    return math.factorial(entrada)


ENTRADAS = {
    'fibonacci': [0, 1, 2, 7, 10, 20],
    'busqueda': [19, 2, 40, 6, 41, 4, 33, 0],
    'factorial': [0, 1, 3, 5, 7, 10, 20],
}
ROTULO = {'fibonacci': 'fib', 'busqueda': 'buscar', 'factorial': 'factorial'}


def resultado_de(memoria, direcciones):
    return a_signed64(memoria.leer_ram(direcciones['resultado']))


fallos = []


def comprobar(condicion, mensaje):
    print(f"  [{'OK' if condicion else 'FALLA'}] {mensaje}")
    if not condicion:
        fallos.append(mensaje)


# ---------------------------------------------------------------- 1
def prueba_codigo_maquina_entregado():
    print("\n=== 1. Codigo maquina entregado vs. ensamblador ===")
    for programa in ENTREGADO:
        res = ensamblar(programa).ensamblar(BASE_CODIGO, BASE_DATOS)
        generado = [f"{p:016X}" for p in res.palabras_codigo]
        entregado = ENTREGADO[programa]
        comprobar(len(generado) == len(entregado),
                  f"{programa}: {len(generado)} instrucciones (el documento lista {len(entregado)})")
        diferencias = [(BASE_CODIGO + i, e, g) for i, (e, g) in enumerate(zip(entregado, generado)) if e != g]
        for direccion, e, g in diferencias:
            corregido = CORRECCIONES.get((programa, direccion))
            if corregido == g:
                print(f"  [AVISO] {programa} 0x{direccion:08X}: el documento dice {e}; "
                      f"el codigo correcto es {g}")
            else:
                comprobar(False, f"{programa} 0x{direccion:08X}: documento {e} != ensamblador {g}")
        sin_avisos = [d for d in diferencias if CORRECCIONES.get((programa, d[0])) != d[2]]
        comprobar(not sin_avisos, f"{programa}: todas las demas palabras coinciden con el documento")


# ---------------------------------------------------------------- 2
def prueba_desde_listado_hex():
    print("\n=== 2. Carga desde listado hexadecimal contiguo ===")
    for programa in ENTREGADO:
        res = ensamblar(programa).ensamblar(BASE_CODIGO)
        direcciones = res.simbolos
        ruta = os.path.join(EJEMPLOS_CORE, programa, f'{programa}.hex')
        todos_ok = True
        for entrada in ENTRADAS[programa]:
            memoria = Memoria()
            cpu = CPU(memoria)
            Cargador(memoria, cpu).cargar_hex(ruta)
            poner_datos(memoria, programa, direcciones, entrada)
            cpu.CP = BASE_CODIGO
            cpu.correr()
            r, e = resultado_de(memoria, direcciones), esperado(programa, entrada)
            ok = (r == e) and cpu.detenida and cpu.R[7] == CPU.SP_INICIAL
            todos_ok &= ok
            if not ok:
                print(f"    {ROTULO[programa]}({entrada}) -> {r}, esperado {e}")
        comprobar(todos_ok, f"{programa}: {len(ENTRADAS[programa])} casos correctos "
                            f"(y R7 vuelve a su valor inicial)")


# ---------------------------------------------------------------- 3
def prueba_modulo_objeto():
    print("\n=== 3. Modulo objeto reubicable cargado con el Cargador ===")
    for programa in ENTREGADO:
        asm = ensamblar(programa)
        texto_objeto, rel = asm.generar_objeto(programa)
        absoluto = ensamblar(programa).ensamblar(
            BASE_CODIGO, BASE_CODIGO + len(rel.palabras_codigo))

        # a) cargado en 0x1000 debe dejar la RAM identica al ensamblado absoluto
        memoria = Memoria()
        info = Cargador(memoria).cargar_objeto_texto(texto_objeto, BASE_CODIGO)
        iguales = all(memoria.leer_ram(BASE_CODIGO + i) == p for i, p in enumerate(absoluto.palabras_codigo))
        iguales &= all(
            memoria.leer_ram(absoluto.base_datos + i) == p
            for i, p in enumerate(absoluto.palabras_datos)
        )
        comprobar(iguales and info['PC'] == BASE_CODIGO,
                  f"{programa}: cargado en 0x1000 queda igual al ensamblado absoluto (PC=0x{info['PC']:X})")

        # b) cargado en otras direcciones tambien debe funcionar
        for lad in (BASE_CODIGO, 0x4000, 0x8123):
            todos_ok = True
            for entrada in ENTRADAS[programa]:
                memoria = Memoria()
                cpu = CPU(memoria)
                Cargador(memoria, cpu).cargar_objeto_texto(texto_objeto, lad)
                direcciones = {k: lad + v for k, v in rel.simbolos.items()}
                poner_datos(memoria, programa, direcciones, entrada)
                cpu.correr()
                todos_ok &= (resultado_de(memoria, direcciones) == esperado(programa, entrada)
                             and cpu.R[7] == CPU.SP_INICIAL)
            comprobar(todos_ok, f"{programa}: cargado en LAD=0x{lad:X}, {len(ENTRADAS[programa])} casos correctos")


# ---------------------------------------------------------------- 4
def prueba_paso_a_paso():
    print("\n=== 4. Paso a paso vs. completo ===")
    for programa, entrada in (('fibonacci', 10), ('busqueda', 19), ('factorial', 5)):
        res = ensamblar(programa).ensamblar(BASE_CODIGO, BASE_DATOS)
        resultados = []
        for modo in ('completo', 'paso'):
            memoria = Memoria()
            cpu = CPU(memoria)
            memoria.cargar_palabras(BASE_CODIGO, res.palabras_codigo)
            poner_datos(memoria, programa, res.simbolos, entrada)
            cpu.CP = BASE_CODIGO
            if modo == 'completo':
                cpu.correr()
            else:
                while not cpu.detenida:
                    cpu.paso()
            resultados.append((resultado_de(memoria, res.simbolos), cpu.pasos, tuple(cpu.R)))
        comprobar(resultados[0] == resultados[1] and resultados[0][0] == esperado(programa, entrada),
                  f"{programa}({entrada}): {resultados[0][1]} pasos, resultado {resultados[0][0]} "
                  f"igual en ambos modos")


if __name__ == '__main__':
    prueba_codigo_maquina_entregado()
    prueba_desde_listado_hex()
    prueba_modulo_objeto()
    prueba_paso_a_paso()
    print("\n" + "=" * 60)
    if fallos:
        print(f"HAY {len(fallos)} PRUEBA(S) FALLIDA(S)")
        sys.exit(1)
    print("TODAS LAS PRUEBAS DE LA TAREA 9 PASARON")
