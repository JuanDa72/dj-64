"""
pruebas_tarea29.py - Suite de pruebas de la Fase 5 (Tarea 29):
Librerias reutilizables de vectores y matrices en ensamblador DJ-64.

Modelo de compilacion (decidido en el Taller 1): un programa que usa librerias
se construye por la cadena SPL de FLEX. El preprocesador de FLEX resuelve
#include/#define y une los .asm; el .obj queda autocontenido, sin .global/
.externo ni registros ;G/;X. El ensamblador de Python (core/dj64) NO resuelve
#include ni #define.

Por eso esta suite:
  - En las pruebas por rutina, las librerias (ya sin .global) se unen con el
    ensamblador de Python mediante .incluir, que es ensamblado directo de .asm
    plano, sin preprocesado.
  - En los tres problemas completos y en la inclusion conjunta, el programa pasa
    primero por el preprocesador de FLEX (y el paso de union de spl.sh) y luego
    se ensambla el .pp.asm resultante. El .obj asi obtenido es identico, palabra
    por palabra, al que produce ensamblador.l dentro de spl.sh.

Valida:
  1. Rutinas de vectores.asm:
     - vec_obtener, vec_asignar, vec_insertar, vec_eliminar,
       vec_buscar_lineal, vec_buscar_binaria, vec_mergesort,
       vec_producto_punto, vec_suma, vec_imprimir.
     - Preservacion estricta de R1..R6 (y R0 en rutinas void) y pila R7 (SP).
  2. Rutinas de matrices.asm:
     - mat_dir, mat_obtener, mat_asignar, mat_recorrer_filas,
       mat_recorrer_cols, mat_transponer, mat_multiplicar, mat_sumar,
       mat_mult_vector, mat_identidad, mat_imprimir.
     - Preservacion estricta de R1..R6 (y R0 en rutinas void) y pila R7 (SP).
  3. Tres problemas computacionales integrados con #include y el preprocesador:
     - Problema 1: Ordenamiento de lista con MergeSort + insercion y busqueda
       (mergesort.asm), en multiples escenarios, LADs y paso a paso vs completo.
     - Problema 2: Conteo de caminos de longitud k en grafo dirigido A^k
       (caminos_grafo.asm), verificando multiplicacion, recorridos y ranking.
     - Problema 3: Planificacion matricial de costos de produccion C = U*W + F
       (produccion_matricial.asm), verificando producto, transpuesta,
       producto matriz-vector, producto punto, insercion, MergeSort y busqueda.
  4. Inclusion conjunta de ambas librerias + FPU por el preprocesador de FLEX
     y deteccion de inclusiones circulares por ese mismo preprocesador.

Requiere flex y gcc para las pruebas que pasan por el preprocesador del SPL
(los tres problemas y la inclusion conjunta).

Ejecutar:  python pruebas_tarea29.py   (desde core/)
"""
import os
import random
import re
import subprocess
import sys
import tempfile

# Esta prueba vive en pruebas/ensamblador/; el emulador (dj64) sigue en core/,
# los ejemplos del core en ejemplos/core/<nombre>/ (Fase 2) y el SPL
# (preprocesador FLEX) en spl/.
AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, '..', '..'))
CORE = os.path.join(RAIZ, 'core')
sys.path.insert(0, CORE)

from dj64.cargador import Cargador  # noqa: E402
from dj64.cpu import CPU  # noqa: E402
from dj64.ensamblador import Ensamblador  # noqa: E402
from dj64.isa import MASCARA_PALABRA, a_signed64  # noqa: E402
from dj64.memoria import Memoria  # noqa: E402
from dj64.perifericos import Perifericos  # noqa: E402

EJEMPLOS_CORE = os.path.join(RAIZ, 'ejemplos', 'core')
DIR_SPL = os.path.join(RAIZ, 'spl')

# Las librerias se copian dentro de la carpeta de cada ejemplo que las usa
# (Fase 2: nada de _lib/ para el core). Aqui mapeamos cada libreria/programa a
# una carpeta de ejemplo que ya contiene sus .asm de inclusion:
#   vectores.asm   -> mergesort/ (tambien caminos_grafo/, produccion_matricial/)
#   matrices.asm   -> caminos_grafo/ (tambien produccion_matricial/)
#   fpu.asm        -> raiz/ (tambien brun/)
# Un ejemplo (mergesort, caminos_grafo, produccion_matricial) se preprocesa
# desde su propia carpeta, donde viven sus copias de vectores/matrices.
DIR_VECTORES = os.path.join(EJEMPLOS_CORE, 'mergesort')
DIR_MATRICES = os.path.join(EJEMPLOS_CORE, 'caminos_grafo')
DIR_FPU = os.path.join(EJEMPLOS_CORE, 'raiz')
# Carpeta con vectores.asm y matrices.asm juntos (para la inclusion conjunta).
DIR_VEC_MAT = os.path.join(EJEMPLOS_CORE, 'produccion_matricial')

_DIR_LIBRERIA = {
    'vectores.asm': DIR_VECTORES,
    'matrices.asm': DIR_MATRICES,
    'fpu.asm': DIR_FPU,
}

# --------------------------------------------------------------------------
# Preprocesador del SPL (FLEX).
#
# Decision de la Tarea 29: la via canonica para un programa que usa librerias
# es la cadena SPL de FLEX (spl/spl.sh). El ensamblador de Python (core/dj64)
# NO resuelve #include ni #define; eso es responsabilidad del preprocesador
# del SPL (modelo del Taller 1). Por eso, para un programa que usa #include/
# #define, estas pruebas primero lo pasan por el preprocesador de FLEX y luego
# ensamblan el .pp.asm ya unido (texto plano, sin directivas de preproceso ni
# .global) con el ensamblador de Python, que es quien da la tabla de simbolos
# para inspeccionar la RAM. El .obj asi obtenido es identico, palabra por
# palabra, al que produce ensamblador.l dentro de spl.sh.
# --------------------------------------------------------------------------
_PREPROCESADOR = os.path.join(DIR_SPL, 'preprocesador')


