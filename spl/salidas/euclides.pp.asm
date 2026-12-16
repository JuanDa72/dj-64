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
; =====================================================================
;  djl.asm - Libreria de tiempo de ejecucion de los programas en DJL
;  Taller 02 - Lenguajes de programacion (2025966) - Grupo 2 2026-2
;
;  El compilador de DJL la incluye al final de cada programa que genera
;  (#include "djl.asm"). Trae la FPU de la Tarea 17 (fpu.asm: aritmetica
;  IEEE 754 e impresion de enteros, reales y textos) y agrega la entrada
;  y salida que necesitan print y read.
;
;  Convencion de llamado (la misma de fpu.asm): entrada y salida en R0;
;  R1 a R6 se conservan; R7 es la pila.
;     djl_imprimir_caracter  muestra el caracter cuyo codigo esta en R0
;     djl_imprimir_bool      muestra "true" si R0 != 0 y "false" si R0 = 0
;     djl_sin_pila           informa que la pila se desbordo y se detiene
;     djl_leer_caracter      R0 = siguiente caracter que no sea un blanco
;     djl_leer_entero        R0 = entero escrito como [+-]digitos
;     djl_leer_bool          R0 = 1 si el entero leido es distinto de 0
;     djl_leer_real          R0 = doble IEEE 754 escrito como
;                            [+-]digitos[.digitos][(e|E)[+-]digitos]
;  El teclado (TECLADO_DATO) entrega un caracter por lectura y 0 cuando ya
;  no hay datos. El caracter que termina un numero se consume.
; =====================================================================
; =====================================================================
;  fpu.asm - Emulador de la FPU del DJ-64 (Hunza DJ Systems)
;  Aritmetica de punto flotante IEEE 754 de doble precision (64 bits),
;  escrita en el lenguaje ensamblador del DJ-64.
;
;  Formato de un doble:  signo (1 bit) | exponente (11 bits, sesgo 1023)
;                        | fraccion (52 bits, con un 1 implicito)
;
;  Convencion de llamado (Llamar <rutina>):
;     entrada: R0 = a, R1 = b      salida: R0 = resultado
;     R1 a R6 se conservan; R7 es la pila.
;
;  Rutinas publicas:
;     fpu_sumar        R0 = a + b
;     fpu_restar       R0 = a - b
;     fpu_mult         R0 = a * b
;     fpu_div          R0 = a / b
;     fpu_desde_entero R0 = (doble) R0          (entero con signo -> doble)
;     fpu_a_entero     R0 = (entero) R0         (trunca hacia cero)
;     fpu_comparar     R0 = -1 si a<b, 0 si a=b, 1 si a>b, 2 si hay NaN
;                      (deja las banderas como CmpInm R0, 0)
;     fpu_neg, fpu_abs R0 = -a, |a|
;     fpu_imprimir     muestra R0 en pantalla con R1 decimales
;     imprimir_entero  muestra el entero R0 en pantalla
;     imprimir_texto   muestra el texto (terminado en 0) que empieza en R0
;     nueva_linea      salto de linea
;
;  Redondeo al par mas cercano (el de IEEE 754 por omision). Los numeros
;  subnormales se tratan como cero (modo "flush to zero").
; =====================================================================

; ---------------------------------------------------------------------
; Taller 01: para usar la FPU como modulo aparte (enlazador) se exportan
; sus rutinas publicas. '.codigo' asegura que, si se incluye con
; #include despues de una seccion .datos, el codigo vuelva a ser codigo.
; ---------------------------------------------------------------------
.codigo




.equ PANTALLA_CARACTER, 0xFFFF0010

; ---------------------------------------------------------------------
; fpu_sumar: R0 = R0 + R1
; ---------------------------------------------------------------------
fpu_sumar:      Push    R1
                Push    R2
                Push    R3
                Push    R4
                Push    R5
                Push    R6
                Almacenar R0, fpu_a
                Almacenar R1, fpu_b
                Llamar  fpu_desempacar_ab
                ; --- infinitos y NaN ---
                Cargar  R3, fpu_ea
                CmpInm  R3, 2047
                SaltarSiCero fpu_su_a_especial
                Cargar  R3, fpu_eb
                CmpInm  R3, 2047
                SaltarSiCero fpu_su_b_especial
                ; --- ceros ---
                Cargar  R3, fpu_ea
                CmpInm  R3, 0
                SaltarSiCero fpu_su_a_cero
                Cargar  R3, fpu_eb
                CmpInm  R3, 0
                SaltarSiCero fpu_dev_a              ; a + 0 = a
                Saltar  fpu_su_normal
fpu_su_a_especial:                                  ; a es infinito o NaN
                Cargar  R4, fpu_ma
                CmpInm  R4, 0
                SaltarSiNoCero fpu_ret_nan          ; NaN + b
                Cargar  R3, fpu_eb
                CmpInm  R3, 2047
                SaltarSiNoCero fpu_dev_a            ; inf + finito = inf
                Cargar  R4, fpu_mb
                CmpInm  R4, 0
                SaltarSiNoCero fpu_ret_nan          ; inf + NaN
                Cargar  R2, fpu_sa
                Cargar  R3, fpu_sb
                Comparar R2, R3
                SaltarSiCero fpu_dev_a              ; inf + inf (mismo signo)
                Saltar  fpu_ret_nan                 ; inf - inf
