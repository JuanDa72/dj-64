; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/primos.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; void criba()   linea 10, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_criba:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 12: asignacion
            Lea           R0, g_compuesto
            Push          R0
            CargarValor   R0, 1
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 13: asignacion
            Lea           R0, g_compuesto
            SumarInm      R0, 1
            Push          R0
            CargarValor   R0, 1
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 14: for
            CargarValor   R0, 2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L3
L1:
            ; linea 15: if
            Lea           R0, g_compuesto
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiCero  L5
            Saltar        L2
L5:
            ; linea 18: for
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -1
            CargarIndR    R1, R1
            Mult          R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L8
L6:
            ; linea 19: asignacion
            Lea           R0, g_compuesto
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            CargarValor   R0, 1
            Pop           R2
            AlmacenarIndR R0, R2
L7:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -1
            CargarIndR    R1, R1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L8:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 2000
            SaltarSiMenorIgual L6
L9:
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
            SumarInm      R1, -1
            CargarIndR    R1, R1
            Mult          R0, R1
            CmpInm        R0, 2000
            SaltarSiMenorIgual L1
L4:
r_criba:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; bool es_primo(int n [R6+2])   linea 24, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_es_primo:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 25: return
            Lea           R0, g_compuesto
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L10
            CargarValor   R0, 1
            Saltar        L11
L10:
            CargarValor   R0, 0
L11:
            Saltar        r_es_primo
r_es_primo:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 28, 7 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 29: cuantos = ...
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 29: gemelos = ...
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -4
            AlmacenarIndR R0, R2
            ; linea 29: ultimo = ...
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -5
            AlmacenarIndR R0, R2
            ; linea 30: brun = ...
            Cargar        R0, k1
            Copiar        R2, R6
            SumarInm      R2, -6
            AlmacenarIndR R0, R2
            ; linea 32: llamada a criba
            Llamar        f_criba
            ; linea 33: for
            CargarValor   R0, 2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L14
L12:
            ; linea 34: if
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_es_primo
            SumarInm      R7, 1
            CmpInm        R0, 0
            SaltarSiCero  L16
            ; linea 35: asignacion
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 36: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -5
            AlmacenarIndR R0, R2
L16:
L13:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L14:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 2000
            SaltarSiMenorIgual L12
L15:
            ; linea 39: print
            Lea           R0, s1
            Llamar        imprimir_texto
            CargarValor   R0, 2000
            Llamar        imprimir_entero
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s3
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -5
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
            ; linea 40: print
            Lea           R0, s5
            Llamar        imprimir_texto
            ; linea 41: asignacion
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 42: for
            CargarValor   R0, 2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L19
L17:
            ; linea 43: if
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_es_primo
            SumarInm      R7, 1
            CmpInm        R0, 0
            SaltarSiNoCero L21
            Saltar        L18
L21:
            ; linea 46: print
            Lea           R0, s6
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            ; linea 47: asignacion
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L18:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L19:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 15
            SaltarSiMenor L17
L20:
            ; linea 49: for
            CargarValor   R0, 3
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L24
L22:
            ; linea 50: if
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_es_primo
            SumarInm      R7, 1
            CmpInm        R0, 0
            SaltarSiCero  L26
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Sumar         R0, R1
            Push          R0
            Llamar        f_es_primo
            SumarInm      R7, 1
            CmpInm        R0, 0
            SaltarSiCero  L26
            ; linea 51: asignacion
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -4
            AlmacenarIndR R0, R2
            ; linea 52: asignacion
            Copiar        R0, R6
            SumarInm      R0, -6
            CargarIndR    R0, R0
            Push          R0
            Cargar        R0, k2
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Llamar        fpu_desde_entero
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_div
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_sumar
            Push          R0
            Cargar        R0, k2
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Sumar         R0, R1
            Llamar        fpu_desde_entero
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_div
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_sumar
            Copiar        R2, R6
            SumarInm      R2, -6
            AlmacenarIndR R0, R2
L26:
L23:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L24:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Sumar         R0, R1
            CmpInm        R0, 2000
            SaltarSiMenorIgual L22
L25:
            ; linea 55: print
            Lea           R0, s7
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 56: print
            Lea           R0, s8
            Llamar        imprimir_texto
            CargarValor   R0, 2000
            Llamar        imprimir_entero
            Lea           R0, s9
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -6
            CargarIndR    R0, R0
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 57: for
            CargarValor   R0, 4
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L29
L27:
            ; linea 58: asignacion
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -7
            AlmacenarIndR R0, R2
            ; linea 59: for
            CargarValor   R0, 2
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L33
L31:
            ; linea 60: if
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_es_primo
            SumarInm      R7, 1
            CmpInm        R0, 0
            SaltarSiCero  L35
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Restar        R0, R1
            Push          R0
            Llamar        f_es_primo
            SumarInm      R7, 1
            CmpInm        R0, 0
            SaltarSiCero  L35
            ; linea 61: asignacion
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, -7
            AlmacenarIndR R0, R2
            Saltar        L34
L35:
L32:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L33:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Div           R0, R1
            Copiar        R1, R0
            Pop           R0
            Comparar      R0, R1
            SaltarSiMenorIgual L31
L34:
            ; linea 65: if
            Copiar        R0, R6
            SumarInm      R0, -7
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L36
            ; linea 66: print
            Lea           R0, s10
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
L36:
L28:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L29:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 100
            SaltarSiMenorIgual L27
L30:
            ; linea 69: print
            Lea           R0, s11
            Llamar        imprimir_texto
            CargarValor   R0, 100
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 70: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; variables globales
g_compuesto:0, 0, 0, 0, 0, 0, 0, 0      ; bool[2001]
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0
; constantes de 64 bits
k1:         0      ; 0.0
k2:         0x3FF0000000000000      ; 1.0
; cadenas (un caracter por palabra y un 0 al final)
s1:         112, 114, 105, 109, 111, 115, 32, 104      ; "primos hasta "
            97, 115, 116, 97, 32, 0
s2:         58, 32, 0      ; ": "
s3:         32, 40, 101, 108, 32, 109, 97, 121      ; " (el mayor es "
            111, 114, 32, 101, 115, 32, 0
s4:         41, 10, 0      ; ")\n"
s5:         112, 114, 105, 109, 101, 114, 111, 115      ; "primeros 15:"
            32, 49, 53, 58, 0
s6:         32, 0      ; " "
s7:         10, 112, 97, 114, 101, 115, 32, 100      ; "\npares de primos gemelos: "
            101, 32, 112, 114, 105, 109, 111, 115
            32, 103, 101, 109, 101, 108, 111, 115
            58, 32, 0
s8:         115, 117, 109, 97, 32, 112, 97, 114      ; "suma parcial de Brun B("
            99, 105, 97, 108, 32, 100, 101, 32
            66, 114, 117, 110, 32, 66, 40, 0
s9:         41, 32, 61, 32, 0      ; ") = "
s10:        71, 111, 108, 100, 98, 97, 99, 104      ; "Goldbach falla en "
            32, 102, 97, 108, 108, 97, 32, 101
            110, 32, 0
s11:        71, 111, 108, 100, 98, 97, 99, 104      ; "Goldbach se cumple para los pares de 4 a "
            32, 115, 101, 32, 99, 117, 109, 112
            108, 101, 32, 112, 97, 114, 97, 32
            108, 111, 115, 32, 112, 97, 114, 101
            115, 32, 100, 101, 32, 52, 32, 97
            32, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