def _asegurar_preprocesador():
    """Compila spl/preprocesador.l con flex y gcc si falta o esta desactualizado."""
    fuente = os.path.join(DIR_SPL, 'preprocesador.l')
    if os.path.exists(_PREPROCESADOR) and os.path.getmtime(_PREPROCESADOR) >= os.path.getmtime(fuente):
        return
    yy_c = os.path.join(DIR_SPL, 'preprocesador.yy.c')
    subprocess.run(['flex', '-o', yy_c, fuente], check=True)
    subprocess.run(['gcc', '-Wall', '-Wextra', '-O2', yy_c, '-o', _PREPROCESADOR], check=True)


def _preprocesar(nombre):
    """Pasa ejemplos/core/<nombre>/<nombre>.asm por el preprocesador de FLEX y
    devuelve el .pp.asm resultante (con los #include/#define ya resueltos). El
    #include de las librerias (vectores/matrices) se resuelve porque sus copias
    viven en la misma carpeta del ejemplo (Fase 2)."""
    _asegurar_preprocesador()
    carpeta = os.path.join(EJEMPLOS_CORE, nombre)
    entrada = os.path.join(carpeta, f"{nombre}.asm")
    with tempfile.NamedTemporaryFile('r', suffix='.pp.asm', delete=False) as tmp:
        salida = tmp.name
    try:
        res = subprocess.run([_PREPROCESADOR, "-I", carpeta, entrada, salida],
                             capture_output=True, text=True)
        if res.returncode != 0:
            raise RuntimeError(f"preprocesador fallo en {nombre}.asm:\n{res.stderr}")
        with open(salida, encoding='utf-8') as f:
            return f.read()
    finally:
        os.unlink(salida)

SENTINELAS = {
    1: 0x1111222233334444,
    2: 0x2222333344445555,
    3: 0x3333444455556666,
    4: 0x4444555566667777,
    5: 0x5555666677778888,
    6: 0x6666777788889999,
}

fallos = []


def comprobar(condicion, mensaje):
    print(f"  [{'OK' if condicion else 'FALLA'}] {mensaje}")
    if not condicion:
        fallos.append(mensaje)


def _ejecutar_rutina(rutina, libreria, *, regs=None, datos_extra="", max_pasos=2_000_000,
                     preservar_r0=False):
    """Ensambla y ejecuta una llamada aislada a `rutina`, verificando R7 y R1..R6."""
    regs = dict(regs or {})
    carga_regs = []
    for r in range(6, -1, -1):
        val = regs.get(r, SENTINELAS.get(r, 0x777788889999AAAA))
        carga_regs.append(f"Cargar R{r}, arg_r{r}")
    cuerpo = "\n        ".join(carga_regs)
    fuente = (
        f"inicio:\n"
        f"        {cuerpo}\n"
        f"        Llamar {rutina}\n"
        f"        Almacenar R0, ret_r0\n"
        f"        Parar\n"
        f".datos\n"
        + "\n".join(
            f"arg_r{r}: {regs.get(r, SENTINELAS.get(r, 0x777788889999AAAA))}"
            for r in range(7)
        )
        + f"\nret_r0: 0\n{datos_extra}\n.incluir \"{libreria}\"\n"
    )
    asm = Ensamblador()
    asm.leer_texto(fuente, _DIR_LIBRERIA[libreria])
    obj, res = asm.generar_objeto("test_rutina")

    mem = Memoria()
    per = Perifericos(mem, salida=lambda s: None)
    cpu = CPU(mem)
    Cargador(mem, cpu).cargar_objeto_texto(obj, 0x1000)

    # Resolver simbolos con LAD=0x1000 si hay referencias simbolicas en arg_r*
    simbolos = {k: 0x1000 + v for k, v in res.simbolos.items()}
    return {
        'mem': mem,
        'per': per,
        'cpu': cpu,
        'simbolos': simbolos,
        'max_pasos': max_pasos,
        'preservar_r0': preservar_r0,
        'regs': regs,
        'rutina': rutina,
    }


def _correr_env(env):
    mem, cpu, s = env['mem'], env['cpu'], env['simbolos']
    cpu.correr(env['max_pasos'])
    if not cpu.detenida or cpu.mensaje:
        raise RuntimeError(f"{env['rutina']} fallo en ejecucion: {cpu.mensaje}")
    if cpu.R[7] != CPU.SP_INICIAL:
        raise AssertionError(
            f"{env['rutina']} no preservo R7 (SP): quedo en 0x{cpu.R[7]:X}"
        )
    for r in range(1, 7):
        esperado = env['regs'].get(r, SENTINELAS[r]) & MASCARA_PALABRA
        if cpu.R[r] != esperado:
            raise AssertionError(
                f"{env['rutina']} altero R{r}: 0x{cpu.R[r]:X} != 0x{esperado:X}"
            )
    if env['preservar_r0']:
        r0_esp = env['regs'].get(0, 0x777788889999AAAA) & MASCARA_PALABRA
        if cpu.R[0] != r0_esp:
            raise AssertionError(
                f"{env['rutina']} (void) altero R0: 0x{cpu.R[0]:X} != 0x{r0_esp:X}"
            )
    return a_signed64(mem.leer_ram(s['ret_r0']))


def _poner_vector(mem, base, datos):
    for i, v in enumerate(datos):
        mem.escribir_ram(base + i, v & MASCARA_PALABRA)


def _leer_vector(mem, base, n):
    return [a_signed64(mem.leer_ram(base + i)) for i in range(n)]


