"""
compilar_ejemplos.py - Genera en programas/compilados/, para cada programa de
ejemplo:
    <nombre>.obj   modulo objeto reubicable (para el Cargador, opcion 3 del emulador)
    <nombre>.hex   listado hexadecimal absoluto: codigo desde 0x1000 y datos
                   contiguos al codigo (para cargar con la opcion 5 del emulador)

Ejecutar:  python3 compilar_ejemplos.py
"""
import os

from dj64.ensamblador import Ensamblador

AQUI = os.path.dirname(os.path.abspath(__file__))
DESTINO = os.path.join(AQUI, 'programas', 'compilados')
os.makedirs(DESTINO, exist_ok=True)

for nombre in (
    'fibonacci', 'busqueda', 'factorial', 'perifericos', 'raiz', 'brun',
    'mergesort', 'caminos_grafo', 'produccion_matricial',
):
    asm = Ensamblador()
    asm.leer_archivo(os.path.join(AQUI, 'programas', f'{nombre}.asm'))
    texto_objeto, _ = asm.generar_objeto(nombre)
    with open(os.path.join(DESTINO, f'{nombre}.obj'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(texto_objeto)
    absoluto = asm.ensamblar(0x1000)
    with open(os.path.join(DESTINO, f'{nombre}.hex'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(f"; {nombre}: codigo desde 0x1000, datos contiguos desde "
                f"0x{absoluto.base_datos:08X}\n")
        f.write("\n".join(absoluto.lineas_hex()) + "\n")
    print(f"{nombre}: {len(absoluto.palabras_codigo)} palabras de codigo, "
          f"{len(absoluto.palabras_datos)} de datos -> compilados/{nombre}.obj y .hex")
