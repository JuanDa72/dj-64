; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de salidas/compilador/taller01/heron.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; float abs_f(float x [R6+2])   linea 6, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_abs_f:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 7: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Cargar        R1, k1
            Llamar        fpu_comparar
            SaltarSiMayorIgual L1
            ; linea 8: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        fpu_neg
            Saltar        r_abs_f
L1:
            ; linea 10: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Saltar        r_abs_f
r_abs_f:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; float heron(float x [R6+3], float y0 [R6+2])   linea 14, 3 palabra(s) de locales
; ---------------------------------------------------------------------
f_heron:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 3
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 15: y = ...
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 17: i = ...
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 18: do-while
L2:
            ; linea 19: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 20: asignacion
            Cargar        R0, k2
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -1
            CargarIndR    R1, R1
            Llamar        fpu_div
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_sumar
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_mult
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 21: asignacion
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
L3:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Llamar        fpu_restar
            Push          R0
            Llamar        f_abs_f
            SumarInm      R7, 1
            Cargar        R1, k3
            Llamar        fpu_comparar
            CmpInm        R0, 1
            SaltarSiNoCero L5
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            CmpInm        R0, 50
            SaltarSiMenor L2
L5:
L4:
            ; linea 23: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Saltar        r_heron
r_heron:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 26, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 27: x = ...
            Cargar        R0, k4
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 28: print
            Lea           R0, s1
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Cargar        R0, k5
            Push          R0
            Llamar        f_heron
            SumarInm      R7, 2
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 29: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; constantes de 64 bits
k1:         0      ; 0.0
k2:         0x3FE0000000000000      ; 0.5
k3:         0x3D719799812DEA11      ; 1e-12
k4:         0x405F400000000000      ; 125.0
k5:         0x4024000000000000      ; 10.0
; cadenas (un caracter por palabra y un 0 al final)
s1:         114, 97, 105, 122, 40, 0      ; "raiz("
s2:         41, 32, 61, 32, 0      ; ") = "

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
