; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/euclides.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; int mcd(int x [R6+3], int y [R6+2])   linea 12, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_mcd:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 14: if
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiMayorIgual L1
            ; linea 14: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Neg           R0
            Copiar        R2, R6
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
L1:
            ; linea 15: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiMayorIgual L2
            ; linea 15: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Neg           R0
            Copiar        R2, R6
            SumarInm      R2, 2
            AlmacenarIndR R0, R2
L2:
            ; linea 16: while
            Saltar        L4
L3:
            ; linea 17: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 18: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
            ; linea 19: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 2
            AlmacenarIndR R0, R2
L4:
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L3
L5:
            ; linea 21: return
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Saltar        r_mcd
r_mcd:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int mcd_rec(int x [R6+3], int y [R6+2])   linea 25, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_mcd_rec:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 26: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L6
            ; linea 27: return
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Saltar        r_mcd_rec
L6:
            ; linea 29: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Push          R0
            Llamar        f_mcd_rec
            SumarInm      R7, 2
            Saltar        r_mcd_rec
r_mcd_rec:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int extendido(int x [R6+3], int y [R6+2])   linea 34, 3 palabra(s) de locales
; ---------------------------------------------------------------------
f_extendido:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 3
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 36: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L7
            ; linea 37: asignacion
            Lea           R0, g_bezout
            Push          R0
            CargarValor   R0, 1
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 38: asignacion
            Lea           R0, g_bezout
            SumarInm      R0, 1
            Push          R0
            CargarValor   R0, 0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 39: return
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Saltar        r_extendido
L7:
            ; linea 41: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Push          R0
            Llamar        f_extendido
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 42: asignacion
            Lea           R0, g_bezout
            SumarInm      R0, 1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 43: asignacion
            Lea           R0, g_bezout
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Div           R0, R1
            Push          R0
            Lea           R0, g_bezout
            SumarInm      R0, 1
            CargarIndR    R0, R0
            Copiar        R1, R0
            Pop           R0
            Mult          R0, R1
            Copiar        R1, R0
            Pop           R0
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 44: asignacion
            Lea           R0, g_bezout
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 45: asignacion
            Lea           R0, g_bezout
            SumarInm      R0, 1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 46: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Saltar        r_extendido
r_extendido:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int mcm(int x [R6+3], int y [R6+2])   linea 49, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_mcm:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 50: if
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiCero  L9
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L8
L9:
            ; linea 51: return
            CargarValor   R0, 0
            Saltar        r_mcm
L8:
            ; linea 53: return
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_mcd
            SumarInm      R7, 2
            Copiar        R1, R0
            Pop           R0
            Div           R0, R1
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Mult          R0, R1
            Saltar        r_mcm
r_mcm:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 56, 5 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 5
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 58: asignacion
            Lea           R0, g_a
            Push          R0
            CargarValor   R0, 48
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 58: asignacion
            Lea           R0, g_b
            Push          R0
            CargarValor   R0, 18
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 59: asignacion
            Lea           R0, g_a
            SumarInm      R0, 1
            Push          R0
            CargarValor   R0, 1071
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 59: asignacion
            Lea           R0, g_b
            SumarInm      R0, 1
            Push          R0
            CargarValor   R0, 462
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 60: asignacion
            Lea           R0, g_a
            SumarInm      R0, 2
            Push          R0
            CargarValor   R0, 270
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 60: asignacion
            Lea           R0, g_b
            SumarInm      R0, 2
            Push          R0
            CargarValor   R0, 192
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 61: asignacion
            Lea           R0, g_a
            SumarInm      R0, 3
            Push          R0
            CargarValor   R0, 17
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 61: asignacion
            Lea           R0, g_b
            SumarInm      R0, 3
            Push          R0
            CargarValor   R0, 5
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 62: asignacion
            Lea           R0, g_a
            SumarInm      R0, 4
            Push          R0
            CargarValor   R0, 0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 62: asignacion
            Lea           R0, g_b
            SumarInm      R0, 4
            Push          R0
            CargarValor   R0, 9
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 63: asignacion
            Lea           R0, g_a
            SumarInm      R0, 5
            Push          R0
            CargarValor   R0, 123456789
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 63: asignacion
            Lea           R0, g_b
            SumarInm      R0, 5
            Push          R0
            CargarValor   R0, 987654321
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 65: print
            Lea           R0, s1
            Llamar        imprimir_texto
            ; linea 66: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L12
