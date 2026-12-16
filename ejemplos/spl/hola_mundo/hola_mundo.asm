; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de salidas/hola_mundo/hola_mundo.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; int main()   linea 2, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 3: print
            Lea           R0, s1
            Llamar        imprimir_texto
            ; linea 4: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; cadenas (un caracter por palabra y un 0 al final)
s1:         72, 111, 108, 97, 44, 32, 109, 117      ; "Hola, mundo\n"
            110, 100, 111, 10, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
