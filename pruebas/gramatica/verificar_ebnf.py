#!/usr/bin/env python3
"""verificar_ebnf.py - Revisa que la gramatica E-BNF este completa: cada
no terminal que se usa esta definido una sola vez, y cada no terminal
definido se alcanza desde un simbolo inicial (Programa, TextoFuente o
Directiva). Uso: python3 verificar_ebnf.py [djl.ebnf]"""
import re, sys

ruta = sys.argv[1] if len(sys.argv) > 1 else 'djl.ebnf'
texto = open(ruta, encoding='utf-8').read()
texto = re.sub(r'/\*.*?\*/', ' ', texto, flags=re.S)          # comentarios
reglas = {}
for m in re.finditer(r'^([A-Za-z][A-Za-z0-9_]*)\s*::=(.*?)(?=^[A-Za-z][A-Za-z0-9_]*\s*::=|\Z)', texto, re.S | re.M):
    nombre, derecha = m.group(1), m.group(2)
    if nombre in reglas:
        sys.exit(f"{nombre} esta definido dos veces")
    sin_literales = re.sub(r"'[^']*'|\"[^\"]*\"|\[[^\]]*\]|#x[0-9A-Fa-f]+", ' ', derecha)
    reglas[nombre] = set(re.findall(r'[A-Za-z][A-Za-z0-9_]*', sin_literales))
errores = 0
for nombre, usados in reglas.items():
    for u in sorted(usados - reglas.keys()):
        print(f"no definido: {u} (se usa en {nombre})"); errores += 1
alcanzados, pendientes = set(), ['Programa', 'TextoFuente', 'Directiva']
while pendientes:
    n = pendientes.pop()
    if n in alcanzados or n not in reglas: continue
    alcanzados.add(n); pendientes.extend(reglas[n])
for n in reglas:
    if n not in alcanzados:
        print(f"inalcanzable: {n}"); errores += 1
print(f"{ruta}: {len(reglas)} no terminales, {errores} problema(s)")
sys.exit(1 if errores else 0)
