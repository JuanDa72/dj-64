; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de ../ejemplos/spl/estudiantes/estudiantes.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; void ordenar()   linea 17, 5 palabra(s) de locales
; ---------------------------------------------------------------------
f_ordenar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 5
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 19: cambio = ...
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 21: while
            Saltar        L2
L1:
            ; linea 22: asignacion
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 23: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L6
L4:
            ; linea 24: if
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_comparar
            SaltarSiMayorIgual L8
            ; linea 25: asignacion
            Copiar        R0, R6
            SumarInm      R0, -5
            Push          R0
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Copiar        R1, R0
            Pop           R2
            CargarIndR    R0, R1
            AlmacenarIndR R0, R2
            SumarInm      R1, 1
            SumarInm      R2, 1
            CargarIndR    R0, R1
            AlmacenarIndR R0, R2
            SumarInm      R1, 1
            SumarInm      R2, 1
            CargarIndR    R0, R1
            AlmacenarIndR R0, R2
            ; linea 26: asignacion
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Copiar        R1, R0
            Pop           R2
            CargarIndR    R0, R1
            AlmacenarIndR R0, R2
            SumarInm      R1, 1
            SumarInm      R2, 1
            CargarIndR    R0, R1
            AlmacenarIndR R0, R2
            SumarInm      R1, 1
            SumarInm      R2, 1
            CargarIndR    R0, R1
            AlmacenarIndR R0, R2
            ; linea 27: asignacion
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -5
            Copiar        R1, R0
            Pop           R2
            CargarIndR    R0, R1
            AlmacenarIndR R0, R2
            SumarInm      R1, 1
            SumarInm      R2, 1
            CargarIndR    R0, R1
            AlmacenarIndR R0, R2
            SumarInm      R1, 1
            SumarInm      R2, 1
            CargarIndR    R0, R1
            AlmacenarIndR R0, R2
            ; linea 28: asignacion
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L8:
L5:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L6:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 6
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R1, R0
            Pop           R0
            Comparar      R0, R1
            SaltarSiMenor L4
L7:
L2:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L1
L3:
r_ordenar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void mostrar(struct Estudiante e [R6+2])   linea 35, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_mostrar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 36: print
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        djl_imprimir_caracter
            Lea           R0, s1
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            SumarInm      R0, 1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s1
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            ; linea 37: if
            Copiar        R0, R6
            SumarInm      R0, 2
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Cargar        R1, g_APROBAR
            Llamar        fpu_comparar
            SaltarSiNeg   L9
            CmpInm        R0, 2
            SaltarSiCero  L9
            ; linea 38: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Saltar        L10
L9:
            ; linea 40: print
            Lea           R0, s3
            Llamar        imprimir_texto
L10:
r_mostrar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; float promedio()   linea 44, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_promedio:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 45: suma = ...
            Cargar        R0, k1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 47: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L13
L11:
            ; linea 48: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_sumar
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L12:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L13:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 6
            SaltarSiMenor L11
L14:
            ; linea 50: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 6
            Llamar        fpu_desde_entero
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_div
            Saltar        r_promedio
r_promedio:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 53, 3 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 3
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 54: aprobados = ...
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 55: hay_cinco = ...
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 56: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L17
L15:
            ; linea 57: read
            Llamar        djl_leer_caracter
            Push          R0
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Copiar        R2, R0
            Pop           R0
            AlmacenarIndR R0, R2
            Llamar        djl_leer_entero
            Push          R0
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            SumarInm      R0, 1
            Copiar        R2, R0
            Pop           R0
            AlmacenarIndR R0, R2
            Llamar        djl_leer_real
            Push          R0
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            SumarInm      R0, 2
            Copiar        R2, R0
            Pop           R0
            AlmacenarIndR R0, R2
L16:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L17:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 6
            SaltarSiMenor L15
L18:
            ; linea 59: llamada a ordenar
            Llamar        f_ordenar
            ; linea 60: print
            Lea           R0, s4
            Llamar        imprimir_texto
            ; linea 61: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L21