# ------------------------------------------------------------------ 1. vectores.asm
def pruebas_vectores():
    print("\n=== 1. Libreria de Vectores (vectores.asm) ===")
    datos_buf = "vec: " + ", ".join(["0"] * 60) + "\nvec_b: " + ", ".join(["0"] * 20)

    # vec_obtener y vec_asignar
    env = _ejecutar_rutina("vec_obtener", "vectores.asm", datos_extra=datos_buf)
    base = env['simbolos']['vec']
    _poner_vector(env['mem'], base, [10, -25, 30, 42])
    ok_obt = True
    for idx, esp in ((0, 10), (1, -25), (3, 42), (-1, 0), (4, 0)):
        env2 = _ejecutar_rutina("vec_obtener", "vectores.asm",
                                regs={0: 0, 1: 4, 2: idx}, datos_extra=datos_buf)
        b2 = env2['simbolos']['vec']
        _poner_vector(env2['mem'], b2, [10, -25, 30, 42])
        env2['mem'].escribir_ram(env2['simbolos']['arg_r0'], b2)
        env2['regs'][0] = b2
        ok_obt &= (_correr_env(env2) == esp)
    comprobar(ok_obt, "vec_obtener: indices validos y fuera de rango conservan R1..R6 y R7")

    ok_asg = True
    for idx, val, ret_esp, vec_esp in (
        (2, -99, 0, [10, -25, -99, 42]),
        (4, 777, -1, [10, -25, 30, 42]),
        (-1, 777, -1, [10, -25, 30, 42]),
    ):
        env2 = _ejecutar_rutina("vec_asignar", "vectores.asm",
                                regs={0: 0, 1: 4, 2: idx, 3: val}, datos_extra=datos_buf)
        b2 = env2['simbolos']['vec']
        _poner_vector(env2['mem'], b2, [10, -25, 30, 42])
        env2['mem'].escribir_ram(env2['simbolos']['arg_r0'], b2)
        env2['regs'][0] = b2
        ret = _correr_env(env2)
        ok_asg &= (ret == ret_esp and _leer_vector(env2['mem'], b2, 4) == vec_esp)
    comprobar(ok_asg, "vec_asignar: escritura por indice y deteccion de fuera de rango")

    # vec_insertar y vec_eliminar
    ok_ins = True
    casos_ins = [
        ([], 0, 99, 1, [99]),
        ([10, 20, 30], 0, 5, 4, [5, 10, 20, 30]),
        ([10, 20, 30], 1, 15, 4, [10, 15, 20, 30]),
        ([10, 20, 30], 3, 40, 4, [10, 20, 30, 40]),
        ([10, 20, 30], -1, 7, -1, [10, 20, 30]),
        ([10, 20, 30], 4, 7, -1, [10, 20, 30]),
    ]
    for arr, pos, val, n_esp, arr_esp in casos_ins:
        env2 = _ejecutar_rutina("vec_insertar", "vectores.asm",
                                regs={0: 0, 1: len(arr), 2: pos, 3: val}, datos_extra=datos_buf)
        b2 = env2['simbolos']['vec']
        _poner_vector(env2['mem'], b2, arr)
        env2['mem'].escribir_ram(env2['simbolos']['arg_r0'], b2)
        ret = _correr_env(env2)
        ok_ins &= (ret == n_esp and _leer_vector(env2['mem'], b2, len(arr_esp)) == arr_esp)
    comprobar(ok_ins, "vec_insertar: inicio, medio, final, vector vacio e indices invalidos")

    ok_eli = True
    casos_eli = [
        ([10], 0, 0, []),
        ([10, 20, 30, 40], 0, 3, [20, 30, 40]),
        ([10, 20, 30, 40], 2, 3, [10, 20, 40]),
        ([10, 20, 30, 40], 3, 3, [10, 20, 30]),
        ([10, 20], 2, -1, [10, 20]),
        ([], 0, -1, []),
    ]
    for arr, pos, n_esp, arr_esp in casos_eli:
        env2 = _ejecutar_rutina("vec_eliminar", "vectores.asm",
                                regs={0: 0, 1: len(arr), 2: pos}, datos_extra=datos_buf)
        b2 = env2['simbolos']['vec']
        _poner_vector(env2['mem'], b2, arr)
        env2['mem'].escribir_ram(env2['simbolos']['arg_r0'], b2)
        ret = _correr_env(env2)
        ok_eli &= (ret == n_esp and _leer_vector(env2['mem'], b2, len(arr_esp)) == arr_esp)
    comprobar(ok_eli, "vec_eliminar: inicio, medio, final, unico elemento e invalidos")

    # vec_buscar_lineal y vec_buscar_binaria
    ok_busq = True
    arr_busq = [-20, -5, 0, 3, 7, 7, 15, 42, 100]
    for clave in [-20, 0, 7, 100, -99, 8, 500]:
        esp_lin = arr_busq.index(clave) if clave in arr_busq else -1
        env_l = _ejecutar_rutina("vec_buscar_lineal", "vectores.asm",
                                 regs={0: 0, 1: len(arr_busq), 2: clave}, datos_extra=datos_buf)
        bl = env_l['simbolos']['vec']
        _poner_vector(env_l['mem'], bl, arr_busq)
        env_l['mem'].escribir_ram(env_l['simbolos']['arg_r0'], bl)
        ok_busq &= (_correr_env(env_l) == esp_lin)

        env_b = _ejecutar_rutina("vec_buscar_binaria", "vectores.asm",
                                 regs={0: 0, 1: len(arr_busq), 2: clave}, datos_extra=datos_buf)
        bb = env_b['simbolos']['vec']
        _poner_vector(env_b['mem'], bb, arr_busq)
        env_b['mem'].escribir_ram(env_b['simbolos']['arg_r0'], bb)
        idx_b = _correr_env(env_b)
        if clave in arr_busq:
            ok_busq &= (0 <= idx_b < len(arr_busq) and arr_busq[idx_b] == clave)
        else:
            ok_busq &= (idx_b == -1)
    comprobar(ok_busq, "vec_buscar_lineal y vec_buscar_binaria: presentes, duplicados y ausentes")

    # vec_mergesort (borde, repetidos, invertidos, aleatorios)
    rnd = random.Random(29)
    casos_ms = [
        [],
        [42],
        [2, 1],
        [1, 2],
        [5, 5, 5, 5, 5],
        [9, 8, 7, 6, 5, 4, 3, 2, 1, 0, -1, -2],
        [3, -10, 0, 3, -10, 100, 7, -1, 50, 7, 2],
        [rnd.randint(-1000, 1000) for _ in range(45)],
    ]
    ok_ms = True
    for arr in casos_ms:
        env_m = _ejecutar_rutina("vec_mergesort", "vectores.asm",
                                 regs={0: 0, 1: len(arr)}, datos_extra=datos_buf,
                                 preservar_r0=True)
        bm = env_m['simbolos']['vec']
        _poner_vector(env_m['mem'], bm, arr)
        env_m['mem'].escribir_ram(env_m['simbolos']['arg_r0'], bm)
        env_m['regs'][0] = bm
        _correr_env(env_m)
        obt = _leer_vector(env_m['mem'], bm, len(arr))
        if obt != sorted(arr):
            ok_ms = False
            print(f"    Fallo MergeSort: {arr} -> {obt}")
    comprobar(ok_ms, f"vec_mergesort: {len(casos_ms)} casos (incl. 45 aleatorios) con pila R7 intacta")

    # vec_producto_punto, vec_suma y vec_imprimir (incluye -2^63)
    env_pp = _ejecutar_rutina("vec_producto_punto", "vectores.asm",
                              regs={0: 0, 1: 0, 2: 4}, datos_extra=datos_buf)
    ba, bb = env_pp['simbolos']['vec'], env_pp['simbolos']['vec_b']
    _poner_vector(env_pp['mem'], ba, [2, -3, 5, 7])
    _poner_vector(env_pp['mem'], bb, [4, 10, -1, 0])
    env_pp['mem'].escribir_ram(env_pp['simbolos']['arg_r0'], ba)
    env_pp['mem'].escribir_ram(env_pp['simbolos']['arg_r1'], bb)
    env_pp['regs'][1] = bb
    comprobar(_correr_env(env_pp) == -27, "vec_producto_punto: [2,-3,5,7].[4,10,-1,0] = -27")

    env_sm = _ejecutar_rutina("vec_suma", "vectores.asm",
                              regs={0: 0, 1: 5}, datos_extra=datos_buf)
    bs = env_sm['simbolos']['vec']
    _poner_vector(env_sm['mem'], bs, [10, -3, 0, 25, -2])
    env_sm['mem'].escribir_ram(env_sm['simbolos']['arg_r0'], bs)
    comprobar(_correr_env(env_sm) == 30, "vec_suma: sum([10,-3,0,25,-2]) = 30")

    env_imp = _ejecutar_rutina("vec_imprimir", "vectores.asm",
                               regs={0: 0, 1: 4}, datos_extra=datos_buf, preservar_r0=True)
    bi = env_imp['simbolos']['vec']
    _poner_vector(env_imp['mem'], bi, [0, -42, 12345, -(2 ** 63)])
    env_imp['mem'].escribir_ram(env_imp['simbolos']['arg_r0'], bi)
    env_imp['regs'][0] = bi
    _correr_env(env_imp)
    comprobar(env_imp['per'].pantalla.contenido == "[0, -42, 12345, -9223372036854775808]\n",
              f"vec_imprimir: formato exacto con 0, negativos y -2^63")