fpu_su_b_especial:                                  ; a finito, b infinito o NaN
                Cargar  R4, fpu_mb
                CmpInm  R4, 0
                SaltarSiNoCero fpu_ret_nan
                Saltar  fpu_dev_b
fpu_su_a_cero:
                Cargar  R3, fpu_eb
                CmpInm  R3, 0
                SaltarSiNoCero fpu_dev_b            ; 0 + b = b
                Cargar  R2, fpu_sa                  ; 0 + 0: negativo solo si ambos lo son
                Cargar  R3, fpu_sb
                And     R2, R3
                Saltar  fpu_ret_cero
fpu_su_normal:
                ; que a sea el de mayor exponente (si no, se intercambian)
                Cargar  R3, fpu_ea
                Cargar  R4, fpu_eb
                Comparar R3, R4
                SaltarSiMayorIgual fpu_su_alinear
                Almacenar R4, fpu_ea
                Almacenar R3, fpu_eb
                Cargar  R3, fpu_ma
                Cargar  R4, fpu_mb
                Almacenar R4, fpu_ma
                Almacenar R3, fpu_mb
                Cargar  R3, fpu_sa
                Cargar  R4, fpu_sb
                Almacenar R4, fpu_sa
                Almacenar R3, fpu_sb
fpu_su_alinear:
                CargarValor R6, 3
                Cargar  R4, fpu_ma
                DespIzq R4, R6                      ; 3 bits de guarda para redondear
                Cargar  R5, fpu_mb
                DespIzq R5, R6
                Cargar  R3, fpu_ea
                Cargar  R6, fpu_eb
                Copiar  R1, R3
                Restar  R1, R6                      ; d = ea - eb
                CmpInm  R1, 58
                SaltarSiMenor fpu_su_desplazar
                CargarValor R5, 1                   ; b es tan pequeño que solo cuenta como "bit pegajoso"
                Saltar  fpu_su_operar
fpu_su_desplazar:
                CmpInm  R1, 0
                SaltarSiCero fpu_su_operar
                CargarValor R6, 1
                DespIzq R6, R1
                RestarInm R6, 1                     ; mascara de los d bits que se pierden
                And     R6, R5
                DespDer R5, R1                      ; mb >> d
                CmpInm  R6, 0
                SaltarSiCero fpu_su_operar
                OrInm   R5, 1                       ; si se perdio algo, queda el bit pegajoso
fpu_su_operar:
                Cargar  R2, fpu_sa
                Cargar  R6, fpu_sb
                Comparar R2, R6
                SaltarSiNoCero fpu_su_resta
                Sumar   R4, R5                      ; signos iguales: se suman magnitudes
                Saltar  fpu_redondear
fpu_su_resta:
                Restar  R4, R5                      ; signos distintos: se restan magnitudes
                SaltarSiCero fpu_su_cero_exacto
                SaltarSiMayor fpu_redondear
                Neg     R4
                Copiar  R2, R6                      ; el resultado lleva el signo de b
                Saltar  fpu_redondear
fpu_su_cero_exacto:
                CargarValor R2, 0                   ; x - x = +0
                Saltar  fpu_ret_cero

; ---------------------------------------------------------------------
; fpu_restar: R0 = R0 - R1   (a + (-b))
; ---------------------------------------------------------------------
fpu_restar:     Push    R1
                Push    R2
                Cargar  R2, fpu_k_signo
                Xor     R1, R2
                Pop     R2
                Llamar  fpu_sumar
                Pop     R1
                Ret

; ---------------------------------------------------------------------
; fpu_mult: R0 = R0 * R1
; El producto de dos mantisas de 53 bits tiene 106 bits y Mult solo da
; 64, asi que cada mantisa se parte en 27 + 26 bits y se suman los
; productos parciales (multiplicacion "de escuela" en base 2^26).
; ---------------------------------------------------------------------
fpu_mult:       Push    R1
                Push    R2
                Push    R3
                Push    R4
                Push    R5
                Push    R6
                Almacenar R0, fpu_a
                Almacenar R1, fpu_b
                Llamar  fpu_desempacar_ab
                Cargar  R2, fpu_sa
                Cargar  R3, fpu_sb
                Xor     R2, R3                      ; signo del resultado
                Cargar  R3, fpu_ea
                Cargar  R4, fpu_eb
                CmpInm  R3, 2047
                SaltarSiCero fpu_mu_a_especial
                CmpInm  R4, 2047
                SaltarSiCero fpu_mu_b_especial
                CmpInm  R3, 0
                SaltarSiCero fpu_ret_cero           ; 0 * b
                CmpInm  R4, 0
                SaltarSiCero fpu_ret_cero           ; a * 0
                Saltar  fpu_mu_normal
