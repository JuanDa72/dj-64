"""Escenarios de actores del DJ-64 desde la GUI (Opcion A del diseno).

El dialogo tiene DOS modos, elegibles con un selector:

  * "Dos maquinas (red)": comportamiento original (abajo). Orquesta con UN clic
    los dos nodos de un escenario de comunicacion entre actores (celda.djl,
    semaforo.djl, celda_movil.djl o cualquier otro .djl de actores).

  * "Una maquina (sin red)": para los ejemplos de actores que corren en una
    sola maquina sin red (saludo.djl, anillo.djl). Compila el .djl a .hex con
    la MISMA cadena del SPL y lo carga y ejecuta en ESTA ventana, sin abrir
    conexion de red ni una segunda ventana. Equivale a spl.sh -e (que solo
    carga el .hex y lo ejecuta en un unico DJ-64). anillo.djl corre igual con
    -e y con -r, asi que no se impide elegir un .djl de red en una maquina ni
    al reves: lo que el CLI permite, el panel lo deja correr.

Por omision el dialogo abre en "Una maquina (sin red)", que es el escenario mas
simple de probar; el ultimo modo elegido se recuerda entre aperturas del panel
mientras viva la ventana principal (ver DialogoEscenariosActores).

Modo DOS MAQUINAS (comportamiento original):

  1. Compila el .djl a una imagen .hex con la MISMA cadena del SPL que usa
     spl.sh -r (preprocesador DJL -> compilador DJL -> preprocesador del
     ensamblador -> ensamblador -> enlazador/cargador -x), de modo que las dos
     maquinas carguen EXACTAMENTE la misma imagen.
  2. Pide un puerto libre al sistema (mismo truco de correr_red.puerto_libre()).
  3. La ventana actual se vuelve la Maquina 1: carga el .hex y se conecta como
     nodo 1 en 127.0.0.1:<puerto>, activa Turbo y arranca.
  4. Lanza con subprocess.Popen la segunda ventana:
         python3 run_gui.py <hex> --nodo 2 --puerto <puerto>
     (main() de app.py ya soporta esos flags y auto-activa Turbo). La
     autoconexion funciona porque la paciencia de ConexionTCP es de 3600 s.

La entrada del semaforo (una linea, "1" o "0") NO usa un simpledialog modal:
se toma de un Entry del dialogo y se inyecta en la cola del teclado del nodo 1
con perifericos.teclado.teclear(valor + "\n") antes de arrancar. El programa
semaforo.djl lee esa linea con read(pedir) (djl_leer_entero consume los
caracteres ASCII hasta un no-digito). Los escenarios que no leen teclado
(celda, celda_movil) ignoran el campo.

La logica de compilacion y lanzamiento vive en funciones puras
(`compilar_djl_a_hex`, `puerto_libre`, `orden_nodo2`) sin dependencias de
Tkinter, para poder probarla sin GUI. El dialogo
(`DialogoEscenariosActores`) solo pone esa logica detras de widgets siguiendo
el estilo de app.py y de transformador_spl.py.
"""

import os
import socket
import subprocess
import sys
import tempfile
import tkinter as tk
from tkinter import filedialog, messagebox, ttk

from .transformador_spl import _decodificar


# --------------------------------------------------------------------------
# Logica pura (sin Tkinter)
# --------------------------------------------------------------------------

#: LAD con que spl.sh carga la imagen de actores. Debe ser la misma en los dos
#: nodos, asi que se fija aqui (igual al valor por omision de spl.sh).
LAD_ACTORES = "1000"

#: Entrada por defecto del semaforo: "1" = con semaforo (maximo 1 adentro),
#: "0" = sin semaforo (pueden entrar los dos a la vez).
ENTRADA_SEMAFORO_POR_DEFECTO = "1"

#: Escenarios oficiales de DOS maquinas (nombre de archivo en pruebas/actores/).
ESCENARIOS_OFICIALES = ("celda.djl", "semaforo.djl", "celda_movil.djl")

