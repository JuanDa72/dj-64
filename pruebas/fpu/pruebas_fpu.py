"""
pruebas_fpu.py - Verifica el emulador de la FPU (programas/fpu.asm).

Cada rutina se ejecuta DENTRO del emulador del DJ-64 y su resultado se compara
bit a bit con la aritmetica IEEE 754 de doble precision de Python (la de la
FPU real del computador donde se corren las pruebas). Se usan casos especiales
(ceros con signo, infinitos, NaN, empates de redondeo, desbordamientos) y
miles de casos aleatorios.

La FPU del DJ-64 trata los subnormales como cero ("flush to zero"), 
asi que un resultado subnormal se espera como cero.

Ejecutar:  python3 pruebas_fpu.py           (o con un numero: casos aleatorios por operacion)
"""
import math
import os
import random
import struct
import sys
import time

# Esta prueba vive en pruebas/fpu/; el emulador (dj64) sigue en core/ y fpu.asm
# vive ahora en ejemplos/core/raiz/ (biblioteca copiada por ejemplo; Fase 2).
AQUI = os.path.dirname(os.path.abspath(__file__))
CORE = os.path.abspath(os.path.join(AQUI, '..', '..', 'core'))
sys.path.insert(0, CORE)
# Directorio base para resolver `.incluir "fpu.asm"` (el ensamblador de Python
# resuelve .incluir relativo al directorio base, sin -I).
PROGRAMAS = os.path.abspath(os.path.join(AQUI, '..', '..', 'ejemplos', 'core', 'raiz'))

from dj64.cpu import CPU  # noqa: E402
from dj64.ensamblador import Ensamblador  # noqa: E402
from dj64.memoria import Memoria  # noqa: E402

MIN_NORMAL = 2.2250738585072014e-308


def bits(x):
    return struct.unpack('>Q', struct.pack('>d', x))[0]


def doble(b):
    return struct.unpack('>d', struct.pack('>Q', b & (2 ** 64 - 1)))[0]


class BancoFPU:
    """Ensambla un programa minimo por rutina y la ejecuta con los operandos dados."""

    def __init__(self, rutinas):
        self.maquinas = {}
        for rutina in rutinas:
            texto = (f"inicio: Cargar R0, op_a\n        Cargar R1, op_b\n"
                     f"        Llamar {rutina}\n        Almacenar R0, op_r\n        Parar\n"
                     f".datos\nop_a: 0\nop_b: 0\nop_r: 0\n.incluir \"fpu.asm\"\n")
            asm = Ensamblador()
            asm.leer_texto(texto, PROGRAMAS)
            res = asm.ensamblar(0x1000, 0x8000)
            memoria = Memoria()
            memoria.cargar_palabras(0x1000, res.palabras_codigo)
            memoria.cargar_palabras(0x8000, res.palabras_datos)
            self.maquinas[rutina] = (memoria, CPU(memoria), res.simbolos)
        self.instrucciones = {r: [] for r in rutinas}

    def ejecutar(self, rutina, a_bits, b_bits=0):
        memoria, cpu, s = self.maquinas[rutina]
        memoria.escribir_ram(s['op_a'], a_bits)
        memoria.escribir_ram(s['op_b'], b_bits)
        cpu.reiniciar()
        cpu.CP = 0x1000
        cpu.correr(200000)
        if not cpu.detenida or cpu.mensaje:
            raise RuntimeError(f"{rutina} no termino bien: {cpu.mensaje}")
        if cpu.R[1] != (b_bits & (2 ** 64 - 1)) and rutina != 'fpu_desde_entero':
            raise RuntimeError(f"{rutina} no conservo R1")
        self.instrucciones[rutina].append(cpu.pasos - 4)
        return memoria.leer_ram(s['op_r'])


# ------------------------------------------------------------------ referencia (IEEE 754 + flush to zero)
def ftz(x):
    return math.copysign(0.0, x) if x != 0 and abs(x) < MIN_NORMAL else x


def ref_binaria(op, a, b):
    a, b = ftz(a), ftz(b)
    if op == 'fpu_sumar':
        r = a + b
    elif op == 'fpu_restar':
        r = a - b
    elif op == 'fpu_mult':
        r = a * b
    else:
        if b == 0:
            if a == 0 or math.isnan(a):
                return math.nan
            return math.copysign(math.inf, a) * math.copysign(1.0, b)
        r = a / b
    return ftz(r)


