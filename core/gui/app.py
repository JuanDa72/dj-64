"""Ventana principal del emulador DJ-64 y su orquestacion."""

import os
import tkinter as tk
from tkinter import filedialog, messagebox, simpledialog, ttk
from tkinter import font as tkfont

from dj64 import perifericos as P
from dj64.cargador import Cargador, ErrorDeCarga
from dj64.cpu import CPU
from dj64.isa import MASCARA_DIR, MASCARA_PALABRA

from .cargador_archivos import leer_secciones_hex, leer_secciones_objeto
from .formato import clasificar_direccion, formatear_instruccion
from .memoria import MemoriaObservada
from .plataforma import habilitar_dpi_windows, pantalla_completa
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


class InterfazEmuladorDJ64:
    """GUI para cargar, inspeccionar y ejecutar programas DJ-64."""

    def __init__(self, root=None):
        if root is None:
            habilitar_dpi_windows()
            root = tk.Tk()
        self.root = root
        self.root.title("DJ-64 | Consola de arquitectura")
        self.root.minsize(1024, 720)
        pantalla_completa(self.root)

        self.fuente_mono = self._elegir_fuente_mono()
        self._after_id = None
        self._ejecutando = False
        self._archivo_cargado = None
        self._pc_inicial = 0
        self._direcciones_codigo = set()
        self._direcciones_datos = set()
        self._salida_mmio = ""

        self.estado_var = tk.StringVar(value="SIN PROGRAMA")
        self.pasos_var = tk.StringVar(value="Ciclos: 0")
        self.instruccion_var = tk.StringVar(value="IR: 0x0000000000000000")
        self.speed_var = tk.DoubleVar(value=120)
        self.speed_label_var = tk.StringVar(value="120 ms")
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
        self.root.update_idletasks()
        self._ajustar_sashes_iniciales()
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
        estilo.configure("Accent.TButton", background=AZUL, foreground="#FFFFFF", padding=(10, 7))
        estilo.map("Accent.TButton", background=[("active", "#1683C7"), ("disabled", "#3A3A3D")])
        estilo.configure("Run.TButton", background="#277A68", foreground="#FFFFFF", padding=(10, 7))
        estilo.map("Run.TButton", background=[("active", "#31967F"), ("disabled", "#3A3A3D")])
        estilo.configure("Treeview", background=PANEL_SECUNDARIO, fieldbackground=PANEL_SECUNDARIO,
                         foreground=TEXTO, rowheight=20, font=(self.fuente_mono, 9))
        estilo.configure("Treeview.Heading", background="#353538", foreground=TEXTO,
                         font=("TkDefaultFont", 9, "bold"))
        estilo.map("Treeview", background=[("selected", AZUL)], foreground=[("selected", "#FFFFFF")])
        estilo.configure("TScale", background=PANEL)
        estilo.configure("TPanedwindow", background=FONDO)

    def _crear_interfaz(self):
        contenedor = ttk.Frame(self.root, padding=12)
        self.root.columnconfigure(0, weight=1)
        self.root.rowconfigure(0, weight=1)
        contenedor.grid(row=0, column=0, sticky="nsew")
        contenedor.columnconfigure(0, weight=1)
        contenedor.rowconfigure(1, weight=1)

        cabecera = ttk.Frame(contenedor)
        cabecera.grid(row=0, column=0, sticky="ew", pady=(0, 10))
        ttk.Label(cabecera, text="DJ-64", font=("TkDefaultFont", 22, "bold"),
                  foreground=VERDE).pack(side="left")
        ttk.Label(cabecera, text="  CONSOLA DE ARQUITECTURA  /  VON NEUMANN",
                  style="Muted.TLabel", font=(self.fuente_mono, 10)).pack(side="left", padx=12, pady=(8, 0))
        ttk.Label(cabecera, textvariable=self.estado_var, foreground=AMARILLO,
                  font=(self.fuente_mono, 10, "bold")).pack(side="right", pady=(8, 0))
        acentos = tk.Frame(cabecera, bg=FONDO)
        acentos.pack(side="right", padx=18, pady=(8, 0))
        for color in (AZUL, VERDE, "#C586C0", "#CE9178"):
            tk.Frame(acentos, bg=color, width=15, height=5).pack(side="left", padx=2)

        self.paneles = ttk.Panedwindow(contenedor, orient="vertical")
        self.paneles.grid(row=1, column=0, sticky="nsew")
        self.superior = ttk.Panedwindow(self.paneles, orient="horizontal")
        self.inferior = ttk.Panedwindow(self.paneles, orient="horizontal")
        self.paneles.add(self.superior, weight=3)
        self.paneles.add(self.inferior, weight=2)

        cpu_panel = self._crear_panel(self.superior, "01  CPU Y BANDERAS ALU")
        controles_panel = self._crear_panel(self.superior, "02  CONTROL Y DECODIFICADOR")
        memoria_panel = self._crear_panel(self.inferior, "03  RAM Y CACHE")
        io_panel = self._crear_panel(self.inferior, "04  CONSOLA Y E/S MMIO")
        self.superior.add(cpu_panel, weight=3)
        self.superior.add(controles_panel, weight=2)
        self.inferior.add(memoria_panel, weight=3)
        self.inferior.add(io_panel, weight=2)

        self._crear_panel_cpu(cpu_panel)
        self._crear_panel_controles(controles_panel)
        self._crear_panel_memoria(memoria_panel)
        self._crear_panel_io(io_panel)

    def _ajustar_sashes_iniciales(self):
        alto = self.paneles.winfo_height()
        if alto > 1:
            self.paneles.sashpos(0, int(alto * 0.54))
        for panel in (self.superior, self.inferior):
            ancho = panel.winfo_width()
            if ancho > 1:
                panel.sashpos(0, int(ancho * 0.58))

    @staticmethod
    def _crear_panel(paned, titulo):
        panel = ttk.LabelFrame(paned, text=titulo, style="Panel.TLabelframe", padding=10)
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
        registros_especiales.pack(fill="both", expand=True)
        self._vars_especiales = {}
        especiales = (("PC / CP", "pc"), ("IR / RI", "ir"), ("SP / PE (R7)", "sp"),
                      ("MAR", "mar"), ("MDR", "mdr"))
        for titulo, clave in especiales:
            celda = tk.Frame(registros_especiales, bg=PANEL_SECUNDARIO, padx=7, pady=3)
            celda.pack(fill="x", pady=2)
            tk.Label(celda, text=titulo, bg=PANEL_SECUNDARIO, fg=TEXTO_SUAVE,
                     font=("TkDefaultFont", 8, "bold"), anchor="w").pack(side="left")
            variable = tk.StringVar(value="0x" + "0" * (8 if clave in ("pc", "mar") else 16))
            tk.Label(celda, textvariable=variable, bg=PANEL_SECUNDARIO, fg=VERDE,
                     font=(self.fuente_mono, 9, "bold"), anchor="e").pack(side="right")
            self._vars_especiales[clave] = variable

        ttk.Label(banco, text="BANCO DE REGISTROS  /  R0-R7",
                  foreground=TEXTO_SUAVE, font=("TkDefaultFont", 8, "bold")).pack(anchor="w", pady=(0, 3))
        self.registros_tree = ttk.Treeview(banco, columns=("registro", "valor"), show="headings", height=8)
        self.registros_tree.heading("registro", text="REG")
        self.registros_tree.heading("valor", text="VALOR HEXADECIMAL (64 BITS)")
        self.registros_tree.column("registro", width=65, stretch=False, anchor="center")
        self.registros_tree.column("valor", width=250, anchor="w")
        self.registros_tree.pack(fill="both", expand=True, pady=5)

    def _crear_panel_controles(self, panel):
        self.boton_cargar = ttk.Button(panel, text="Cargar archivo .obj / .hex",
                                       style="Accent.TButton", command=self._seleccionar_archivo)
        self.boton_cargar.pack(fill="x", pady=(0, 5))

        botones = ttk.Frame(panel)
        botones.pack(fill="x")
        self.boton_paso = ttk.Button(botones, text="STEP  >  Paso", command=self._paso)
        self.boton_run = ttk.Button(botones, text="RUN  >>  Ejecutar", style="Run.TButton",
                                    command=self._iniciar_ejecucion)
        self.boton_pausa = ttk.Button(botones, text="PAUSE  ||", command=self._pausar)
        self.boton_reset = ttk.Button(botones, text="RESET", command=self._reiniciar)
        for indice, boton in enumerate((self.boton_paso, self.boton_run, self.boton_pausa, self.boton_reset)):
            boton.grid(row=indice // 2, column=indice % 2, sticky="ew", padx=(0, 5), pady=2)
        botones.columnconfigure(0, weight=1)
        botones.columnconfigure(1, weight=1)

        velocidad = ttk.Frame(panel)
        velocidad.pack(fill="x", pady=(6, 2))
        ttk.Label(velocidad, text="VELOCIDAD DE EJECUCION", foreground=TEXTO_SUAVE,
                  font=("TkDefaultFont", 8, "bold")).pack(side="left")
        ttk.Label(velocidad, textvariable=self.speed_label_var, foreground=VERDE,
                  font=(self.fuente_mono, 9, "bold")).pack(side="right")
        ttk.Scale(panel, from_=10, to=1000, orient="horizontal", variable=self.speed_var,
                  command=self._cambio_velocidad).pack(fill="x")

        ttk.Separator(panel).pack(fill="x", pady=6)
        ttk.Label(panel, text="INSTRUCCION EN IR / RI", foreground=TEXTO_SUAVE,
                  font=("TkDefaultFont", 8, "bold")).pack(anchor="w")
        self.instruccion_label = tk.Label(
            panel,
            textvariable=self.instruccion_var,
            bg="#182C36",
            fg="#9CDCFE",
            font=(self.fuente_mono, 10, "bold"),
            justify="left",
            anchor="w",
            padx=10,
            pady=9,
            wraplength=420,
        )
        self.instruccion_label.pack(fill="x", expand=False, pady=5)
        self.pasos_label = ttk.Label(panel, textvariable=self.pasos_var, style="Muted.TLabel",
                                     font=(self.fuente_mono, 9))
        self.pasos_label.pack(anchor="w", pady=(5, 0))

    def _crear_panel_memoria(self, panel):
        resumen = ttk.Frame(panel)
        resumen.pack(fill="x", pady=(0, 5))
        ttk.Label(resumen, textvariable=self.ram_count_var, style="Muted.TLabel").pack(side="left")
        ttk.Label(resumen, textvariable=self.cache_var, foreground=VERDE,
                  font=(self.fuente_mono, 9, "bold")).pack(side="right")

        columnas = ("direccion", "palabra", "seccion")
        self.ram_tree = ttk.Treeview(panel, columns=columnas, show="headings", height=4)
        self.ram_tree.heading("direccion", text="DIRECCION ABSOLUTA")
        self.ram_tree.heading("palabra", text="PALABRA 64 BITS")
        self.ram_tree.heading("seccion", text="CONTENIDO / SECCION")
        self.ram_tree.column("direccion", width=150, minwidth=120, stretch=False, anchor="w")
        self.ram_tree.column("palabra", width=200, minwidth=180, stretch=True, anchor="w")
        self.ram_tree.column("seccion", width=150, minwidth=120, stretch=True, anchor="w")
        scroll_ram = ttk.Scrollbar(panel, orient="vertical", command=self.ram_tree.yview)
        scroll_ram.pack(side="right", fill="y")
        self.ram_tree.configure(yscrollcommand=scroll_ram.set)
        self.ram_tree.pack(fill="both", expand=True)
        self.ram_tree.tag_configure("pc", background=VERDE_OSCURO, foreground=VERDE)

        ttk.Label(panel, text="LINEAS ACTIVAS DE CACHE", foreground=TEXTO_SUAVE,
                  font=("TkDefaultFont", 8, "bold")).pack(anchor="w", pady=(7, 3))
        marco_cache = ttk.Frame(panel)
        marco_cache.pack(fill="x")
        self.cache_tree = ttk.Treeview(
            marco_cache, columns=("indice", "etiqueta", "base", "palabras"), show="headings", height=2
        )
        for clave, titulo, ancho in (
            ("indice", "IDX", 45), ("etiqueta", "TAG", 70),
            ("base", "BASE", 105), ("palabras", "PALABRAS", 300),
        ):
            self.cache_tree.heading(clave, text=titulo)
            self.cache_tree.column(clave, width=ancho, stretch=clave == "palabras", anchor="w")
        scroll_cache = ttk.Scrollbar(marco_cache, orient="vertical", command=self.cache_tree.yview)
        self.cache_tree.configure(yscrollcommand=scroll_cache.set)
        self.cache_tree.pack(side="left", fill="x", expand=True)
        scroll_cache.pack(side="right", fill="y")

    def _crear_panel_io(self, panel):
        ttk.Label(panel, textvariable=self.mmio_status_var, style="Muted.TLabel",
                  font=(self.fuente_mono, 8)).pack(anchor="w", pady=(0, 5))
        ttk.Label(panel, text="PANTALLA MMIO  /  0xFFFF0010-0xFFFF0011",
                  foreground=TEXTO_SUAVE, font=("TkDefaultFont", 8, "bold")).pack(anchor="w")
        marco_pantalla = ttk.Frame(panel)
        marco_pantalla.pack(fill="both", expand=True, pady=(3, 8))
        self.pantalla_text = tk.Text(
            marco_pantalla, height=5, bg="#151515", fg=VERDE, insertbackground=TEXTO,
            font=(self.fuente_mono, 10), wrap="word", relief="flat", padx=8, pady=7,
        )
        scroll_pantalla = ttk.Scrollbar(marco_pantalla, orient="vertical", command=self.pantalla_text.yview)
        self.pantalla_text.configure(yscrollcommand=scroll_pantalla.set, state="disabled")
        self.pantalla_text.pack(side="left", fill="both", expand=True)
        scroll_pantalla.pack(side="right", fill="y")

        ttk.Label(panel, text="LOG DE EJECUCION", foreground=TEXTO_SUAVE,
                  font=("TkDefaultFont", 8, "bold")).pack(anchor="w")
        marco_log = ttk.Frame(panel)
        marco_log.pack(fill="both", expand=True, pady=(3, 0))
        self.log_text = tk.Text(
            marco_log, height=10, bg="#151515", fg=TEXTO, insertbackground=TEXTO,
            font=(self.fuente_mono, 9), wrap="none", relief="flat", padx=8, pady=6,
            state="disabled",
        )
        scroll_log = ttk.Scrollbar(marco_log, orient="vertical", command=self.log_text.yview)
        self.log_text.configure(yscrollcommand=scroll_log.set)
        self.log_text.pack(side="left", fill="both", expand=True)
        scroll_log.pack(side="right", fill="y")

    def _entrada_teclado(self):
        texto = simpledialog.askstring("Entrada MMIO", "Datos para el teclado virtual:", parent=self.root)
        if texto is None:
            return ""
        try:
            return [int(valor, 0) for valor in texto.split()]
        except ValueError:
            return texto + "\n"

    def _salida_pantalla(self, texto):
        self._salida_mmio += texto
        if hasattr(self, "pantalla_text"):
            self.pantalla_text.configure(state="normal")
            self.pantalla_text.insert("end", texto)
            self.pantalla_text.see("end")
            self.pantalla_text.configure(state="disabled")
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
            f"Red RX {len(red.rx)}  TX {len(red.enviados)}"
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
            filetypes=(("Modulos DJ-64", "*.obj *.hex"), ("Objeto", "*.obj"),
                       ("Hexadecimal", "*.hex"), ("Todos los archivos", "*")),
        )
        if not ruta:
            return
        lad = None
        if os.path.splitext(ruta)[1].lower() == ".obj":
            lad = simpledialog.askinteger(
                "Direccion base de carga",
                "LAD (direccion inicial, hexadecimal o decimal):",
                parent=self.root, initialvalue=BASE_CODIGO, minvalue=0, maxvalue=MASCARA_DIR,
                base=0,
            )
            if lad is None:
                return
        try:
            self.cargar_archivo(ruta, lad)
        except (OSError, ValueError) as error:
            self._agregar_log(f"ERROR al cargar {ruta}: {error}")
            messagebox.showerror("No se pudo cargar el programa", str(error), parent=self.root)

    def cargar_archivo(self, ruta, lad=None):
        """Carga un .obj reubicable o un .hex absoluto, conservando el programa actual si falla."""
        extension = os.path.splitext(ruta)[1].lower()
        if extension not in (".obj", ".hex"):
            raise ErrorDeCarga("formato no compatible; selecciona un archivo .obj o .hex")

        nueva_memoria = MemoriaObservada()
        nuevo_cpu = CPU(nueva_memoria)
        nuevo_cargador = Cargador(nueva_memoria, nuevo_cpu)
        if extension == ".obj":
            base = BASE_CODIGO if lad is None else lad
            codigo, datos = leer_secciones_objeto(ruta, base)
            informacion = nuevo_cargador.cargar_objeto(ruta, base)
            pc_inicial = informacion["PC"]
        else:
            codigo, datos, direccionado = leer_secciones_hex(ruta)
            base = 0 if direccionado else BASE_CODIGO
            nuevo_cargador.cargar_hex(ruta, base)
            pc_inicial = min(codigo) if codigo else (min(datos) if datos else base)
            if not direccionado:
                codigo = {(direccion + base) & MASCARA_DIR for direccion in codigo}
                datos = {(direccion + base) & MASCARA_DIR for direccion in datos}
            pc_inicial = (pc_inicial + base) & MASCARA_DIR if not direccionado else pc_inicial
            nuevo_cpu.CP = pc_inicial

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

    def _paso(self):
        if self._archivo_cargado is None or self._ejecutando:
            return
        self._ejecutar_un_paso()

    def _ejecutar_un_paso(self):
        if self.cpu.detenida:
            return None
        resultado = self.cpu.paso()
        if resultado is not None:
            direccion, mnemonico, _ = resultado
            self._agregar_log(
                f"{direccion:08X}  {self.cpu.IC & MASCARA_PALABRA:016X}  "
                f"{formatear_instruccion(self.cpu.IC)}"
            )
            if self.cpu.mensaje:
                self._agregar_log(self.cpu.mensaje)
            elif mnemonico == "Parar":
                self._agregar_log("CPU detenida por instruccion Parar.")
        elif self.cpu.mensaje:
            self._agregar_log(self.cpu.mensaje)
        self.actualizar_gui()
        return resultado

    def _iniciar_ejecucion(self):
        if self._archivo_cargado is None or self.cpu.detenida or self._ejecutando:
            return
        self._ejecutando = True
        self._agregar_log("Ejecucion continua iniciada.")
        self.actualizar_gui()
        self._tick_ejecucion()

    def _tick_ejecucion(self):
        self._after_id = None
        if not self._ejecutando:
            return
        resultado = self._ejecutar_un_paso()
        if self.cpu.detenida or resultado is None:
            self._ejecutando = False
            self.actualizar_gui()
            return
        demora = max(10, min(1000, int(self.speed_var.get())))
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
        self._agregar_log(f"CPU reiniciada; PC = 0x{self._pc_inicial:08X}. RAM conservada.")
        self.actualizar_gui()

    def _cerrar(self):
        self._pausar(silencioso=True)
        self.root.destroy()


def main():
    aplicacion = InterfazEmuladorDJ64()
    aplicacion.root.mainloop()


if __name__ == "__main__":
    main()
