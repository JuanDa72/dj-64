; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de ../ejemplos/spl/recursion/recursion.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; int factorial(int n [R6+2])   linea 13, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_factorial:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 14: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 1
            SaltarSiMayor L1
            ; linea 14: return
            CargarValor   R0, 1
            Saltar        r_factorial
L1:
            ; linea 15: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Llamar        f_factorial
            SumarInm      R7, 1
            Copiar        R1, R0
            Pop           R0
            Mult          R0, R1
            Saltar        r_factorial
r_factorial:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int fibonacci(int n [R6+2])   linea 18, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_fibonacci:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 19: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 2
            SaltarSiMayorIgual L2
            ; linea 19: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Saltar        r_fibonacci
L2:
            ; linea 20: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Llamar        f_fibonacci
            SumarInm      R7, 1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Restar        R0, R1
            Push          R0
            Llamar        f_fibonacci
            SumarInm      R7, 1
            Copiar        R1, R0
            Pop           R0
            Sumar         R0, R1
            Saltar        r_fibonacci
r_fibonacci:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void hanoi(int discos [R6+5], char origen [R6+4], char destino [R6+3], char auxiliar [R6+2])   linea 23, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_hanoi:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 24: if
            Copiar        R0, R6
            SumarInm      R0, 5
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L3
            ; linea 24: return
            Saltar        r_hanoi
L3:
            ; linea 25: llamada a hanoi
            Copiar        R0, R6
            SumarInm      R0, 5
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_hanoi
            SumarInm      R7, 4
            ; linea 26: asignacion
            Cargar        R0, g_movimientos
            CargarValor   R1, 1
            Sumar         R0, R1
            Almacenar     R0, g_movimientos
            ; linea 27: if
            Copiar        R0, R6
            SumarInm      R0, 5
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiNoCero L4
            ; linea 28: print
            Lea           R0, s1
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Llamar        djl_imprimir_caracter
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Llamar        djl_imprimir_caracter
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
L4:
            ; linea 30: llamada a hanoi
            Copiar        R0, R6
            SumarInm      R0, 5
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_hanoi
            SumarInm      R7, 4
r_hanoi:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int ackermann(int m [R6+3], int n [R6+2])   linea 33, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_ackermann:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 34: if
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L5
            ; linea 34: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Saltar        r_ackermann
L5:
            ; linea 35: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L6
            ; linea 35: return
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            CargarValor   R0, 1
            Push          R0
            Llamar        f_ackermann
            SumarInm      R7, 2
            Saltar        r_ackermann
L6:
            ; linea 36: return
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Llamar        f_ackermann
            SumarInm      R7, 2
            Push          R0
            Llamar        f_ackermann
            SumarInm      R7, 2
            Saltar        r_ackermann
r_ackermann:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; float potencia(float base [R6+3], int e [R6+2])   linea 39, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_potencia:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 41: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L7
            ; linea 41: return
            Cargar        R0, k1
            Saltar        r_potencia
L7:
            ; linea 42: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiMayorIgual L8
            ; linea 42: return
            Cargar        R0, k1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Neg           R0
            Push          R0
            Llamar        f_potencia
            SumarInm      R7, 2
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_div
            Saltar        r_potencia
L8:
            ; linea 43: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Div           R0, R1
            Push          R0
            Llamar        f_potencia
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 44: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            CmpInm        R0, 0
            SaltarSiNoCero L9
            ; linea 44: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -1
            CargarIndR    R1, R1
            Llamar        fpu_mult
            Saltar        r_potencia
L9:
            ; linea 45: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -1
            CargarIndR    R1, R1
            Llamar        fpu_mult
            Copiar        R1, R6
            SumarInm      R1, 3
            CargarIndR    R1, R1
            Llamar        fpu_mult
            Saltar        r_potencia
r_potencia:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; bool es_par(int n [R6+2])   linea 48, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_es_par:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 49: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L10
            ; linea 49: return
            CargarValor   R0, 1
            Saltar        r_es_par
L10:
            ; linea 50: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Llamar        f_es_impar
            SumarInm      R7, 1
            Saltar        r_es_par
r_es_par:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; bool es_impar(int n [R6+2])   linea 53, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_es_impar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 54: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L11
            ; linea 54: return
            CargarValor   R0, 0
            Saltar        r_es_impar
L11:
            ; linea 55: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Llamar        f_es_par
            SumarInm      R7, 1
            Saltar        r_es_impar
r_es_impar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void quicksort(int[] a [R6+4], int izq [R6+3], int der [R6+2])   linea 58, 4 palabra(s) de locales
; ---------------------------------------------------------------------
f_quicksort:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 4
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 59: i = ...
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 59: j = ...
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 59: pivote = ...
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Sumar         R0, R1
            CargarValor   R1, 2
            Div           R0, R1
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 60: while
            Saltar        L13
L12:
            ; linea 61: while
            Saltar        L16
L15:
            ; linea 61: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L16:
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -3
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenor L15
L17:
            ; linea 62: while
            Saltar        L19