fpu_mu_a_especial:                                  ; a infinito o NaN
                Cargar  R5, fpu_ma
                CmpInm  R5, 0
                SaltarSiNoCero fpu_ret_nan
                CmpInm  R4, 0
                SaltarSiCero fpu_ret_nan            ; inf * 0
                CmpInm  R4, 2047
                SaltarSiNoCero fpu_ret_inf          ; inf * finito
                Cargar  R5, fpu_mb
                CmpInm  R5, 0
                SaltarSiNoCero fpu_ret_nan          ; inf * NaN
                Saltar  fpu_ret_inf                 ; inf * inf
fpu_mu_b_especial:                                  ; a finito, b infinito o NaN
                Cargar  R5, fpu_mb
                CmpInm  R5, 0
                SaltarSiNoCero fpu_ret_nan
                CmpInm  R3, 0
                SaltarSiCero fpu_ret_nan            ; 0 * inf
                Saltar  fpu_ret_inf
fpu_mu_normal:
                Cargar  R1, fpu_ma
                Copiar  R3, R1
                AndInm  R3, 0x3FFFFFF               ; al (26 bits bajos de a)
                DespInm R1, 26                      ; ah
                Cargar  R4, fpu_mb
                Copiar  R5, R4
                AndInm  R5, 0x3FFFFFF               ; bl
                DespInm R4, 26                      ; bh
                Copiar  R6, R1
                Mult    R6, R4
                Almacenar R6, fpu_t                 ; alto = ah * bh
                Copiar  R6, R1
                Mult    R6, R5                      ; ah * bl
                Mult    R4, R3                      ; bh * al
                Sumar   R6, R4                      ; medio = ah*bl + al*bh
                Mult    R3, R5                      ; bajo = al * bl
                Copiar  R4, R6
                AndInm  R4, 0x3FFFFFF
                CargarValor R5, 26
                DespIzq R4, R5
                Sumar   R3, R4                      ; bajo + (medio mod 2^26) * 2^26
                DespInm R6, 26
                Cargar  R4, fpu_t
                Sumar   R4, R6
                Copiar  R6, R3
                DespInm R6, 52
                Sumar   R4, R6                      ; Q = producto >> 52
                Cargar  R6, fpu_k_fraccion
                And     R3, R6                      ; los 52 bits bajos del producto
                CargarValor R6, 3
                DespIzq R4, R6
                Copiar  R6, R3
                DespInm R6, 49
                Or      R4, R6                      ; Q con 3 bits de guarda
                Cargar  R6, fpu_k_masc49
                And     R3, R6
                SaltarSiCero fpu_mu_exponente
                OrInm   R4, 1                       ; bit pegajoso
fpu_mu_exponente:
                Cargar  R3, fpu_ea
                Cargar  R6, fpu_eb
                Sumar   R3, R6
                RestarInm R3, 1023                  ; los exponentes se suman y se quita un sesgo
                Saltar  fpu_redondear

; ---------------------------------------------------------------------
; fpu_div: R0 = R0 / R1
; Division larga de las mantisas: 57 bits de cociente + bit pegajoso.
; ---------------------------------------------------------------------
fpu_div:        Push    R1
                Push    R2
                Push    R3
                Push    R4
                Push    R5
                Push    R6
                Almacenar R0, fpu_a
                Almacenar R1, fpu_b
                Llamar  fpu_desempacar_ab
                Cargar  R2, fpu_sa
                Cargar  R3, fpu_sb
                Xor     R2, R3
                Cargar  R3, fpu_ea
                Cargar  R4, fpu_eb
                CmpInm  R3, 2047
                SaltarSiCero fpu_dv_a_especial
                CmpInm  R4, 2047
                SaltarSiCero fpu_dv_b_especial
                CmpInm  R4, 0
                SaltarSiCero fpu_dv_b_cero
                CmpInm  R3, 0
                SaltarSiCero fpu_ret_cero           ; 0 / b = 0
                Saltar  fpu_dv_normal
fpu_dv_a_especial:
                Cargar  R5, fpu_ma
                CmpInm  R5, 0
                SaltarSiNoCero fpu_ret_nan          ; NaN / b
                CmpInm  R4, 2047
                SaltarSiCero fpu_ret_nan            ; inf / inf, inf / NaN
                Saltar  fpu_ret_inf                 ; inf / finito
fpu_dv_b_especial:                                  ; a finito
                Cargar  R5, fpu_mb
                CmpInm  R5, 0
                SaltarSiNoCero fpu_ret_nan          ; a / NaN
                Saltar  fpu_ret_cero                ; a / inf = 0
fpu_dv_b_cero:
                CmpInm  R3, 0
                SaltarSiCero fpu_ret_nan            ; 0 / 0
                Saltar  fpu_ret_inf                 ; a / 0 = inf
fpu_dv_normal:
                Cargar  R4, fpu_ma                  ; resto
                Cargar  R5, fpu_mb                  ; divisor
                CargarValor R6, 0                   ; cociente
                CargarValor R1, 57                  ; bits a calcular
                CargarValor R3, 1
fpu_dv_bucle:
                DespIzq R6, R3
                Comparar R4, R5
                SaltarSiMenor fpu_dv_sigue
                Restar  R4, R5
                OrInm   R6, 1
