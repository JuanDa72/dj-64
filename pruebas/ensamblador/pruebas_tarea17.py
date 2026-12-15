"""
pruebas_tarea17.py - Verifica los programas de la Tarea 17, que corren en el
emulador del DJ-64 y usan el emulador de la FPU escrito en su ensamblador.

  * raiz.asm (metodo de Heron, De Euclides a Java p. 26): reproduce la
    sucesion del libro para x = 125, y0 = 10, y se compara con math.sqrt
    para varios x.
  * brun.asm (constante de Brun): la suma parcial debe ser IDENTICA bit a bit
    a la misma suma hecha en Python con la FPU real, y se comparan el numero
    de pares de primos gemelos y la estimacion corregida.

Ejecutar:  python3 pruebas_tarea17.py          (agregue 'largo' para incluir N = 10^5)
"""
import math
import os
import sys

# correr_tarea17 se movio a herramientas/ (Fase 1); se agrega esa carpeta al path.
HERRAMIENTAS = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'herramientas'))
sys.path.insert(0, HERRAMIENTAS)

from correr_tarea17 import correr_raiz, correr_brun  # noqa: E402

fallos = []


def comprobar(condicion, mensaje):
    print(f"  [{'OK' if condicion else 'FALLA'}] {mensaje}")
    if not condicion:
        fallos.append(mensaje)


def ulps(a, b):
    return abs(a - b) / math.ulp(b) if b else abs(a)


def referencia_brun(n):
    es_compuesto = bytearray([1, 1] + [0] * (n - 1))
    for i in range(2, math.isqrt(n) + 1):
        if not es_compuesto[i]:
            es_compuesto[i * i::i] = b'\x01' * len(es_compuesto[i * i::i])
    suma, pares = 0.0, 0
    for p in range(3, n - 1, 2):
        if not es_compuesto[p] and not es_compuesto[p + 2]:
            pares += 1
            suma = float(2 * p + 2) / float(p * (p + 2)) + suma
    return pares, suma


print("\n=== Raiz cuadrada por el metodo de Heron ===")
r = correr_raiz(125.0, 10.0, 4)
lineas = [l.split('=')[1].strip() for l in r['pantalla'].splitlines() if l.strip().startswith('y')]
comprobar(lineas[:4] == ['10.0000', '11.2500', '11.1806', '11.1803'],
          f"x=125, y0=10 reproduce el ejemplo del libro: {' -> '.join(lineas[:4])} ...")
casos = [125.0, 2.0, 3.0, 0.25, 0.5, 1.0, 10.0, 1e6, 1e-6, 12345.6789, 1e100, 7e-200, 1.7e308, 3e-308]
for x in casos:
    r = correr_raiz(x, 0.0)
    d = ulps(r['resultado'], math.sqrt(x))
    cercania = 'identica a' if d == 0 else ('a 1 ulp de' if d <= 1 else f'a {d:.3g} ulps de')
    comprobar(d <= 1 and r['iteraciones'] < 200,
              f"raiz({x!r}) = {r['resultado']!r} en {r['iteraciones']} iteraciones ({cercania} math.sqrt)")
r = correr_raiz(-4.0, 0.0)
comprobar(math.isnan(r['resultado']) and 'no es un numero real' in r['pantalla'], "raiz(-4): avisa que no es real (NaN)")
r = correr_raiz(0.0, 0.0)
comprobar(r['resultado'] == 0.0, "raiz(0) = 0")

print("\n=== Constante de Brun ===")
limites = [100, 1000, 10000] + ([100000] if 'largo' in sys.argv else [])
for n in limites:
    r = correr_brun(n)
    pares, suma = referencia_brun(n)
    estimacion = (0.6601618158468696 * 4.0) / math.log(n) + suma
    comprobar(r['pares'] == pares and r['suma'] == suma and ulps(r['estimacion'], estimacion) <= 2,
              f"N={n}: {r['pares']} pares, B(N)={r['suma']:.12f} (identica bit a bit), "
              f"corregida={r['estimacion']:.12f}  [{r['instrucciones']} instrucciones]")

print("\n" + "=" * 60)
if fallos:
    print(f"HAY {len(fallos)} PRUEBA(S) FALLIDA(S)")
    sys.exit(1)
print("TODAS LAS PRUEBAS DE LA TAREA 17 PASARON")