#: Ejemplos de UNA sola maquina (sin red) en pruebas/actores/. anillo.djl corre
#: igual con -e (una) y con -r (dos), pero su hogar natural es una maquina.
ESCENARIOS_UNA_MAQUINA = ("saludo.djl", "anillo.djl")

#: Lista completa de escenarios que ofrece el desplegable (ambos modos). No se
#: restringe por modo: spl.sh permite correr un .djl de red en una sola maquina.
ESCENARIOS_TODOS = ESCENARIOS_UNA_MAQUINA + ESCENARIOS_OFICIALES

#: Etiquetas de los dos modos del panel.
MODO_UNA = "Una maquina (sin red)"
MODO_DOS = "Dos maquinas (red)"

#: Etiqueta de la opcion "elegir otro .djl" del desplegable.
ELEGIR_OTRO = "Elegir otro .djl..."


class ErrorEscenario(Exception):
    """Falla al compilar el escenario (binario ausente, returncode, etc.)."""


class ResultadoCompilacion:
    """Imagen .hex producida y el registro textual de cada etapa."""

    def __init__(self, ruta_hex, pasos):
        self.ruta_hex = ruta_hex
        self.pasos = pasos          # lista de lineas de bitacora para mostrar


def puerto_libre():
    """Puerto TCP efimero libre en 127.0.0.1 (igual que correr_red.puerto_libre)."""
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


def _ejecutar(binario, argumentos, descripcion, pasos):
    """Ejecuta un binario del SPL por subprocess; registra la etapa en `pasos`.

    Levanta ErrorEscenario si el binario no existe o termina con codigo != 0.
    """
    if not os.path.isfile(binario):
        raise ErrorEscenario(
            "el binario '{0}' del SPL no esta disponible.\n"
            "Compila el SPL con:  cd spl && ./compilar_y_probar.sh".format(
                os.path.basename(binario)))
    try:
        completado = subprocess.run(
            [binario] + argumentos, capture_output=True, check=False)
    except OSError as error:
        raise ErrorEscenario(
            "no se pudo ejecutar '{0}': {1}".format(os.path.basename(binario), error)
        ) from error
    # bytes + decodificacion tolerante: los binarios del SPL pueden emitir
    # acentos en latin-1 o bytes sueltos y text=True rompia con UnicodeDecodeError.
    salida = _decodificar(completado.stdout).strip()
    errores = _decodificar(completado.stderr).strip()
    if completado.returncode != 0:
        detalle = errores or salida or "codigo " + str(completado.returncode)
        pasos.append("  FALLO ({0}): {1}".format(descripcion, detalle))
        raise ErrorEscenario("{0} fallo:\n{1}".format(descripcion, detalle))
    return salida, errores


def _quitar_directivas_de_enlace(ruta):
    """Vacia las lineas .global/.externo (igual que app._quitar_directivas_de_enlace
    y que el sed de spl.sh): con un solo modulo no hay enlace entre modulos."""
    with open(ruta, "r", encoding="utf-8") as f:
        lineas = f.readlines()
    limpias = []
    for linea in lineas:
        primera = linea.lstrip().split(None, 1)
        if primera and primera[0].lower() in (".global", ".externo"):
            limpias.append("\n")
        else:
            limpias.append(linea)
    with open(ruta, "w", encoding="utf-8") as f:
        f.writelines(limpias)


