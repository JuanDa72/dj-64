; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de ../ejemplos/spl/limites/limites.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            ; valor inicial de MINIMO
            Cargar        R0, k1
            Neg           R0
            CargarValor   R1, 1
            Restar        R0, R1
            Almacenar     R0, g_MINIMO
            ; valor inicial de VUELTA
            Cargar        R0, g_MINIMO
            Push          R0
            CargarValor   R0, 1
            Neg           R0
            Copiar        R1, R0
            Pop           R0
            Div           R0, R1
            Almacenar     R0, g_VUELTA
            ; valor inicial de RESTO
            Cargar        R0, g_MINIMO
            Push          R0
            CargarValor   R0, 1
            Neg           R0
            Copiar        R1, R0
            Pop           R0
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Almacenar     R0, g_RESTO
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; int main()   linea 8, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 9: x = ...
            Cargar        R0, k1
            Neg           R0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 10: print
            Cargar        R0, g_MINIMO
            Llamar        imprimir_entero
            CargarValor   R0, 32
            Llamar        djl_imprimir_caracter
            Cargar        R0, g_VUELTA
            Llamar        imprimir_entero
            CargarValor   R0, 32
            Llamar        djl_imprimir_caracter
            Cargar        R0, g_RESTO
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 11: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 12: print
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 32
            Llamar        djl_imprimir_caracter
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Neg           R0
            Llamar        imprimir_entero
            CargarValor   R0, 32
            Llamar        djl_imprimir_caracter
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 10
            Div           R0, R1
            Llamar        imprimir_entero
            CargarValor   R0, 32
            Llamar        djl_imprimir_caracter
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 10
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 13: print
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Llamar        imprimir_entero
            CargarValor   R0, 32
            Llamar        djl_imprimir_caracter
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Neg           R0
            Llamar        imprimir_entero
            CargarValor   R0, 32
            Llamar        djl_imprimir_caracter
            CargarValor   R0, 0
            Llamar        imprimir_entero
            CargarValor   R0, 32
            Llamar        djl_imprimir_caracter
            CargarValor   R0, 7
            Neg           R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 14: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L3
L1:
            ; linea 14: asignacion
            Lea           R0, g_v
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
            Push          R0
            CargarValor   R0, 1
            Neg           R0
            Copiar        R1, R0
            Pop           R0
            Div           R0, R1
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 14: print
            Lea           R0, g_v
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 32
            Llamar        djl_imprimir_caracter
L2:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L3:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 2
            SaltarSiMenor L1
L4:
            ; linea 15: print
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 16: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; variables globales
g_MINIMO:   0      ; const int
g_VUELTA:   0      ; const int
g_RESTO:    0      ; const int
g_v:        0, 0      ; int[2]
; constantes de 64 bits
k1:         0x7FFFFFFFFFFFFFFF      ; 9223372036854775807

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
