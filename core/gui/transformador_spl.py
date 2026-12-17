"""Transformador de etapas del SPL del DJ-64.

Dialogo Toplevel (Opcion B del diseno) que NO ejecuta en el emulador: solo
transforma un archivo de entrada por las etapas del SPL (preprocesador,
compilador, ensamblador, enlazador/cargador, lexico) y muestra el artefacto o
el informe resultante.

La logica que arma y ejecuta los comandos vive en funciones puras
(`acciones_para_extension`, `ejecutar_accion`) sin dependencias de Tkinter, de
modo que se puede probar sin GUI. El dialogo (`DialogoTransformadorSPL`) solo
pone esa logica detras de widgets siguiendo el estilo de `app.py`.

Comandos exactos verificados contra los binarios reales de spl/ (ver
md/INVENTARIO_SALIDAS_SPL.md). Avisos clave respetados aqui:
  - preprocesador: salida es el 2o argumento posicional, no hay -o.
  - ensamblador: no usa getopt; -s solo se reconoce como 3er argumento.
  - enlazador: -o obligatorio y sobrescribe; se usa un nombre .enlazado.obj
    distinto del input. -x (hex) exige -l LAD.
  - compilador/lexico: para informes sobre un .djl crudo hay que preprocesar
    antes a .pp.djl (lexico falla con la directiva #define/#include cruda).
  - tabla de simbolos del ensamblador y resumenes del preprocesador salen por
    stderr; el visor muestra ambos canales.
"""

import os
import re
import subprocess
import tempfile
import tkinter as tk
from tkinter import filedialog, messagebox, ttk


# --------------------------------------------------------------------------
# Logica pura: construccion y ejecucion de comandos (sin Tkinter)
# --------------------------------------------------------------------------

LAD_POR_DEFECTO = "1000"
DECIMALES_POR_DEFECTO = "6"


class ErrorTransformador(Exception):
    """Falla al ejecutar una etapa del SPL (binario ausente, returncode, etc.)."""


class ResultadoEtapa:
    """Salida de una etapa: texto para el visor y, si lo hay, artefacto en disco."""

    def __init__(self, texto, ruta_artefacto=None, extension_sugerida=".txt",
                 returncode=0):
        self.texto = texto
        self.ruta_artefacto = ruta_artefacto
        self.extension_sugerida = extension_sugerida
        self.returncode = returncode


def _nombre_base(ruta):
    """Nombre base sin extension; conserva el .pp interior (euclides.pp.djl -> euclides)."""
    nombre = os.path.basename(ruta)
    for sufijo in (".pp.djl", ".pp.asm", ".enlazado.obj"):
        if nombre.endswith(sufijo):
            return nombre[: -len(sufijo)]
    return os.path.splitext(nombre)[0]


def extension_etapa(ruta):
    """Clasifica la extension de entrada para filtrar las acciones.

    Devuelve una de: '.djl', '.pp.djl', '.asm', '.pp.asm', '.obj', '.hex' o ''.
    """
    nombre = os.path.basename(ruta).lower()
    if nombre.endswith(".pp.djl"):
        return ".pp.djl"
    if nombre.endswith(".pp.asm"):
        return ".pp.asm"
    if nombre.endswith(".djl"):
        return ".djl"
    if nombre.endswith(".asm"):
        return ".asm"
    if nombre.endswith(".obj"):
        return ".obj"
    if nombre.endswith(".hex"):
        return ".hex"
    return ""


class _Accion:
    """Descripcion declarativa de una transformacion o informe del SPL.

    Campos:
      clave:        identificador interno.
      etiqueta:     texto visible en el desplegable.
      extensiones:  extensiones de entrada aceptadas (segun extension_etapa).
      binario:      clave del binario requerido ('preprocesador', 'compilador',
                    'ensamblador', 'enlazador', 'lexico').
      es_informe:   True si es un informe de analisis (no avanza el pipeline).
      usa_lad:      muestra el control LAD (hex) cuando True.
      usa_decimales: muestra el control de decimales -p cuando True.
      preprocesa_djl: encadena el preprocesado a .pp.djl si la entrada es .djl crudo.
      ext_salida:   extension sugerida del artefacto/informe para "Guardar como...".
    """

    def __init__(self, clave, etiqueta, extensiones, binario, es_informe=False,
                 usa_lad=False, usa_decimales=False, preprocesa_djl=False,
                 ext_salida=".txt"):
        self.clave = clave
        self.etiqueta = etiqueta
        self.extensiones = extensiones
        self.binario = binario
        self.es_informe = es_informe
        self.usa_lad = usa_lad
        self.usa_decimales = usa_decimales
        self.preprocesa_djl = preprocesa_djl
        self.ext_salida = ext_salida