L19:
            ; linea 62: llamada a mostrar
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Copiar        R1, R0
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Push          R1
            Copiar        R1, R0
            SumarInm      R1, 1
            CargarIndR    R1, R1
            Push          R1
            Copiar        R1, R0
            CargarIndR    R1, R1
            Push          R1
            Llamar        f_mostrar
            SumarInm      R7, 3
            ; linea 63: if
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Cargar        R1, g_APROBAR
            Llamar        fpu_comparar
            SaltarSiNeg   L23
            CmpInm        R0, 2
            SaltarSiCero  L23
            ; linea 64: asignacion
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L23:
L20:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L21:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 6
            SaltarSiMenor L19
L22:
            ; linea 67: print
            Lea           R0, s5
            Llamar        imprimir_texto
            Llamar        f_promedio
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 68: print
            Lea           R0, s6
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s7
            Llamar        imprimir_texto
            CargarValor   R0, 6
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 69: print
            Lea           R0, s8
            Llamar        imprimir_texto
            ; linea 70: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L26
L24:
            ; linea 71: if
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Cargar        R1, g_APROBAR
            Llamar        fpu_comparar
            SaltarSiCero  L29
            CmpInm        R0, 1
            SaltarSiCero  L29
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            SumarInm      R0, 1
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            CmpInm        R0, 0
            SaltarSiCero  L28
L29:
            Saltar        L25
L28:
            ; linea 74: print
            Lea           R0, s9
            Llamar        imprimir_texto
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            SumarInm      R0, 1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
L25:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L26:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 6
            SaltarSiMenor L24
L27:
            ; linea 76: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L32
L30:
            ; linea 77: if
            Lea           R0, g_grupo
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Cargar        R1, k2
            Llamar        fpu_comparar
            SaltarSiNoCero L34
            ; linea 78: asignacion
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            Saltar        L33
L34:
L31:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L32:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 6
            SaltarSiMenor L30
L33:
            ; linea 82: print
            Lea           R0, s10
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Llamar        djl_imprimir_bool
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 83: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; variables globales
g_APROBAR:  0x4008000000000000      ; const float
g_grupo:    0, 0, 0, 0, 0, 0, 0, 0      ; struct Estudiante[6]
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0
; constantes de 64 bits
k1:         0      ; 0.0
k2:         0x4014000000000000      ; 5.0
; cadenas (un caracter por palabra y un 0 al final)
s1:         32, 32, 0      ; "  "
s2:         32, 32, 97, 112, 114, 111, 98, 111      ; "  aprobo\n"
            10, 0
s3:         32, 32, 114, 101, 112, 114, 111, 98      ; "  reprobo\n"
            111, 10, 0
s4:         76, 105, 115, 116, 97, 100, 111, 32      ; "Listado ordenado por nota:\n"
            111, 114, 100, 101, 110, 97, 100, 111
            32, 112, 111, 114, 32, 110, 111, 116
            97, 58, 10, 0
s5:         112, 114, 111, 109, 101, 100, 105, 111      ; "promedio del grupo = "
            32, 100, 101, 108, 32, 103, 114, 117
            112, 111, 32, 61, 32, 0
s6:         97, 112, 114, 111, 98, 97, 100, 111      ; "aprobados = "
            115, 32, 61, 32, 0
s7:         32, 100, 101, 32, 0      ; " de "
s8:         99, 111, 100, 105, 103, 111, 115, 32      ; "codigos pares que reprobaron:"
            112, 97, 114, 101, 115, 32, 113, 117
            101, 32, 114, 101, 112, 114, 111, 98
            97, 114, 111, 110, 58, 0
s9:         32, 0      ; " "
s10:        10, 97, 108, 103, 117, 105, 101, 110      ; "\nalguien saco 5.0: "
            32, 115, 97, 99, 111, 32, 53, 46
            48, 58, 32, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