fpu_dv_sigue:
                DespIzq R4, R3
                RestarInm R1, 1
                SaltarSiNoCero fpu_dv_bucle
                CmpInm  R4, 0
                SaltarSiCero fpu_dv_exponente
                OrInm   R6, 1                       ; resto distinto de cero: bit pegajoso
fpu_dv_exponente:
                Copiar  R4, R6
                Cargar  R3, fpu_ea
                Cargar  R6, fpu_eb
                Restar  R3, R6
                SumarInm R3, 1022                   ; los exponentes se restan
                Saltar  fpu_redondear

; ---------------------------------------------------------------------
; fpu_desde_entero: R0 (entero con signo) -> R0 (doble)
; ---------------------------------------------------------------------
fpu_desde_entero:
                Push    R1
                Push    R2
                Push    R3
                Push    R4
                Push    R5
                Push    R6
                CargarValor R2, 0
                Copiar  R4, R0
                CmpInm  R4, 0
                SaltarSiCero fpu_ret_cero
                SaltarSiMayor fpu_de_positivo
                CargarValor R2, 1
                Neg     R4
                SaltarSiMayor fpu_de_positivo
                Cargar  R0, fpu_k_menos2a63         ; -2^63 no tiene opuesto en 64 bits
                Saltar  fpu_salir
fpu_de_positivo:
                CargarValor R3, 1078                ; valor = M * 2^(1078 - 1078)
                Saltar  fpu_redondear

; ---------------------------------------------------------------------
; fpu_a_entero: R0 (doble) -> R0 (entero), truncando hacia cero.
; Si no cabe en 64 bits (o es NaN/inf) devuelve 0x8000000000000000.
; ---------------------------------------------------------------------
fpu_a_entero:   Push    R1
                Push    R2
                Push    R3
                Push    R4
                Push    R5
                Push    R6
                Llamar  fpu_desempacar
                CmpInm  R3, 0
                SaltarSiCero fpu_ae_cero
                CmpInm  R3, 2047
                SaltarSiCero fpu_ae_invalido
                RestarInm R3, 1075                  ; valor = mantisa * 2^(e - 1075)
                CmpInm  R3, 0
                SaltarSiMayorIgual fpu_ae_izquierda
                Neg     R3
                CmpInm  R3, 53
                SaltarSiMayorIgual fpu_ae_cero      ; |x| < 1
                DespDer R4, R3
                Saltar  fpu_ae_signo
fpu_ae_izquierda:
                CmpInm  R3, 11
                SaltarSiMayorIgual fpu_ae_invalido  ; |x| >= 2^63
                DespIzq R4, R3
fpu_ae_signo:
                CmpInm  R2, 0
                SaltarSiCero fpu_ae_fin
                Neg     R4
fpu_ae_fin:
                Copiar  R0, R4
                Saltar  fpu_salir
fpu_ae_cero:
                CargarValor R0, 0
                Saltar  fpu_salir
fpu_ae_invalido:
                Cargar  R0, fpu_k_signo
                Saltar  fpu_salir

; ---------------------------------------------------------------------
; fpu_comparar: R0 = -1, 0, 1 (a<b, a=b, a>b) o 2 si alguno es NaN
; ---------------------------------------------------------------------
fpu_comparar:   Push    R1
                Push    R2
                Push    R3
                Push    R4
                Push    R5
                Push    R6
                Cargar  R5, fpu_k_magnitud
                Cargar  R6, fpu_k_inf
                Copiar  R2, R0
                And     R2, R5                      ; |a| como entero
                Comparar R2, R6
                SaltarSiMayor fpu_cp_nan
                Copiar  R3, R1
                And     R3, R5                      ; |b| como entero
                Comparar R3, R6
                SaltarSiMayor fpu_cp_nan
                CmpInm  R0, 0
                SaltarSiMayorIgual fpu_cp_a
                Neg     R2                          ; negativo: se compara como -|a|
fpu_cp_a:       CmpInm  R1, 0
                SaltarSiMayorIgual fpu_cp_b
                Neg     R3
fpu_cp_b:       CargarValor R0, 0
                Comparar R2, R3
                SaltarSiCero fpu_cp_fin
                CargarValor R0, 1
                SaltarSiMayor fpu_cp_fin
                CargarValor R0, -1
                Saltar  fpu_cp_fin
fpu_cp_nan:     CargarValor R0, 2
fpu_cp_fin:     CmpInm  R0, 0
                Saltar  fpu_salir

; ---------------------------------------------------------------------
; fpu_neg y fpu_abs
; ---------------------------------------------------------------------
fpu_neg:        Push    R1
                Cargar  R1, fpu_k_signo
                Xor     R0, R1
                Pop     R1
                Ret
fpu_abs:        Push    R1
                Cargar  R1, fpu_k_magnitud
                And     R0, R1
                Pop     R1
                Ret