def iguales(obtenido_bits, esperado):
    if math.isnan(esperado):
        return math.isnan(doble(obtenido_bits))
    return obtenido_bits == bits(esperado)


# ------------------------------------------------------------------ generadores de operandos
def aleatorio(rnd, exp_min, exp_max):
    signo = rnd.getrandbits(1)
    exponente = rnd.randint(exp_min, exp_max) + 1023
    return doble((signo << 63) | (exponente << 52) | rnd.getrandbits(52))


ESPECIALES = [0.0, -0.0, 1.0, -1.0, 0.5, 2.0, 3.0, 0.1, 0.2, 0.3, 1e308, -1e308, 1.7976931348623157e308,
              MIN_NORMAL, -MIN_NORMAL, 2.225073858507202e-308, math.inf, -math.inf, math.nan,
              1.0 + 2 ** -52, 2 ** -53, 3 * 2 ** -53, 1e-300, 123456789.0, 5e-324]

fallos = []


def comprobar(condicion, mensaje):
    print(f"  [{'OK' if condicion else 'FALLA'}] {mensaje}")
    if not condicion:
        fallos.append(mensaje)


def probar_binaria(banco, rutina, rnd, n):
    casos = [(a, b) for a in ESPECIALES for b in ESPECIALES]
    rango = {'fpu_sumar': (-60, 60), 'fpu_restar': (-60, 60), 'fpu_mult': (-500, 500), 'fpu_div': (-500, 500)}[rutina]
    for i in range(n):
        if i % 4 == 0:     # exponentes muy distintos
            casos.append((aleatorio(rnd, -1000, 1000), aleatorio(rnd, -1000, 1000)))
        else:
            casos.append((aleatorio(rnd, *rango), aleatorio(rnd, *rango)))
    for i in range(n // 4):  # casos de cancelacion y de empate en la suma/resta
        a = aleatorio(rnd, -5, 5)
        casos.append((a, -a * (1 + rnd.choice([0, 2 ** -52, -2 ** -52, 2 ** -30]))))
        casos.append((a, doble(bits(a) & ~0xF) * 2 ** -rnd.randint(50, 56)))
    malos = []
    for a, b in casos:
        esperado = ref_binaria(rutina, a, b)
        obtenido = banco.ejecutar(rutina, bits(a), bits(b))
        if not iguales(obtenido, esperado):
            malos.append((a, b, doble(obtenido), esperado))
    for a, b, o, e in malos[:5]:
        print(f"      {rutina}({a!r}, {b!r}) = {o!r}, se esperaba {e!r}")
    pasos = banco.instrucciones[rutina]
    comprobar(not malos, f"{rutina}: {len(casos)} casos, todos identicos bit a bit a IEEE 754 "
                         f"(~{sum(pasos) // len(pasos)} instrucciones por operacion)")


def probar_conversiones(banco, rnd, n):
    enteros = [0, 1, -1, 2, 10, -10, 2 ** 53, 2 ** 53 + 1, 2 ** 53 + 3, -(2 ** 53 + 1), 2 ** 62 + 2 ** 9,
               2 ** 63 - 1, -2 ** 63, 2 ** 63 - 2 ** 10, 123456789123456789]
    enteros += [rnd.randint(-2 ** 63, 2 ** 63 - 1) for _ in range(n)]
    enteros += [rnd.randint(-2 ** 20, 2 ** 20) for _ in range(n // 4)]
    malos = [k for k in enteros if banco.ejecutar('fpu_desde_entero', k) != bits(float(k))]
    comprobar(not malos, f"fpu_desde_entero: {len(enteros)} enteros convertidos igual que float() "
                         f"(redondeo al par)" + (f"; fallan {malos[:3]}" if malos else ""))

    valores = [0.0, -0.0, 0.5, -0.5, 0.999999, 1.0, -1.0, 1.5, -1.5, 2.5, 1e18, -1e18, 9.2e18, -2.0 ** 63,
               2.0 ** 63, 1e19, math.inf, -math.inf, math.nan, 1e-300, 4503599627370497.0]
    valores += [aleatorio(rnd, -5, 62) for _ in range(n)]
    malos = []
    for x in valores:
        if math.isnan(x) or math.isinf(x) or not (-2.0 ** 63 <= x < 2.0 ** 63):
            esperado = 0x8000000000000000
        else:
            esperado = int(x) & (2 ** 64 - 1)
        if banco.ejecutar('fpu_a_entero', bits(x)) != esperado:
            malos.append(x)
    comprobar(not malos, f"fpu_a_entero: {len(valores)} casos truncados hacia cero como int()"
                         + (f"; fallan {malos[:3]}" if malos else ""))


def probar_comparar(banco, rnd, n):
    casos = [(a, b) for a in ESPECIALES for b in ESPECIALES]
    casos += [(aleatorio(rnd, -20, 20), aleatorio(rnd, -20, 20)) for _ in range(n)]
    malos = []
    for a, b in casos:
        if math.isnan(a) or math.isnan(b):
            esperado = 2
        else:
            esperado = -1 if a < b else (1 if a > b else 0)
        if banco.ejecutar('fpu_comparar', bits(a), bits(b)) != esperado & (2 ** 64 - 1):
            malos.append((a, b))
    comprobar(not malos, f"fpu_comparar: {len(casos)} casos (incluye +0 = -0 y NaN)"
                         + (f"; fallan {malos[:3]}" if malos else ""))


def probar_imprimir():
    from dj64.perifericos import Perifericos
    casos = [(11.180339887498949, 12, "11.180339887499"), (2.0, 3, "2.000"), (-0.5, 2, "-0.50"),
             (1.9021605831, 10, "1.9021605831"), (0.000123, 6, "0.000123"), (42.0, 0, "42"),
             (math.inf, 2, "inf"), (-math.inf, 2, "-inf"), (math.nan, 2, "NaN"),
             (5000000000.5, 12, "5000000000.500000"), (1e300, 3, "(muy grande para mostrarlo)")]
    texto = ("inicio: Cargar R0, op_a\n Cargar R1, op_b\n Llamar fpu_imprimir\n Parar\n"
             ".datos\nop_a: 0\nop_b: 0\n.incluir \"fpu.asm\"\n")
    malos = []
    for x, dec, esperado in casos:
        asm = Ensamblador()
        asm.leer_texto(texto, PROGRAMAS)
        res = asm.ensamblar(0x1000, 0x8000)
        memoria = Memoria()
        per = Perifericos(memoria, salida=lambda s: None)
        memoria.cargar_palabras(0x1000, res.palabras_codigo)
        memoria.cargar_palabras(0x8000, res.palabras_datos)
        memoria.escribir_ram(res.simbolos['op_a'], bits(x))
        memoria.escribir_ram(res.simbolos['op_b'], dec)
        cpu = CPU(memoria)
        cpu.CP = 0x1000
        cpu.correr()
        if per.pantalla.contenido != esperado:
            malos.append((x, per.pantalla.contenido, esperado))
    comprobar(not malos, f"fpu_imprimir: {len(casos)} numeros mostrados en pantalla correctamente"
                         + (f"; fallan {malos}" if malos else ""))


if __name__ == '__main__':
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 400
    rnd = random.Random(2026)
    t0 = time.time()
    banco = BancoFPU(['fpu_sumar', 'fpu_restar', 'fpu_mult', 'fpu_div',
                      'fpu_desde_entero', 'fpu_a_entero', 'fpu_comparar'])
    print("=== FPU del DJ-64 vs. IEEE 754 de doble precision ===")
    for rutina in ('fpu_sumar', 'fpu_restar', 'fpu_mult', 'fpu_div'):
        probar_binaria(banco, rutina, rnd, n)
    probar_conversiones(banco, rnd, n)
    probar_comparar(banco, rnd, n)
    probar_imprimir()
    print("\n" + "=" * 60)
    print(f"({time.time() - t0:.1f} s)")
    if fallos:
        print(f"HAY {len(fallos)} PRUEBA(S) FALLIDA(S)")
        sys.exit(1)
    print("TODAS LAS PRUEBAS DE LA FPU PASARON")
