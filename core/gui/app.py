"""Ventana principal del emulador DJ-64 y su orquestacion."""

import argparse
import os
import subprocess
import tempfile
import time
import tkinter as tk
from tkinter import filedialog, messagebox, simpledialog, ttk
from tkinter import font as tkfont

from dj64 import perifericos as P
from dj64.cargador import Cargador, ErrorDeCarga
from dj64.cpu import CPU
from dj64.ensamblador import Ensamblador, ErrorDeEnsamblado
from dj64.isa import MASCARA_DIR, MASCARA_PALABRA
from dj64.red import PUERTO, ConexionTCP, ErrorDeRed

from .cargador_archivos import leer_cp_hex, leer_secciones_hex, leer_secciones_objeto
from .formato import clasificar_direccion, formatear_instruccion, formatear_resumen_parada
from .memoria import MemoriaObservada
from .plataforma import habilitar_dpi_windows, pantalla_completa
from .transformador_spl import DialogoTransformadorSPL, _decodificar
from .escenarios_actores import DialogoEscenariosActores
from .tema import (
    AMARILLO,
    AZUL,
    BASE_CODIGO,
    BORDE,
    FONDO,
    PANEL,
    PANEL_SECUNDARIO,
    TEXTO,
    TEXTO_SUAVE,
    VERDE,
    VERDE_OSCURO,
)

DIRECTORIO_CORE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIRECTORIO_RAIZ = os.path.dirname(DIRECTORIO_CORE)
DIRECTORIO_SPL = os.path.join(DIRECTORIO_RAIZ, "spl")
PREPROCESADOR_SPL = os.path.join(DIRECTORIO_SPL, "preprocesador")
COMPILADOR_SPL = os.path.join(DIRECTORIO_SPL, "compilador")
# Binarios adicionales del SPL que usa el transformador de etapas (dialogo).
ENSAMBLADOR_SPL = os.path.join(DIRECTORIO_SPL, "ensamblador")
ENLAZADOR_SPL = os.path.join(DIRECTORIO_SPL, "enlazador")
LEXICO_SPL = os.path.join(DIRECTORIO_SPL, "lexico")
# Fase 3: los ejemplos se agruparon por ejemplo bajo ejemplos/ y las librerias
# del SPL/DJL (djl.asm, fpu.asm, matematicas.djl, ...) viven en ejemplos/spl/_lib/.
# El preprocesador resuelve #include "djl.asm"/"matematicas.djl" por -I a esa carpeta.
DIRECTORIO_EJEMPLOS = os.path.join(DIRECTORIO_RAIZ, "ejemplos")
EJEMPLOS_CORE = os.path.join(DIRECTORIO_EJEMPLOS, "core")
EJEMPLOS_SPL = os.path.join(DIRECTORIO_EJEMPLOS, "spl")
LIB_SPL = os.path.join(EJEMPLOS_SPL, "_lib")
# compatibilidad: las librerias del SPL que antes estaban en spl/programas/
PROGRAMAS_SPL = LIB_SPL
# Escenarios de actores (comunicacion entre dos DJ-64): los .djl siguen en
# pruebas/actores/ (no se movieron en la Fase 3). run_gui.py es el lanzador que
# el panel de escenarios usa para abrir la segunda ventana (Maquina 2).
ACTORES_DJL = os.path.join(DIRECTORIO_RAIZ, "pruebas", "actores")
RUN_GUI = os.path.join(DIRECTORIO_CORE, "run_gui.py")
# La libreria de ejecucion de actores (actores.asm) la incluye el .asm generado
# por el compilador DJL y vive en spl/programas/ (igual que el -I extra de
# spl.sh). El preprocesador del ensamblador la resuelve con este -I.
DIRECTORIO_PROGRAMAS_SPL = os.path.join(DIRECTORIO_SPL, "programas")
EJEMPLOS = {
    "Factorial recursivo (Tarea 9)": os.path.join("factorial", "factorial.asm"),
    "Fibonacci iterativo (Tarea 9)": os.path.join("fibonacci", "fibonacci.asm"),
    "Busqueda binaria (Tarea 9)": os.path.join("busqueda", "busqueda.asm"),
    "Raiz cuadrada IEEE 754 (Tarea 17)": os.path.join("raiz", "raiz.asm"),
    "Constante de Brun IEEE 754 (Tarea 17)": os.path.join("brun", "brun.asm"),
}