# ------------------------------------------------------------------ 2. matrices.asm
def pruebas_matrices():
    print("\n=== 2. Libreria de Matrices (matrices.asm) ===")
    datos_mat = (
        "mat_a: " + ", ".join(["0"] * 30) + "\n"
        "mat_b: " + ", ".join(["0"] * 30) + "\n"
        "mat_c: " + ", ".join(["0"] * 30) + "\n"
        "vec_x: " + ", ".join(["0"] * 10) + "\n"
        "vec_y: " + ", ".join(["0"] * 10)
    )

    # mat_dir, mat_asignar, mat_obtener
    env = _ejecutar_rutina("mat_asignar", "matrices.asm",
                           regs={0: 0, 1: 4, 2: 2, 3: 3, 4: -77}, datos_extra=datos_mat,
                           preservar_r0=True)
    ba = env['simbolos']['mat_a']
    env['mem'].escribir_ram(env['simbolos']['arg_r0'], ba)
    env['regs'][0] = ba
    _correr_env(env)
    ok_idx = (a_signed64(env['mem'].leer_ram(ba + 2 * 4 + 3)) == -77)

    env_o = _ejecutar_rutina("mat_obtener", "matrices.asm",
                             regs={0: 0, 1: 4, 2: 2, 3: 3}, datos_extra=datos_mat)
    bo = env_o['simbolos']['mat_a']
    _poner_vector(env_o['mem'], bo, list(range(1, 13)))
    env_o['mem'].escribir_ram(env_o['simbolos']['arg_r0'], bo)
    ok_idx &= (_correr_env(env_o) == 12)

    env_d = _ejecutar_rutina("mat_dir", "matrices.asm",
                             regs={0: 0, 1: 5, 2: 2, 3: 4}, datos_extra=datos_mat)
    bd = env_d['simbolos']['mat_a']
    env_d['mem'].escribir_ram(env_d['simbolos']['arg_r0'], bd)
    ok_idx &= (_correr_env(env_d) == bd + 2 * 5 + 4)
    comprobar(ok_idx, "mat_dir, mat_asignar y mat_obtener sobre matrices rectangulares")

    # mat_recorrer_filas, mat_recorrer_cols y mat_transponer (2x3)
    m2x3 = [1, 2, 3,
            4, 5, 6]
    env_rf = _ejecutar_rutina("mat_recorrer_filas", "matrices.asm",
                              regs={0: 0, 1: 2, 2: 3, 3: 0}, datos_extra=datos_mat)
    ba, bc = env_rf['simbolos']['mat_a'], env_rf['simbolos']['mat_c']
    _poner_vector(env_rf['mem'], ba, m2x3)
    env_rf['mem'].escribir_ram(env_rf['simbolos']['arg_r0'], ba)
    env_rf['mem'].escribir_ram(env_rf['simbolos']['arg_r3'], bc)
    env_rf['regs'][3] = bc
    suma_f = _correr_env(env_rf)
    seq_f = _leer_vector(env_rf['mem'], bc, 6)

    env_rc = _ejecutar_rutina("mat_recorrer_cols", "matrices.asm",
                              regs={0: 0, 1: 2, 2: 3, 3: 0}, datos_extra=datos_mat)
    ba, bc = env_rc['simbolos']['mat_a'], env_rc['simbolos']['mat_c']
    _poner_vector(env_rc['mem'], ba, m2x3)
    env_rc['mem'].escribir_ram(env_rc['simbolos']['arg_r0'], ba)
    env_rc['mem'].escribir_ram(env_rc['simbolos']['arg_r3'], bc)
    env_rc['regs'][3] = bc
    suma_c = _correr_env(env_rc)
    seq_c = _leer_vector(env_rc['mem'], bc, 6)

    # Tambien con dest=0 (solo suma, sin escribir RAM[0])
    env_rc0 = _ejecutar_rutina("mat_recorrer_cols", "matrices.asm",
                               regs={0: 0, 1: 2, 2: 3, 3: 0}, datos_extra=datos_mat)
    _poner_vector(env_rc0['mem'], env_rc0['simbolos']['mat_a'], m2x3)
    env_rc0['mem'].escribir_ram(env_rc0['simbolos']['arg_r0'], env_rc0['simbolos']['mat_a'])
    suma_c0 = _correr_env(env_rc0)

    comprobar(
        suma_f == 21 and suma_c == 21 and suma_c0 == 21
        and seq_f == [1, 2, 3, 4, 5, 6]
        and seq_c == [1, 4, 2, 5, 3, 6]
        and env_rc0['mem'].leer_ram(0) == 0,
        "mat_recorrer_filas y mat_recorrer_cols: orden exacto, suma=21 y dest=0 seguro"
    )

    env_tr = _ejecutar_rutina("mat_transponer", "matrices.asm",
                              regs={0: 0, 1: 0, 2: 2, 3: 3}, datos_extra=datos_mat,
                              preservar_r0=True)
    ba, bc = env_tr['simbolos']['mat_a'], env_tr['simbolos']['mat_c']
    _poner_vector(env_tr['mem'], ba, m2x3)
    env_tr['mem'].escribir_ram(env_tr['simbolos']['arg_r0'], ba)
    env_tr['mem'].escribir_ram(env_tr['simbolos']['arg_r1'], bc)
    env_tr['regs'][0], env_tr['regs'][1] = ba, bc
    _correr_env(env_tr)
    comprobar(_leer_vector(env_tr['mem'], bc, 6) == [1, 4, 2, 5, 3, 6],
              "mat_transponer: (2x3) -> (3x2)")

    # mat_multiplicar: (2x3) * (3x4) -> (2x4)
    A = [[1, -2, 3],
         [4,  0, -1]]
    B = [[ 2, 1,  0, -3],
         [-1, 5,  2,  4],
         [ 3, 0, -2,  1]]
    C_esp = [
        sum(A[i][k] * B[k][j] for k in range(3))
        for i in range(2) for j in range(4)
    ]
    env_mul = _ejecutar_rutina("mat_multiplicar", "matrices.asm",
                               regs={0: 0, 1: 0, 2: 0, 3: 2, 4: 3, 5: 4},
                               datos_extra=datos_mat, preservar_r0=True)
    ba, bb, bc = env_mul['simbolos']['mat_a'], env_mul['simbolos']['mat_b'], env_mul['simbolos']['mat_c']
    _poner_vector(env_mul['mem'], ba, [v for fila in A for v in fila])
    _poner_vector(env_mul['mem'], bb, [v for fila in B for v in fila])
    env_mul['mem'].escribir_ram(env_mul['simbolos']['arg_r0'], ba)
    env_mul['mem'].escribir_ram(env_mul['simbolos']['arg_r1'], bb)
    env_mul['mem'].escribir_ram(env_mul['simbolos']['arg_r2'], bc)
    env_mul['regs'][0], env_mul['regs'][1], env_mul['regs'][2] = ba, bb, bc
    _correr_env(env_mul)
    comprobar(_leer_vector(env_mul['mem'], bc, 8) == C_esp,
              f"mat_multiplicar: (2x3)*(3x4) = {C_esp} con pila R7 intacta")

    # mat_sumar, mat_mult_vector, mat_identidad, mat_imprimir
    env_sm = _ejecutar_rutina("mat_sumar", "matrices.asm",
                              regs={0: 0, 1: 0, 2: 0, 3: 2, 4: 3},
                              datos_extra=datos_mat, preservar_r0=True)
    ba, bb, bc = env_sm['simbolos']['mat_a'], env_sm['simbolos']['mat_b'], env_sm['simbolos']['mat_c']
    _poner_vector(env_sm['mem'], ba, [1, 2, 3, 4, 5, 6])
    _poner_vector(env_sm['mem'], bb, [10, -2, 0, -4, 5, 14])
    env_sm['mem'].escribir_ram(env_sm['simbolos']['arg_r0'], ba)
    env_sm['mem'].escribir_ram(env_sm['simbolos']['arg_r1'], bb)
    env_sm['mem'].escribir_ram(env_sm['simbolos']['arg_r2'], bc)
    env_sm['regs'][0], env_sm['regs'][1], env_sm['regs'][2] = ba, bb, bc
    _correr_env(env_sm)
    comprobar(_leer_vector(env_sm['mem'], bc, 6) == [11, 0, 3, 0, 10, 20],
              "mat_sumar: C = A + B exacta")

    env_mv = _ejecutar_rutina("mat_mult_vector", "matrices.asm",
                              regs={0: 0, 1: 0, 2: 0, 3: 2, 4: 3},
                              datos_extra=datos_mat, preservar_r0=True)
    ba, bx, by = env_mv['simbolos']['mat_a'], env_mv['simbolos']['vec_x'], env_mv['simbolos']['vec_y']
    _poner_vector(env_mv['mem'], ba, [2, -1, 3, 0, 4, -2])
    _poner_vector(env_mv['mem'], bx, [5, 2, -1])
    env_mv['mem'].escribir_ram(env_mv['simbolos']['arg_r0'], ba)
    env_mv['mem'].escribir_ram(env_mv['simbolos']['arg_r1'], bx)
    env_mv['mem'].escribir_ram(env_mv['simbolos']['arg_r2'], by)
    env_mv['regs'][0], env_mv['regs'][1], env_mv['regs'][2] = ba, bx, by
    _correr_env(env_mv)
    comprobar(_leer_vector(env_mv['mem'], by, 2) == [5, 10],
              "mat_mult_vector: (2x3) * [5,2,-1] = [5, 10]")

    env_id = _ejecutar_rutina("mat_identidad", "matrices.asm",
                              regs={0: 0, 1: 3}, datos_extra=datos_mat, preservar_r0=True)
    ba = env_id['simbolos']['mat_a']
    env_id['mem'].escribir_ram(env_id['simbolos']['arg_r0'], ba)
    env_id['regs'][0] = ba
    _correr_env(env_id)
    comprobar(_leer_vector(env_id['mem'], ba, 9) == [1, 0, 0, 0, 1, 0, 0, 0, 1],
              "mat_identidad: I_3")

    env_mi = _ejecutar_rutina("mat_imprimir", "matrices.asm",
                              regs={0: 0, 1: 2, 2: 3}, datos_extra=datos_mat, preservar_r0=True)
    ba = env_mi['simbolos']['mat_a']
    _poner_vector(env_mi['mem'], ba, [1, -2, 3, 4, 0, -5])
    env_mi['mem'].escribir_ram(env_mi['simbolos']['arg_r0'], ba)
    env_mi['regs'][0] = ba
    _correr_env(env_mi)
    comprobar(env_mi['per'].pantalla.contenido == "| 1 -2 3 |\n| 4 0 -5 |\n",
              "mat_imprimir: formato de filas en pantalla MMIO")