# Catalogo de acciones. El orden define el orden del desplegable.
# Transformaciones primero, informes despues.
ACCIONES = [
    # --- Transformaciones de pipeline (producen artefacto) ---
    _Accion("pp_djl", "Transformar: preprocesar a .pp.djl",
            {".djl", ".pp.djl"}, "preprocesador", ext_salida=".pp.djl"),
    _Accion("compilar_asm", "Transformar: compilar a ensamblador (.asm)",
            {".djl", ".pp.djl"}, "compilador", usa_decimales=True,
            preprocesa_djl=True, ext_salida=".asm"),
    _Accion("pp_asm", "Transformar: preprocesar a .pp.asm",
            {".asm", ".pp.asm"}, "preprocesador", ext_salida=".pp.asm"),
    _Accion("ensamblar", "Transformar: ensamblar a modulo objeto (.obj)",
            {".asm", ".pp.asm"}, "ensamblador", ext_salida=".obj"),
    _Accion("enlazar", "Transformar: enlazar a .enlazado.obj",
            {".obj"}, "enlazador", ext_salida=".enlazado.obj"),
    _Accion("cargar_hex", "Transformar: cargar a imagen en memoria (.hex)",
            {".obj"}, "enlazador", usa_lad=True, ext_salida=".hex"),
    # --- Informes de analisis (no avanzan el pipeline) ---
    _Accion("resumen_pp_djl", "Informe: resumen de preprocesado (DJL)",
            {".djl", ".pp.djl"}, "preprocesador", es_informe=True, ext_salida=".txt"),
    _Accion("resumen_pp_asm", "Informe: resumen de preprocesado (ASM)",
            {".asm", ".pp.asm"}, "preprocesador", es_informe=True, ext_salida=".txt"),
    _Accion("lexico", "Informe: tokens + tablas + resumen (lexico)",
            {".djl", ".pp.djl"}, "lexico", es_informe=True,
            preprocesa_djl=True, ext_salida=".txt"),
    _Accion("compilador_d", "Informe: prueba de escritorio LALR(1) (-d)",
            {".djl", ".pp.djl"}, "compilador", es_informe=True,
            preprocesa_djl=True, ext_salida=".txt"),
    _Accion("compilador_t", "Informe: tabla de simbolos semantica (-t)",
            {".djl", ".pp.djl"}, "compilador", es_informe=True,
            preprocesa_djl=True, ext_salida=".txt"),
    _Accion("compilador_l", "Informe: listado completo (-l)",
            {".djl", ".pp.djl"}, "compilador", es_informe=True,
            preprocesa_djl=True, ext_salida=".lst"),
    _Accion("ensamblador_s", "Informe: tabla de simbolos del ensamblador (-s)",
            {".asm", ".pp.asm"}, "ensamblador", es_informe=True, ext_salida=".txt"),
    _Accion("mapa_enlace", "Informe: mapa de enlace/carga",
            {".obj"}, "enlazador", es_informe=True, ext_salida=".txt"),
]

ACCIONES_POR_CLAVE = {a.clave: a for a in ACCIONES}


def acciones_para_extension(extension):
    """Lista de acciones alcanzables desde una extension de entrada."""
    return [a for a in ACCIONES if extension in a.extensiones]


def _ejecutar(binarios, clave_binario, argumentos):
    """Ejecuta un binario del SPL por subprocess. Devuelve (returncode, stdout, stderr).

    Levanta ErrorTransformador si el binario no existe (mensaje con como compilar)
    o no se puede ejecutar. No aborta por returncode != 0: el llamador decide.
    """
    ejecutable = binarios[clave_binario]
    if not os.path.isfile(ejecutable):
        raise ErrorTransformador(
            "el binario '{0}' del SPL no esta disponible.\n"
            "Compila el SPL con:  cd spl && ./compilar_y_probar.sh".format(clave_binario))
    try:
        completado = subprocess.run(
            [ejecutable] + argumentos, capture_output=True, check=False)
    except OSError as error:
        raise ErrorTransformador(
            "no se pudo ejecutar '{0}': {1}".format(clave_binario, error)) from error
    # Capturamos en bytes y decodificamos nosotros con errors="replace": los
    # binarios del SPL (C) pueden emitir acentos en latin-1 o bytes sueltos, y
    # subprocess con text=True decodifica UTF-8 estricto y lanza UnicodeDecodeError.
    salida = _decodificar(completado.stdout)
    errores = _decodificar(completado.stderr)
    return completado.returncode, salida, errores


