; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/estadistica.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; float raiz(float x [R6+2])   linea 11, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_raiz:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 13: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Cargar        R1, k1
            Llamar        fpu_comparar
            SaltarSiMayor L1
            ; linea 14: return
            Cargar        R0, k1
            Saltar        r_raiz
L1:
            ; linea 16: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 17: do-while
L2:
            ; linea 18: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 19: asignacion
            Cargar        R0, k2
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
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
L3:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -1
            CargarIndR    R1, R1
            Llamar        fpu_restar
            Push          R0
            Cargar        R0, k3
            Copiar        R1, R6
            SumarInm      R1, -1
            CargarIndR    R1, R1
            Llamar        fpu_mult
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_comparar
            CmpInm        R0, 1
            SaltarSiCero  L2
L4:
            ; linea 21: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Saltar        r_raiz
r_raiz:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; float media(float[] v [R6+3], int n [R6+2])   linea 24, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_media:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 25: suma = ...
            Cargar        R0, k1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 27: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L7
L5:
            ; linea 28: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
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
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_sumar
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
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
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenor L5
L8:
            ; linea 30: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        fpu_desde_entero
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_div
            Saltar        r_media
r_media:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; float varianza(float[] v [R6+3], int n [R6+2])   linea 33, 4 palabra(s) de locales
; ---------------------------------------------------------------------
f_varianza:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 4
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 34: m = ...
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_media
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 34: suma = ...
            Cargar        R0, k1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 36: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -4
            AlmacenarIndR R0, R2
            Saltar        L11
L9:
            ; linea 37: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -1
            CargarIndR    R1, R1
            Llamar        fpu_restar
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 38: asignacion
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -3
            CargarIndR    R1, R1
            Llamar        fpu_mult
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_sumar
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L10:
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -4
            AlmacenarIndR R0, R2
L11:
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenor L9
L12:
            ; linea 40: return
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Llamar        fpu_desde_entero
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_div
            Saltar        r_varianza
r_varianza:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void ordenar(float[] v [R6+3], int n [R6+2])   linea 44, 3 palabra(s) de locales
; ---------------------------------------------------------------------
f_ordenar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 3
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 47: for
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L15
L13:
            ; linea 48: asignacion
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
            ; linea 49: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 50: while
            Saltar        L18
L17:
            ; linea 51: asignacion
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
            ; linea 52: asignacion
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L18:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiMenor L20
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
            Llamar        fpu_comparar
            CmpInm        R0, 1
            SaltarSiCero  L17
L20:
L19:
            ; linea 54: asignacion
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
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenor L13
L16:
r_ordenar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; float mediana(float[] v [R6+3], int n [R6+2])   linea 58, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_mediana:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 59: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            CmpInm        R0, 1
            SaltarSiNoCero L21
            ; linea 60: return
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Div           R0, R1
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Saltar        r_mediana
L21:
            ; linea 62: return
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Div           R0, R1
            CargarValor   R1, 1
            Restar        R0, R1
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Div           R0, R1
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_sumar
            Push          R0
            CargarValor   R0, 2
            Llamar        fpu_desde_entero
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_div
            Saltar        r_mediana
r_mediana:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 65, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 68: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L24
L22:
            ; linea 69: read
            Llamar        djl_leer_real
            Push          R0
            Lea           R0, g_muestra
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Copiar        R2, R0
            Pop           R0
            AlmacenarIndR R0, R2
L23:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L24:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 10
            SaltarSiMenor L22
L25:
            ; linea 71: print
            Lea           R0, s1
            Llamar        imprimir_texto
            ; linea 72: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L28
L26:
            ; linea 73: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Lea           R0, g_muestra
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            CargarValor   R1, 6
            Llamar        fpu_imprimir
L27:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L28:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 10
            SaltarSiMenor L26
L29:
            ; linea 75: asignacion
            Lea           R0, g_muestra
            Push          R0
            CargarValor   R0, 10
            Push          R0
            Llamar        f_varianza
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 76: print
            Lea           R0, s3
            Llamar        imprimir_texto
            Lea           R0, g_muestra
            Push          R0
            CargarValor   R0, 10
            Push          R0
            Llamar        f_media
            SumarInm      R7, 2
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 77: print
            Lea           R0, s4
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 78: print
            Lea           R0, s5
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_raiz
            SumarInm      R7, 1
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 79: llamada a ordenar
            Lea           R0, g_muestra
            Push          R0
            CargarValor   R0, 10
            Push          R0
            Llamar        f_ordenar
            SumarInm      R7, 2
            ; linea 80: print
            Lea           R0, s6
            Llamar        imprimir_texto
            ; linea 81: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L32
L30:
            ; linea 82: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Lea           R0, g_muestra
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            CargarValor   R1, 6
            Llamar        fpu_imprimir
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
            CmpInm        R0, 10
            SaltarSiMenor L30
L33:
            ; linea 84: print
            Lea           R0, s7
            Llamar        imprimir_texto
            Lea           R0, g_muestra
            CargarIndR    R0, R0
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 85: print
            Lea           R0, s8
            Llamar        imprimir_texto
            Lea           R0, g_muestra
            Push          R0
            CargarValor   R0, 10
            CargarValor   R1, 1
            Restar        R0, R1
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 86: print
            Lea           R0, s9
            Llamar        imprimir_texto
            Lea           R0, g_muestra
            Push          R0
            CargarValor   R0, 10
            Push          R0
            Llamar        f_mediana
            SumarInm      R7, 2
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 87: print
            Lea           R0, s10
            Llamar        imprimir_texto
            Cargar        R0, k4
            Push          R0
            Llamar        f_raiz
            SumarInm      R7, 1
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 88: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; variables globales
g_muestra:  0, 0, 0, 0, 0, 0, 0, 0      ; float[10]
            0, 0
; constantes de 64 bits
k1:         0      ; 0.0
k2:         0x3FE0000000000000      ; 0.5
k3:         0x3CD203AF9EE75616      ; 1e-15
k4:         0x4000000000000000      ; 2.0
; cadenas (un caracter por palabra y un 0 al final)
s1:         109, 117, 101, 115, 116, 114, 97, 58      ; "muestra:"
            0
s2:         32, 0      ; " "
s3:         10, 109, 101, 100, 105, 97, 32, 32      ; "\nmedia      = "
            32, 32, 32, 32, 61, 32, 0
s4:         118, 97, 114, 105, 97, 110, 122, 97      ; "varianza   = "
            32, 32, 32, 61, 32, 0
s5:         100, 101, 115, 118, 105, 97, 99, 105      ; "desviacion = "
            111, 110, 32, 61, 32, 0
s6:         111, 114, 100, 101, 110, 97, 100, 97      ; "ordenada:"
            58, 0
s7:         10, 109, 105, 110, 105, 109, 111, 32      ; "\nminimo     = "
            32, 32, 32, 32, 61, 32, 0
s8:         109, 97, 120, 105, 109, 111, 32, 32      ; "maximo     = "
            32, 32, 32, 61, 32, 0
s9:         109, 101, 100, 105, 97, 110, 97, 32      ; "mediana    = "
            32, 32, 32, 61, 32, 0
s10:        114, 97, 105, 122, 40, 50, 41, 32      ; "raiz(2)    = "
            32, 32, 32, 61, 32, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
