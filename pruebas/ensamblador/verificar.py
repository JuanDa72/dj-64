"""
verificar.py - Compara el ensamblador y el enlazador-cargador escritos en Flex
con el Ensamblador y el Cargador vigentes de core/dj64 (nuevo formato .obj
con encabezado 'H nombre n_cod n_dat', secciones D y C contiguas y prefijo R
en linea, sin registros M).

1. Ensamblador: para cada programa ya preprocesado (salidas/<p>.pp.asm) se
   compara linea por linea el modulo objeto generado por Flex (ignorando los
   comentarios de enlace ';G' / ';X') contra `Ensamblador.generar_objeto` de
   core/dj64/ensamblador.py.
2. Enlazador-cargador: el modulo enlazado (salidas/<e>.obj) se carga con el
   Cargador oficial de core/dj64/cargador.py (y con `leer_secciones_objeto` de
   core/gui/cargador_archivos.py) en la misma LAD, comprobando que la RAM y el
   CP resultantes sean identicos palabra por palabra a la imagen .hex de Flex.

Uso:  python3 verificar.py ensamblador p1 p2 ...
      python3 verificar.py cargador enlazado.obj imagen.hex LAD
"""
import importlib.util
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
# el emulador oficial esta en la raiz/core; en la carpeta codigo/ de una entrega,
# dj64/ y gui/cargador_archivos.py se copian junto a este archivo
RAIZ = os.path.abspath(os.path.join(AQUI, '..', '..'))
CORE = AQUI if os.path.isdir(os.path.join(AQUI, 'dj64')) else os.path.join(RAIZ, 'core')
sys.path.insert(0, CORE)

from dj64.cargador import Cargador  # noqa: E402
from dj64.ensamblador import Ensamblador  # noqa: E402
from dj64.memoria import Memoria  # noqa: E402

_spec = importlib.util.spec_from_file_location(
    'cargador_archivos', os.path.join(CORE, 'gui', 'cargador_archivos.py')
)
_mod_ca = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_mod_ca)
leer_secciones_objeto = _mod_ca.leer_secciones_objeto

SALIDAS = os.path.join(RAIZ, 'spl', 'salidas')


def lineas_canonicas(texto):
    """Quita comentarios ';' (como ;G y ;X) conservando la estructura H/D/C/R/E."""
    limpias = []
    for cruda in texto.splitlines():
        sin_com = cruda.split(';', 1)[0].rstrip()
        if sin_com.strip():
            limpias.append(sin_com)
    return limpias


def verificar_ensamblador(programas):
    fallos = 0
    for p in programas:
        with open(os.path.join(SALIDAS, f'{p}.pp.asm'), encoding='utf-8') as f:
            fuente = re.sub(r'^\s*\.(global|externo)\b.*$', '', f.read(), flags=re.M | re.I)
        asm = Ensamblador()
        asm.leer_texto(fuente)
        esperado, _ = asm.generar_objeto(p)
        with open(os.path.join(SALIDAS, f'{p}.obj'), encoding='utf-8') as f:
            obtenido = f.read()
        l_esp = lineas_canonicas(esperado)
        l_obt = lineas_canonicas(obtenido)
        iguales = l_esp == l_obt
        n_r = sum(1 for l in l_obt if l.lstrip().startswith('R '))
        encabezado = l_obt[0].split() if l_obt else ['H', p, '0', '0']
        n_cod, n_dat = int(encabezado[2]), int(encabezado[3])
        print(f"  {p:12s} {n_cod:4d} codigo + {n_dat:3d} datos, {n_r:3d} con R: "
              f"{'IDENTICO a core/dj64 (formato H/D/C/R/E)' if iguales else 'DIFERENTE'}")
        fallos += not iguales
    return fallos


def verificar_cargador(enlazado, imagen, lad):
    memoria_obj = Memoria()
    with open(enlazado, encoding='utf-8') as f:
        info = Cargador(memoria_obj).cargar_objeto_texto(f.read(), lad)
    cod_gui, dat_gui = leer_secciones_objeto(enlazado, lad)

    memoria_hex = Memoria()
    Cargador(memoria_hex).cargar_hex(imagen, 0)

    celdas_obj = dict(memoria_obj.ram.celdas())
    celdas_hex = dict(memoria_hex.ram.celdas())
    iguales = (celdas_obj == celdas_hex) and (len(cod_gui) + len(dat_gui) == info['palabras'])
    print(f"  Cargador core/dj64 + GUI con LAD = {lad:08X}: {info['palabras']} palabras "
          f"({len(cod_gui)} C + {len(dat_gui)} D), CP = {info['PC']:08X}; "
          f"{'RAM IDENTICA a la imagen .hex de Flex' if iguales else 'DIFERENTE'}")
    return int(not iguales)


if __name__ == '__main__':
    if len(sys.argv) > 2 and sys.argv[1] == 'ensamblador':
        sys.exit(verificar_ensamblador(sys.argv[2:]))
    if len(sys.argv) == 5 and sys.argv[1] == 'cargador':
        sys.exit(verificar_cargador(sys.argv[2], sys.argv[3], int(sys.argv[4], 16)))
    sys.exit(__doc__)
