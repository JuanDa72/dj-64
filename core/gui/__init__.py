"""Interfaz grafica interactiva del emulador DJ-64 (solo biblioteca estandar).

El paquete esta dividido en modulos con una responsabilidad cada uno:

    tema        colores y constantes de estilo
    plataforma  ajustes dependientes del sistema (DPI y pantalla completa)
    memoria     MemoriaObservada (expone MAR y MDR del bus)
    formato     decodificacion y clasificacion de direcciones para mostrar
    cargador    lectura de secciones de archivos .obj / .hex para la GUI
    app         ventana principal y orquestacion del emulador

El punto de entrada es `main()`, reexportado aqui para conservar la forma de
uso anterior (`from gui import main`).
"""

from .app import InterfazEmuladorDJ64, main

__all__ = ["InterfazEmuladorDJ64", "main"]