L18:
            ; linea 62: asignacion
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L19:
            Copiar        R0, R6
            SumarInm      R0, 4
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
            SaltarSiMayor L18
L20:
            ; linea 63: if
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMayor L21
            ; linea 64: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -4
            AlmacenarIndR R0, R2
            ; linea 65: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 4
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
            ; linea 66: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 67: asignacion
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 68: asignacion
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L21:
L13:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenorIgual L12
L14:
            ; linea 71: if
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMayorIgual L22
            ; linea 71: llamada a quicksort
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_quicksort
            SumarInm      R7, 3
L22:
            ; linea 72: if
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMayorIgual L23
            ; linea 72: llamada a quicksort
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_quicksort
            SumarInm      R7, 3
L23:
r_quicksort:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int buscar(int[] a [R6+5], int izq [R6+4], int der [R6+3], int x [R6+2])   linea 75, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_buscar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 77: if
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 3
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenorIgual L24
            ; linea 77: return
            CargarValor   R0, 1
            Neg           R0
            Saltar        r_buscar
L24:
            ; linea 78: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 3
            CargarIndR    R1, R1
            Sumar         R0, R1
            CargarValor   R1, 2
            Div           R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 79: if
            Copiar        R0, R6
            SumarInm      R0, 5
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiNoCero L25
            ; linea 79: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Saltar        r_buscar
L25:
            ; linea 80: if
            Copiar        R0, R6
            SumarInm      R0, 5
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMayorIgual L26
            ; linea 80: return
            Copiar        R0, R6
            SumarInm      R0, 5
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_buscar
            SumarInm      R7, 4
            Saltar        r_buscar
L26:
            ; linea 81: return
            Copiar        R0, R6
            SumarInm      R0, 5
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_buscar
            SumarInm      R7, 4
            Saltar        r_buscar
r_buscar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 84, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 85: semilla = ...
            CargarValor   R0, 7
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 86: print
            Lea           R0, s3
            Llamar        imprimir_texto
            CargarValor   R0, 10
            Push          R0
            Llamar        f_factorial
            SumarInm      R7, 1
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
            CargarValor   R0, 20
            Push          R0
            Llamar        f_factorial
            SumarInm      R7, 1
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 87: print
            Lea           R0, s5
            Llamar        imprimir_texto
            ; linea 88: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L29
L27:
            ; linea 89: print
            Lea           R0, s6
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_fibonacci
            SumarInm      R7, 1
            Llamar        imprimir_entero
L28:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L29:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 15
            SaltarSiMenorIgual L27
L30:
            ; linea 91: print
            Lea           R0, s7
            Llamar        imprimir_texto
            ; linea 92: llamada a hanoi
            CargarValor   R0, 5
            Push          R0
            CargarValor   R0, 65
            Push          R0
            CargarValor   R0, 67
            Push          R0
            CargarValor   R0, 66
            Push          R0
            Llamar        f_hanoi
            SumarInm      R7, 4
            ; linea 93: print
            Lea           R0, s8
            Llamar        imprimir_texto
            Cargar        R0, g_movimientos
            Llamar        imprimir_entero
            Lea           R0, s9
            Llamar        imprimir_texto
            CargarValor   R0, 1
            Push          R0
            Llamar        f_factorial
            SumarInm      R7, 1
            CargarValor   R1, 31
            Mult          R0, R1
            Llamar        imprimir_entero
            Lea           R0, s10
            Llamar        imprimir_texto
            ; linea 94: print
            Lea           R0, s11
            Llamar        imprimir_texto
            CargarValor   R0, 2
            Push          R0
            CargarValor   R0, 3
            Push          R0
            Llamar        f_ackermann
            SumarInm      R7, 2
            Llamar        imprimir_entero
            Lea           R0, s12
            Llamar        imprimir_texto
            CargarValor   R0, 3
            Push          R0
            CargarValor   R0, 3
            Push          R0
            Llamar        f_ackermann
            SumarInm      R7, 2
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 95: print
            Lea           R0, s13
            Llamar        imprimir_texto
            Cargar        R0, k2
            Push          R0
            CargarValor   R0, 10
            Push          R0
            Llamar        f_potencia
            SumarInm      R7, 2
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            Lea           R0, s14
            Llamar        imprimir_texto
            Cargar        R0, k3
            Push          R0
            CargarValor   R0, 3
            Neg           R0
            Push          R0
            Llamar        f_potencia
            SumarInm      R7, 2
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 96: print
            Lea           R0, s15
            Llamar        imprimir_texto
            CargarValor   R0, 10
            Push          R0
            Llamar        f_es_par
            SumarInm      R7, 1
            Llamar        djl_imprimir_bool
            Lea           R0, s16
            Llamar        imprimir_texto
            CargarValor   R0, 7
            Push          R0
            Llamar        f_es_impar
            SumarInm      R7, 1
            Llamar        djl_imprimir_bool
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 97: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L33
L31:
            ; linea 98: asignacion
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 37
            Mult          R0, R1
            CargarValor   R1, 11
            Sumar         R0, R1
            CargarValor   R1, 101
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 99: asignacion
            Lea           R0, g_v
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
L32:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L33:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 12
            SaltarSiMenor L31