def _decodificar(datos):
    """Convierte bytes de un binario del SPL a texto sin fallar nunca.

    Intenta UTF-8; si hay bytes invalidos cae a latin-1 (que acepta cualquier
    byte) para conservar los acentos de los mensajes en espanol."""
    if datos is None:
        return ""
    if isinstance(datos, str):
        return datos
    try:
        return datos.decode("utf-8")
    except UnicodeDecodeError:
        return datos.decode("latin-1")


# Linea de directiva de enlace (.global / .externo), con o sin sangria y sin
# distinguir mayusculas. Igual que el patron de spl.sh (paso 2 "Union").
_LINEA_ENLACE = re.compile(r"^[ \t]*\.(global|externo)([ \t].*|$)", re.IGNORECASE)


def quitar_directivas_enlace(ruta):
    """Borra el contenido de las lineas .global/.externo de un .pp.asm, igual
    que hace spl.sh antes de ensamblar un unico modulo autocontenido.

    Deja cada linea quitada VACIA (no la elimina) para no mover la numeracion,
    tal como el `sed` de spl.sh. Devuelve cuantas lineas se quitaron."""
    with open(ruta, "r", encoding="utf-8") as f:
        lineas = f.readlines()
    quitadas = 0
    for i, linea in enumerate(lineas):
        if _LINEA_ENLACE.match(linea):
            # conserva el salto de linea final para no mover la numeracion
            lineas[i] = "\n" if linea.endswith("\n") else ""
            quitadas += 1
    if quitadas:
        with open(ruta, "w", encoding="utf-8") as f:
            f.writelines(lineas)
    return quitadas


def _preprocesar_a_pp_djl(binarios, lib, ruta, carpeta):
    """Preprocesa un .djl crudo a .pp.djl (igual que spl.sh) y devuelve su ruta.

    Un .pp.djl ya preprocesado se devuelve tal cual (idempotente, evita doble paso)."""
    if extension_etapa(ruta) == ".pp.djl":
        return ruta, ""
    salida = os.path.join(carpeta, _nombre_base(ruta) + ".pp.djl")
    rc, _out, err = _ejecutar(binarios, "preprocesador", ["-I", lib, ruta, salida])
    if rc != 0:
        raise ErrorTransformador(
            "fallo el preprocesado previo a .pp.djl:\n" + (err.strip() or "codigo " + str(rc)))
    return salida, err


