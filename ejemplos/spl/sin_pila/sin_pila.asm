; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de ../ejemplos/spl/sin_pila/sin_pila.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; int hondo(int n [R6+2])   linea 2, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_hondo:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 2: return
            CargarValor   R0, 1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Push          R0
            Llamar        f_hondo
            SumarInm      R7, 1
            Copiar        R1, R0
            Pop           R0
            Sumar         R0, R1
            Saltar        r_hondo
r_hondo:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 3, 0 palabra(s) de locales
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
            ; linea 3: print
            CargarValor   R0, 0
            Push          R0
            Llamar        f_hondo
            SumarInm      R7, 1
            Llamar        imprimir_entero
            ; linea 3: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; cadenas (un caracter por palabra y un 0 al final)
s1:         97, 110, 116, 101, 115, 10, 0      ; "antes\n"

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