; ---------------------------------------------------------------------
; fpu_imprimir: muestra R0 en pantalla con R1 decimales (0 a 15).
; Calcula round(|x| * 10^R1) con la FPU y escribe sus digitos poniendo
; el punto decimal. Si |x| * 10^R1 pasa de 2^53 (donde los enteros dejan de
; ser exactos en doble precision), usa menos decimales.
; ---------------------------------------------------------------------
fpu_imprimir:   Push    R1
                Push    R2
                Push    R3
                Push    R4
                Push    R5
                Push    R6
                Almacenar R1, fpu_dec
                Cargar  R5, fpu_k_magnitud
                Copiar  R2, R0
                And     R2, R5
                Cargar  R5, fpu_k_inf
                Comparar R2, R5
                SaltarSiMenor fpu_im_finito
                SaltarSiCero fpu_im_infinito
                Lea     R0, fpu_txt_nan
                Llamar  imprimir_texto
                Saltar  fpu_salir
fpu_im_infinito:
                CmpInm  R0, 0
                SaltarSiMayorIgual fpu_im_inf_pos
                CargarValor R2, 45                  ; '-'
                Almacenar R2, PANTALLA_CARACTER
fpu_im_inf_pos: Lea     R0, fpu_txt_inf
                Llamar  imprimir_texto
                Saltar  fpu_salir
fpu_im_finito:
                CmpInm  R0, 0
                SaltarSiMayorIgual fpu_im_positivo
                CargarValor R2, 45                  ; '-'
                Almacenar R2, PANTALLA_CARACTER
fpu_im_positivo:
                Llamar  fpu_abs
                Copiar  R2, R0                      ; R2 = |x|
fpu_im_intento: Cargar  R0, fpu_k_uno               ; R0 = 10^decimales
                Cargar  R1, fpu_k_diez
                Cargar  R3, fpu_dec
fpu_im_potencia:
                CmpInm  R3, 0
                SaltarSiCero fpu_im_escalar
                Llamar  fpu_mult
                RestarInm R3, 1
                Saltar  fpu_im_potencia
fpu_im_escalar:
                Copiar  R1, R0
                Copiar  R0, R2
                Llamar  fpu_mult                    ; |x| * 10^decimales
                Cargar  R1, fpu_k_medio
                Llamar  fpu_sumar                   ; + 0.5 para redondear
                Llamar  fpu_a_entero
                CmpInm  R0, 0
                SaltarSiMenor fpu_im_reducir        ; ni siquiera cabe en 64 bits
                Cargar  R5, fpu_k_dos53
                Comparar R0, R5
                SaltarSiMenor fpu_im_cabe           ; < 2^53: todos sus digitos son exactos
fpu_im_reducir: Cargar  R3, fpu_dec                 ; si no, un decimal menos
                CmpInm  R3, 0
                SaltarSiCero fpu_im_grande
                RestarInm R3, 1
                Almacenar R3, fpu_dec
                Saltar  fpu_im_intento
fpu_im_grande:  Lea     R0, fpu_txt_grande
                Llamar  imprimir_texto
                Saltar  fpu_salir
fpu_im_cabe:    Copiar  R4, R0
                Llamar  fpu_imp_digitos
                Saltar  fpu_salir

; imprimir_entero: muestra el entero con signo R0
imprimir_entero:
                Push    R1
                Push    R2
                Push    R3
                Push    R4
                Push    R5
                Push    R6
                CargarValor R2, 0
                Almacenar R2, fpu_dec
                Copiar  R4, R0
                CmpInm  R4, 0
                SaltarSiMayorIgual fpu_ie_positivo
                CargarValor R2, 45                  ; '-'
                Almacenar R2, PANTALLA_CARACTER
                Neg     R4
                CmpInm  R4, 0
                SaltarSiMayorIgual fpu_ie_positivo
                CargarValor R2, 57                  ; -2^63 no tiene positivo en 64 bits:
                Almacenar R2, PANTALLA_CARACTER     ; se muestra el 9 y luego el resto
                Cargar  R4, fpu_k_resto_min
fpu_ie_positivo:
                Llamar  fpu_imp_digitos
                Saltar  fpu_salir

; fpu_imp_digitos (interna): muestra R4 (>= 0) con fpu_dec decimales.
; Apila los digitos de derecha a izquierda y los saca en orden.
fpu_imp_digitos:
                CargarValor R3, 0                   ; digitos apilados
                CargarValor R5, 10
fpu_id_bucle:   Copiar  R6, R4
                Div     R6, R5                      ; n / 10
                Copiar  R1, R6
                Mult    R1, R5
                Copiar  R2, R4
                Restar  R2, R1                      ; digito = n - (n/10)*10
                Push    R2
                SumarInm R3, 1
                Copiar  R4, R6
                CmpInm  R4, 0
                SaltarSiNoCero fpu_id_bucle
                Cargar  R6, fpu_dec
                Comparar R3, R6
                SaltarSiMenorIgual fpu_id_bucle     ; al menos decimales + 1 digitos
fpu_id_salida:  Cargar  R6, fpu_dec
                Comparar R3, R6
                SaltarSiNoCero fpu_id_digito
                CmpInm  R6, 0
                SaltarSiCero fpu_id_digito
                CargarValor R2, 46                  ; '.'
                Almacenar R2, PANTALLA_CARACTER