def ejecutar_accion(clave_accion, ruta, rutas, opciones=None):
    """Arma y ejecuta el/los comando(s) de una accion. Logica pura (sin Tkinter).

    Parametros:
      clave_accion: clave de ACCIONES.
      ruta:         archivo de entrada seleccionado.
      rutas:        dict con 'binarios' (nombre->ruta de binario), 'lib', 'prog'
                    y 'carpeta' (carpeta temporal de trabajo).
      opciones:     dict opcional con 'lad' (str hex) y 'decimales' (str).

    Devuelve un ResultadoEtapa. Nunca aborta por returncode != 0 de la etapa
    final: muestra stdout+stderr. Si un paso previo imprescindible falla
    (preprocesado) o el binario no existe, levanta ErrorTransformador.
    """
    opciones = opciones or {}
    accion = ACCIONES_POR_CLAVE[clave_accion]
    binarios = rutas["binarios"]
    lib = rutas["lib"]
    prog = rutas["prog"]
    carpeta = rutas["carpeta"]
    base = _nombre_base(ruta)
    lad = (opciones.get("lad") or LAD_POR_DEFECTO).strip() or LAD_POR_DEFECTO
    decimales = (opciones.get("decimales") or DECIMALES_POR_DEFECTO).strip() or DECIMALES_POR_DEFECTO

    # Para etapas DJL que lo necesiten, preprocesa un .djl crudo a .pp.djl antes.
    entrada = ruta
    nota_pp = ""
    if accion.preprocesa_djl and extension_etapa(ruta) == ".djl":
        entrada, nota_pp = _preprocesar_a_pp_djl(binarios, lib, ruta, carpeta)
        if nota_pp.strip():
            nota_pp = "[preprocesado previo a .pp.djl]\n" + nota_pp.strip() + "\n\n"
        else:
            nota_pp = "[preprocesado previo a .pp.djl]\n\n"

    descartable = os.path.join(carpeta, base + ".descartar.asm")

    # --- Construccion del comando exacto por accion ---
    if clave_accion == "pp_djl":
        salida = os.path.join(carpeta, base + ".pp.djl")
        rc, out, err = _ejecutar(binarios, "preprocesador", ["-I", lib, ruta, salida])
        return _resultado_artefacto(salida, err, out, rc, ".pp.djl")

    if clave_accion == "pp_asm":
        salida = os.path.join(carpeta, base + ".pp.asm")
        rc, out, err = _ejecutar(
            binarios, "preprocesador", ["-I", lib, "-I", prog, ruta, salida])
        return _resultado_artefacto(salida, err, out, rc, ".pp.asm")

    if clave_accion == "compilar_asm":
        salida = os.path.join(carpeta, base + ".asm")
        # compilador no usa getopt: entrada primero, luego -o salida, -p dec.
        rc, out, err = _ejecutar(
            binarios, "compilador", [entrada, "-o", salida, "-p", decimales])
        texto = nota_pp + _leer_o(salida, out, err, rc)
        return ResultadoEtapa(texto, salida if rc == 0 and os.path.isfile(salida) else None,
                              ".asm", rc)

    if clave_accion == "ensamblar":
        salida = os.path.join(carpeta, base + ".obj")
        # Igual que spl.sh (paso 2 "Union" antes del ensamblador): se quitan
        # .global/.externo para que el modulo quede autocontenido, sin registros
        # ;G ni ;X. No tocamos el archivo de entrada del usuario: copiamos a un
        # temporal, lo limpiamos y ensamblamos ese. Se dejan las lineas vacias
        # para no mover la numeracion (los errores siguen apuntando a la linea).
        a_ensamblar = os.path.join(carpeta, base + ".sin_enlace.asm")
        with open(ruta, "r", encoding="utf-8") as origen:
            with open(a_ensamblar, "w", encoding="utf-8") as destino:
                destino.write(origen.read())
        quitadas = quitar_directivas_enlace(a_ensamblar)
        # firma: entrada.asm salida.obj  (sin -s: solo el .obj)
        rc, out, err = _ejecutar(binarios, "ensamblador", [a_ensamblar, salida])
        nota = ("[{0} linea(s) .global/.externo quitada(s) antes de ensamblar: "
                "el .obj queda sin ;G ni ;X]\n\n".format(quitadas))
        resultado = _resultado_artefacto(salida, err, out, rc, ".obj")
        resultado.texto = nota + resultado.texto
        return resultado

    if clave_accion == "enlazar":
        salida = os.path.join(carpeta, base + ".enlazado.obj")
        # -o distinto del input (no sobrescribir el .obj de entrada).
        rc, out, err = _ejecutar(binarios, "enlazador", ["-o", salida, ruta])
        return _resultado_artefacto(salida, err, out, rc, ".enlazado.obj")

    if clave_accion == "cargar_hex":
        enlazado = os.path.join(carpeta, base + ".enlazado.obj")
        salida = os.path.join(carpeta, base + ".hex")
        # -x (hex) exige -l LAD; -o distinto del input.
        rc, out, err = _ejecutar(
            binarios, "enlazador",
            ["-o", enlazado, "-l", lad, "-x", salida, ruta])
        return _resultado_artefacto(salida, err, out, rc, ".hex")

    # --- Informes ---
    if clave_accion == "resumen_pp_djl":
        salida = os.path.join(carpeta, base + ".pp.djl")
        rc, out, err = _ejecutar(binarios, "preprocesador", ["-I", lib, ruta, salida])
        return _resultado_informe(err, out, rc, ".txt")

    if clave_accion == "resumen_pp_asm":
        salida = os.path.join(carpeta, base + ".pp.asm")
        rc, out, err = _ejecutar(
            binarios, "preprocesador", ["-I", lib, "-I", prog, ruta, salida])
        return _resultado_informe(err, out, rc, ".txt")

    if clave_accion == "lexico":
        tok = os.path.join(carpeta, base + ".tok")
        rc, out, err = _ejecutar(binarios, "lexico", [entrada, tok])
        texto = nota_pp + _combinar(out, err)
        return ResultadoEtapa(texto, None, ".txt", rc)

    if clave_accion == "compilador_d":
        rc, out, err = _ejecutar(binarios, "compilador", ["-d", entrada, "-o", descartable])
        return ResultadoEtapa(nota_pp + _combinar(out, err), None, ".txt", rc)

    if clave_accion == "compilador_t":
        rc, out, err = _ejecutar(binarios, "compilador", ["-t", entrada, "-o", descartable])
        return ResultadoEtapa(nota_pp + _combinar(out, err), None, ".txt", rc)

    if clave_accion == "compilador_l":
        listado = os.path.join(carpeta, base + ".lst")
        rc, out, err = _ejecutar(
            binarios, "compilador", [entrada, "-o", descartable, "-l", listado])
        texto = nota_pp + _leer_o(listado, out, err, rc)
        return ResultadoEtapa(texto, listado if os.path.isfile(listado) else None,
                              ".lst", rc)

    if clave_accion == "ensamblador_s":
        salida = os.path.join(carpeta, base + ".obj")
        # -s solo se reconoce como 3er argumento. La tabla sale por stderr.
        rc, out, err = _ejecutar(binarios, "ensamblador", [ruta, salida, "-s"])
        return _resultado_informe(err, out, rc, ".txt")

    if clave_accion == "mapa_enlace":
        enlazado = os.path.join(carpeta, base + ".enlazado.obj")
        rc, out, err = _ejecutar(binarios, "enlazador", ["-o", enlazado, ruta])
        # el mapa de carga va por stdout.
        return _resultado_informe(out, err, rc, ".txt")

    raise ErrorTransformador("accion desconocida: " + str(clave_accion))


