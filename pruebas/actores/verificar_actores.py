"""
verificar_actores.py - Compila y ejecuta los escenarios de actores y revisa
las pantallas. Como los mensajes de dos maquinas se intercalan distinto en
cada ejecucion, no se compara un texto fijo: se comprueba lo que debe
cumplirse siempre (y, donde no hay concurrencia, la pantalla exacta).

Uso:  python3 verificar_actores.py [repeticiones]        (por omision 3)
Las pantallas de la ultima repeticion quedan en salidas/actores/.
"""
import os
import re
import subprocess
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
# Esta prueba vive en pruebas/actores/; las fuentes .djl viajan con ella (mismo
# dir), pero spl.sh/compilador y las salidas siguen en spl/ (no se mueve en Fase 1).
RAIZ = os.path.abspath(os.path.join(AQUI, '..', '..'))
SPL = os.path.join(RAIZ, 'spl')
SALIDA = os.path.join(SPL, 'salidas', 'actores')
fallos = 0


def comprobar(condicion, texto):
    global fallos
    print(f"  [{'OK' if condicion else 'FALLA'}] {texto}")
    fallos += not condicion


def spl(programa, *opciones, entrada='', nombre=None):
    """Compila y ejecuta; devuelve (codigo, pantallas, mensajes)."""
    carpeta = os.path.join(SALIDA, nombre) if nombre else SALIDA
    r = subprocess.run([os.path.join(SPL, 'spl.sh'), '-o', carpeta, *opciones, os.path.join(AQUI, programa + '.djl')],
                       input=entrada, capture_output=True, text=True, timeout=180)
    if '-e' in opciones:
        return r.returncode, r.stdout, r.stderr
    pantallas = []
    for m in (1, 2):
        with open(os.path.join(carpeta, f'{programa}.m{m}.txt'), encoding='utf-8') as f:
            pantallas.append(f.read())
    return r.returncode, pantallas, r.stderr


def red(mensajes):
    """Palabras y paquetes que envio cada maquina."""
    datos = {}
    for m, palabras, detalle in re.findall(r'\[DJ-64 M(\d)\] red: (\d+) palabras enviadas \((.*)\)', mensajes):
        datos[int(m)] = {'palabras': int(palabras)}
        for n, tipo in re.findall(r'(\d+) ([A-Z]+)', detalle):
            datos[int(m)][tipo] = int(n)
    return datos


def anillo():
    esperado = "main termino\nel testigo termina en el puesto 2 (201 pases)\n"
    codigo, pantalla, _ = spl('anillo', '-e')
    comprobar(codigo == 0 and pantalla == esperado, "una maquina: el testigo da 1003 pases y el programa termina solo")
    codigo, (m1, m2), _ = spl('anillo', '-r')
    comprobar(codigo == 0 and (m1, m2) == (esperado, ''), "dos maquinas: misma pantalla; la 2 no hace nada y tambien termina")


def celda():
    codigo, (m1, m2), _ = spl('celda', '-r')
    esperado = ''.join(f"cliente en la maquina 2: fijar {v}\nla celda vale {v}\n" for v in (10, 20, 40))
    comprobar(codigo == 0 and m2 == esperado, "el cliente remoto fija y consulta 10, 20 y 40")
    orden = re.search(r'orden de llegada:([ 12]+)\n', m1)
    orden = orden.group(1).split() if orden else []
    comprobar(sorted(orden) == ['1'] * 12 + ['2'] * 12 and 'total: 36\n' in m1,
              f"24 sumas de dos maquinas, total 36; orden {''.join(orden)}")


def semaforo():
    for pedir in (1, 0):
        codigo, (m1, m2), _ = spl('semaforo', '-r', entrada=f'{pedir}\n', nombre=f'semaforo_{pedir}')
        adentro = maximo = 0
        for linea in m1.splitlines():
            adentro += linea.startswith('entra') - linea.startswith('sale')
            maximo = max(maximo, adentro)
        bien = codigo == 0 and m1.count('entra') == m1.count('sale') == 6 and adentro == 0
        informado = f"maximo adentro a la vez: {maximo}\n" in m1 and '2: 3 rondas' in m2
        if pedir:
            comprobar(bien and informado and maximo == 1, "con semaforo: 6 usos y nunca dos clientes adentro")
        else:
            comprobar(bien and informado and maximo == 2, "sin semaforo (control): los dos clientes si se cruzan")


def celda_movil():
    codigo, (m1, m2), mensajes = spl('celda_movil', '-r')
    e1 = ("celda creada: 1000001\n"
          "paso 1: ultimo 25, promedio 17.500000, la celda esta en la maquina 1\n"
          "la celda sale de la maquina 1 con 2 valores\n"
          "paso 2: ultimo 40, promedio 25.000000, la celda esta en la maquina 2\n"
          "paso 3: ultimo 57, promedio 33.000000, la celda esta en la maquina 2\n"
          "paso 4: ultimo 63, promedio 39.000000, la celda esta en la maquina 1\n"
          "maquina 1, celda 1000001: 10 25 40 57 63 | mudanzas 2\n")
    e2 = ("maquina 2, celda 1000001: 10 25 40 57 0 | mudanzas 1\n"
          "la celda sale de la maquina 2 con 4 valores\n")
    comprobar(codigo == 0 and (m1, m2) == (e1, e2), "la celda va y vuelve con su estado y su identificador; pantallas exactas")
    r = red(mensajes)
    comprobar(r[1].get('MIGRAR') == 1 and r[2].get('MIGRAR') == 1, "un paquete MIGRAR en cada sentido")