# ------------------------------------------------------------------ 3. Problemas computacionales
def _cargar_y_correr_prog(nombre, lad=0x1000, setup_fn=None, paso_a_paso=False):
    # Via canonica: el preprocesador de FLEX resuelve #include/#define y une las
    # librerias; el ensamblador de Python ensambla ese .pp.asm ya plano (que da
    # la tabla de simbolos para inspeccionar la RAM). El .obj resultante es
    # identico al que produce ensamblador.l en spl.sh.
    asm = Ensamblador()
    asm.leer_texto(_preprocesar(nombre), os.path.join(EJEMPLOS_CORE, nombre))
    obj, rel = asm.generar_objeto(nombre)
    mem = Memoria()
    per = Perifericos(mem, salida=lambda s: None)
    cpu = CPU(mem)
    info = Cargador(mem, cpu).cargar_objeto_texto(obj, lad)
    sims = {k: lad + v for k, v in rel.simbolos.items()}
    if setup_fn:
        setup_fn(mem, sims)
    if paso_a_paso:
        while not cpu.detenida and cpu.pasos < 500_000:
            cpu.paso()
    else:
        cpu.correr(500_000)
    assert cpu.detenida and not cpu.mensaje, f"{nombre}: fallo ({cpu.mensaje})"
    assert cpu.R[7] == CPU.SP_INICIAL, f"{nombre}: R7={cpu.R[7]:X}"
    return mem, per, cpu, sims, info