def _combinar(stdout, stderr):
    """Une stdout y stderr marcando el canal de errores si lo hay."""
    partes = []
    if stdout.strip():
        partes.append(stdout.rstrip())
    if stderr.strip():
        partes.append("----- stderr -----\n" + stderr.rstrip())
    return "\n\n".join(partes) if partes else "(sin salida)"


def _leer_o(ruta_salida, stdout, stderr, rc):
    """Lee el artefacto de archivo si existe; si no, cae a stdout/stderr."""
    if rc == 0 and os.path.isfile(ruta_salida):
        try:
            with open(ruta_salida, "r", encoding="utf-8", errors="replace") as f:
                texto = f.read()
        except OSError as error:
            texto = "(no se pudo leer {0}: {1})".format(ruta_salida, error)
        extra = _combinar(stdout, stderr)
        if extra != "(sin salida)":
            texto += "\n\n===== mensajes de la etapa =====\n" + extra
        return texto
    return _combinar(stdout, stderr)


def _resultado_artefacto(ruta_salida, stdout, stderr, rc, extension):
    """Resultado de una transformacion: muestra el artefacto + mensajes de etapa."""
    texto = _leer_o(ruta_salida, stdout, stderr, rc)
    artefacto = ruta_salida if (rc == 0 and os.path.isfile(ruta_salida)) else None
    return ResultadoEtapa(texto, artefacto, extension, rc)


def _resultado_informe(canal_principal, canal_secundario, rc, extension):
    """Resultado de un informe (texto en memoria, sin artefacto para guardar extra)."""
    return ResultadoEtapa(_combinar(canal_principal, canal_secundario), None, extension, rc)


# extensiones de etapa que debemos reemplazar (no solo la ultima parte): asi,
# si el usuario deja un nombre como "euclides.pp.djl" al compilar a .asm, el
# resultado no queda con la extension de ENTRADA sino con la de SALIDA.
_EXTENSIONES_ETAPA = (".pp.djl", ".pp.asm", ".enlazado.obj",
                      ".djl", ".asm", ".obj", ".hex", ".lst", ".txt")