class InterfazEmuladorDJ64:
    """GUI para cargar, inspeccionar y ejecutar programas DJ-64."""

    def __init__(self, root=None):
        if root is None:
            habilitar_dpi_windows()
            root = tk.Tk()
        self.root = root
        self.root.title("DJ-64 | Consola de arquitectura")
        ancho_min = min(980, max(780, self.root.winfo_screenwidth() - 60))
        alto_min = min(640, max(540, self.root.winfo_screenheight() - 90))
        self.root.minsize(ancho_min, alto_min)

        self.fuente_mono = self._elegir_fuente_mono()
        self._sashes_inicializados = False
        self._after_id = None
        self._ejecutando = False
        self._archivo_cargado = None
        self._pc_inicial = 0
        self._direcciones_codigo = set()
        self._direcciones_datos = set()
        self._salida_mmio = ""
        self._red_config = None         # (nodo, host, puerto) o None: sin red
        self._conexion = None
        self._traza_red = True          # monitor de paquetes -> log (equivale a --traza del CLI)
        self._dialogo_actores = None    # DialogoEscenariosActores abierto (o None)

        self.estado_var = tk.StringVar(value="SIN PROGRAMA")
        self.ejemplo_var = tk.StringVar(value="")
        self.pasos_var = tk.StringVar(value="Ciclos: 0")
        self.instruccion_var = tk.StringVar(value="IR: 0x0000000000000000")
        self.speed_var = tk.DoubleVar(value=120)
        self.speed_label_var = tk.StringVar(value="120 ms")
        self.turbo_var = tk.BooleanVar(value=False)
        self.cache_var = tk.StringVar(value="Hits 0  |  Misses 0  |  Hit rate 0.0%")
        self.ram_count_var = tk.StringVar(value="0 palabras activas")
        self.mmio_status_var = tk.StringVar(value="")

        self.memoria = MemoriaObservada()
        self.cpu = CPU(self.memoria)
        self.cargador = Cargador(self.memoria, self.cpu)
        self.perifericos = P.Perifericos(
            self.memoria,
            entrada_fn=self._entrada_teclado,
            salida=self._salida_pantalla,
        )

        self._configurar_estilos()
        self._crear_interfaz()
        self.actualizar_gui()
        pantalla_completa(self.root)
        self.root.update_idletasks()
        self._ajustar_sashes_iniciales()
        self.root.after_idle(self._ajustar_sashes_iniciales)
        self.paneles.bind("<Configure>", self._al_redimensionar_paneles)
        self.root.protocol("WM_DELETE_WINDOW", self._cerrar)

    def _elegir_fuente_mono(self):
        disponibles = set(tkfont.families(self.root))
        for nombre in ("Consolas", "Courier New", "DejaVu Sans Mono", "Liberation Mono", "Monospace"):
            if nombre in disponibles:
                return nombre
        return "TkFixedFont"

    def _configurar_estilos(self):
        estilo = ttk.Style(self.root)
        if "clam" in estilo.theme_names():
            estilo.theme_use("clam")
        estilo.configure(".", background=FONDO, foreground=TEXTO, font=("TkDefaultFont", 10))
        estilo.configure("TFrame", background=FONDO)
        estilo.configure("Panel.TLabelframe", background=PANEL, bordercolor=BORDE, relief="solid")
        estilo.configure(
            "Panel.TLabelframe.Label",
            background=PANEL,
            foreground=VERDE,
            font=("TkDefaultFont", 10, "bold"),
        )
        estilo.configure("TLabel", background=FONDO, foreground=TEXTO)
        estilo.configure("Muted.TLabel", foreground=TEXTO_SUAVE)
        fuente_tabla = tkfont.Font(root=self.root, family=self.fuente_mono, size=9)
        alto_fila = max(20, fuente_tabla.metrics("linespace") + 6)
        estilo.configure("TButton", padding=(8, 3))
        estilo.configure("Accent.TButton", background=AZUL, foreground="#FFFFFF", padding=(10, 4))
        estilo.map("Accent.TButton", background=[("active", "#1683C7"), ("disabled", "#3A3A3D")])
        estilo.configure("Run.TButton", background="#277A68", foreground="#FFFFFF", padding=(10, 4))
        estilo.map("Run.TButton", background=[("active", "#31967F"), ("disabled", "#3A3A3D")])
        estilo.configure("Treeview", background=PANEL_SECUNDARIO, fieldbackground=PANEL_SECUNDARIO,
                         foreground=TEXTO, rowheight=alto_fila, font=(self.fuente_mono, 9))
        estilo.configure("Treeview.Heading", background="#353538", foreground=TEXTO,
                         font=("TkDefaultFont", 9, "bold"))
        estilo.map("Treeview", background=[("selected", AZUL)], foreground=[("selected", "#FFFFFF")])
        estilo.configure("TScale", background=PANEL)
        estilo.configure("TPanedwindow", background=FONDO)

    def _crear_interfaz(self):
        contenedor = ttk.Frame(self.root, padding=(10, 6))
        self.root.columnconfigure(0, weight=1)
        self.root.rowconfigure(0, weight=1)
        contenedor.grid(row=0, column=0, sticky="nsew")
        contenedor.columnconfigure(0, weight=1)
        contenedor.rowconfigure(1, weight=1)

        cabecera = ttk.Frame(contenedor)
        cabecera.grid(row=0, column=0, sticky="ew", pady=(0, 5))
        ttk.Label(cabecera, text="DJ-64", font=("TkDefaultFont", 18, "bold"),
                  foreground=VERDE).pack(side="left")
        ttk.Label(cabecera, text="  CONSOLA DE ARQUITECTURA  /  VON NEUMANN",
                  style="Muted.TLabel", font=(self.fuente_mono, 10)).pack(side="left", padx=12, pady=(4, 0))
        ttk.Label(cabecera, textvariable=self.estado_var, foreground=AMARILLO,
                  font=(self.fuente_mono, 10, "bold")).pack(side="right", pady=(4, 0))
        acentos = tk.Frame(cabecera, bg=FONDO)
        acentos.pack(side="right", padx=18, pady=(4, 0))
        for color in (AZUL, VERDE, "#C586C0", "#CE9178"):
            tk.Frame(acentos, bg=color, width=15, height=5).pack(side="left", padx=2)

        self.paneles = ttk.Panedwindow(contenedor, orient="vertical")
        self.paneles.grid(row=1, column=0, sticky="nsew")
        self.superior = ttk.Panedwindow(self.paneles, orient="horizontal")
        self.inferior = ttk.Panedwindow(self.paneles, orient="horizontal")
        self.paneles.add(self.superior, weight=1)
        self.paneles.add(self.inferior, weight=1)

        cpu_panel = self._crear_panel(self.superior, "01  CPU Y BANDERAS ALU")
        controles_panel = self._crear_panel(self.superior, "02  CONTROL Y DECODIFICADOR")
        memoria_panel = self._crear_panel(self.inferior, "03  RAM Y CACHE")
        io_panel = self._crear_panel(self.inferior, "04  CONSOLA Y E/S MMIO")
        self.superior.add(cpu_panel, weight=5)
        self.superior.add(controles_panel, weight=4)
        self.inferior.add(memoria_panel, weight=5)
        self.inferior.add(io_panel, weight=4)

        self._crear_panel_cpu(cpu_panel)
        self._crear_panel_controles(controles_panel)
        self._crear_panel_memoria(memoria_panel)
        self._crear_panel_io(io_panel)

    def _al_redimensionar_paneles(self, evento):
        if not self._sashes_inicializados and evento.height > 200 and evento.width > 300:
            self._sashes_inicializados = True
            self.root.after_idle(self._ajustar_sashes_iniciales)

    def _ajustar_sashes_iniciales(self):
        alto = self.paneles.winfo_height()
        if alto > 100:
            req_sup = self.superior.winfo_reqheight()
            req_inf = self.inferior.winfo_reqheight()
            if req_sup + req_inf > 0:
                proporcion = req_sup / (req_sup + req_inf)
                proporcion = max(0.38, min(0.44, proporcion))
            else:
                proporcion = 0.41
            self.paneles.sashpos(0, int(alto * proporcion))
        ancho_sup = self.superior.winfo_width()
        if ancho_sup > 100:
            self.superior.sashpos(0, int(ancho_sup * 0.55))
        ancho_inf = self.inferior.winfo_width()
        if ancho_inf > 100:
            self.inferior.sashpos(0, int(ancho_inf * 0.48))

    @staticmethod
    def _crear_panel(paned, titulo):
        panel = ttk.LabelFrame(paned, text=titulo, style="Panel.TLabelframe", padding=(8, 5))
        return panel

    def _crear_panel_cpu(self, panel):
        contenido = ttk.Frame(panel)
        contenido.pack(fill="both", expand=True)
        indicadores = ttk.Frame(contenido)
        indicadores.pack(side="left", fill="y", padx=(0, 12))
        banco = ttk.Frame(contenido)
        banco.pack(side="left", fill="both", expand=True)

        banda_banderas = ttk.Frame(indicadores)
        banda_banderas.pack(fill="x", pady=(0, 7))
        self._widgets_banderas = {}
        for bandera in ("Z", "N", "P"):
            tarjeta = tk.Frame(banda_banderas, bg=PANEL_SECUNDARIO, padx=7, pady=4)
            tarjeta.pack(side="left", fill="x", expand=True, padx=(0, 4))
            valor = tk.Label(tarjeta, text=f"{bandera} 0", bg="#353538", fg=TEXTO_SUAVE,
                             font=(self.fuente_mono, 11, "bold"), padx=7)
            valor.pack()
            self._widgets_banderas[bandera] = valor

        registros_especiales = ttk.Frame(indicadores)
        registros_especiales.pack(fill="x")
        self._vars_especiales = {}
        especiales = (("PC / CP", "pc"), ("IR / RI", "ir"), ("SP / PE (R7)", "sp"),
                      ("MAR", "mar"), ("MDR", "mdr"))
        for titulo, clave in especiales:
            celda = tk.Frame(registros_especiales, bg=PANEL_SECUNDARIO, padx=7, pady=3)
            celda.pack(fill="x", pady=2)
            etiqueta = tk.Label(celda, text=titulo, bg=PANEL_SECUNDARIO, fg=TEXTO_SUAVE,
                                font=("TkDefaultFont", 8, "bold"), anchor="w")
            etiqueta.pack(side="left")
            variable = tk.StringVar(value="0x" + "0" * (8 if clave in ("pc", "mar") else 16))
            valor = tk.Label(celda, textvariable=variable, bg=PANEL_SECUNDARIO, fg=VERDE,
                             font=(self.fuente_mono, 9, "bold"), anchor="e")
            valor.pack(side="right")
            self._vars_especiales[clave] = variable
            if clave == "pc":
                celda.configure(cursor="hand2")
                for widget in (celda, etiqueta, valor):
                    widget.bind("<Double-1>", self._editar_pc)

        ttk.Label(banco, text="BANCO DE REGISTROS  /  R0-R7",
                  foreground=TEXTO_SUAVE, font=("TkDefaultFont", 8, "bold")).pack(anchor="w", pady=(0, 3))
        marco_registros = ttk.Frame(banco)
        marco_registros.pack(fill="both", expand=True, pady=2)
        self.registros_tree = ttk.Treeview(
            marco_registros, columns=("registro", "valor"), show="headings", height=4
        )
        self.registros_tree.heading("registro", text="REG")
        self.registros_tree.heading("valor", text="VALOR HEXADECIMAL (64 BITS)")
        self.registros_tree.column("registro", width=65, stretch=False, anchor="center")
        self.registros_tree.column("valor", width=220, anchor="w")
        scroll_reg = ttk.Scrollbar(marco_registros, orient="vertical", command=self.registros_tree.yview)
        self.registros_tree.configure(yscrollcommand=scroll_reg.set)
        self.registros_tree.pack(side="left", fill="both", expand=True)
        scroll_reg.pack(side="right", fill="y")

    def _crear_panel_controles(self, panel):
        panel.columnconfigure(0, weight=1)
        panel.rowconfigure(5, weight=1)

        acciones_carga = ttk.Frame(panel)
        acciones_carga.grid(row=0, column=0, sticky="ew", pady=(0, 4))
        acciones_carga.columnconfigure(0, weight=1)
        acciones_carga.columnconfigure(1, weight=1)
        self.boton_cargar = ttk.Button(
            acciones_carga, text="Cargar (.obj / .hex / .bin / .asm / .djl)",
            style="Accent.TButton", command=self._seleccionar_archivo,
        )
        self.boton_cargar.grid(row=0, column=0, sticky="ew", padx=(0, 5))
        ttk.Button(acciones_carga, text="Fijar PC / CP",
                   command=self._editar_pc).grid(row=0, column=1, sticky="ew")
        ttk.Button(acciones_carga, text="Transformador SPL...",
                   command=self._abrir_transformador_spl).grid(
            row=1, column=0, sticky="ew", padx=(0, 5), pady=(4, 0))
        ttk.Button(acciones_carga, text="Escenarios de actores...",
                   command=self._abrir_escenarios_actores).grid(
            row=1, column=1, sticky="ew", pady=(4, 0))

        selector_ejemplos = ttk.Frame(panel)
        selector_ejemplos.grid(row=1, column=0, sticky="ew", pady=(0, 4))
        selector_ejemplos.columnconfigure(1, weight=1)
        ttk.Label(selector_ejemplos, text="EJEMPLO:", foreground=TEXTO_SUAVE,
                  font=("TkDefaultFont", 8, "bold")).grid(row=0, column=0, sticky="w", padx=(0, 6))
        self.ejemplo_combo = ttk.Combobox(
            selector_ejemplos, textvariable=self.ejemplo_var,
            values=tuple(EJEMPLOS), state="readonly", width=22,
        )
        self.ejemplo_combo.grid(row=0, column=1, sticky="ew", padx=(0, 5))
        ttk.Button(selector_ejemplos, text="Cargar ejemplo",
                   command=self._cargar_ejemplo).grid(row=0, column=2, sticky="ew")

        botones = ttk.Frame(panel)
        botones.grid(row=2, column=0, sticky="ew")
        self.boton_paso = ttk.Button(botones, text="STEP >", command=self._paso)
        self.boton_rapido = ttk.Button(botones, text="RUN >>| Rapido", style="Run.TButton",
                                       command=self._ejecutar_rapido)
        self.boton_run = ttk.Button(botones, text="RUN >> Animado", style="Run.TButton",
                                    command=self._iniciar_ejecucion)
        self.boton_pausa = ttk.Button(botones, text="PAUSE ||", command=self._pausar)
        self.boton_reset = ttk.Button(botones, text="RESET", command=self._reiniciar)
        fila_acciones = (
            self.boton_paso, self.boton_rapido, self.boton_run,
            self.boton_pausa, self.boton_reset,
        )
        for columna, boton in enumerate(fila_acciones):
            relleno = (0, 4) if columna < len(fila_acciones) - 1 else (0, 0)
            boton.grid(row=0, column=columna, sticky="ew", padx=relleno, pady=2)
            botones.columnconfigure(columna, weight=1)

        velocidad = ttk.Frame(panel)
        velocidad.grid(row=3, column=0, sticky="ew", pady=(3, 0))
        velocidad.columnconfigure(1, weight=1)
        ttk.Label(velocidad, text="VELOCIDAD:", foreground=TEXTO_SUAVE,
                  font=("TkDefaultFont", 8, "bold")).grid(row=0, column=0, sticky="w", padx=(0, 8))
        ttk.Scale(velocidad, from_=10, to=1000, orient="horizontal", variable=self.speed_var,
                  command=self._cambio_velocidad).grid(row=0, column=1, sticky="ew")
        ttk.Label(velocidad, textvariable=self.speed_label_var, foreground=VERDE,
                  font=(self.fuente_mono, 9, "bold")).grid(row=0, column=2, sticky="e", padx=(8, 0))
        # muchas instrucciones por cuadro, sin listarlas en el log: para programas
        # largos, como los de actores
        ttk.Checkbutton(velocidad, text="Turbo", variable=self.turbo_var).grid(row=0, column=3, padx=(8, 0))

        ttk.Separator(panel).grid(row=4, column=0, sticky="ew", pady=4)

        caja_ir = ttk.Frame(panel)
        caja_ir.grid(row=5, column=0, sticky="nsew")
        caja_ir.columnconfigure(0, weight=1)
        cabecera_ir = ttk.Frame(caja_ir)
        cabecera_ir.grid(row=0, column=0, sticky="ew")
        ttk.Label(cabecera_ir, text="INSTRUCCION EN IR / RI", foreground=TEXTO_SUAVE,
                  font=("TkDefaultFont", 8, "bold")).pack(side="left")
        self.pasos_label = ttk.Label(cabecera_ir, textvariable=self.pasos_var, style="Muted.TLabel",
                                     font=(self.fuente_mono, 9, "bold"))
        self.pasos_label.pack(side="right")

        self.instruccion_label = tk.Label(
            caja_ir,
            textvariable=self.instruccion_var,
            bg="#182C36",
            fg="#9CDCFE",
            font=(self.fuente_mono, 10, "bold"),
            justify="left",
            anchor="w",
            padx=10,
            pady=5,
            wraplength=420,
        )
        self.instruccion_label.grid(row=1, column=0, sticky="ew", pady=(3, 0))
        caja_ir.bind(
            "<Configure>",
            lambda e: self.instruccion_label.configure(wraplength=max(180, e.width - 24)),
        )

    def _crear_panel_memoria(self, panel):
        panel.columnconfigure(0, weight=1)
        panel.rowconfigure(2, weight=3)
        panel.rowconfigure(4, weight=1)

        resumen = ttk.Frame(panel)
        resumen.grid(row=0, column=0, sticky="ew", pady=(0, 3))
        ttk.Label(resumen, textvariable=self.ram_count_var, style="Muted.TLabel").pack(side="left")
        ttk.Label(resumen, textvariable=self.cache_var, foreground=VERDE,
                  font=(self.fuente_mono, 9, "bold")).pack(side="right")

        edicion_ram = ttk.Frame(panel)
        edicion_ram.grid(row=1, column=0, sticky="ew", pady=(0, 4))
        ttk.Button(edicion_ram, text="Modificar palabra",
                   command=self._modificar_palabra).pack(side="left", padx=(0, 5))
        ttk.Button(edicion_ram, text="Modificar bit",
                   command=self._modificar_bit).pack(side="left")

        marco_ram = ttk.Frame(panel)
        marco_ram.grid(row=2, column=0, sticky="nsew")
        columnas = ("direccion", "palabra", "seccion")
        self.ram_tree = ttk.Treeview(marco_ram, columns=columnas, show="headings", height=2)
        self.ram_tree.heading("direccion", text="DIRECCION ABSOLUTA")
        self.ram_tree.heading("palabra", text="PALABRA 64 BITS")
        self.ram_tree.heading("seccion", text="CONTENIDO / SECCION")
        self.ram_tree.column("direccion", width=135, minwidth=105, stretch=False, anchor="w")
        self.ram_tree.column("palabra", width=185, minwidth=155, stretch=True, anchor="w")
        self.ram_tree.column("seccion", width=125, minwidth=95, stretch=True, anchor="w")
        scroll_ram = ttk.Scrollbar(marco_ram, orient="vertical", command=self.ram_tree.yview)
        self.ram_tree.configure(yscrollcommand=scroll_ram.set)
        self.ram_tree.pack(side="left", fill="both", expand=True)
        scroll_ram.pack(side="right", fill="y")
        self.ram_tree.tag_configure("pc", background=VERDE_OSCURO, foreground=VERDE)

        ttk.Label(panel, text="LINEAS ACTIVAS DE CACHE", foreground=TEXTO_SUAVE,
                  font=("TkDefaultFont", 8, "bold")).grid(row=3, column=0, sticky="w", pady=(5, 2))
        marco_cache = ttk.Frame(panel)
        marco_cache.grid(row=4, column=0, sticky="nsew")
        self.cache_tree = ttk.Treeview(
            marco_cache, columns=("indice", "etiqueta", "base", "palabras"), show="headings", height=1
        )
        for clave, titulo, ancho in (
            ("indice", "IDX", 45), ("etiqueta", "TAG", 65),
            ("base", "BASE", 100), ("palabras", "PALABRAS", 250),
        ):
            self.cache_tree.heading(clave, text=titulo)
            self.cache_tree.column(clave, width=ancho, stretch=clave == "palabras", anchor="w")
        scroll_cache = ttk.Scrollbar(marco_cache, orient="vertical", command=self.cache_tree.yview)
        self.cache_tree.configure(yscrollcommand=scroll_cache.set)
        self.cache_tree.pack(side="left", fill="both", expand=True)
        scroll_cache.pack(side="right", fill="y")

    def _crear_panel_io(self, panel):
        panel.columnconfigure(0, weight=1)
        panel.rowconfigure(2, weight=5)
        panel.rowconfigure(5, weight=3)

        ttk.Label(panel, textvariable=self.mmio_status_var, style="Muted.TLabel",
                  font=(self.fuente_mono, 8)).grid(row=0, column=0, sticky="w", pady=(0, 2))
        ttk.Label(panel, text="PANTALLA MMIO  /  0xFFFF0010-0xFFFF0011",
                  foreground=TEXTO_SUAVE, font=("TkDefaultFont", 8, "bold")).grid(row=1, column=0, sticky="w")
        marco_pantalla = ttk.Frame(panel)
        marco_pantalla.grid(row=2, column=0, sticky="nsew", pady=(2, 4))
        self.pantalla_text = tk.Text(
            marco_pantalla, width=28, height=8, bg="#151515", fg=VERDE, insertbackground=TEXTO,
            font=(self.fuente_mono, 10), wrap="word", relief="flat", padx=8, pady=4,
        )
        scroll_pantalla = ttk.Scrollbar(marco_pantalla, orient="vertical", command=self.pantalla_text.yview)
        self.pantalla_text.configure(yscrollcommand=scroll_pantalla.set, state="disabled")
        self.pantalla_text.pack(side="left", fill="both", expand=True)
        scroll_pantalla.pack(side="right", fill="y")

        controles_mmio = ttk.Frame(panel)
        controles_mmio.grid(row=3, column=0, sticky="ew", pady=(0, 4))
        controles_mmio.columnconfigure(0, weight=1)
        controles_mmio.columnconfigure(1, weight=1)
        ttk.Button(controles_mmio, text="Simular tecla",
                   command=self._simular_tecla).grid(row=0, column=0, sticky="ew", padx=(0, 4))
        ttk.Button(controles_mmio, text="Enviar palabra por red",
                   command=self._enviar_red).grid(row=0, column=1, sticky="ew")
        self.boton_red = ttk.Button(controles_mmio, text="Conectar con otra maquina",
                                    command=self._configurar_red)
        self.boton_red.grid(row=1, column=0, columnspan=2, sticky="ew", pady=(3, 0))

        ttk.Label(panel, text="LOG DE EJECUCION", foreground=TEXTO_SUAVE,
                  font=("TkDefaultFont", 8, "bold")).grid(row=4, column=0, sticky="w")
        marco_log = ttk.Frame(panel)
        marco_log.grid(row=5, column=0, sticky="nsew", pady=(2, 0))
        self.log_text = tk.Text(
            marco_log, width=28, height=5, bg="#151515", fg=TEXTO, insertbackground=TEXTO,
            font=(self.fuente_mono, 9), wrap="none", relief="flat", padx=8, pady=4,
            state="disabled",
        )
        scroll_log = ttk.Scrollbar(marco_log, orient="vertical", command=self.log_text.yview)
        scroll_log_x = ttk.Scrollbar(marco_log, orient="horizontal", command=self.log_text.xview)
        self.log_text.configure(yscrollcommand=scroll_log.set, xscrollcommand=scroll_log_x.set)
        scroll_log_x.pack(side="bottom", fill="x")
        self.log_text.pack(side="left", fill="both", expand=True)
        scroll_log.pack(side="right", fill="y")

    def _entrada_teclado(self):
        texto = simpledialog.askstring("Entrada MMIO", "Datos para el teclado virtual:", parent=self.root)
        if texto is None:
            return ""
        # El teclado del DJ-64 (TECLADO_DATO) entrega UN CARACTER por lectura, y
        # el runtime de DJL (djl_leer_entero/real/caracter en djl.asm) lee codigos
        # ASCII y parsea los digitos. Hay que entregar el texto tal cual, como hace
        # la CLI con sys.stdin.readline(): Teclado.teclear(str) hace ord() de cada
        # caracter. Si convirtieramos "10 20" a [10, 20], read veria los codigos
        # 10 y 20 (saltos/controles), no los digitos '1','0', y leeria basura.
        return texto + "\n"

    def _salida_pantalla(self, texto):
        self._salida_mmio += texto
        if hasattr(self, "pantalla_text"):
            self.pantalla_text.configure(state="normal")
            self.pantalla_text.insert("end", texto)
            self.pantalla_text.see("end")
            self.pantalla_text.configure(state="disabled")
        if not self.turbo_var.get():
            self._agregar_log(f"MMIO pantalla: {texto!r}")

    def _agregar_log(self, texto):
        if not hasattr(self, "log_text"):
            return
        self.log_text.configure(state="normal")
        self.log_text.insert("end", texto.rstrip() + "\n")
        self.log_text.see("end")
        self.log_text.configure(state="disabled")

    def _clasificar_direccion(self, direccion):
        return clasificar_direccion(
            direccion,
            memoria=self.memoria,
            codigo=self._direcciones_codigo,
            datos=self._direcciones_datos,
            sp=self.cpu.R[7],
            sp_inicial=CPU.SP_INICIAL,
        )

    def _actualizar_registros(self, estado):
        for item in self.registros_tree.get_children():
            self.registros_tree.delete(item)
        for indice in range(8):
            self.registros_tree.insert(
                "", "end", iid=f"R{indice}",
                values=(f"R{indice}", f"0x{estado['R'][indice] & MASCARA_PALABRA:016X}"),
            )

    def _actualizar_memoria(self, estado):
        for item in self.ram_tree.get_children():
            self.ram_tree.delete(item)
        celdas = dict(self.memoria.ram.celdas())
        pc = estado["CP"] & MASCARA_DIR
        celdas.setdefault(pc, self.memoria.leer_ram(pc))
        self.ram_count_var.set(f"{self.memoria.ram.celdas_usadas()} palabras activas")
        for direccion, palabra in sorted(celdas.items()):
            tags = ("pc",) if direccion == pc else ()
            self.ram_tree.insert(
                "", "end", iid=f"M{direccion:08X}",
                values=(f"0x{direccion:08X}", f"0x{palabra:016X}",
                        self._clasificar_direccion(direccion)),
                tags=tags,
            )
        item_pc = f"M{pc:08X}"
        if self.ram_tree.exists(item_pc):
            self.ram_tree.see(item_pc)

    def _actualizar_cache(self):
        estadisticas = self.memoria.cache.estadisticas()
        hits = estadisticas["aciertos_lectura"] + estadisticas["aciertos_escritura"]
        misses = estadisticas["fallos_lectura"] + estadisticas["fallos_escritura"]
        tasa = hits / (hits + misses) if hits + misses else 0.0
        self.cache_var.set(f"Hits {hits}  |  Misses {misses}  |  Hit rate {tasa:.1%}")
        for item in self.cache_tree.get_children():
            self.cache_tree.delete(item)
        for indice, etiqueta, base, palabras in self.memoria.cache.lineas_activas():
            texto_palabras = " ".join(f"{palabra:016X}" for palabra in palabras)
            self.cache_tree.insert(
                "", "end",
                values=(f"{indice:02d}", f"{etiqueta:X}", f"0x{base:08X}", texto_palabras),
            )

    def actualizar_gui(self):
        """Refresca los registros, RAM, cache, decodificador y estado general."""
        estado = self.cpu.estado()
        self._vars_especiales["pc"].set(f"0x{estado['CP'] & MASCARA_DIR:08X}")
        self._vars_especiales["ir"].set(f"0x{estado['IC'] & MASCARA_PALABRA:016X}")
        self._vars_especiales["sp"].set(f"0x{estado['R'][7] & MASCARA_PALABRA:016X}")
        self._vars_especiales["mar"].set(f"0x{self.memoria.MAR:08X}")
        self._vars_especiales["mdr"].set(f"0x{self.memoria.MDR & MASCARA_PALABRA:016X}")
        self.instruccion_var.set(
            f"IR: 0x{estado['IC'] & MASCARA_PALABRA:016X}   "
            f"{formatear_instruccion(estado['IC'])}"
        )
        for bandera, widget in self._widgets_banderas.items():
            activa = bool(estado["banderas"][bandera])
            widget.configure(
                text=f"{bandera} {int(activa)}",
                bg=VERDE if activa else "#353538",
                fg="#10231F" if activa else TEXTO_SUAVE,
            )
        self.pasos_var.set(f"Ciclos: {estado['pasos']}")
        disco = self.perifericos.disco
        red = self.perifericos.red
        self.mmio_status_var.set(
            f"Teclado {len(self.perifericos.teclado.cola)}  |  "
            f"Disco ptr {disco.puntero:08X}  R/W {disco.lecturas}/{disco.escrituras}  |  "
            f"Red RX {len(red.rx)}  TX {len(red.enviados)}{self._estado_red()}"
        )
        if self._archivo_cargado:
            if estado["mensaje"]:
                self.estado_var.set("ERROR")
            elif self._ejecutando:
                self.estado_var.set("EJECUTANDO")
            else:
                self.estado_var.set("DETENIDA" if estado["detenida"] else "LISTA")
        else:
            self.estado_var.set("SIN PROGRAMA")
        self._actualizar_registros(estado)
        self._actualizar_memoria(estado)
        self._actualizar_cache()
        activo = self._archivo_cargado is not None
        disponible = activo and not estado["detenida"] and not self._ejecutando
        self.boton_paso.configure(state="normal" if disponible else "disabled")
        self.boton_rapido.configure(state="normal" if disponible else "disabled")
        self.boton_run.configure(state="normal" if disponible else "disabled")
        self.boton_pausa.configure(state="normal" if self._ejecutando else "disabled")
        self.boton_reset.configure(state="normal" if activo else "disabled")

    def _cambio_velocidad(self, valor):
        demora = max(10, min(1000, int(float(valor))))
        self.speed_label_var.set(f"{demora} ms")

    def _seleccionar_archivo(self):
        ruta = filedialog.askopenfilename(
            parent=self.root,
            title="Cargar programa DJ-64",
            filetypes=(("Programas DJ-64", "*.obj *.hex *.bin *.asm *.djl"),
                       ("Modulo objeto", "*.obj"), ("Hexadecimal", "*.hex"),
                       ("Binario", "*.bin"), ("Ensamblador", "*.asm"),
                       ("DJL (alto nivel)", "*.djl"),
                       ("Todos los archivos", "*")),
        )
        if not ruta:
            return
        # Un .hex del SPL trae sus direcciones ABSOLUTAS y su punto de entrada en
        # la linea '; CP ...'; el LAD no se usa (se ignora al cargar), asi que no
        # tiene sentido preguntarlo. Para los formatos reubicables (.obj, .bin) y
        # para .asm/.djl (que se ensamblan en una base) si se pide. Un .hex suelto
        # sin '; CP' tambien se pregunta, porque no lleva su direccion dentro.
        extension = os.path.splitext(ruta)[1].lower()
        try:
            es_hex_spl = extension == ".hex" and leer_cp_hex(ruta) is not None
        except OSError:
            es_hex_spl = False
        if es_hex_spl:
            try:
                self.cargar_archivo(ruta, 0)
            except (OSError, ValueError, ErrorDeEnsamblado, ErrorDeCarga) as error:
                self._agregar_log(f"ERROR al cargar {ruta}: {error}")
                self._mostrar_error_largo("No se pudo cargar el programa", str(error))
            return
        lad_texto = simpledialog.askstring(
            "Direccion base de carga",
            "LAD en hexadecimal (ej. 0x00005000):",
            parent=self.root, initialvalue="0x00000000",
        )
        if lad_texto is None:
            return
        try:
            lad = int(lad_texto.strip(), 16)
            if not 0 <= lad <= MASCARA_DIR:
                raise ValueError("LAD debe estar entre 0x00000000 y 0xFFFFFFFF")
            self.cargar_archivo(ruta, lad)
        except (OSError, ValueError, ErrorDeEnsamblado, ErrorDeCarga) as error:
            self._agregar_log(f"ERROR al cargar {ruta}: {error}")
            self._mostrar_error_largo("No se pudo cargar el programa", str(error))

    def _mostrar_error_largo(self, titulo, mensaje):
        """Muestra un error en una ventana redimensionable con texto desplazable.

        messagebox.showerror usa un dialogo nativo de tamano fijo: con mensajes
        largos (muchos errores de compilacion de DJL) el texto se corta y no hay
        forma de leerlo todo. Esta ventana tiene scroll vertical y horizontal,
        se puede agrandar y permite copiar el texto completo."""
        ventana = tk.Toplevel(self.root)
        ventana.title(titulo)
        ventana.configure(background=FONDO)
        ventana.transient(self.root)
        ventana.minsize(480, 220)
        # tamano inicial segun el mensaje, acotado para no exceder la pantalla
        lineas = mensaje.count("\n") + 1
        ancho = min(max((max((len(l) for l in mensaje.splitlines()), default=40)) + 4, 60), 120)
        alto = min(max(lineas + 3, 10), 32)

        marco = ttk.Frame(ventana, padding=10)
        marco.pack(fill="both", expand=True)
        marco.rowconfigure(1, weight=1)
        marco.columnconfigure(0, weight=1)

        ttk.Label(marco, text=titulo, style="Muted.TLabel").grid(
            row=0, column=0, columnspan=2, sticky="w", pady=(0, 6))

        texto = tk.Text(marco, wrap="none", font=(self.fuente_mono, 10),
                        width=ancho, height=alto, background=PANEL_SECUNDARIO,
                        foreground=TEXTO, insertbackground=TEXTO,
                        relief="solid", borderwidth=1, highlightthickness=0)
        texto.grid(row=1, column=0, sticky="nsew")
        barra_v = ttk.Scrollbar(marco, orient="vertical", command=texto.yview)
        barra_v.grid(row=1, column=1, sticky="ns")
        barra_h = ttk.Scrollbar(marco, orient="horizontal", command=texto.xview)
        barra_h.grid(row=2, column=0, sticky="ew")
        texto.configure(yscrollcommand=barra_v.set, xscrollcommand=barra_h.set)
        texto.insert("1.0", mensaje)
        texto.configure(state="disabled")

        fila = ttk.Frame(marco)
        fila.grid(row=3, column=0, columnspan=2, sticky="e", pady=(8, 0))

        def copiar():
            self.root.clipboard_clear()
            self.root.clipboard_append(mensaje)

        ttk.Button(fila, text="Copiar", command=copiar).pack(side="left", padx=(0, 6))
        boton_cerrar = ttk.Button(fila, text="Cerrar", command=ventana.destroy)
        boton_cerrar.pack(side="left")

        ventana.bind("<Escape>", lambda _e: ventana.destroy())
        ventana.update_idletasks()
        ventana.lift()
        boton_cerrar.focus_set()

    def _abrir_transformador_spl(self):
        """Abre el dialogo transformador de etapas del SPL (no ejecuta en el emulador)."""
        rutas = {
            "binarios": {
                "preprocesador": PREPROCESADOR_SPL,
                "compilador": COMPILADOR_SPL,
                "ensamblador": ENSAMBLADOR_SPL,
                "enlazador": ENLAZADOR_SPL,
                "lexico": LEXICO_SPL,
            },
            "lib": LIB_SPL,
            "prog": PROGRAMAS_SPL,
        }
        colores = {
            "FONDO": FONDO, "PANEL": PANEL, "PANEL_SECUNDARIO": PANEL_SECUNDARIO,
            "TEXTO": TEXTO, "TEXTO_SUAVE": TEXTO_SUAVE, "AMARILLO": AMARILLO,
        }
        DialogoTransformadorSPL(self.root, rutas, fuente_mono=self.fuente_mono,
                                colores=colores)

    def _abrir_escenarios_actores(self):
        """Abre el panel que lanza un escenario de actores en dos ventanas (Opcion A).

        Reutiliza conectar_red/cargar_archivo/turbo/_iniciar_ejecucion de esta
        ventana como Maquina 1 y lanza run_gui.py --nodo 2 como Maquina 2."""
        if self._dialogo_actores is not None and self._dialogo_actores.ventana.winfo_exists():
            self._dialogo_actores.ventana.lift()
            self._dialogo_actores.ventana.focus_force()
            return
        rutas = {
            "binarios": {
                "preprocesador": PREPROCESADOR_SPL,
                "compilador": COMPILADOR_SPL,
                "ensamblador": ENSAMBLADOR_SPL,
                "enlazador": ENLAZADOR_SPL,
            },
            "lib": LIB_SPL,
            "prog": DIRECTORIO_PROGRAMAS_SPL,
        }
        colores = {
            "FONDO": FONDO, "PANEL": PANEL, "PANEL_SECUNDARIO": PANEL_SECUNDARIO,
            "TEXTO": TEXTO, "TEXTO_SUAVE": TEXTO_SUAVE, "AMARILLO": AMARILLO,
        }
        self._dialogo_actores = DialogoEscenariosActores(
            self.root, self, rutas, RUN_GUI, ACTORES_DJL,
            fuente_mono=self.fuente_mono, colores=colores)

    def _ejecutar_etapa_spl(self, descripcion, argumentos):
        """Ejecuta un binario de spl/ y devuelve su salida; registra en el log y
        levanta ErrorDeCarga con un mensaje legible si falla."""
        ejecutable = argumentos[0]
        if not os.path.isfile(ejecutable):
            raise ErrorDeCarga(
                "el compilador de DJL no esta disponible; compilalo con "
                "spl/compilar_y_probar.sh")
        try:
            resultado = subprocess.run(
                argumentos, capture_output=True, check=False)
        except OSError as error:
            raise ErrorDeCarga(
                f"no se pudo ejecutar {os.path.basename(ejecutable)}: {error}") from error
        # Capturamos en bytes y decodificamos con tolerancia: el compilador de
        # DJL (C) puede emitir en su stderr acentos en latin-1 o bytes sueltos
        # (p. ej. al reflejar un lexema del fuente). Con text=True, subprocess
        # decodifica UTF-8 estricto y lanzaba UnicodeDecodeError, ocultando el
        # verdadero mensaje de error de compilacion.
        salida = _decodificar(resultado.stdout).strip()
        errores = _decodificar(resultado.stderr).strip()
        if salida:
            for linea in salida.splitlines():
                self._agregar_log(f"  {linea}")
        if resultado.returncode != 0:
            detalle = errores or salida or f"codigo de salida {resultado.returncode}"
            for linea in detalle.splitlines():
                self._agregar_log(f"  {linea}")
            raise ErrorDeCarga(f"{descripcion}: la compilacion de DJL fallo:\n{detalle}")
        if errores:
            for linea in errores.splitlines():
                self._agregar_log(f"  {linea}")
        return salida

    def _compilar_djl(self, ruta):
        """Replica el flujo djl -> pp.djl -> asm -> pp.asm del SPL y devuelve la
        ruta del ensamblador autocontenido, listo para el ensamblador en Python.

        Deja los intermedios (.pp.djl y .asm) en una carpeta temporal y los
        anuncia en el log para que se vea el camino djl -> pp -> asm."""
        if not os.path.isfile(PREPROCESADOR_SPL) or not os.path.isfile(COMPILADOR_SPL):
            raise ErrorDeCarga(
                "el compilador de DJL no esta disponible; compilalo con "
                "spl/compilar_y_probar.sh")
        nombre = os.path.splitext(os.path.basename(ruta))[0]
        carpeta = tempfile.mkdtemp(prefix="dj64_djl_")
        pp_djl = os.path.join(carpeta, nombre + ".pp.djl")
        asm = os.path.join(carpeta, nombre + ".asm")
        pp_asm = os.path.join(carpeta, nombre + ".pp.asm")

        self._agregar_log(f"Compilando DJL: {os.path.basename(ruta)}")
        self._agregar_log("  0a. Preprocesador DJL (#include / #define)")
        self._ejecutar_etapa_spl(
            "preprocesador DJL", [PREPROCESADOR_SPL, "-I", LIB_SPL, ruta, pp_djl])
        self._agregar_log("  0b. Compilador DJL -> ensamblador DJ-64")
        self._ejecutar_etapa_spl("compilador DJL", [COMPILADOR_SPL, pp_djl, "-o", asm])
        # el .asm generado incluye "djl.asm" (en _lib) y, si es de actores,
        # "actores.asm" (en spl/programas); el preprocesador los resuelve con -I
        self._agregar_log("  1. Preprocesador del ensamblador (resuelve #include \"djl.asm\"/\"actores.asm\")")
        self._ejecutar_etapa_spl(
            "preprocesador del ensamblador",
            [PREPROCESADOR_SPL, "-I", LIB_SPL, "-I", DIRECTORIO_PROGRAMAS_SPL, asm, pp_asm])
        # el ensamblador en Python no conoce .global / .externo (enlace de modulos
        # separados); aqui todo quedo en un solo texto, asi que se quitan
        self._agregar_log("  2. Union: se quitan .global y .externo")
        self._quitar_directivas_de_enlace(pp_asm)
        self._agregar_log(f"  Ensamblador generado en {pp_asm}")
        return pp_asm

    @staticmethod
    def _quitar_directivas_de_enlace(ruta):
        """Vacia las lineas .global/.externo del ensamblador para que el
        ensamblador en Python (que solo ve un modulo) pueda procesarlo."""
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

    def cargar_archivo(self, ruta, lad=None):
        """Carga un .obj, .hex, .bin, .asm o .djl, conservando el programa actual si falla.

        Un .djl se compila antes a ensamblador DJ-64 con el preprocesador y el
        compilador de DJL (spl/) y el .asm resultante sigue el mismo camino de
        ensamblado en Python que un .asm normal.
        """
        extension = os.path.splitext(ruta)[1].lower()
        if extension not in (".obj", ".hex", ".bin", ".asm", ".djl"):
            raise ErrorDeCarga("formato no compatible; selecciona .obj, .hex, .bin, .asm o .djl")
        base = 0 if lad is None else lad
        if not isinstance(base, int) or not 0 <= base <= MASCARA_DIR:
            raise ErrorDeCarga("LAD debe estar entre 0x00000000 y 0xFFFFFFFF")

        # un .djl se compila a ensamblador; a partir de ahi es un .asm mas
        ruta_asm = ruta
        if extension == ".djl":
            ruta_asm = self._compilar_djl(ruta)
            extension = ".asm"

        nueva_memoria = MemoriaObservada()
        nuevo_cpu = CPU(nueva_memoria)
        nuevo_cargador = Cargador(nueva_memoria, nuevo_cpu)
        if extension == ".obj":
            codigo, datos = leer_secciones_objeto(ruta, base)
            informacion = nuevo_cargador.cargar_objeto(ruta, base)
            pc_inicial = informacion["PC"]
        elif extension == ".hex":
            codigo, datos, _ = leer_secciones_hex(ruta)
            # El .hex del SPL trae '; CP xxxxxxxx' y sus direcciones son
            # ABSOLUTAS (ya incluyen el LAD con que lo genero el enlazador).
            # Hay que cargarlo con base 0 y arrancar en ese CP, igual que hace
            # correr_dj64.py. Si se le sumara el LAD del dialogo, los datos y el
            # codigo quedarian desplazados y la CPU arrancaria sobre basura (el
            # programa no llega a usar la pantalla). Un .hex suelto sin '; CP'
            # conserva el comportamiento anterior: se respeta la base.
            cp_archivo = leer_cp_hex(ruta)
            base_hex = 0 if cp_archivo is not None else base
            nuevo_cargador.cargar_hex(ruta, base_hex)
            codigo = {(direccion + base_hex) & MASCARA_DIR for direccion in codigo}
            datos = {(direccion + base_hex) & MASCARA_DIR for direccion in datos}
            if cp_archivo is not None:
                pc_inicial = cp_archivo & MASCARA_DIR
            else:
                direcciones = codigo or datos
                pc_inicial = min(direcciones) if direcciones else base_hex
            nuevo_cpu.CP = pc_inicial
        elif extension == ".bin":
            cantidad = nuevo_cargador.cargar_bin(ruta, base)
            codigo = {(base + indice) & MASCARA_DIR for indice in range(cantidad)}
            datos = set()
            pc_inicial = base
            nuevo_cpu.CP = pc_inicial
        else:
            # .asm / .pp.asm: el ensamblador del core resuelve los #include del
            # SPL (djl.asm, fpu.asm, ...) buscandolos en ejemplos/spl/_lib, e
            # ignora las directivas de enlace .global/.externo.
            ensamblador = Ensamblador(rutas_busqueda=[LIB_SPL, PROGRAMAS_SPL])
            ensamblador.leer_archivo(ruta_asm)
            objeto, ensamblado = ensamblador.generar_objeto(os.path.basename(ruta))
            informacion = nuevo_cargador.cargar_objeto_texto(objeto, base)
            pc_inicial = informacion["PC"]
            codigo = {(base + indice) & MASCARA_DIR
                      for indice in range(len(ensamblado.palabras_codigo))}
            inicio_datos = len(ensamblado.palabras_codigo)
            datos = {(base + inicio_datos + indice) & MASCARA_DIR
                     for indice in range(len(ensamblado.palabras_datos))}

        nuevos_perifericos = P.Perifericos(
            nueva_memoria,
            entrada_fn=self._entrada_teclado,
            salida=self._salida_pantalla,
        )
        self._pausar(silencioso=True)
        self.memoria = nueva_memoria
        self.cpu = nuevo_cpu
        self.cargador = nuevo_cargador
        self.perifericos = nuevos_perifericos
        self._abrir_red()
        self._archivo_cargado = os.path.abspath(ruta)
        self._pc_inicial = pc_inicial
        self._direcciones_codigo = codigo
        self._direcciones_datos = datos
        self._salida_mmio = ""
        self.pantalla_text.configure(state="normal")
        self.pantalla_text.delete("1.0", "end")
        self.pantalla_text.configure(state="disabled")
        self._agregar_log(f"Cargado {os.path.basename(ruta)}; PC inicial = 0x{pc_inicial:08X}")
        self.actualizar_gui()

    def _cargar_ejemplo(self):
        nombre = self.ejemplo_var.get()
        if not nombre:
            return
        ruta = os.path.join(EJEMPLOS_CORE, EJEMPLOS[nombre])
        try:
            self.cargar_archivo(ruta, BASE_CODIGO)
        except (OSError, ValueError, ErrorDeEnsamblado, ErrorDeCarga) as error:
            self._agregar_log(f"ERROR al cargar ejemplo {nombre}: {error}")
            self._mostrar_error_largo("No se pudo cargar el ejemplo", str(error))

    @staticmethod
    def _leer_hexadecimal(texto, campo):
        try:
            return int(texto.strip(), 16)
        except ValueError as error:
            raise ValueError(f"{campo} debe ser un numero hexadecimal") from error

    def _pedir_hexadecimal(self, titulo, mensaje):
        texto = simpledialog.askstring(titulo, mensaje, parent=self.root)
        if texto is None:
            return None
        return self._leer_hexadecimal(texto, titulo)

    def _editar_pc(self, evento=None):
        if evento is not None:
            evento.widget.focus_set()
        try:
            direccion = self._pedir_hexadecimal("Fijar PC / CP", "Nueva direccion del PC en hexadecimal:")
            if direccion is None:
                return
            if not 0 <= direccion <= MASCARA_DIR:
                raise ValueError("PC debe estar entre 0x00000000 y 0xFFFFFFFF")
            self.cpu.CP = direccion
            self.cpu.detenida = False
            self.cpu.mensaje = ""
            self._agregar_log(f"PC / CP actualizado a 0x{direccion:08X}.")
            self.actualizar_gui()
        except ValueError as error:
            messagebox.showerror("PC / CP invalido", str(error), parent=self.root)

    def _modificar_palabra(self):
        try:
            direccion = self._pedir_hexadecimal("Modificar palabra", "Direccion hexadecimal de RAM:")
            if direccion is None:
                return
            valor = self._pedir_hexadecimal("Modificar palabra", "Palabra hexadecimal de 64 bits:")
            if valor is None:
                return
            if not 0 <= direccion <= MASCARA_DIR:
                raise ValueError("La direccion debe estar entre 0x00000000 y 0xFFFFFFFF")
            if not 0 <= valor <= MASCARA_PALABRA:
                raise ValueError("La palabra debe estar entre 0x0000000000000000 y 0xFFFFFFFFFFFFFFFF")
            self.memoria.escribir_ram(direccion, valor)
            self._agregar_log(f"RAM[0x{direccion:08X}] = 0x{valor:016X}")
            self.actualizar_gui()
        except ValueError as error:
            messagebox.showerror("No se pudo modificar la RAM", str(error), parent=self.root)

    def _modificar_bit(self):
        try:
            direccion = self._pedir_hexadecimal("Modificar bit", "Direccion hexadecimal de RAM:")
            if direccion is None:
                return
            bit = simpledialog.askinteger(
                "Modificar bit", "Numero de bit (0-63):",
                parent=self.root, minvalue=0, maxvalue=63,
            )
            if bit is None:
                return
            valor = simpledialog.askinteger(
                "Modificar bit", "Nuevo valor del bit (0 o 1):",
                parent=self.root, minvalue=0, maxvalue=1,
            )
            if valor is None:
                return
            if not 0 <= direccion <= MASCARA_DIR:
                raise ValueError("La direccion debe estar entre 0x00000000 y 0xFFFFFFFF")
            self.memoria.escribir_bit(direccion, bit, valor)
            palabra = self.memoria.leer_ram(direccion)
            self._agregar_log(f"RAM[0x{direccion:08X}] = 0x{palabra:016X} (bit {bit} = {valor})")
            self.actualizar_gui()
        except ValueError as error:
            messagebox.showerror("No se pudo modificar el bit", str(error), parent=self.root)

    def _simular_tecla(self):
        texto = simpledialog.askstring(
            "Entrada MMIO", "Caracteres o texto para la cola de TECLADO_DATO (0xFFFF0000):",
            parent=self.root,
        )
        if texto is None:
            return
        self.perifericos.teclado.teclear(texto)
        self._agregar_log(f"Teclado MMIO: {len(texto)} caracter(es) en cola.")
        self.actualizar_gui()

    def _enviar_red(self):
        texto = simpledialog.askstring(
            "Salida MMIO de red", "Palabras decimales o hexadecimales para RED_ENVIAR (separadas por espacios):",
            parent=self.root,
        )
        if texto is None:
            return
        try:
            palabras = [int(token, 0) for token in texto.split()]
            if not palabras:
                raise ValueError("Ingresa al menos una palabra")
            if any(not 0 <= palabra <= MASCARA_PALABRA for palabra in palabras):
                raise ValueError("Cada palabra debe estar entre 0 y 0xFFFFFFFFFFFFFFFF")
            for palabra in palabras:
                self.memoria.escribir_palabra(P.RED_ENVIAR, palabra)
            self._agregar_log(f"Red MMIO: {len(palabras)} palabra(s) enviada(s) por 0x{P.RED_ENVIAR:08X}.")
            self.actualizar_gui()
        except ValueError as error:
            messagebox.showerror("No se pudo enviar por la red", str(error), parent=self.root)

    # ---------------- red entre dos maquinas ----------------
    def _estado_red(self):
        if self._red_config is None:
            return ""
        c = self._conexion
        estado = "cerrada" if c is None else "conectada" if c.conectada else "esperando a la otra"
        return f"  M{self._red_config[0]} {estado}"

    def _configurar_red(self):
        actual = " ".join(map(str, self._red_config)) if self._red_config else f"1 127.0.0.1 {PUERTO}"
        texto = simpledialog.askstring(
            "Red entre dos DJ-64",
            "Numero de esta maquina (1 o 2), direccion de la maquina 1 y puerto.\n"
            "La misma direccion y el mismo puerto en las dos. Vacio: sin red.",
            parent=self.root, initialvalue=actual,
        )
        if texto is None:
            return
        try:
            partes = texto.split()
            if not partes:
                self.conectar_red(None)
                return
            if len(partes) > 3 or partes[0] not in ("1", "2"):
                raise ValueError("Se espera: maquina (1 o 2), direccion y puerto")
            self.conectar_red(int(partes[0]), *partes[1:2], **({"puerto": int(partes[2])} if len(partes) == 3 else {}))
        except (OSError, ValueError) as error:
            messagebox.showerror("No se pudo abrir la red", str(error), parent=self.root)

    def conectar_red(self, nodo, host="127.0.0.1", puerto=PUERTO):
        """Une este DJ-64 a otra ventana (o a otro computador). nodo None: sin red.
        Conviene hacerlo antes de ejecutar: el programa pregunta su numero al empezar."""
        anterior = self._red_config
        self._red_config = (nodo, host, puerto) if nodo else None
        try:
            self._abrir_red()
        except OSError:
            self._red_config = anterior
            raise
        self.root.title(f"DJ-64 M{nodo} | Consola de arquitectura" if nodo else "DJ-64 | Consola de arquitectura")
        self._agregar_log(f"Red: esta es la maquina {nodo} ({host}:{puerto})." if nodo else "Red: desconectada.")
        self.actualizar_gui()

    def _abrir_red(self):
        """Conexion nueva segun la configuracion: al configurarla, al cargar y con RESET."""
        self._cerrar_red()
        red = self.perifericos.red
        red.unir(None)
        red.rx.clear()
        if self._red_config is not None:
            nodo, host, puerto = self._red_config
            self._conexion = ConexionTCP(nodo, host, puerto, paciencia=3600)
            red.descanso = 0.0          # la ventana no puede quedarse esperando
            # el monitor de traza (paquetes -> log) se engancha solo si la traza
            # esta activa; equivale a --traza del CLI (correr_red.py)
            avisar = self._agregar_log if self._traza_red else None
            red.unir(self._conexion, avisar)

    def _cerrar_red(self):
        if self._conexion is not None:
            self._conexion.cerrar(0.3)
            self._conexion = None

    def _paso(self):
        if self._archivo_cargado is None or self._ejecutando:
            return
        self._ejecutar_un_paso()

    def _paso_cpu(self):
        """cpu.paso(), con los errores de red como mensaje de la maquina."""
        try:
            resultado = self.cpu.paso()
        except ErrorDeRed as error:
            self.cpu.detenida = True
            self.cpu.mensaje = f"ERROR DE RED: {error}"
            resultado = None
        if self.cpu.detenida:
            self._cerrar_red()          # entrega lo ultimo que se envio
        return resultado

    def _ejecutar_lote(self, segundos=0.03):
        """Turbo: ejecuta instrucciones durante un momento y refresca una sola vez."""
        red = self.perifericos.red
        red.en_espera = False
        limite = time.monotonic() + segundos
        while not self.cpu.detenida and not red.en_espera and time.monotonic() < limite:
            self._paso_cpu()
        if self.cpu.detenida:
            self._agregar_log(self.cpu.mensaje or formatear_resumen_parada(self.cpu.estado()))
        self.actualizar_gui()

    def _ejecutar_un_paso(self):
        if self.cpu.detenida:
            return None
        resultado = self._paso_cpu()
        if resultado is not None:
            direccion, mnemonico, _ = resultado
            self._agregar_log(
                f"{direccion:08X}  {self.cpu.IC & MASCARA_PALABRA:016X}  "
                f"{formatear_instruccion(self.cpu.IC)}"
            )
            if self.cpu.mensaje:
                self._agregar_log(self.cpu.mensaje)
            elif mnemonico == "Parar":
                self._agregar_log(formatear_resumen_parada(self.cpu.estado()))
        elif self.cpu.mensaje:
            self._agregar_log(self.cpu.mensaje)
        self.actualizar_gui()
        return resultado

    #: tope de instrucciones del modo rapido, para que un bucle infinito no
    #: congele la GUI indefinidamente
    MAX_PASOS_RAPIDO = 5_000_000

    def _ejecutar_rapido(self):
        """Ejecuta el programa de un tiron hasta Parar, sin animacion ni pausas,
        y refresca la pantalla una sola vez al terminar. Mucho mas rapido que el
        modo animado para programas con muchas instrucciones."""
        if self._archivo_cargado is None or self.cpu.detenida:
            return
        # Si habia un run animado (o cualquier ejecucion) en curso, se cancela
        # primero: _pausar detiene el bucle y cancela su after. Asi pasar de
        # animado/step a rapido no deja el flujo a medias ni la UI pillada.
        self._pausar(silencioso=True)
        self._ejecutando = True
        self.estado_var.set("EJECUTANDO")
        self.boton_rapido.configure(state="disabled")
        self.boton_run.configure(state="disabled")
        self.root.update_idletasks()
        pasos_antes = self.cpu.pasos
        self._agregar_log("Ejecucion rapida (sin animacion) iniciada.")
        try:
            # Se ejecuta de un tiron a traves de _paso_cpu (no de cpu.correr)
            # para respetar el manejo de red que agrego main: _paso_cpu
            # convierte ErrorDeRed en una parada con mensaje y cierra la
            # conexion cuando la CPU se detiene. Usar cpu.correr crudo se
            # saltaria esa logica y dejaria la conexion abierta.
            limite = self.cpu.pasos + self.MAX_PASOS_RAPIDO
            while not self.cpu.detenida and self.cpu.pasos < limite:
                self._paso_cpu()
        except Exception as error:  # noqa: BLE001 - se informa, no se propaga a Tk
            self._ejecutando = False
            self._cerrar_red()
            self._agregar_log(f"ERROR durante la ejecucion rapida: {error}")
            self.actualizar_gui()
            messagebox.showerror("Error en la ejecucion", str(error), parent=self.root)
            return
        self._ejecutando = False
        ejecutadas = self.cpu.pasos - pasos_antes
        if self.cpu.detenida:
            self._agregar_log(f"Programa detenido (Parar) tras {ejecutadas} instruccion(es).")
            if self.cpu.mensaje:
                self._agregar_log(self.cpu.mensaje)
            else:
                self._agregar_log(formatear_resumen_parada(self.cpu.estado()))
        else:
            self._agregar_log(
                f"Ejecucion rapida detenida tras {ejecutadas} instruccion(es) "
                f"sin llegar a Parar (limite de {self.MAX_PASOS_RAPIDO}; "
                f"posible bucle infinito). Usa STEP o RESET para continuar.")
        self.actualizar_gui()

    def _iniciar_ejecucion(self):
        if self._archivo_cargado is None or self.cpu.detenida:
            return
        # Cancela cualquier ejecucion previa (otro animado en curso) antes de
        # arrancar, para no dejar dos bucles 'after' agendados a la vez.
        self._pausar(silencioso=True)
        self._ejecutando = True
        self._agregar_log("Ejecucion continua iniciada.")
        self.actualizar_gui()
        self._tick_ejecucion()

    def _tick_ejecucion(self):
        self._after_id = None
        if not self._ejecutando:
            return
        turbo = self.turbo_var.get()
        resultado = self._ejecutar_lote() if turbo else self._ejecutar_un_paso()
        if self.cpu.detenida or (resultado is None and not turbo):
            self._ejecutando = False
            self.actualizar_gui()
            return
        demora = 5 if turbo else max(10, min(1000, int(self.speed_var.get())))
        self._after_id = self.root.after(demora, self._tick_ejecucion)

    def _pausar(self, silencioso=False):
        estaba_ejecutando = self._ejecutando
        self._ejecutando = False
        if self._after_id is not None:
            self.root.after_cancel(self._after_id)
            self._after_id = None
        if estaba_ejecutando and not silencioso:
            self._agregar_log("Ejecucion pausada.")
        if hasattr(self, "boton_pausa"):
            self.actualizar_gui()

    def _reiniciar(self):
        if self._archivo_cargado is None:
            return
        self._pausar(silencioso=True)
        self.cpu.reiniciar()
        self.cpu.CP = self._pc_inicial
        self.memoria.cache.vaciar()
        self.memoria.cache.reiniciar_estadisticas()
        self.memoria.MAR = 0
        self.memoria.MDR = 0
        self._abrir_red()
        self._agregar_log(f"CPU reiniciada; PC = 0x{self._pc_inicial:08X}. RAM conservada.")
        self.actualizar_gui()

    def _cerrar(self):
        self._pausar(silencioso=True)
        # termina la Maquina 2 lanzada desde el panel de actores, si sigue viva,
        # para no dejar procesos/ventanas huerfanos
        if self._dialogo_actores is not None:
            try:
                self._dialogo_actores._terminar_m2()
            except Exception:  # noqa: BLE001 - el cierre no debe fallar por esto
                pass
        self._cerrar_red()
        self.root.destroy()