def prueba_problema_mergesort():
    print("\n=== 3a. Problema 1: MergeSort + Insercion + Busqueda (mergesort.asm) ===")
    inicial = [38, -5, 27, 43, 3, -5, 9, 82, 10]
    tras_ins = inicial[:4] + [15] + inicial[4:]
    ordenada = sorted(tras_ins)

    for lad in (0x1000, 0x4000, 0x8123):
        mem, per, cpu, s, info = _cargar_y_correr_prog("mergesort", lad=lad)
        n_fin = a_signed64(mem.leer_ram(s['n_actual']))
        lista_fin = _leer_vector(mem, s['lista'], n_fin)
        ok = (
            info['PC'] == lad
            and n_fin == 10
            and a_signed64(mem.leer_ram(s['suma_total'])) == sum(tras_ins)
            and lista_fin == ordenada
            and a_signed64(mem.leer_ram(s['idx_bin_ok'])) == ordenada.index(27)
            and a_signed64(mem.leer_ram(s['idx_bin_no'])) == -1
            and a_signed64(mem.leer_ram(s['idx_lin_ok'])) == ordenada.index(27)
            and a_signed64(cpu.R[0]) == ordenada.index(27)
            and "Lista ordenada: [-5, -5, 3, 9, 10, 15, 27, 38, 43, 82]\n" in per.pantalla.contenido
        )
        comprobar(ok, f"mergesort.asm en LAD=0x{lad:X}: ordenamiento, insercion, busqueda y pantalla OK")

    # Paso a paso vs completo con datos modificados en RAM
    def caso_extra(mem, s):
        datos = [100, -1, 50, -1, 0, 7, 3, 99, -50, 12]
        mem.escribir_ram(s['n_actual'], len(datos))
        mem.escribir_ram(s['pos_ins'], 0)
        mem.escribir_ram(s['val_ins'], 42)
        mem.escribir_ram(s['clave_ok'], 42)
        _poner_vector(mem, s['lista'], datos)

    m_full, _, c_full, s_full, _ = _cargar_y_correr_prog("mergesort", setup_fn=caso_extra, paso_a_paso=False)
    m_step, _, c_step, s_step, _ = _cargar_y_correr_prog("mergesort", setup_fn=caso_extra, paso_a_paso=True)
    esp_ord = sorted([42, 100, -1, 50, -1, 0, 7, 3, 99, -50, 12])
    comprobar(
        _leer_vector(m_full, s_full['lista'], 11) == esp_ord
        and _leer_vector(m_step, s_step['lista'], 11) == esp_ord
        and c_full.pasos == c_step.pasos
        and tuple(c_full.R) == tuple(c_step.R),
        f"mergesort paso a paso vs completo ({c_full.pasos} pasos) identicos"
    )


