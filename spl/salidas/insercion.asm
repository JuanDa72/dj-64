; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/insercion.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; void imprimir(int[] v [R6+3], int n [R6+2])   linea 19, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_imprimir:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 21: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L3
L1:
            ; linea 22: print
            Lea           R0, s1
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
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
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenor L1
L4:
            ; linea 24: print
            Lea           R0, s2
            Llamar        imprimir_texto
r_imprimir:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void ordenar(int[] v [R6+3], int n [R6+2])   linea 29, 3 palabra(s) de locales
; ---------------------------------------------------------------------
f_ordenar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 3
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 31: for
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L7
L5:
            ; linea 32: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 33: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 35: while
            Saltar        L10
L9:
            ; linea 36: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 37: asignacion
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L10:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiMenor L12
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -3
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMayor L9
L12:
L11:
            ; linea 39: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 40: print
            Lea           R0, s3
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
            ; linea 41: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L15
L13:
            ; linea 41: print
            Lea           R0, s1
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
L14:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L15:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenor L13
L16:
            ; linea 42: print
            Lea           R0, s2
            Llamar        imprimir_texto
L6:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L7:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenor L5
L8:
r_ordenar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 46, 8 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 8
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 50: asignacion
            Copiar        R0, R6
            SumarInm      R0, -8
            Push          R0
            CargarValor   R0, 5
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 50: asignacion
            Copiar        R0, R6
            SumarInm      R0, -8
            SumarInm      R0, 1
            Push          R0
            CargarValor   R0, 2
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 50: asignacion
            Copiar        R0, R6
            SumarInm      R0, -8
            SumarInm      R0, 2
            Push          R0
            CargarValor   R0, 9
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 50: asignacion
            Copiar        R0, R6
            SumarInm      R0, -8
            SumarInm      R0, 3
            Push          R0
            CargarValor   R0, 1
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 51: asignacion
            Copiar        R0, R6
            SumarInm      R0, -8
            SumarInm      R0, 4
            Push          R0
            CargarValor   R0, 7
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 51: asignacion
            Copiar        R0, R6
            SumarInm      R0, -8
            SumarInm      R0, 5
            Push          R0
            CargarValor   R0, 3
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 51: asignacion
            Copiar        R0, R6
            SumarInm      R0, -8
            SumarInm      R0, 6
            Push          R0
            CargarValor   R0, 8
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 51: asignacion
            Copiar        R0, R6
            SumarInm      R0, -8
            SumarInm      R0, 7
            Push          R0
            CargarValor   R0, 4
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 53: print
            Lea           R0, s5
            Llamar        imprimir_texto
            ; linea 54: llamada a imprimir
            Copiar        R0, R6
            SumarInm      R0, -8
            Push          R0
            CargarValor   R0, 8
            Push          R0
            Llamar        f_imprimir
            SumarInm      R7, 2
            ; linea 55: print
            Lea           R0, s6
            Llamar        imprimir_texto
            ; linea 56: llamada a ordenar
            Copiar        R0, R6
            SumarInm      R0, -8
            Push          R0
            CargarValor   R0, 8
            Push          R0
            Llamar        f_ordenar
            SumarInm      R7, 2
            ; linea 57: print
            Lea           R0, s7
            Llamar        imprimir_texto
            ; linea 58: llamada a imprimir
            Copiar        R0, R6
            SumarInm      R0, -8
            Push          R0
            CargarValor   R0, 8
            Push          R0
            Llamar        f_imprimir
            SumarInm      R7, 2
            ; linea 59: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; cadenas (un caracter por palabra y un 0 al final)
s1:         32, 0      ; " "
s2:         10, 0      ; "\n"
s3:         32, 32, 116, 114, 97, 115, 32, 105      ; "  tras insertar el "
            110, 115, 101, 114, 116, 97, 114, 32
            101, 108, 32, 0
s4:         111, 32, 101, 108, 101, 109, 101, 110      ; "o elemento:"
            116, 111, 58, 0
s5:         100, 101, 115, 111, 114, 100, 101, 110      ; "desordenado:"
            97, 100, 111, 58, 0
s6:         111, 114, 100, 101, 110, 97, 110, 100      ; "ordenando por insercion...\n"
            111, 32, 112, 111, 114, 32, 105, 110
            115, 101, 114, 99, 105, 111, 110, 46
            46, 46, 10, 0
s7:         111, 114, 100, 101, 110, 97, 100, 111      ; "ordenado:   "
            58, 32, 32, 32, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
