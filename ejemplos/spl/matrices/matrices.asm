; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de ../ejemplos/spl/matrices/matrices.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; void producto(float[][3] x [R6+4], float[][3] y [R6+3], float[][3] z [R6+2])   linea 12, 4 palabra(s) de locales
; ---------------------------------------------------------------------
f_producto:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 4
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 15: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L3
L1:
            ; linea 16: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L7
L5:
            ; linea 17: asignacion
            Cargar        R0, k1
            Copiar        R2, R6
            SumarInm      R2, -4
            AlmacenarIndR R0, R2
            ; linea 18: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            Saltar        L11
L9:
            ; linea 19: asignacion
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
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
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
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
            Llamar        fpu_mult
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_sumar
            Copiar        R2, R6
            SumarInm      R2, -4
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
            ; linea 21: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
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
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Pop           R2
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
r_producto:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void transpuesta(float[][3] x [R6+3], float[][3] y [R6+2])   linea 26, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_transpuesta:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 28: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L15
L13:
            ; linea 29: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L19
L17:
            ; linea 30: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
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
r_transpuesta:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; float valor_absoluto(float x [R6+2])   linea 35, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_valor_absoluto:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 36: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Cargar        R1, k1
            Llamar        fpu_comparar
            SaltarSiMayorIgual L21
            ; linea 37: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        fpu_neg
            Saltar        r_valor_absoluto
L21:
            ; linea 39: return
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Saltar        r_valor_absoluto
r_valor_absoluto:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; float determinante(float[][3] m [R6+2])   linea 43, 16 palabra(s) de locales
; ---------------------------------------------------------------------
f_determinante:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 16
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 45: det = ...
            Cargar        R0, k2
            Copiar        R2, R6
            SumarInm      R2, -10
            AlmacenarIndR R0, R2
            ; linea 47: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -13
            AlmacenarIndR R0, R2
            Saltar        L24
L22:
            ; linea 48: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -14
            AlmacenarIndR R0, R2
            Saltar        L28
L26:
            ; linea 49: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
L27:
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -14
            AlmacenarIndR R0, R2
L28:
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L26
L29:
L23:
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -13
            AlmacenarIndR R0, R2
L24:
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L22
L25:
            ; linea 52: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -15
            AlmacenarIndR R0, R2
            Saltar        L32
L30:
            ; linea 53: asignacion
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -16
            AlmacenarIndR R0, R2
            ; linea 54: for
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -13
            AlmacenarIndR R0, R2
            Saltar        L36
L34:
            ; linea 55: if
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_valor_absoluto
            SumarInm      R7, 1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -16
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Llamar        f_valor_absoluto
            SumarInm      R7, 1
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_comparar
            CmpInm        R0, 1
            SaltarSiNoCero L38
            ; linea 56: asignacion
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -16
            AlmacenarIndR R0, R2
L38:
L35:
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -13
            AlmacenarIndR R0, R2
L36:
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L34
L37:
            ; linea 59: if
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -16
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Cargar        R1, k1
            Llamar        fpu_comparar
            SaltarSiNoCero L39
            ; linea 60: return
            Cargar        R0, k1
            Saltar        r_determinante
L39:
            ; linea 62: if
            Copiar        R0, R6
            SumarInm      R0, -16
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -15
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiCero  L40
            ; linea 63: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -14
            AlmacenarIndR R0, R2
            Saltar        L43
L41:
            ; linea 64: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -12
            AlmacenarIndR R0, R2
            ; linea 65: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -16
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 66: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -16
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -12
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
L42:
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -14
            AlmacenarIndR R0, R2
L43:
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L41
L44:
            ; linea 68: asignacion
            Copiar        R0, R6
            SumarInm      R0, -10
            CargarIndR    R0, R0
            Llamar        fpu_neg
            Copiar        R2, R6
            SumarInm      R2, -10
            AlmacenarIndR R0, R2
L40:
            ; linea 70: asignacion
            Copiar        R0, R6
            SumarInm      R0, -10
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_mult
            Copiar        R2, R6
            SumarInm      R2, -10
            AlmacenarIndR R0, R2
            ; linea 71: for
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -13
            AlmacenarIndR R0, R2
            Saltar        L47
L45:
            ; linea 72: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_div
            Copiar        R2, R6
            SumarInm      R2, -11
            AlmacenarIndR R0, R2
            ; linea 73: for
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -14
            AlmacenarIndR R0, R2
            Saltar        L51
L49:
            ; linea 74: asignacion
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -11
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -9
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            CargarValor   R1, 3
            Mult          R0, R1
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_mult
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_restar
            Pop           R2
            AlmacenarIndR R0, R2
L50:
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -14
            AlmacenarIndR R0, R2
L51:
            Copiar        R0, R6
            SumarInm      R0, -14
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L49
L52:
L46:
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -13
            AlmacenarIndR R0, R2
L47:
            Copiar        R0, R6
            SumarInm      R0, -13
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L45
L48:
L31:
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -15
            AlmacenarIndR R0, R2
L32:
            Copiar        R0, R6
            SumarInm      R0, -15
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L30
L33:
            ; linea 78: return
            Copiar        R0, R6
            SumarInm      R0, -10
            CargarIndR    R0, R0
            Saltar        r_determinante
r_determinante:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void mostrar(float[][3] m [R6+2])   linea 81, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_mostrar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 83: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L55
L53:
            ; linea 84: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L59
L57:
            ; linea 85: print
            Lea           R0, s1
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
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
            CargarValor   R1, 6
            Llamar        fpu_imprimir