def compilar_djl_a_hex(binarios, lib, prog, djl, carpeta, lad=LAD_ACTORES):
    """Compila un .djl de actores a una imagen .hex con la cadena del SPL.

    Replica spl.sh -r (sin ejecutar): preprocesador DJL -> compilador DJL ->
    preprocesador del ensamblador -> (quitar .global/.externo) -> ensamblador ->
    enlazador -x (cargador). Devuelve un ResultadoCompilacion con la ruta del
    .hex y la bitacora de etapas. Logica pura (sin Tkinter).

    binarios: dict con 'preprocesador', 'compilador', 'ensamblador', 'enlazador'.
    lib:      carpeta de librerias DJL/ASM (ejemplos/spl/_lib).
    prog:     carpeta extra de -I para el preprocesador del ensamblador.
    carpeta:  carpeta temporal de trabajo donde se dejan los intermedios.
    lad:      direccion de carga hexadecimal (por defecto 1000, como spl.sh).
    """
    nombre = os.path.splitext(os.path.basename(djl))[0]
    pp_djl = os.path.join(carpeta, nombre + ".pp.djl")
    asm = os.path.join(carpeta, nombre + ".asm")
    pp_asm = os.path.join(carpeta, nombre + ".pp.asm")
    obj = os.path.join(carpeta, nombre + ".obj")
    hexa = os.path.join(carpeta, nombre + ".hex")
    pasos = []

    pasos.append("Compilando escenario DJL: " + os.path.basename(djl))
    pasos.append("  0a. Preprocesador DJL (#include / #define)")
    _ejecutar(binarios["preprocesador"], ["-I", lib, djl, pp_djl],
              "preprocesador DJL", pasos)
    pasos.append("  0b. Compilador DJL -> ensamblador DJ-64")
    _ejecutar(binarios["compilador"], [pp_djl, "-o", asm],
              "compilador DJL", pasos)
    pasos.append("  1. Preprocesador del ensamblador (resuelve #include \"djl.asm\")")
    _ejecutar(binarios["preprocesador"], ["-I", lib, "-I", prog, asm, pp_asm],
              "preprocesador del ensamblador", pasos)
    pasos.append("  2. Union: se quitan .global y .externo")
    _quitar_directivas_de_enlace(pp_asm)
    pasos.append("  3. Ensamblador -> modulo objeto (.obj)")
    _ejecutar(binarios["ensamblador"], [pp_asm, obj], "ensamblador", pasos)
    pasos.append("  4. Cargador (enlazador -x): LAD = {0} -> imagen .hex".format(lad))
    # con un solo modulo, el 'enlazado' que escribe -o es el mismo .obj de entrada
    _ejecutar(binarios["enlazador"], ["-o", obj, "-l", lad, "-x", hexa, obj],
              "enlazador/cargador", pasos)
    if not os.path.isfile(hexa):
        raise ErrorEscenario("el cargador no produjo la imagen .hex esperada: " + hexa)
    pasos.append("  Imagen .hex generada en: " + hexa)
    return ResultadoCompilacion(hexa, pasos)


def orden_nodo2(ejecutable, run_gui, ruta_hex, puerto, traza=False):
    """Orden del subprocess que lanza la segunda ventana (Maquina 2).

    Equivale a:  python3 run_gui.py <hex> --nodo 2 --puerto <puerto> [--traza].
    main() de app.py acepta --traza y lo propaga al monitor de red del nodo 2,
    de modo que la casilla de traza del panel afecta a las dos ventanas. Logica
    pura (sin Tkinter)."""
    orden = [ejecutable, run_gui, ruta_hex, "--nodo", "2", "--puerto", str(puerto)]
    if traza:
        orden.append("--traza")
    return orden


def requiere_teclado(nombre_djl):
    """True si el escenario lee el teclado del nodo 1 (solo semaforo.djl)."""
    return os.path.basename(nombre_djl).lower() == "semaforo.djl"


# --------------------------------------------------------------------------
# Dialogo Toplevel (Opcion A)
# --------------------------------------------------------------------------