def _mat_mul_py(A, B):
    n = len(A)
    return [
        [sum(A[i][k] * B[k][j] for k in range(n)) for j in range(n)]
        for i in range(n)
    ]


def _mat_pow_py(A, k):
    n = len(A)
    res = [[1 if i == j else 0 for j in range(n)] for i in range(n)]
    for _ in range(k):
        res = _mat_mul_py(res, A)
    return res


def prueba_problema_caminos_grafo():
    print("\n=== 3b. Problema 2: Caminos de longitud K en grafo A^K (caminos_grafo.asm) ===")
    A = [
        [0, 1, 1, 0],
        [0, 0, 1, 1],
        [1, 0, 0, 1],
        [0, 1, 0, 0],
    ]
    for k, lad in ((3, 0x1000), (0, 0x2500), (5, 0x5000)):
        ak = _mat_pow_py(A, k)
        ak_filas = [v for row in ak for v in row]
        ak_cols = [ak[i][j] for j in range(4) for i in range(4)]
        salidas = [sum(row) for row in ak]
        ranking = sorted(salidas)
        total = sum(salidas)

        def setup(mem, s, kval=k):
            mem.escribir_ram(s['k_pasos'], kval)

        mem, per, cpu, s, _ = _cargar_y_correr_prog("caminos_grafo", lad=lad, setup_fn=setup)
        ok = (
            _leer_vector(mem, s['mat_res'], 16) == ak_filas
            and _leer_vector(mem, s['rec_filas'], 16) == ak_filas
            and _leer_vector(mem, s['rec_cols'], 16) == ak_cols
            and a_signed64(mem.leer_ram(s['total_filas'])) == total
            and a_signed64(mem.leer_ram(s['total_cols'])) == total
            and _leer_vector(mem, s['vec_salidas'], 4) == salidas
            and _leer_vector(mem, s['vec_ranking'], 4) == ranking
            and a_signed64(cpu.R[0]) == total
        )
        comprobar(ok, f"caminos_grafo.asm K={k} en LAD=0x{lad:X}: A^{k} total={total}, salidas={salidas}")

    m1, _, c1, s1, _ = _cargar_y_correr_prog("caminos_grafo", paso_a_paso=False)
    m2, _, c2, s2, _ = _cargar_y_correr_prog("caminos_grafo", paso_a_paso=True)
    comprobar(
        c1.pasos == c2.pasos and _leer_vector(m1, s1['mat_res'], 16) == _leer_vector(m2, s2['mat_res'], 16),
        f"caminos_grafo paso a paso vs completo ({c1.pasos} pasos) identicos"
    )


def prueba_problema_produccion_matricial():
    print("\n=== 3c. Problema 3: Produccion Matricial C = U*W + F (produccion_matricial.asm) ===")
    U = [[2, 1, 0, 3], [1, 4, 2, 1], [3, 0, 5, 2]]
    W = [[10, 12, 9], [5, 4, 6], [8, 7, 9], [3, 5, 4]]
    F = [[15, 10, 20], [12, 18, 10], [25, 15, 12]]
    d = [10, 5, 8]
    UW = [[sum(U[i][k] * W[k][j] for k in range(4)) for j in range(3)] for i in range(3)]
    C = [[UW[i][j] + F[i][j] for j in range(3)] for i in range(3)]
    CT = [[C[j][i] for j in range(3)] for i in range(3)]
    totales = [sum(CT[p][i] * d[i] for i in range(3)) for p in range(3)]

    for contingencia, lad in ((950, 0x1000), (1615, 0x6000)):
        ord_esp = sorted(totales + [contingencia])
        def setup(mem, s, val=contingencia):
            mem.escribir_ram(s['costo_contingencia'], val)

        mem, per, cpu, s, _ = _cargar_y_correr_prog("produccion_matricial", lad=lad, setup_fn=setup)
        ok = (
            _leer_vector(mem, s['mat_UW'], 9) == [v for r in UW for v in r]
            and _leer_vector(mem, s['mat_C'], 9) == [v for r in C for v in r]
            and _leer_vector(mem, s['mat_CT'], 9) == [v for r in CT for v in r]
            and a_signed64(mem.leer_ram(s['pp_prov0'])) == totales[0]
            and a_signed64(mem.leer_ram(s['n_costos'])) == 4
            and _leer_vector(mem, s['vec_totales'], 4) == ord_esp
            and a_signed64(mem.leer_ram(s['costo_minimo'])) == ord_esp[0]
            and a_signed64(mem.leer_ram(s['idx_contingencia'])) == ord_esp.index(contingencia)
            and a_signed64(cpu.R[0]) == ord_esp[0]
        )
        comprobar(ok, f"produccion_matricial.asm (contingencia={contingencia}) LAD=0x{lad:X}: "
                      f"costos={ord_esp}, minimo={ord_esp[0]}")

    m1, _, c1, s1, _ = _cargar_y_correr_prog("produccion_matricial", paso_a_paso=False)
    m2, _, c2, s2, _ = _cargar_y_correr_prog("produccion_matricial", paso_a_paso=True)
    comprobar(
        c1.pasos == c2.pasos and _leer_vector(m1, s1['vec_totales'], 4) == _leer_vector(m2, s2['vec_totales'], 4),
        f"produccion_matricial paso a paso vs completo ({c1.pasos} pasos) identicos"
    )