L58:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L59:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L57
L60:
            ; linea 87: print
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
L54:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L55:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L53
L56:
r_mostrar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 91, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 93: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L63
L61:
            ; linea 94: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            Saltar        L67
L65:
            ; linea 95: asignacion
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
            CargarValor   R1, 3
            Mult          R0, R1
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Sumar         R0, R1
            CargarValor   R1, 1
            Sumar         R0, R1
            Llamar        fpu_desde_entero
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 96: asignacion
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
            Cargar        R0, k2
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -2
            CargarIndR    R1, R1
            Sumar         R0, R1
            CargarValor   R1, 1
            Sumar         R0, R1
            Llamar        fpu_desde_entero
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_div
            Pop           R2
            AlmacenarIndR R0, R2
L66:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L67:
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L65
L68:
L62:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L63:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMenor L61
L64:
            ; linea 99: asignacion
            Lea           R0, g_a
            SumarInm      R0, 6
            SumarInm      R0, 2
            Push          R0
            CargarValor   R0, 10
            Llamar        fpu_desde_entero
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 100: print
            Lea           R0, s2
            Llamar        imprimir_texto
            ; linea 101: llamada a mostrar
            Lea           R0, g_a
            Push          R0
            Llamar        f_mostrar
            SumarInm      R7, 1
            ; linea 102: print
            Lea           R0, s3
            Llamar        imprimir_texto
            ; linea 103: llamada a mostrar
            Lea           R0, g_b
            Push          R0
            Llamar        f_mostrar
            SumarInm      R7, 1
            ; linea 104: llamada a producto
            Lea           R0, g_a
            Push          R0
            Lea           R0, g_b
            Push          R0
            Lea           R0, g_c
            Push          R0
            Llamar        f_producto
            SumarInm      R7, 3
            ; linea 105: print
            Lea           R0, s4
            Llamar        imprimir_texto
            ; linea 106: llamada a mostrar
            Lea           R0, g_c
            Push          R0
            Llamar        f_mostrar
            SumarInm      R7, 1
            ; linea 107: llamada a transpuesta
            Lea           R0, g_a
            Push          R0
            Lea           R0, g_t
            Push          R0
            Llamar        f_transpuesta
            SumarInm      R7, 2
            ; linea 108: print
            Lea           R0, s5
            Llamar        imprimir_texto
            ; linea 109: llamada a mostrar
            Lea           R0, g_t
            Push          R0
            Llamar        f_mostrar
            SumarInm      R7, 1
            ; linea 110: print
            Lea           R0, s6
            Llamar        imprimir_texto
            Lea           R0, g_a
            Push          R0
            Llamar        f_determinante
            SumarInm      R7, 1
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 111: print
            Lea           R0, s7
            Llamar        imprimir_texto
            Lea           R0, g_t
            Push          R0
            Llamar        f_determinante
            SumarInm      R7, 1
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 112: print
            Lea           R0, s8
            Llamar        imprimir_texto
            Lea           R0, g_b
            Push          R0
            Llamar        f_determinante
            SumarInm      R7, 1
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 113: print
            Lea           R0, s9
            Llamar        imprimir_texto
            Lea           R0, g_c
            Push          R0
            Llamar        f_determinante
            SumarInm      R7, 1
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 114: print
            Lea           R0, s10
            Llamar        imprimir_texto
            Lea           R0, g_a
            Push          R0
            Llamar        f_determinante
            SumarInm      R7, 1
            Push          R0
            Lea           R0, g_b
            Push          R0
            Llamar        f_determinante
            SumarInm      R7, 1
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_mult
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 115: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; variables globales
g_a:        0, 0, 0, 0, 0, 0, 0, 0      ; float[3][3]
            0
g_b:        0, 0, 0, 0, 0, 0, 0, 0      ; float[3][3]
            0
g_c:        0, 0, 0, 0, 0, 0, 0, 0      ; float[3][3]
            0
g_t:        0, 0, 0, 0, 0, 0, 0, 0      ; float[3][3]
            0
; constantes de 64 bits
k1:         0      ; 0.0
k2:         0x3FF0000000000000      ; 1.0
; cadenas (un caracter por palabra y un 0 al final)
s1:         32, 32, 0      ; "  "
s2:         65, 32, 61, 10, 0      ; "A =\n"
s3:         66, 32, 40, 72, 105, 108, 98, 101      ; "B (Hilbert) =\n"
            114, 116, 41, 32, 61, 10, 0
s4:         67, 32, 61, 32, 65, 32, 42, 32      ; "C = A * B =\n"
            66, 32, 61, 10, 0
s5:         116, 114, 97, 110, 115, 112, 117, 101      ; "transpuesta de A =\n"
            115, 116, 97, 32, 100, 101, 32, 65
            32, 61, 10, 0
s6:         100, 101, 116, 40, 65, 41, 32, 32      ; "det(A)     = "
            32, 32, 32, 61, 32, 0
s7:         100, 101, 116, 40, 65, 94, 84, 41      ; "det(A^T)   = "
            32, 32, 32, 61, 32, 0
s8:         100, 101, 116, 40, 66, 41, 32, 32      ; "det(B)     = "
            32, 32, 32, 61, 32, 0
s9:         100, 101, 116, 40, 65, 32, 42, 32      ; "det(A * B) = "
            66, 41, 32, 61, 32, 0
s10:        100, 101, 116, 40, 65, 41, 32, 42      ; "det(A) * det(B) = "
            32, 100, 101, 116, 40, 66, 41, 32
            61, 32, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
