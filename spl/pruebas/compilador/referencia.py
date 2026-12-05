#!/usr/bin/env python3
"""referencia.py - Los seis programas de prueba del compilador de DJL
escritos en Python con los mismos algoritmos y el mismo formato de salida
(print de DJL: los float con 6 decimales, los bool como true/false). Lo
que el programa DJL muestra en la pantalla del DJ-64 debe ser identico a
lo que muestra este programa (compilar_y_probar.sh, prueba 6a).

Uso: python3 referencia.py programa < programa.entrada
     (programa: euclides, estadistica, matrices, estudiantes, primos, recursion, mcd)
"""
import sys

salida = []
def p(*valores):                       # print(...) de DJL: sin salto de linea al final
    for v in valores:
        if isinstance(v, bool): salida.append('true' if v else 'false')
        elif isinstance(v, float): salida.append(f"{v:.6f}")
        else: salida.append(str(v))

def div(a, b): return int(a / b) if abs(a) < 2**52 and abs(b) < 2**52 else (abs(a) // abs(b)) * (1 if (a < 0) == (b < 0) else -1)
def mod(a, b): return a - div(a, b) * b          # como C y el DJ-64: el cociente se trunca hacia 0
entrada = sys.stdin.read().split()

def euclides():
    a = [48, 1071, 270, 17, 0, 123456789]
    b = [18, 462, 192, 5, 9, 987654321]
    bezout = [0, 0]
    def mcd(x, y):
        x, y = abs(x), abs(y)
        while y != 0: x, y = y, mod(x, y)
        return x
    def mcd_rec(x, y): return x if y == 0 else mcd_rec(y, mod(x, y))
    def extendido(x, y):
        if y == 0:
            bezout[0], bezout[1] = 1, 0
            return x
        d = extendido(y, mod(x, y))
        s, t = bezout[1], bezout[0] - div(x, y) * bezout[1]
        bezout[0], bezout[1] = s, t
        return d
    def mcm(x, y): return 0 if x == 0 or y == 0 else div(x, mcd(x, y)) * y
    p("Algoritmo de Euclides\n")
    for i in range(6):
        d = mcd(a[i], b[i])
        p("mcd(", a[i], ", ", b[i], ") = ", d)
        if mcd_rec(a[i], b[i]) != d: p("  ERROR: la version recursiva no coincide")
        p("   mcm = ", mcm(a[i], b[i]))
        d = extendido(a[i], b[i])
        p("   ", bezout[0], " * ", a[i], " + ", bezout[1], " * ", b[i], " = ", bezout[0] * a[i] + bezout[1] * b[i], '\n')
    x, y = int(entrada[0]), int(entrada[1])
    p("\nmcd(", x, ", ", y, ") paso a paso:\n")
    pasos = 0
    while y != 0:
        pasos += 1
        p("  ", x, " = ", div(x, y), " * ", y, " + ", mod(x, y), '\n')
        x, y = y, mod(x, y)
    p("mcd = ", x, " en ", pasos, " divisiones\n")

def raiz(x):
    if x <= 0.0: return 0.0
    y = x
    while True:
        anterior = y
        y = 0.5 * (y + x / y)
        if not (anterior - y > 1e-15 * y): return y

def estadistica():
    n = 10
    m = [float(t) for t in entrada[:n]]
    def media(v): 
        s = 0.0
        for x in v: s = s + x
        return s / n
    def varianza(v):
        md, s = media(v), 0.0
        for x in v: s = s + (x - md) * (x - md)
        return s / (n - 1)
    p("muestra:"); [p(" ", x) for x in m]
    s2 = varianza(m)
    p("\nmedia      = ", media(m), '\n')
    p("varianza   = ", s2, '\n')
    p("desviacion = ", raiz(s2), '\n')
    for i in range(1, n):                            # insercion
        x, j = m[i], i - 1
        while j >= 0 and m[j] > x:
            m[j + 1] = m[j]; j -= 1
        m[j + 1] = x
    p("ordenada:"); [p(" ", x) for x in m]
    p("\nminimo     = ", m[0], '\n')
    p("maximo     = ", m[n - 1], '\n')
    p("mediana    = ", m[n // 2] if n % 2 == 1 else (m[n // 2 - 1] + m[n // 2]) / 2, '\n')
    p("raiz(2)    = ", raiz(2.0), '\n')

def matrices():
    N = 3
    a = [[float(i * N + j + 1) for j in range(N)] for i in range(N)]
    b = [[1.0 / (i + j + 1) for j in range(N)] for i in range(N)]
    a[2][2] = 10.0
    def producto(x, y):
        z = [[0.0] * N for _ in range(N)]
        for i in range(N):
            for j in range(N):
                s = 0.0
                for k in range(N): s = s + x[i][k] * y[k][j]
                z[i][j] = s
        return z
    def determinante(mat):
        u = [fila[:] for fila in mat]
        det = 1.0
        for k in range(N):
            piv = k
            for i in range(k + 1, N):
                if abs(u[i][k]) > abs(u[piv][k]): piv = i
            if u[piv][k] == 0.0: return 0.0
            if piv != k:
                u[k], u[piv] = u[piv], u[k]
                det = -det
            det = det * u[k][k]
            for i in range(k + 1, N):
                f = u[i][k] / u[k][k]
                for j in range(k, N): u[i][j] = u[i][j] - f * u[k][j]
        return det
    def mostrar(mat):
        for fila in mat:
            for x in fila: p("  ", x)
            p('\n')
    c = producto(a, b)
    t = [[a[j][i] for j in range(N)] for i in range(N)]
    p("A =\n"); mostrar(a)
    p("B (Hilbert) =\n"); mostrar(b)
    p("C = A * B =\n"); mostrar(c)
    p("transpuesta de A =\n"); mostrar(t)
    p("det(A)     = ", determinante(a), '\n')
    p("det(A^T)   = ", determinante(t), '\n')
    p("det(B)     = ", determinante(b), '\n')
    p("det(A * B) = ", determinante(c), '\n')
    p("det(A) * det(B) = ", determinante(a) * determinante(b), '\n')

def estudiantes():
    CUANTOS, APROBAR = 6, 3.0
    g = [[entrada[3 * i], int(entrada[3 * i + 1]), float(entrada[3 * i + 2])] for i in range(CUANTOS)]
    cambio = True
    while cambio:                                    # burbuja, de mayor a menor nota
        cambio = False
        for i in range(CUANTOS - 1):
            if g[i][2] < g[i + 1][2]:
                g[i], g[i + 1] = g[i + 1], g[i]; cambio = True
    p("Listado ordenado por nota:\n")
    aprobados = 0
    for e in g:
        p(e[0], "  ", e[1], "  ", e[2])
        p("  aprobo\n" if e[2] >= APROBAR else "  reprobo\n")
        if e[2] >= APROBAR: aprobados += 1
    s = 0.0
    for e in g: s = s + e[2]
    p("promedio del grupo = ", s / CUANTOS, '\n')
    p("aprobados = ", aprobados, " de ", CUANTOS, '\n')
    p("codigos pares que reprobaron:")
    for e in g:
        if e[2] >= APROBAR or e[1] % 2 != 0: continue
        p(" ", e[1])
    p("\nalguien saco 5.0: ", any(e[2] == 5.0 for e in g), '\n')

def primos():
    L, LG = 2000, 100
    comp = [False] * (L + 1); comp[0] = comp[1] = True
    i = 2
    while i * i <= L:
        if not comp[i]:
            for j in range(i * i, L + 1, i): comp[j] = True
        i += 1
    pr = [n for n in range(2, L + 1) if not comp[n]]
    p("primos hasta ", L, ": ", len(pr), " (el mayor es ", pr[-1], ")\n")
    p("primeros 15:"); [p(" ", n) for n in pr[:15]]
    gem, brun = 0, 0.0
    for n in range(3, L - 1, 2):
        if not comp[n] and not comp[n + 2]:
            gem += 1; brun = brun + 1.0 / n + 1.0 / (n + 2)
    p("\npares de primos gemelos: ", gem, '\n')
    p("suma parcial de Brun B(", L, ") = ", brun, '\n')
    for n in range(4, LG + 1, 2):
        if not any(not comp[q] and not comp[n - q] for q in range(2, n // 2 + 1)):
            p("Goldbach falla en ", n, '\n')
    p("Goldbach se cumple para los pares de 4 a ", LG, '\n')

def recursion():
    sys.setrecursionlimit(10000)
    N = 12
    mov = [0]
    def factorial(n): return 1 if n <= 1 else n * factorial(n - 1)
    def fib(n): return n if n < 2 else fib(n - 1) + fib(n - 2)
    def hanoi(d, o, de, au):
        if d == 0: return
        hanoi(d - 1, o, au, de)
        mov[0] += 1
        if d == 3: p("  mover el disco 3 de ", o, " a ", de, '\n')
        hanoi(d - 1, au, de, o)
    def ack(m, n):
        if m == 0: return n + 1
        if n == 0: return ack(m - 1, 1)
        return ack(m - 1, ack(m, n - 1))
    def potencia(b, e):
        if e == 0: return 1.0
        if e < 0: return 1.0 / potencia(b, -e)
        m = potencia(b, div(e, 2))
        return m * m if e % 2 == 0 else m * m * b
    p("10! = ", factorial(10), "   20! = ", factorial(20), '\n')
    p("Fibonacci:"); [p(" ", fib(i)) for i in range(16)]
    p("\nHanoi con 5 discos:\n"); hanoi(5, 'A', 'C', 'B')
    p("  movimientos = ", mov[0], " (2^5 - 1 = ", factorial(1) * 31, ")\n")
    p("ackermann(2, 3) = ", ack(2, 3), "   ackermann(3, 3) = ", ack(3, 3), '\n')
    p("2^10 = ", potencia(2.0, 10), "   1.5^-3 = ", potencia(1.5, -3), '\n')
    p("es_par(10) = ", 10 % 2 == 0, "   es_impar(7) = ", 7 % 2 == 1, '\n')
    v, s = [], 7
    for i in range(N):
        s = (s * 37 + 11) % 101; v.append(s)
    p("arreglo:  "); [p(" ", x) for x in v]
    v.sort()
    p("\nordenado: "); [p(" ", x) for x in v]
    def buscar(x): return v.index(x) if x in v else -1
    p("\nbuscar(", v[5], ") = posicion ", buscar(v[5]), "   buscar(100) = ", buscar(100), '\n')

def mcd():
    def f(x, y):
        while y != 0: x, y = y, mod(x, y)
        return x
    p(f(1071, 462), '\n')

programas = dict(mcd=mcd, euclides=euclides, estadistica=estadistica, matrices=matrices,
                 estudiantes=estudiantes, primos=primos, recursion=recursion)
if len(sys.argv) != 2 or sys.argv[1] not in programas:
    sys.exit("uso: python3 referencia.py " + "|".join(programas) + " < entrada")
programas[sys.argv[1]]()
sys.stdout.write(''.join(salida))
