; =====================================================================
;  doble_inclusion.asm - Prueba de la guarda de inclusion con la FPU.
;
;  fpu.asm se incluye dos veces: directamente y a traves de usa_fpu.asm.
;  Sin la guarda, el ensamblador encontraria cada rutina de la FPU
;  definida dos veces ("el simbolo ... ya esta definido"). Con la guarda,
;  el preprocesador copia fpu.asm una sola vez y el programa corre.
; =====================================================================

inicio:     Lea     R0, mensaje
            Llamar  imprimir_texto
            Cargar  R0, a
            Cargar  R1, b
            Llamar  fpu_sumar               ; R0 = a + b
            CargarValor R1, 2               ; con 2 decimales
            Llamar  fpu_imprimir
            Llamar  nueva_linea
            Parar

.datos
mensaje:    "fpu.asm incluida dos veces y copiada una: 1.5 + 2.25 = "
a:          1.5
b:          2.25

#include "../../../ejemplos/spl/_lib/fpu.asm"
#include "usa_fpu.asm"
