"""
compilar_ejemplos.py - Regenera, para cada programa de ejemplo del core, dentro de
ejemplos/core/<nombre>/:
    <nombre>.obj   modulo objeto reubicable (para el Cargador, opcion 3 del emulador)
    <nombre>.hex   listado hexadecimal absoluto: codigo desde 0x1000 y datos
                   contiguos al codigo (para cargar con la opcion 5 del emulador)

Ejecutar:  python3 herramientas/compilar_ejemplos.py
"""
import os
import sys

# Esta herramienta vive en herramientas/; el emulador (dj64) esta en core/ y los
# ejemplos del core en ejemplos/core/<nombre>/ (Fase 2).
AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, '..'))
CORE = os.path.join(RAIZ, 'core')
sys.path.insert(0, CORE)
EJEMPLOS_CORE = os.path.join(RAIZ, 'ejemplos', 'core')

from dj64.ensamblador import Ensamblador  # noqa: E402

for nombre in ('fibonacci', 'busqueda', 'factorial', 'perifericos', 'raiz', 'brun'):
    carpeta = os.path.join(EJEMPLOS_CORE, nombre)
    asm = Ensamblador()
    asm.leer_archivo(os.path.join(carpeta, f'{nombre}.asm'))
    texto_objeto, _ = asm.generar_objeto(nombre)
    with open(os.path.join(carpeta, f'{nombre}.obj'), 'w', encoding='utf-8') as f:
        f.write(texto_objeto)
    absoluto = asm.ensamblar(0x1000)
    with open(os.path.join(carpeta, f'{nombre}.hex'), 'w', encoding='utf-8') as f:
        f.write(f"; {nombre}: codigo desde 0x1000, datos contiguos desde "
                f"0x{absoluto.base_datos:08X}\n")
        f.write("\n".join(absoluto.lineas_hex()) + "\n")
    print(f"{nombre}: {len(absoluto.palabras_codigo)} palabras de codigo, "
          f"{len(absoluto.palabras_datos)} de datos -> ejemplos/core/{nombre}/{nombre}.obj y .hex")