fpu_id_digito:  Pop     R2
                SumarInm R2, 48                     ; '0' + digito
                Almacenar R2, PANTALLA_CARACTER
                RestarInm R3, 1
                SaltarSiNoCero fpu_id_salida
                Ret

; imprimir_texto: muestra el texto que empieza en la direccion R0
imprimir_texto: Push    R1
                Push    R2
                Copiar  R1, R0
fpu_it_bucle:   CargarIndR R2, R1
                CmpInm  R2, 0
                SaltarSiCero fpu_it_fin
                Almacenar R2, PANTALLA_CARACTER
                SumarInm R1, 1
                Saltar  fpu_it_bucle
fpu_it_fin:     Pop     R2
                Pop     R1
                Ret

nueva_linea:    Push    R1
                CargarValor R1, 10
                Almacenar R1, PANTALLA_CARACTER
                Pop     R1
                Ret

; =====================================================================
;  Rutinas internas
; =====================================================================

; fpu_desempacar: R0 (doble) -> R2 = signo (0/1), R3 = exponente (0..2047),
; R4 = mantisa con el 1 implicito (0 si es cero/subnormal; la fraccion
; cruda si es infinito o NaN). Usa R5.
fpu_desempacar: CargarValor R2, 0
                Copiar  R3, R0
                CmpInm  R3, 0
                SaltarSiMayorIgual fpu_dp_positivo
                CargarValor R2, 1
fpu_dp_positivo:
                Cargar  R5, fpu_k_magnitud
                And     R3, R5
                Copiar  R4, R3
                Cargar  R5, fpu_k_fraccion
                And     R4, R5
                DespInm R3, 52
                CmpInm  R3, 0
                SaltarSiCero fpu_dp_cero
                CmpInm  R3, 2047
                SaltarSiCero fpu_dp_fin
                Cargar  R5, fpu_k_implicito
                Or      R4, R5
                Ret
fpu_dp_cero:    CargarValor R4, 0
fpu_dp_fin:     Ret

; fpu_desempacar_ab: desempaca fpu_a y fpu_b en las variables sa, ea, ma, sb, eb, mb
fpu_desempacar_ab:
                Cargar  R0, fpu_a
                Llamar  fpu_desempacar
                Almacenar R2, fpu_sa
                Almacenar R3, fpu_ea
                Almacenar R4, fpu_ma
                Cargar  R0, fpu_b
                Llamar  fpu_desempacar
                Almacenar R2, fpu_sb
                Almacenar R3, fpu_eb
                Almacenar R4, fpu_mb
                Ret

; fpu_redondear: normaliza, redondea y empaqueta.
; Entrada: R2 = signo, R3 = exponente, R4 = M >= 0, con valor = M * 2^(R3 - 1078).
; Deja M en [2^55, 2^56): 53 bits de mantisa + 3 de guarda (guarda, redondeo
; y pegajoso), redondea al par mas cercano y arma el doble en R0.
fpu_redondear:  CmpInm  R4, 0
                SaltarSiCero fpu_ret_cero
                Cargar  R5, fpu_k_dos56
fpu_rd_derecha: Comparar R4, R5                     ; mientras M >= 2^56
                SaltarSiMenor fpu_rd_izq_inicio
                Copiar  R6, R4
                AndInm  R6, 1
                DespInm R4, 1
                Or      R4, R6                      ; el bit que sale se conserva como pegajoso
                SumarInm R3, 1
                Saltar  fpu_rd_derecha
fpu_rd_izq_inicio:
                Cargar  R5, fpu_k_dos55
                CargarValor R6, 1
fpu_rd_izquierda:
                Comparar R4, R5                     ; mientras M < 2^55
                SaltarSiMayorIgual fpu_rd_redondeo
                DespIzq R4, R6
                RestarInm R3, 1
                Saltar  fpu_rd_izquierda
fpu_rd_redondeo:
                Copiar  R6, R4
                AndInm  R6, 7                       ; bits de guarda
                DespInm R4, 3
                CmpInm  R6, 4
                SaltarSiMenor fpu_rd_listo          ; menos de la mitad: se trunca
                SaltarSiMayor fpu_rd_subir          ; mas de la mitad: se sube
                Copiar  R5, R4                      ; exactamente la mitad: al par
                AndInm  R5, 1
                SaltarSiCero fpu_rd_listo
fpu_rd_subir:   SumarInm R4, 1
                Cargar  R5, fpu_k_dos53
                Comparar R4, R5
                SaltarSiMenor fpu_rd_listo
                DespInm R4, 1                       ; 1.111..1 + 1 = 10.000..0
                SumarInm R3, 1
fpu_rd_listo:   CmpInm  R3, 2047
                SaltarSiMayorIgual fpu_ret_inf      ; desbordamiento
                CmpInm  R3, 0
                SaltarSiMenorIgual fpu_ret_cero     ; demasiado pequeño: cero
                Cargar  R5, fpu_k_fraccion
                And     R4, R5                      ; quita el 1 implicito
                CargarValor R5, 52
                DespIzq R3, R5
                Or      R4, R3
                CargarValor R5, 63
                DespIzq R2, R5
                Or      R4, R2
                Copiar  R0, R4
                Saltar  fpu_salir