def forzar_extension(ruta, extension):
    """Garantiza que `ruta` termina en `extension`, reemplazando cualquier
    extension de etapa del SPL que el dialogo haya conservado.

    En Linux (Tk 8.6) `defaultextension` de asksaveasfilename no reemplaza la
    extension de un nombre con varios puntos (p. ej. ".pp.djl"), asi que el
    archivo salia con la extension de entrada. Esta funcion lo corrige al
    escribir, sin depender del dialogo.
    """
    if not extension:
        return ruta
    if ruta.endswith(extension):
        return ruta
    base = os.path.basename(ruta)
    for suf in _EXTENSIONES_ETAPA:
        if base.endswith(suf):
            return ruta[: -len(suf)] + extension
    return ruta + extension


# --------------------------------------------------------------------------
# Dialogo Toplevel (Opcion B)
# --------------------------------------------------------------------------

class DialogoTransformadorSPL:
    """Ventana Toplevel para transformar un archivo por las etapas del SPL.

    No ejecuta en el emulador. Reutiliza el estilo (tema oscuro, Accent.TButton,
    fuente mono) y las constantes de ruta de la ventana principal.
    """

    def __init__(self, padre, rutas, fuente_mono="TkFixedFont", colores=None):
        """padre: ventana raiz. rutas: dict con binarios/lib/prog (ver ejecutar_accion).
        fuente_mono: familia monospace de la GUI. colores: dict de la paleta."""
        self._rutas = rutas
        self._colores = colores or {}
        self._fuente_mono = fuente_mono
        self._ruta_entrada = None
        self._resultado = None            # ResultadoEtapa actual
        self._carpeta_tmp = None

        self.ventana = tk.Toplevel(padre)
        self.ventana.title("DJ-64 | Transformador de etapas del SPL")
        self.ventana.transient(padre)
        self.ventana.minsize(640, 460)
        fondo = self._colores.get("FONDO", "#1E1E1E")
        self.ventana.configure(bg=fondo)

        self.archivo_var = tk.StringVar(value="")
        self.accion_var = tk.StringVar(value="")
        self.lad_var = tk.StringVar(value=LAD_POR_DEFECTO)
        self.decimales_var = tk.StringVar(value=DECIMALES_POR_DEFECTO)
        self.estado_var = tk.StringVar(value="Selecciona un archivo de entrada.")

        self._acciones_visibles = []      # lista de _Accion para el combo actual
        self._construir()
        self._actualizar_controles()

    # -- construccion de widgets --
    def _construir(self):
        marco = ttk.Frame(self.ventana, padding=(12, 10))
        marco.pack(fill="both", expand=True)
        marco.columnconfigure(0, weight=1)
        marco.rowconfigure(5, weight=1)

        # fila 0: archivo
        fila_archivo = ttk.Frame(marco)
        fila_archivo.grid(row=0, column=0, sticky="ew", pady=(0, 6))
        fila_archivo.columnconfigure(1, weight=1)
        ttk.Label(fila_archivo, text="ARCHIVO:",
                  foreground=self._colores.get("TEXTO_SUAVE", "#A6A6A6"),
                  font=("TkDefaultFont", 8, "bold")).grid(row=0, column=0, padx=(0, 6))
        self.entry_archivo = ttk.Entry(fila_archivo, textvariable=self.archivo_var,
                                       state="readonly")
        self.entry_archivo.grid(row=0, column=1, sticky="ew", padx=(0, 5))
        ttk.Button(fila_archivo, text="Examinar...",
                   command=self._examinar).grid(row=0, column=2)

        # fila 1: accion (desplegable filtrado por extension)
        fila_accion = ttk.Frame(marco)
        fila_accion.grid(row=1, column=0, sticky="ew", pady=(0, 6))
        fila_accion.columnconfigure(1, weight=1)
        ttk.Label(fila_accion, text="ACCION:",
                  foreground=self._colores.get("TEXTO_SUAVE", "#A6A6A6"),
                  font=("TkDefaultFont", 8, "bold")).grid(row=0, column=0, padx=(0, 6))
        self.combo_accion = ttk.Combobox(
            fila_accion, textvariable=self.accion_var, state="readonly")
        self.combo_accion.grid(row=0, column=1, sticky="ew")
        self.combo_accion.bind("<<ComboboxSelected>>", lambda e: self._actualizar_controles())

        # fila 2: controles contextuales (LAD / decimales)
        self.fila_opciones = ttk.Frame(marco)
        self.fila_opciones.grid(row=2, column=0, sticky="ew", pady=(0, 6))
        self.lbl_lad = ttk.Label(self.fila_opciones, text="LAD (hex):",
                                 foreground=self._colores.get("TEXTO_SUAVE", "#A6A6A6"),
                                 font=("TkDefaultFont", 8, "bold"))
        self.entry_lad = ttk.Entry(self.fila_opciones, textvariable=self.lad_var, width=12)
        self.lbl_dec = ttk.Label(self.fila_opciones, text="Decimales print (-p):",
                                 foreground=self._colores.get("TEXTO_SUAVE", "#A6A6A6"),
                                 font=("TkDefaultFont", 8, "bold"))
        self.entry_dec = ttk.Entry(self.fila_opciones, textvariable=self.decimales_var, width=6)

        # fila 3: ejecutar
        fila_ejec = ttk.Frame(marco)
        fila_ejec.grid(row=3, column=0, sticky="ew", pady=(0, 4))
        self.boton_ejecutar = ttk.Button(
            fila_ejec, text="Transformar / Ejecutar", style="Accent.TButton",
            command=self._ejecutar)
        self.boton_ejecutar.pack(side="left")
        self.boton_guardar = ttk.Button(
            fila_ejec, text="Guardar como...", command=self._guardar, state="disabled")
        self.boton_guardar.pack(side="left", padx=(6, 0))

        # fila 4: estado
        ttk.Label(marco, textvariable=self.estado_var,
                  foreground=self._colores.get("AMARILLO", "#DCDCAA"),
                  font=(self._fuente_mono, 9)).grid(row=4, column=0, sticky="w", pady=(0, 4))

        # fila 5: visor
        marco_visor = ttk.Frame(marco)
        marco_visor.grid(row=5, column=0, sticky="nsew")
        self.visor = tk.Text(
            marco_visor, width=80, height=18,
            bg=self._colores.get("PANEL_SECUNDARIO", "#151515"),
            fg=self._colores.get("TEXTO", "#E0E0E0"),
            insertbackground=self._colores.get("TEXTO", "#E0E0E0"),
            font=(self._fuente_mono, 9), wrap="none", relief="flat", padx=8, pady=4,
            state="disabled")
        scroll_y = ttk.Scrollbar(marco_visor, orient="vertical", command=self.visor.yview)
        scroll_x = ttk.Scrollbar(marco_visor, orient="horizontal", command=self.visor.xview)
        self.visor.configure(yscrollcommand=scroll_y.set, xscrollcommand=scroll_x.set)
        scroll_x.pack(side="bottom", fill="x")
        self.visor.pack(side="left", fill="both", expand=True)
        scroll_y.pack(side="right", fill="y")

    # -- acciones de UI --
    def _examinar(self):
        ruta = filedialog.askopenfilename(
            parent=self.ventana,
            title="Archivo de entrada del SPL (solo se selecciona, no se edita)",
            filetypes=(("Entradas del SPL", "*.djl *.asm *.obj *.hex"),
                       ("DJL (alto nivel)", "*.djl"), ("Ensamblador", "*.asm"),
                       ("Modulo objeto", "*.obj"), ("Hexadecimal", "*.hex"),
                       ("Todos los archivos", "*")))
        if not ruta:
            return
        self._ruta_entrada = ruta
        self.archivo_var.set(ruta)
        self._refrescar_acciones()

    def _refrescar_acciones(self):
        extension = extension_etapa(self._ruta_entrada or "")
        self._acciones_visibles = acciones_para_extension(extension)
        etiquetas = [a.etiqueta for a in self._acciones_visibles]
        self.combo_accion.configure(values=etiquetas)
        if etiquetas:
            self.accion_var.set(etiquetas[0])
            self.estado_var.set(
                "Entrada {0}: {1} accion(es) disponible(s).".format(extension, len(etiquetas)))
        else:
            self.accion_var.set("")
            self.estado_var.set(
                "Extension no reconocida (usa .djl/.pp.djl/.asm/.pp.asm/.obj).")
        self._actualizar_controles()

    def _accion_actual(self):
        etiqueta = self.accion_var.get()
        for accion in self._acciones_visibles:
            if accion.etiqueta == etiqueta:
                return accion
        return None

    def _actualizar_controles(self):
        accion = self._accion_actual()
        # mostrar/ocultar controles contextuales
        for widget in (self.lbl_lad, self.entry_lad, self.lbl_dec, self.entry_dec):
            widget.pack_forget()
        if accion and accion.usa_lad:
            self.lbl_lad.pack(side="left", padx=(0, 4))
            self.entry_lad.pack(side="left", padx=(0, 12))
        if accion and accion.usa_decimales:
            self.lbl_dec.pack(side="left", padx=(0, 4))
            self.entry_dec.pack(side="left")
        # habilitar Ejecutar solo con archivo + accion valida + binario presente
        habilitar = bool(self._ruta_entrada and accion)
        aviso = ""
        if accion is not None:
            binario = self._rutas["binarios"].get(accion.binario, "")
            if not binario or not os.path.isfile(binario):
                habilitar = False
                aviso = ("Falta el binario '{0}'. Compila el SPL: "
                         "cd spl && ./compilar_y_probar.sh".format(accion.binario))
        self.boton_ejecutar.configure(state="normal" if habilitar else "disabled")
        if aviso:
            self.estado_var.set(aviso)

    def _ejecutar(self):
        accion = self._accion_actual()
        if not self._ruta_entrada or accion is None:
            return
        # segunda barrera: revalidar extension contra la accion
        extension = extension_etapa(self._ruta_entrada)
        if extension not in accion.extensiones:
            messagebox.showerror(
                "Accion incompatible",
                "La accion '{0}' no acepta archivos {1}.".format(accion.etiqueta, extension),
                parent=self.ventana)
            return
        self._carpeta_tmp = tempfile.mkdtemp(prefix="dj64_spl_")
        rutas = dict(self._rutas, carpeta=self._carpeta_tmp)
        opciones = {"lad": self.lad_var.get(), "decimales": self.decimales_var.get()}
        self.estado_var.set("Ejecutando: " + accion.etiqueta)
        self.ventana.update_idletasks()
        try:
            resultado = ejecutar_accion(accion.clave, self._ruta_entrada, rutas, opciones)
        except ErrorTransformador as error:
            self._resultado = None
            self._mostrar_texto(str(error))
            self.boton_guardar.configure(state="disabled")
            self.estado_var.set("Error en la etapa (ver detalle arriba).")
            messagebox.showerror("Error del transformador", str(error), parent=self.ventana)
            return
        self._resultado = resultado
        self._mostrar_texto(resultado.texto)
        self.boton_guardar.configure(state="normal")
        if resultado.returncode == 0:
            self.estado_var.set("Listo: " + accion.etiqueta + " (codigo 0).")
        else:
            self.estado_var.set(
                "La etapa termino con codigo {0}; revisa el detalle (errores por stderr)."
                .format(resultado.returncode))

    def _mostrar_texto(self, texto):
        self.visor.configure(state="normal")
        self.visor.delete("1.0", "end")
        self.visor.insert("1.0", texto)
        self.visor.configure(state="disabled")

    def _guardar(self):
        if self._resultado is None:
            return
        extension = self._resultado.extension_sugerida or ".txt"
        base = _nombre_base(self._ruta_entrada or "salida")
        ruta = filedialog.asksaveasfilename(
            parent=self.ventana, title="Guardar artefacto/informe",
            defaultextension=extension, initialfile=base + extension,
            filetypes=(("Archivo de la etapa", "*" + extension),
                       ("Todos los archivos", "*")))
        if not ruta:
            return
        # Tk en Linux no reemplaza una extension con varios puntos (.pp.djl);
        # la forzamos aqui para que el archivo quede con la extension de la etapa.
        ruta = forzar_extension(ruta, extension)
        try:
            # si hay artefacto en disco con posible contenido binario, copialo tal cual;
            # si no, guarda el texto mostrado.
            if self._resultado.ruta_artefacto and os.path.isfile(self._resultado.ruta_artefacto):
                with open(self._resultado.ruta_artefacto, "rb") as origen:
                    datos = origen.read()
                with open(ruta, "wb") as destino:
                    destino.write(datos)
            else:
                with open(ruta, "w", encoding="utf-8") as destino:
                    destino.write(self._resultado.texto)
        except OSError as error:
            messagebox.showerror("No se pudo guardar", str(error), parent=self.ventana)
            return
        self.estado_var.set("Guardado en " + ruta)