L34:
            ; linea 101: print
            Lea           R0, s17
            Llamar        imprimir_texto
            ; linea 102: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L37
L35:
            ; linea 102: print
            Lea           R0, s6
            Llamar        imprimir_texto
            Lea           R0, g_v
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
L36:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L37:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 12
            SaltarSiMenor L35
L38:
            ; linea 103: llamada a quicksort
            Lea           R0, g_v
            Push          R0
            CargarValor   R0, 0
            Push          R0
            CargarValor   R0, 12
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Llamar        f_quicksort
            SumarInm      R7, 3
            ; linea 104: print
            Lea           R0, s18
            Llamar        imprimir_texto
            ; linea 105: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L41
L39:
            ; linea 105: print
            Lea           R0, s6
            Llamar        imprimir_texto
            Lea           R0, g_v
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
L40:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L41:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 12
            SaltarSiMenor L39
L42:
            ; linea 106: print
            Lea           R0, s19
            Llamar        imprimir_texto
            Lea           R0, g_v
            SumarInm      R0, 5
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s20
            Llamar        imprimir_texto
            Lea           R0, g_v
            Push          R0
            CargarValor   R0, 0
            Push          R0
            CargarValor   R0, 12
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            Lea           R0, g_v
            SumarInm      R0, 5
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_buscar
            SumarInm      R7, 4
            Llamar        imprimir_entero
            Lea           R0, s21
            Llamar        imprimir_texto
            Lea           R0, g_v
            Push          R0
            CargarValor   R0, 0
            Push          R0
            CargarValor   R0, 12
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            CargarValor   R0, 100
            Push          R0
            Llamar        f_buscar
            SumarInm      R7, 4
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 108: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; variables globales
g_v:        0, 0, 0, 0, 0, 0, 0, 0      ; int[12]
            0, 0, 0, 0
g_movimientos:0      ; int
; constantes de 64 bits
k1:         0x3FF0000000000000      ; 1.0
k2:         0x4000000000000000      ; 2.0
k3:         0x3FF8000000000000      ; 1.5
; cadenas (un caracter por palabra y un 0 al final)
s1:         32, 32, 109, 111, 118, 101, 114, 32      ; "  mover el disco 3 de "
            101, 108, 32, 100, 105, 115, 99, 111
            32, 51, 32, 100, 101, 32, 0
s2:         32, 97, 32, 0      ; " a "
s3:         49, 48, 33, 32, 61, 32, 0      ; "10! = "
s4:         32, 32, 32, 50, 48, 33, 32, 61      ; "   20! = "
            32, 0
s5:         70, 105, 98, 111, 110, 97, 99, 99      ; "Fibonacci:"
            105, 58, 0
s6:         32, 0      ; " "
s7:         10, 72, 97, 110, 111, 105, 32, 99      ; "\nHanoi con 5 discos:\n"
            111, 110, 32, 53, 32, 100, 105, 115
            99, 111, 115, 58, 10, 0
s8:         32, 32, 109, 111, 118, 105, 109, 105      ; "  movimientos = "
            101, 110, 116, 111, 115, 32, 61, 32
            0
s9:         32, 40, 50, 94, 53, 32, 45, 32      ; " (2^5 - 1 = "
            49, 32, 61, 32, 0
s10:        41, 10, 0      ; ")\n"
s11:        97, 99, 107, 101, 114, 109, 97, 110      ; "ackermann(2, 3) = "
            110, 40, 50, 44, 32, 51, 41, 32
            61, 32, 0
s12:        32, 32, 32, 97, 99, 107, 101, 114      ; "   ackermann(3, 3) = "
            109, 97, 110, 110, 40, 51, 44, 32
            51, 41, 32, 61, 32, 0
s13:        50, 94, 49, 48, 32, 61, 32, 0      ; "2^10 = "
s14:        32, 32, 32, 49, 46, 53, 94, 45      ; "   1.5^-3 = "
            51, 32, 61, 32, 0
s15:        101, 115, 95, 112, 97, 114, 40, 49      ; "es_par(10) = "
            48, 41, 32, 61, 32, 0
s16:        32, 32, 32, 101, 115, 95, 105, 109      ; "   es_impar(7) = "
            112, 97, 114, 40, 55, 41, 32, 61
            32, 0
s17:        97, 114, 114, 101, 103, 108, 111, 58      ; "arreglo:  "
            32, 32, 0
s18:        10, 111, 114, 100, 101, 110, 97, 100      ; "\nordenado: "
            111, 58, 32, 0
s19:        10, 98, 117, 115, 99, 97, 114, 40      ; "\nbuscar("
            0
s20:        41, 32, 61, 32, 112, 111, 115, 105      ; ") = posicion "
            99, 105, 111, 110, 32, 0
s21:        32, 32, 32, 98, 117, 115, 99, 97      ; "   buscar(100) = "
            114, 40, 49, 48, 48, 41, 32, 61
            32, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