; Salidas comunes (todas restauran R1-R6 y vuelven a quien llamo)
fpu_dev_a:      Cargar  R0, fpu_a
                Saltar  fpu_salir
fpu_dev_b:      Cargar  R0, fpu_b
                Saltar  fpu_salir
fpu_ret_nan:    Cargar  R0, fpu_k_nan
                Saltar  fpu_salir
fpu_ret_cero:   CargarValor R5, 63                  ; cero con el signo de R2
                Copiar  R0, R2
                DespIzq R0, R5
                Saltar  fpu_salir
fpu_ret_inf:    CargarValor R5, 63                  ; infinito con el signo de R2
                Copiar  R0, R2
                DespIzq R0, R5
                Cargar  R5, fpu_k_inf
                Or      R0, R5
fpu_salir:      Pop     R6
                Pop     R5
                Pop     R4
                Pop     R3
                Pop     R2
                Pop     R1
                Ret

.datos
; variables de trabajo
fpu_a:          0
fpu_b:          0
fpu_sa:         0
fpu_ea:         0
fpu_ma:         0
fpu_sb:         0
fpu_eb:         0
fpu_mb:         0
fpu_t:          0
fpu_dec:        0
; constantes
fpu_k_signo:      0x8000000000000000
fpu_k_magnitud:   0x7FFFFFFFFFFFFFFF
fpu_k_fraccion:   0x000FFFFFFFFFFFFF
fpu_k_implicito:  0x0010000000000000
fpu_k_dos53:      0x0020000000000000
fpu_k_dos55:      0x0080000000000000
fpu_k_dos56:      0x0100000000000000
fpu_k_masc49:     0x0001FFFFFFFFFFFF
fpu_k_inf:        0x7FF0000000000000
fpu_k_nan:        0x7FF8000000000000
fpu_k_menos2a63:  0xC3E0000000000000
fpu_k_uno:        1.0
fpu_k_diez:       10.0
fpu_k_medio:      0.5
fpu_k_resto_min:  223372036854775808          ; 2^63 sin su primera cifra
fpu_txt_nan:      "NaN"
fpu_txt_inf:      "inf"
fpu_txt_grande:   "(muy grande para mostrarlo)"

.codigo
.equ DJL_TECLADO, 0xFFFF0000            ; TECLADO_DATO del DJ-64

djl_imprimir_caracter:
            Almacenar R0, PANTALLA_CARACTER
            Ret

djl_imprimir_bool:
            CmpInm  R0, 0
            Lea     R0, djl_txt_falso       ; Lea no cambia las banderas
            SaltarSiCero djl_ib_texto
            Lea     R0, djl_txt_verdadero
djl_ib_texto:
            Llamar  imprimir_texto
            Ret

; ---------------------------------------------------------------------
; djl_sin_pila: el prologo de cada funcion salta aqui si la pila llego a
; menos de 64 palabras del programa (recursion sin fin, locales enormes)
; ---------------------------------------------------------------------
djl_sin_pila:
            CargarValor R7, 0xF000          ; pila nueva: la otra ya no sirve
            Lea     R0, djl_txt_pila
            Llamar  imprimir_texto
            Parar

; ---------------------------------------------------------------------
; djl_leer_caracter: salta espacios, tabuladores y fines de linea
; ---------------------------------------------------------------------
djl_leer_caracter:
            Cargar  R0, DJL_TECLADO
            CmpInm  R0, 32                  ; ' '
            SaltarSiCero djl_leer_caracter
            CmpInm  R0, 10                  ; '\n'
            SaltarSiCero djl_leer_caracter
            CmpInm  R0, 9                   ; '\t'
            SaltarSiCero djl_leer_caracter
            CmpInm  R0, 13                  ; '\r'
            SaltarSiCero djl_leer_caracter
            Ret

; ---------------------------------------------------------------------
; djl_leer_entero: [+-]digitos (valor = valor * 10 + digito)
; ---------------------------------------------------------------------
djl_leer_entero:
            Push    R1
            Push    R2
            Push    R3
            Llamar  djl_leer_caracter
            CargarValor R2, 0               ; R2 = 1 si es negativo
            CmpInm  R0, 45                  ; '-'
            SaltarSiNoCero djl_le_mas
            CargarValor R2, 1
            Cargar  R0, DJL_TECLADO
            Saltar  djl_le_digitos
djl_le_mas: CmpInm  R0, 43                  ; '+'
            SaltarSiNoCero djl_le_digitos
            Cargar  R0, DJL_TECLADO
djl_le_digitos:
            CargarValor R1, 0               ; R1 = valor
djl_le_bucle:
            Copiar  R3, R0
            RestarInm R3, 48                ; R3 = caracter - '0'
            SaltarSiNeg djl_le_fin
            CmpInm  R3, 9
            SaltarSiMayor djl_le_fin
            CargarValor R0, 10
            Mult    R1, R0
            Sumar   R1, R3
            Cargar  R0, DJL_TECLADO
            Saltar  djl_le_bucle