L10:
            ; linea 67: asignacion
            Lea           R0, g_a
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Lea           R0, g_b
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_mcd
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 68: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Lea           R0, g_a
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s3
            Llamar        imprimir_texto
            Lea           R0, g_b
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            ; linea 69: if
            Lea           R0, g_a
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Lea           R0, g_b
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_mcd_rec
            SumarInm      R7, 2
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiCero  L14
            ; linea 70: print
            Lea           R0, s5
            Llamar        imprimir_texto
L14:
            ; linea 72: print
            Lea           R0, s6
            Llamar        imprimir_texto
            Lea           R0, g_a
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Lea           R0, g_b
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_mcm
            SumarInm      R7, 2
            Llamar        imprimir_entero
            ; linea 73: asignacion
            Lea           R0, g_a
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Lea           R0, g_b
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_extendido
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 74: print
            Lea           R0, s7
            Llamar        imprimir_texto
            Lea           R0, g_bezout
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s8
            Llamar        imprimir_texto
            Lea           R0, g_a
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s9
            Llamar        imprimir_texto
            Lea           R0, g_bezout
            SumarInm      R0, 1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s8
            Llamar        imprimir_texto
            Lea           R0, g_b
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s10
            Llamar        imprimir_texto
            Lea           R0, g_bezout
            CargarIndR    R0, R0
            Push          R0
            Lea           R0, g_a
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R0
            Pop           R0
            Mult          R0, R1
            Push          R0
            Lea           R0, g_bezout
            SumarInm      R0, 1
            CargarIndR    R0, R0
            Push          R0
            Lea           R0, g_b
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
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
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
L11:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L12:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 6
            SaltarSiMenor L10
L13:
            ; linea 79: read
            Llamar        djl_leer_entero
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            Copiar        R2, R0
            Pop           R0
            AlmacenarIndR R0, R2
            Llamar        djl_leer_entero
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -4
            Copiar        R2, R0
            Pop           R0
            AlmacenarIndR R0, R2
            ; linea 80: print
            Lea           R0, s11
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s3
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s12
            Llamar        imprimir_texto
            ; linea 81: asignacion
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -5
            AlmacenarIndR R0, R2
            ; linea 82: while
            Saltar        L16
L15:
            ; linea 83: asignacion
            Copiar        R0, R6
            SumarInm      R0, -5
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -5
            AlmacenarIndR R0, R2
            ; linea 84: print
            Lea           R0, s13
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s10
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -4
            CargarIndR    R1, R1
            Div           R0, R1
            Llamar        imprimir_entero
            Lea           R0, s8
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s9
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -4
            CargarIndR    R1, R1
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 85: asignacion
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -4
            CargarIndR    R1, R1
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 86: asignacion
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 87: asignacion
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -4
            AlmacenarIndR R0, R2
L16:
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L15
L17:
            ; linea 89: print
            Lea           R0, s14
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s15
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -5
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s16
            Llamar        imprimir_texto
            ; linea 90: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; variables globales
g_a:        0, 0, 0, 0, 0, 0      ; int[6]
g_b:        0, 0, 0, 0, 0, 0      ; int[6]
g_bezout:   0, 0      ; int[2]
; cadenas (un caracter por palabra y un 0 al final)
s1:         65, 108, 103, 111, 114, 105, 116, 109      ; "Algoritmo de Euclides\n"
            111, 32, 100, 101, 32, 69, 117, 99
            108, 105, 100, 101, 115, 10, 0
s2:         109, 99, 100, 40, 0      ; "mcd("
s3:         44, 32, 0      ; ", "
s4:         41, 32, 61, 32, 0      ; ") = "
s5:         32, 32, 69, 82, 82, 79, 82, 58      ; "  ERROR: la version recursiva no coincide"
            32, 108, 97, 32, 118, 101, 114, 115
            105, 111, 110, 32, 114, 101, 99, 117
            114, 115, 105, 118, 97, 32, 110, 111
            32, 99, 111, 105, 110, 99, 105, 100
            101, 0
s6:         32, 32, 32, 109, 99, 109, 32, 61      ; "   mcm = "
            32, 0
s7:         32, 32, 32, 0      ; "   "
s8:         32, 42, 32, 0      ; " * "
s9:         32, 43, 32, 0      ; " + "
s10:        32, 61, 32, 0      ; " = "
s11:        10, 109, 99, 100, 40, 0      ; "\nmcd("
s12:        41, 32, 112, 97, 115, 111, 32, 97      ; ") paso a paso:\n"
            32, 112, 97, 115, 111, 58, 10, 0
s13:        32, 32, 0      ; "  "
s14:        109, 99, 100, 32, 61, 32, 0      ; "mcd = "
s15:        32, 101, 110, 32, 0      ; " en "
s16:        32, 100, 105, 118, 105, 115, 105, 111      ; " divisiones\n"
            110, 101, 115, 10, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
