; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de salidas/compilador/taller01/matrices.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; void multiplicar()   linea 8, 3 palabra(s) de locales
; ---------------------------------------------------------------------
f_multiplicar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 3
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 12: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L3
L1:
            ; linea 13: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L7
L5:
            ; linea 14: asignacion
            Lea           R0, g_c
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            CargarValor   R0, 0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 15: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            Saltar        L11
L9:
            ; linea 16: asignacion
            Lea           R0, g_c
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Lea           R0, g_c
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Lea           R0, g_a
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Lea           R0, g_b
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R0
            Pop           R0
            Mult          R0, R1
            Copiar        R1, R0
            Pop           R0
            Sumar         R0, R1
            Pop           R2
            AlmacenarIndR R0, R2
L10:
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
L11:
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L9
L12:
L6:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L7:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L5
L8:
L2:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L3:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L1
L4:
r_multiplicar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 22, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 25: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L15
L13:
            ; linea 26: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L19
L17:
            ; linea 27: asignacion
            Lea           R0, g_a
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Sumar         R0, R1
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 28: asignacion
            Lea           R0, g_b
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiNoCero L21
            CargarValor   R0, 1
            Saltar        L22
L21:
            CargarValor   R0, 0
L22:
            Pop           R2
            AlmacenarIndR R0, R2
L18:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L19:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L17
L20:
L14:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L15:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L13
L16:
            ; linea 31: llamada a multiplicar
            Llamar        f_multiplicar
            ; linea 32: print
            Lea           R0, g_c
            SumarInm      R0, 6
            SumarInm      R0, 1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, g_c
            Push          R0
            CargarValor   R0, 3
            CargarValor   R1, 1
            Restar        R0, R1
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            CargarValor   R0, 3
            CargarValor   R1, 1
            Restar        R0, R1
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            ; linea 33: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; variables globales
g_a:        0, 0, 0, 0, 0, 0, 0, 0      ; int[3][3]
            0
g_b:        0, 0, 0, 0, 0, 0, 0, 0      ; int[3][3]
            0
g_c:        0, 0, 0, 0, 0, 0, 0, 0      ; int[3][3]
            0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