djl_le_fin: Copiar  R0, R1
            CmpInm  R2, 0
            SaltarSiCero djl_le_salir
            Neg     R0
djl_le_salir:
            Pop     R3
            Pop     R2
            Pop     R1
            Ret

djl_leer_bool:
            Llamar  djl_leer_entero
            CmpInm  R0, 0
            CargarValor R0, 0
            SaltarSiCero djl_lb_fin
            CargarValor R0, 1
djl_lb_fin: Ret

; ---------------------------------------------------------------------
; djl_leer_real: se leen las cifras como un entero M (hasta 18 cifras) y
; un exponente decimal E; el resultado es M * 10^E. Si E < 0 se hace una
; sola division M / 10^-E (10^k es exacto hasta k = 22), asi "3.75" da
; exactamente 375 / 100 = 3.75.
; ---------------------------------------------------------------------
djl_leer_real:
            Push    R1
            Push    R2
            Push    R3
            Push    R4
            Push    R5
            Llamar  djl_leer_caracter
            CargarValor R2, 0               ; R2 = 1 si es negativo
            CmpInm  R0, 45                  ; '-'
            SaltarSiNoCero djl_lr_mas
            CargarValor R2, 1
            Cargar  R0, DJL_TECLADO
            Saltar  djl_lr_entera
djl_lr_mas: CmpInm  R0, 43                  ; '+'
            SaltarSiNoCero djl_lr_entera
            Cargar  R0, DJL_TECLADO
djl_lr_entera:
            CargarValor R1, 0               ; R1 = M
            CargarValor R4, 0               ; R4 = E
            CargarValor R5, 0               ; R5 = cifras guardadas en M
djl_lr_ent_bucle:
            Copiar  R3, R0
            RestarInm R3, 48
            SaltarSiNeg djl_lr_punto
            CmpInm  R3, 9
            SaltarSiMayor djl_lr_punto
            CmpInm  R5, 18
            SaltarSiMayorIgual djl_lr_ent_sobra
            CargarValor R0, 10
            Mult    R1, R0
            Sumar   R1, R3
            SumarInm R5, 1
            Saltar  djl_lr_ent_sig
djl_lr_ent_sobra:
            SumarInm R4, 1                  ; la cifra no cabe: solo escala
djl_lr_ent_sig:
            Cargar  R0, DJL_TECLADO
            Saltar  djl_lr_ent_bucle
djl_lr_punto:
            CmpInm  R0, 46                  ; '.'
            SaltarSiNoCero djl_lr_exp
            Cargar  R0, DJL_TECLADO
djl_lr_frac_bucle:
            Copiar  R3, R0
            RestarInm R3, 48
            SaltarSiNeg djl_lr_exp
            CmpInm  R3, 9
            SaltarSiMayor djl_lr_exp
            CmpInm  R5, 18
            SaltarSiMayorIgual djl_lr_frac_sig  ; la cifra no cabe: se ignora
            CargarValor R0, 10
            Mult    R1, R0
            Sumar   R1, R3
            SumarInm R5, 1
            RestarInm R4, 1
djl_lr_frac_sig:
            Cargar  R0, DJL_TECLADO
            Saltar  djl_lr_frac_bucle
djl_lr_exp:
            CmpInm  R0, 101                 ; 'e'
            SaltarSiCero djl_lr_exp_leer
            CmpInm  R0, 69                  ; 'E'
            SaltarSiNoCero djl_lr_valor
djl_lr_exp_leer:
            Llamar  djl_leer_entero         ; exponente con signo
            Sumar   R4, R0
djl_lr_valor:
            Copiar  R0, R1
            Llamar  fpu_desde_entero        ; R0 = (doble) M
            Cargar  R1, djl_diez
            CmpInm  R4, 0
            SaltarSiCero djl_lr_signo
            SaltarSiNeg djl_lr_dividir
djl_lr_multiplicar:                         ; E > 0: R0 = R0 * 10, E veces
            Llamar  fpu_mult
            RestarInm R4, 1
            SaltarSiNoCero djl_lr_multiplicar
            Saltar  djl_lr_signo
djl_lr_dividir:                             ; E < 0: R0 = M / 10^-E
            Copiar  R3, R0
            Neg     R4
            Cargar  R0, djl_uno
djl_lr_potencia:
            Llamar  fpu_mult
            RestarInm R4, 1
            SaltarSiNoCero djl_lr_potencia
            Copiar  R1, R0
            Copiar  R0, R3
            Llamar  fpu_div
djl_lr_signo:
            CmpInm  R2, 0
            SaltarSiCero djl_lr_fin
            Llamar  fpu_neg
djl_lr_fin: Pop     R5
            Pop     R4
            Pop     R3
            Pop     R2
            Pop     R1
            Ret

.datos
djl_txt_verdadero:  "true"
djl_txt_falso:      "false"
djl_txt_pila:       "\nerror de ejecucion: se acabo la pila\n"
djl_diez:           10.0
djl_uno:            1.0

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
