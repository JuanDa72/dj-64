"""Ajustes de la ventana que dependen del sistema operativo.

Dos responsabilidades:

  * habilitar el escalado DPI en Windows para que el texto no se vea borroso;
  * dejar la ventana a pantalla completa (maximizada) por defecto, y hacer que
    el gesto del sistema "Win + flecha arriba" la lleve al mismo estado.
"""

import sys
import warnings


def habilitar_dpi_windows():
    """Activa el escalado DPI por monitor en Windows. No hace nada fuera de Windows."""
    if not sys.platform.startswith("win"):
        return
    try:
        import ctypes

        resultado = ctypes.windll.shcore.SetProcessDpiAwareness(1)
    except (AttributeError, OSError) as error:
        warnings.warn(f"No se pudo habilitar el escalado DPI de Windows: {error}", RuntimeWarning)
        return
    codigo = int(resultado) & 0xFFFFFFFF
    if codigo not in (0, 0x80070005):
        warnings.warn(f"SetProcessDpiAwareness devolvio HRESULT 0x{codigo:08X}", RuntimeWarning)


def _maximizar(root):
    """Maximiza la ventana usando el mecanismo propio de cada plataforma.

    Devuelve True si lo logro. En Windows y la mayoria de los Linux el estado
    'zoomed' funciona; en otros gestores de ventana se recurre a 'wm attributes'.
    """
    try:
        root.state("zoomed")
        return True
    except Exception:
        pass
    try:
        root.attributes("-zoomed", True)
        return True
    except Exception:
        return False


def pantalla_completa(root):
    """Deja la ventana maximizada (ocupando toda la pantalla) por defecto.

    Se aplica tanto de inmediato como en `after_idle` para garantizar que la
    ventana maximice despues de construir todos los widgets (en Windows/Linux,
    llamar `state('zoomed')` antes de poblar el arbol puede revertirse o medir
    un tamano provisional). Si el gestor de ventanas no admite el estado
    maximizado, ajusta la geometria al area de pantalla disponible.
    """
    def _asegurar_maximizada(_evento=None):
        if not _maximizar(root):
            ancho = root.winfo_screenwidth()
            alto = root.winfo_screenheight()
            root.geometry(f"{ancho}x{alto}+0+0")

    root.update_idletasks()
    _asegurar_maximizada()
    root.after_idle(_asegurar_maximizada)

    # Win/Super + flecha arriba y F11 para volver a maximizar rapidamente.
    for secuencia in ("<Super-Up>", "<Mod4-Up>", "<F11>"):
        try:
            root.bind_all(secuencia, lambda _e: root.after_idle(_asegurar_maximizada))
        except Exception:
            pass
