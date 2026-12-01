"""Memoria instrumentada para la GUI."""

from dj64.isa import MASCARA_DIR, MASCARA_PALABRA
from dj64.memoria import Memoria


class MemoriaObservada(Memoria):
    """Memoria que expone el ultimo acceso del bus como MAR y MDR."""

    def __init__(self):
        super().__init__()
        self.MAR = 0
        self.MDR = 0

    def leer_palabra(self, direccion):
        self.MAR = direccion & MASCARA_DIR
        self.MDR = super().leer_palabra(direccion)
        return self.MDR

    def escribir_palabra(self, direccion, valor):
        self.MAR = direccion & MASCARA_DIR
        self.MDR = valor & MASCARA_PALABRA
        super().escribir_palabra(direccion, valor)