def cercania():
    suma = sum((i % 64) ** 2 for i in range(1, 101))
    totales = []
    for mudar in (0, 1):
        codigo, (_, m2), mensajes = spl('cercania', '-r', entrada=f'100 {mudar}\n', nombre=f'cercania_{mudar}')
        r = red(mensajes)
        comprobar(codigo == 0 and m2 == f"suma = {suma}\n", f"100 consultas, mudar = {mudar}: suma = {suma}")
        totales.append(sum(x['palabras'] - 4 * x.get('FICHA', 0) for x in r.values()))
    comprobar(totales[1] * 5 < totales[0],
              f"palabras por la red (sin contar la ficha): {totales[0]} sin migrar, {totales[1]} migrando la tabla")


def estres():
    codigo, (m1, _), mensajes = spl('estres', '-r')
    m = re.search(r'mensajes (\d+), sumas malas (\d+)\nmudanzas (\d+), fuera de orden (\d+)\n', m1)
    comprobar(codigo == 0 and m is not None and m.group(1, 2, 3) == ('960', '0', '132'),
              f"960 mensajes a 6 actores que se mudan 132 veces: ninguno perdido ni repetido"
              f" (fuera de orden: {m.group(4) if m else '?'})")


def fallas():
    casos = (('falla_referencia', '-r', 'mensaje a un actor que no existe'),
             ('falla_maquina', '-r', 'no existe esa maquina'),
             ('falla_buzon', '-e', 'buzon lleno'),
             ('falla_pila', '-r', 'se acabo la pila'),
             ('celda_movil', '-e', 'no hay red con la otra'))
    for programa, modo, texto in casos:
        _, pantalla, _ = spl(programa, modo, nombre='fallas')
        otra = modo == '-e' or 'la otra maquina se detuvo por un error' in ''.join(pantalla)
        comprobar(texto in ''.join(pantalla) and otra, f"{programa} ({modo}): '{texto}'" + (" y la otra maquina se entera" if modo == '-r' else ''))

    # cada maquina con un programa distinto
    sys.path.insert(0, SPL)
    from correr_red import CORRER, puerto_libre
    puerto = str(puerto_libre())
    p = [subprocess.Popen([sys.executable, CORRER, '--nodo', str(n), '--puerto', puerto, os.path.join(SALIDA, f'{x}.hex')],
                          stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True) for n, x in ((1, 'celda'), (2, 'estres'))]
    textos = [x.communicate(timeout=60)[0] for x in p]
    comprobar('no tienen el mismo programa' in textos[0] + textos[1] and 'cliente' not in textos[1],
              "programas distintos en las dos maquinas: se detecta antes de empezar")

    # una maquina desaparece: la otra lo informa y no se queda esperando
    puerto = str(puerto_libre())
    lanzar = [sys.executable, CORRER, '--puerto', puerto, os.path.join(SALIDA, 'estres.hex')]
    p1 = subprocess.Popen(lanzar + ['--nodo', '1'], stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    p2 = subprocess.Popen(lanzar + ['--nodo', '2'], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        p2.wait(timeout=2)
    except subprocess.TimeoutExpired:
        p2.kill()
        p2.wait()
    _, error = p1.communicate(timeout=60)
    comprobar(p1.returncode == 1 and 'la maquina 2 se desconecto' in error, "si una maquina se cae, la otra lo informa y se detiene")


def errores():
    fuente = os.path.join(AQUI, 'errores_actores.djl')
    with open(fuente, encoding='utf-8') as f:
        esperadas = sorted(n for n, l in enumerate(f, 1) if '// E' in l)
    r = subprocess.run([os.path.join(SPL, 'compilador'), fuente, '-o', os.devnull], capture_output=True, text=True)
    informadas = sorted(int(n) for n in re.findall(r'^linea (\d+): error semantico', r.stderr, re.M))
    with open(os.path.join(SALIDA, 'errores_actores.txt'), 'w', encoding='utf-8') as f:
        f.write(r.stderr.replace(fuente, 'pruebas/actores/errores_actores.djl'))
    comprobar(r.returncode == 1 and informadas == esperadas,
              f"errores_actores.djl: {len(informadas)} errores semanticos, en las lineas esperadas")


def main():
    veces = int(sys.argv[1]) if len(sys.argv) > 1 else 3
    os.makedirs(SALIDA, exist_ok=True)
    for titulo, prueba, n in (("Anillo en una maquina", anillo, 1),
                              ("Escenario 1: celda distribuida", celda, veces),
                              ("Escenario 2: exclusion mutua", semaforo, veces),
                              ("Escenario 3: celda movil", celda_movil, veces),
                              ("Escenario 4: cercania", cercania, 1),
                              ("Estres: mensajes a actores que se mudan", estres, veces),
                              ("Errores de ejecucion", fallas, 1),
                              ("Errores de compilacion", errores, 1)):
        print(titulo)
        for _ in range(n):
            prueba()
    print(f"Comprobaciones de actores que fallaron: {fallos}")
    return 1 if fallos else 0


if __name__ == '__main__':
    sys.exit(main())
