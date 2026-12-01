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

    Si el gestor de ventanas no admite el estado maximizado, cae a fijar la
    geometria al tamano completo de la pantalla como ultimo recurso. Ademas
    reacciona al gesto 'Win + flecha arriba' (y a la tecla Super sola, que es
    lo que muchos entornos entregan a la aplicacion) volviendo a maximizar.
    """
    root.update_idletasks()
    if not _maximizar(root):
        ancho = root.winfo_screenwidth()
        alto = root.winfo_screenheight()
        root.geometry(f"{ancho}x{alto}+0+0")

    def _al_maximizar(_evento=None):
        root.after_idle(lambda: _maximizar(root))

    # Win/Super + flecha arriba y combinaciones equivalentes que los gestores
    # de ventanas suelen reenviar a la aplicacion.
    for secuencia in ("<Super-Up>", "<Mod4-Up>"):
        try:
            root.bind_all(secuencia, _al_maximizar)
        except Exception:
            pass
