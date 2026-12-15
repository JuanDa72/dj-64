; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de ../ejemplos/spl/local_enorme/local_enorme.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; int main()   linea 2, 60000 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 60000
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 2: asignacion
            Copiar        R0, R6
            SumarInm      R0, -60000
            Push          R0
            CargarValor   R0, 1
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 2: print
            Copiar        R0, R6
            SumarInm      R0, -60000
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            ; linea 2: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