class DialogoEscenariosActores:
    """Ventana Toplevel para lanzar un escenario de actores en dos ventanas.

    No reestructura la ventana principal: reutiliza su conectar_red,
    cargar_archivo, turbo_var, _iniciar_ejecucion, perifericos.teclado.teclear
    y _agregar_log a traves del controlador `app`.
    """

    def __init__(self, padre, app, rutas, run_gui, directorio_actores,
                 fuente_mono="TkFixedFont", colores=None):
        """padre: ventana raiz. app: la instancia InterfazEmuladorDJ64 (controlador).
        rutas: dict con 'binarios', 'lib', 'prog'. run_gui: ruta de run_gui.py.
        directorio_actores: carpeta con los .djl oficiales (pruebas/actores)."""
        self._app = app
        self._rutas = rutas
        self._run_gui = run_gui
        self._directorio_actores = directorio_actores
        self._colores = colores or {}
        self._fuente_mono = fuente_mono
        self._ruta_djl = None             # .djl elegido (oficial o "otro")
        self._proceso_m2 = None           # Popen de la Maquina 2 (modo dos maquinas)
        self._carpeta_tmp = None
        self._lanzado = False

        self.ventana = tk.Toplevel(padre)
        self.ventana.title("DJ-64 | Escenarios de actores")
        self.ventana.transient(padre)
        self.ventana.minsize(620, 500)
        fondo = self._colores.get("FONDO", "#1E1E1E")
        self.ventana.configure(bg=fondo)
        self.ventana.protocol("WM_DELETE_WINDOW", self._cerrar)

        # el ultimo modo elegido se recuerda en la ventana principal (app) para
        # que el panel reabra en el mismo modo; por omision "Una maquina".
        modo_inicial = getattr(app, "_modo_actores", MODO_UNA)
        self.modo_var = tk.StringVar(value=modo_inicial)
        self.escenario_var = tk.StringVar(value=ESCENARIOS_UNA_MAQUINA[0])
        self.otro_archivo_var = tk.StringVar(value="")
        self.traza_var = tk.BooleanVar(value=True)
        self.semaforo_var = tk.StringVar(value=ENTRADA_SEMAFORO_POR_DEFECTO)
        self.estado_var = tk.StringVar(value="")

        self._construir()
        self._actualizar_controles()

    # -- construccion de widgets --
    def _construir(self):
        marco = ttk.Frame(self.ventana, padding=(12, 10))
        marco.pack(fill="both", expand=True)
        marco.columnconfigure(0, weight=1)
        marco.rowconfigure(7, weight=1)

        # fila 0: selector de modo (una maquina / dos maquinas)
        fila_modo = ttk.Frame(marco)
        fila_modo.grid(row=0, column=0, sticky="ew", pady=(0, 6))
        ttk.Label(fila_modo, text="MODO:",
                  foreground=self._colores.get("TEXTO_SUAVE", "#A6A6A6"),
                  font=("TkDefaultFont", 8, "bold")).pack(side="left", padx=(0, 6))
        ttk.Radiobutton(fila_modo, text=MODO_UNA, value=MODO_UNA,
                        variable=self.modo_var,
                        command=self._cambio_modo).pack(side="left", padx=(0, 10))
        ttk.Radiobutton(fila_modo, text=MODO_DOS, value=MODO_DOS,
                        variable=self.modo_var,
                        command=self._cambio_modo).pack(side="left")

        # fila 1: escenario
        fila_esc = ttk.Frame(marco)
        fila_esc.grid(row=1, column=0, sticky="ew", pady=(0, 6))
        fila_esc.columnconfigure(1, weight=1)
        ttk.Label(fila_esc, text="ESCENARIO:",
                  foreground=self._colores.get("TEXTO_SUAVE", "#A6A6A6"),
                  font=("TkDefaultFont", 8, "bold")).grid(row=0, column=0, padx=(0, 6))
        self.combo_escenario = ttk.Combobox(
            fila_esc, textvariable=self.escenario_var, state="readonly",
            values=tuple(ESCENARIOS_TODOS) + (ELEGIR_OTRO,))
        self.combo_escenario.grid(row=0, column=1, sticky="ew")
        self.combo_escenario.bind(
            "<<ComboboxSelected>>", lambda e: self._cambio_escenario())

        # fila 2: archivo "otro" (visible solo cuando se elige "otro")
        self.fila_otro = ttk.Frame(marco)
        self.fila_otro.grid(row=2, column=0, sticky="ew", pady=(0, 6))
        self.fila_otro.columnconfigure(1, weight=1)
        ttk.Label(self.fila_otro, text="ARCHIVO:",
                  foreground=self._colores.get("TEXTO_SUAVE", "#A6A6A6"),
                  font=("TkDefaultFont", 8, "bold")).grid(row=0, column=0, padx=(0, 6))
        self.entry_otro = ttk.Entry(
            self.fila_otro, textvariable=self.otro_archivo_var, state="readonly")
        self.entry_otro.grid(row=0, column=1, sticky="ew", padx=(0, 5))
        ttk.Button(self.fila_otro, text="Examinar...",
                   command=self._examinar).grid(row=0, column=2)

        # fila 3: traza de paquetes (solo modo dos maquinas)
        self.fila_traza = ttk.Frame(marco)
        self.fila_traza.grid(row=3, column=0, sticky="ew", pady=(0, 4))
        self.check_traza = ttk.Checkbutton(
            self.fila_traza,
            text="Traza de paquetes (muestra cada paquete de red en el log)",
            variable=self.traza_var)
        self.check_traza.pack(side="left")

        # fila 4: entrada del semaforo (solo modo dos maquinas + semaforo.djl)
        self.fila_sem = ttk.Frame(marco)
        self.fila_sem.grid(row=4, column=0, sticky="ew", pady=(0, 2))
        ttk.Label(self.fila_sem, text="Entrada semaforo:",
                  foreground=self._colores.get("TEXTO_SUAVE", "#A6A6A6"),
                  font=("TkDefaultFont", 8, "bold")).pack(side="left", padx=(0, 6))
        self.entry_sem = ttk.Entry(self.fila_sem, textvariable=self.semaforo_var, width=6)
        self.entry_sem.pack(side="left")
        ttk.Label(self.fila_sem,
                  text='(solo semaforo.djl; va al teclado del nodo 1. "1" = con semaforo, "0" = sin)',
                  foreground=self._colores.get("TEXTO_SUAVE", "#A6A6A6"),
                  font=("TkDefaultFont", 8)).pack(side="left", padx=(8, 0))

        # fila 5: lanzar
        fila_lanzar = ttk.Frame(marco)
        fila_lanzar.grid(row=5, column=0, sticky="ew", pady=(6, 4))
        self.boton_lanzar = ttk.Button(
            fila_lanzar, text="Lanzar",
            style="Accent.TButton", command=self._lanzar)
        self.boton_lanzar.pack(side="left")
        self.boton_cerrar_m2 = ttk.Button(
            fila_lanzar, text="Cerrar Maquina 2", command=self._terminar_m2,
            state="disabled")
        self.boton_cerrar_m2.pack(side="left", padx=(6, 0))

        # fila 6: estado
        ttk.Label(marco, textvariable=self.estado_var,
                  foreground=self._colores.get("AMARILLO", "#DCDCAA"),
                  font=(self._fuente_mono, 9), wraplength=580, justify="left").grid(
            row=6, column=0, sticky="w", pady=(0, 4))

        # fila 7: bitacora detallada (sin caja negra: todo lo que ocurre se ve aqui)
        marco_log = ttk.Frame(marco)
        marco_log.grid(row=7, column=0, sticky="nsew")
        self.visor = tk.Text(
            marco_log, width=80, height=16,
            bg=self._colores.get("PANEL_SECUNDARIO", "#151515"),
            fg=self._colores.get("TEXTO", "#E0E0E0"),
            insertbackground=self._colores.get("TEXTO", "#E0E0E0"),
            font=(self._fuente_mono, 9), wrap="none", relief="flat", padx=8, pady=4,
            state="disabled")
        scroll_y = ttk.Scrollbar(marco_log, orient="vertical", command=self.visor.yview)
        scroll_x = ttk.Scrollbar(marco_log, orient="horizontal", command=self.visor.xview)
        self.visor.configure(yscrollcommand=scroll_y.set, xscrollcommand=scroll_x.set)
        scroll_x.pack(side="bottom", fill="x")
        self.visor.pack(side="left", fill="both", expand=True)
        scroll_y.pack(side="right", fill="y")

    # -- acciones de UI --
    def _cambio_modo(self):
        # recordar el modo en la ventana principal para la proxima apertura
        setattr(self._app, "_modo_actores", self.modo_var.get())
        self._actualizar_controles()

    def _cambio_escenario(self):
        self._actualizar_controles()

    def _actualizar_controles(self):
        es_dos = self.modo_var.get() == MODO_DOS
        es_otro = self.escenario_var.get() == ELEGIR_OTRO
        # mostrar/ocultar la fila del archivo "otro"
        if es_otro:
            self.fila_otro.grid()
        else:
            self.fila_otro.grid_remove()
        # la traza de paquetes y la entrada del semaforo solo aplican a la red:
        # en una sola maquina no hay paquetes ni nodo 1 que lea el semaforo.
        if es_dos:
            self.fila_traza.grid()
            self.fila_sem.grid()
        else:
            self.fila_traza.grid_remove()
            self.fila_sem.grid_remove()
        # resolver la ruta del .djl y si es semaforo (y modo red) activar el campo
        self._ruta_djl = self._resolver_djl()
        usa_teclado = es_dos and bool(self._ruta_djl and requiere_teclado(self._ruta_djl))
        self.entry_sem.configure(state="normal" if usa_teclado else "disabled")
        self.check_traza.configure(state="normal" if es_dos else "disabled")
        # texto del boton y del estado segun el modo
        if es_dos:
            self.boton_lanzar.configure(text="Lanzar (esta ventana = M1, abre M2)")
            self.estado_var.set(
                "Modo dos maquinas: esta ventana sera la Maquina 1 y se abrira "
                "una segunda ventana (Maquina 2) conectada por red.")
        else:
            self.boton_lanzar.configure(text="Lanzar (en esta ventana, sin red)")
            self.estado_var.set(
                "Modo una sola maquina: el escenario se compila y se ejecuta en "
                "ESTA ventana, sin red ni segunda ventana.")

    def _resolver_djl(self):
        """Ruta absoluta del .djl elegido, o None si falta el 'otro'."""
        seleccion = self.escenario_var.get()
        if seleccion == ELEGIR_OTRO:
            ruta = self.otro_archivo_var.get().strip()
            return ruta or None
        return os.path.join(self._directorio_actores, seleccion)

    def _examinar(self):
        ruta = filedialog.askopenfilename(
            parent=self.ventana,
            title="Escenario de actores (.djl)",
            initialdir=self._directorio_actores,
            filetypes=(("Escenario de actores", "*.djl"),
                       ("Todos los archivos", "*")))
        if not ruta:
            return
        self.otro_archivo_var.set(ruta)
        self._actualizar_controles()

    def _log(self, texto):
        # tras cerrar el dialogo (destroy) el visor ya no existe, pero este
        # metodo puede llamarse desde _terminar_m2 al cerrar la ventana principal
        try:
            if not self.ventana.winfo_exists():
                return
        except Exception:  # noqa: BLE001 - ventana ya destruida
            return
        self.visor.configure(state="normal")
        for linea in str(texto).splitlines() or [""]:
            self.visor.insert("end", linea + "\n")
        self.visor.see("end")
        self.visor.configure(state="disabled")

    def _lanzar(self):
        djl = self._resolver_djl()
        if not djl:
            messagebox.showerror(
                "Falta el escenario",
                "Elige un escenario oficial o un archivo .djl con 'Elegir otro...'.",
                parent=self.ventana)
            return
        if not os.path.isfile(djl):
            messagebox.showerror(
                "Escenario no encontrado",
                "No existe el archivo:\n" + djl, parent=self.ventana)
            return
        if self.modo_var.get() == MODO_UNA:
            self._lanzar_una_maquina(djl)
        else:
            self._lanzar_dos_maquinas(djl)

    def _compilar(self, djl):
        """Compila el .djl a .hex y vuelca la bitacora; devuelve la ruta del .hex
        o None si fallo (ya informado en la bitacora y en un messagebox)."""
        self.estado_var.set("Compilando el escenario a .hex...")
        self.ventana.update_idletasks()
        self._carpeta_tmp = tempfile.mkdtemp(prefix="dj64_actores_")
        try:
            resultado = compilar_djl_a_hex(
                self._rutas["binarios"], self._rutas["lib"], self._rutas["prog"],
                djl, self._carpeta_tmp)
        except ErrorEscenario as error:
            for linea in str(error).splitlines():
                self._log(linea)
            self.estado_var.set("No se lanzo nada: la compilacion fallo (ver bitacora).")
            messagebox.showerror("Error al compilar el escenario", str(error),
                                 parent=self.ventana)
            return None
        for paso in resultado.pasos:
            self._log(paso)
        return resultado.ruta_hex

    def _lanzar_una_maquina(self, djl):
        """Modo una sola maquina: compila el .djl, lo carga en ESTA ventana sin
        red y lo ejecuta aqui mismo. No usa puerto ni subprocess (como spl.sh -e)."""
        # si quedaba una Maquina 2 de un lanzamiento anterior, ciérrala
        self._terminar_m2()

        self._log("=" * 60)
        self._log("MODO UNA SOLA MAQUINA: se ejecuta en esta ventana, sin red.")
        self._log("ESCENARIO: " + djl)

        # 1) compilar .djl -> .hex (misma cadena del SPL que el modo dos maquinas)
        ruta_hex = self._compilar(djl)
        if ruta_hex is None:
            return

        # 2) cargar el .hex en ESTA ventana SIN red y ejecutarlo
        try:
            # asegura que la CPU arranque sin nodo: conectar_red(None) deja
            # _red_config = None, de modo que cargar_archivo -> _abrir_red no abre
            # ninguna conexion (equivale a spl.sh -e, un unico DJ-64).
            self._app.conectar_red(None)
            self._app.cargar_archivo(ruta_hex, 0)
        except Exception as error:  # noqa: BLE001 - se informa, no se propaga a Tk
            self._log("FALLO al cargar el escenario en esta ventana: " + str(error))
            self.estado_var.set("No se ejecuto nada: fallo la carga (ver bitacora).")
            messagebox.showerror("Error al cargar el escenario", str(error),
                                 parent=self.ventana)
            return
        self._log("Imagen .hex cargada en esta ventana (sin red).")

        # 3) ejecutar en esta ventana (Turbo, como hace el CLI y el modo dos maquinas)
        self._app.turbo_var.set(True)
        self._app._iniciar_ejecucion()
        self._lanzado = True
        self.boton_cerrar_m2.configure(state="disabled")
        self.estado_var.set(
            "Ejecutando en esta ventana (una sola maquina, sin red). "
            "La salida del programa aparece en la pantalla del DJ-64.")

    def _lanzar_dos_maquinas(self, djl):
        """Modo dos maquinas (comportamiento original intacto): esta ventana es la
        Maquina 1 (nodo 1) y se abre una segunda ventana (nodo 2) por subprocess."""
        # si ya hay una Maquina 2 viva, ciérrala antes de lanzar otra
        self._terminar_m2()

        self._log("=" * 60)
        self._log("ESCENARIO: " + djl)

        # 1) compilar .djl -> .hex con la cadena del SPL
        ruta_hex = self._compilar(djl)
        if ruta_hex is None:
            return

        # 2) puerto libre
        try:
            puerto = puerto_libre()
        except OSError as error:
            self._log("FALLO al pedir un puerto libre: " + str(error))
            self.estado_var.set("No se lanzo nada: no se pudo reservar un puerto.")
            messagebox.showerror("Error de red", str(error), parent=self.ventana)
            return
        self._log("Puerto libre elegido: {0}".format(puerto))

        # 3) esta ventana se vuelve Maquina 1: cargar .hex + conectar nodo 1 + Turbo
        try:
            self._app._traza_red = bool(self.traza_var.get())
            self._app.conectar_red(1, "127.0.0.1", puerto)
            self._app.cargar_archivo(ruta_hex, 0)
            # cargar_archivo reabre la red con la nueva config (nodo 1), asi que
            # queda escuchando en 127.0.0.1:puerto
        except Exception as error:  # noqa: BLE001 - se informa, no se propaga a Tk
            self._log("FALLO al preparar la Maquina 1: " + str(error))
            self.estado_var.set("No se lanzo la Maquina 2: fallo la Maquina 1 (ver bitacora).")
            messagebox.showerror("Error en la Maquina 1", str(error), parent=self.ventana)
            return
        self._log("Maquina 1: .hex cargado y conectada como nodo 1 en 127.0.0.1:{0}.".format(puerto))

        # 3b) entrada del semaforo (no bloqueante): al teclado del nodo 1
        if requiere_teclado(djl):
            valor = (self.semaforo_var.get() or "").strip() or ENTRADA_SEMAFORO_POR_DEFECTO
            self._app.perifericos.teclado.teclear(valor + "\n")
            self._log("Teclado del nodo 1 precargado con \"{0}\" (entrada del semaforo).".format(valor))

        # 4) lanzar la segunda ventana (Maquina 2) por subprocess
        orden = orden_nodo2(sys.executable, self._run_gui, ruta_hex, puerto,
                            traza=self.traza_var.get())
        self._log("Lanzando Maquina 2 con:")
        self._log("  " + " ".join(orden))
        cwd = os.path.dirname(self._run_gui)  # run_gui.py se ejecuta desde core/
        try:
            self._proceso_m2 = subprocess.Popen(orden, cwd=cwd)
        except OSError as error:
            self._log("FALLO al lanzar la Maquina 2: " + str(error))
            self.estado_var.set("La Maquina 1 esta lista pero no se pudo abrir la Maquina 2.")
            messagebox.showerror("Error al lanzar la Maquina 2", str(error),
                                 parent=self.ventana)
            return
        self._log("Maquina 2 lanzada (PID {0}).".format(self._proceso_m2.pid))

        # 5) arrancar la Maquina 1 en Turbo (como hace main() con --nodo)
        self._app.turbo_var.set(True)
        self._app._iniciar_ejecucion()
        self._lanzado = True
        self.boton_cerrar_m2.configure(state="normal")
        self.estado_var.set(
            "Lanzado. M1 = esta ventana (nodo 1), M2 = ventana nueva (nodo 2), "
            "puerto {0}. La traza {1}.".format(
                puerto, "esta activa" if self.traza_var.get() else "esta inactiva"))

    def _terminar_m2(self):
        """Termina el proceso de la Maquina 2 si sigue vivo (sin dejar huerfanos)."""
        proceso = self._proceso_m2
        if proceso is None:
            return
        if proceso.poll() is None:
            try:
                proceso.terminate()
                try:
                    proceso.wait(timeout=2.0)
                except subprocess.TimeoutExpired:
                    proceso.kill()
            except OSError:
                pass
            self._log("Maquina 2 terminada.")
        self._proceso_m2 = None
        # el boton solo existe mientras el dialogo siga vivo; tras cerrarlo
        # (destroy) este metodo aun puede llamarse desde la ventana principal
        try:
            if hasattr(self, "boton_cerrar_m2") and self.ventana.winfo_exists():
                self.boton_cerrar_m2.configure(state="disabled")
        except Exception:  # noqa: BLE001 - widget ya destruido: no pasa nada
            pass

    def _cerrar(self):
        """Cierre del dialogo: solo cierra esta ventana de logs. NO termina la
        Maquina 2, porque cerrar un panel informativo no deberia tumbar una
        ventana de emulador que esta corriendo. La Maquina 2 se termina con el
        boton explicito "Cerrar Maquina 2", cuando acaba su ejecucion, o al
        cerrar la ventana principal (su _cerrar llama a _terminar_m2)."""
        self.ventana.destroy()