def _preprocesar_texto(fuente, nombre_base):
    """Escribe `fuente` como un .asm temporal en una carpeta de ejemplo que
    contiene vectores.asm y matrices.asm (para que los #include relativos
    resuelvan), lo pasa por el preprocesador de FLEX con -I a la carpeta de
    fpu.asm, y aplica el paso de union de spl.sh (quitar las lineas
    .global/.externo). Devuelve el .asm plano listo para ensamblar."""
    _asegurar_preprocesador()
    entrada = os.path.join(DIR_VEC_MAT, f"_{nombre_base}_tmp.asm")
    with tempfile.NamedTemporaryFile('r', suffix='.pp.asm', delete=False) as tmp:
        salida = tmp.name
    try:
        with open(entrada, 'w', encoding='utf-8') as f:
            f.write(fuente)
        res = subprocess.run([_PREPROCESADOR, "-I", DIR_VEC_MAT, "-I", DIR_FPU,
                              entrada, salida],
                             capture_output=True, text=True)
        if res.returncode != 0:
            raise RuntimeError(f"preprocesador fallo:\n{res.stderr}")
        with open(salida, encoding='utf-8') as f:
            texto = f.read()
    finally:
        os.unlink(salida)
        if os.path.exists(entrada):
            os.unlink(entrada)
    # paso de union de spl.sh: quitar .global / .externo (solo sirven para
    # enlazar modulos por separado; el modelo del Taller 1 une los .asm).
    lineas = []
    for linea in texto.splitlines():
        if re.match(r'\s*\.(global|externo)(\s|$)', linea, re.IGNORECASE):
            lineas.append('')          # linea vacia para conservar la numeracion
        else:
            lineas.append(linea)
    return "\n".join(lineas) + "\n"


# ------------------------------------------------------------------ 4. Preprocesador / inclusion conjunta
def pruebas_preprocesador_inclusion():
    print("\n=== 4. Preprocesador e inclusion conjunta de librerias ===")
    fuente = (
        "#define TAM 3\n"
        "inicio: Lea R0, vec\n"
        "        CargarValor R1, TAM\n"
        "        Llamar vec_mergesort\n"
        "        Lea R0, mat\n"
        "        CargarValor R1, TAM\n"
        "        Llamar mat_identidad\n"
        "        CargarValor R0, 7\n"
        "        Llamar fpu_desde_entero\n"
        "        Almacenar R0, flt\n"
        "        Parar\n"
        ".datos\n"
        "vec: 9, 1, 5\n"
        "mat: 0, 0, 0, 0, 0, 0, 0, 0, 0\n"
        "flt: 0\n"
        "#include \"vectores.asm\"\n"
        "#include \"matrices.asm\"\n"
        "#include \"fpu.asm\"\n"
    )
    # Via canonica: preprocesador de FLEX (resuelve #include/#define) + paso de
    # union de spl.sh (quita .global de fpu.asm) + ensamblador de Python.
    asm = Ensamblador()
    asm.leer_texto(_preprocesar_texto(fuente, "conjunto"), DIR_VEC_MAT)
    obj, res = asm.generar_objeto("conjunto")
    mem = Memoria()
    cpu = CPU(mem)
    Cargador(mem, cpu).cargar_objeto_texto(obj, 0x2000)
    cpu.correr(200_000)
    s = {k: 0x2000 + v for k, v in res.simbolos.items()}
    comprobar(
        cpu.detenida and not cpu.mensaje and cpu.R[7] == CPU.SP_INICIAL
        and _leer_vector(mem, s['vec'], 3) == [1, 5, 9]
        and _leer_vector(mem, s['mat'], 9) == [1, 0, 0, 0, 1, 0, 0, 0, 1]
        and mem.leer_ram(s['flt']) == 0x401C000000000000,
        "inclusion conjunta de vectores.asm + matrices.asm + fpu.asm sin colision de simbolos"
    )

    # La deteccion de inclusion circular vive en el preprocesador de FLEX (donde
    # se resuelven los #include), no en el ensamblador de Python.
    _asegurar_preprocesador()
    ruta_ciclo = os.path.join(RAIZ, 'pruebas', 'preprocesador', 'ciclo_a.djl')
    res_ciclo = subprocess.run([_PREPROCESADOR, ruta_ciclo, os.devnull],
                               capture_output=True, text=True)
    comprobar(res_ciclo.returncode != 0 and 'circular' in res_ciclo.stderr.lower(),
              "inclusion circular detectada y rechazada por el preprocesador de FLEX")


if __name__ == '__main__':
    pruebas_vectores()
    pruebas_matrices()
    prueba_problema_mergesort()
    prueba_problema_caminos_grafo()
    prueba_problema_produccion_matricial()
    pruebas_preprocesador_inclusion()
    print("\n" + "=" * 60)
    if fallos:
        print(f"HAY {len(fallos)} PRUEBA(S) FALLIDA(S)")
        sys.exit(1)
    print("TODAS LAS PRUEBAS DE LA TAREA 29 PASARON")
