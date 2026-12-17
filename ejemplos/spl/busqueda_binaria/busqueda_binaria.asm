; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/ejemplos/spl/busqueda_binaria/busqueda_binaria.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; int busqueda_binaria(int[] arreglo [R6+4], int tam [R6+3], int valor [R6+2])   linea 3, 3 palabra(s) de locales
; ---------------------------------------------------------------------
f_busqueda_binaria:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 3
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 5: izq = ...
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 6: der = ...
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 7: medio = ...
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Div           R0, R1
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 9: while
            Saltar        L2
L1:
            ; linea 11: if
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiNoCero L4
            ; linea 12: return
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Saltar        r_busqueda_binaria
            Saltar        L5
L4:
            ; linea 15: if
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenorIgual L6
            ; linea 16: asignacion
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 17: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Sumar         R0, R1
            CargarValor   R1, 2
            Div           R0, R1
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            Saltar        L7
L6:
            ; linea 21: asignacion
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 22: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Sumar         R0, R1
            CargarValor   R1, 2
            Div           R0, R1
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
L7:
L5:
L2:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenorIgual L1
L3:
            ; linea 27: return
            CargarValor   R0, 1
            Neg           R0
            Saltar        r_busqueda_binaria
r_busqueda_binaria:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 30, 10 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 10
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 38: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            SumarInm      R0, 1
            Push          R0
            CargarValor   R0, 1
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 39: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            SumarInm      R0, 2
            Push          R0
            CargarValor   R0, 2
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 40: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            SumarInm      R0, 3
            Push          R0
            CargarValor   R0, 2
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 41: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            SumarInm      R0, 4
            Push          R0
            CargarValor   R0, 3
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 42: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            SumarInm      R0, 5
            Push          R0
            CargarValor   R0, 4
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 43: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            SumarInm      R0, 6
            Push          R0
            CargarValor   R0, 7
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 44: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            SumarInm      R0, 7
            Push          R0
            CargarValor   R0, 10
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 45: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            SumarInm      R0, 8
            Push          R0
            CargarValor   R0, 11
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 46: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            SumarInm      R0, 9
            Push          R0
            CargarValor   R0, 11
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 49: posicion = ...
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            CargarValor   R0, 9
            Push          R0
            CargarValor   R0, 10
            Push          R0
            Llamar        f_busqueda_binaria
            SumarInm      R7, 3
            Copiar        R2, R6
            SumarInm      R2, -10
            AlmacenarIndR R0, R2
            ; linea 50: print
            Copiar        R0, R6
            SumarInm      R0, -10
            CargarIndR    R0, R0
            Llamar        imprimir_entero
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