def main():
    a = argparse.ArgumentParser(description="Interfaz grafica del DJ-64.")
    a.add_argument("archivo", nargs="?", help="programa .hex, .obj, .bin o .asm que se carga al abrir")
    a.add_argument("--nodo", type=int, choices=(1, 2), help="numero de esta maquina en la red")
    a.add_argument("--host", default="127.0.0.1", help="direccion donde escucha la maquina 1")
    a.add_argument("--puerto", type=int, default=PUERTO)
    a.add_argument("--traza", action="store_true",
                   help="muestra los paquetes de la red en el log (como --traza del CLI)")
    op = a.parse_args()
    aplicacion = InterfazEmuladorDJ64()
    if op.archivo:
        # la imagen .hex ya trae direcciones absolutas
        aplicacion.cargar_archivo(op.archivo, 0 if op.archivo.lower().endswith(".hex") else BASE_CODIGO)
    if op.nodo:
        aplicacion._traza_red = op.traza
        aplicacion.conectar_red(op.nodo, op.host, op.puerto)
        aplicacion.turbo_var.set(True)
        # con una imagen ya cargada (caso de los escenarios de actores), arranca
        # sola en Turbo para que las dos ventanas avancen con un solo clic; sin
        # imagen, se queda lista para que el usuario cargue y pulse RUN.
        if op.archivo:
            aplicacion.root.after(0, aplicacion._iniciar_ejecucion)
    aplicacion.root.mainloop()


if __name__ == "__main__":
    main()
