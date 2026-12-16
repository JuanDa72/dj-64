; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/estructuras_demo.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        f_main
            Parar

; ---------------------------------------------------------------------
; int pila_tamano()   linea 50, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_pila_tamano:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 51: return
            Cargar        R0, g_cima_pila
            Saltar        r_pila_tamano
r_pila_tamano:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; bool pila_vacia()   linea 54, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_pila_vacia:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 55: return
            Cargar        R0, g_cima_pila
            CmpInm        R0, 0
            SaltarSiNoCero L1
            CargarValor   R0, 1
            Saltar        L2
L1:
            CargarValor   R0, 0
L2:
            Saltar        r_pila_vacia
r_pila_vacia:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; bool pila_llena()   linea 58, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_pila_llena:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 59: return
            Cargar        R0, g_cima_pila
            CmpInm        R0, 64
            SaltarSiNoCero L3
            CargarValor   R0, 1
            Saltar        L4
L3:
            CargarValor   R0, 0
L4:
            Saltar        r_pila_llena
r_pila_llena:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void apilar(int x [R6+2])   linea 63, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_apilar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 64: if
            Llamar        f_pila_llena
            CmpInm        R0, 0
            SaltarSiCero  L5
            ; linea 65: print
            Lea           R0, s1
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 66: return
            Saltar        r_apilar
L5:
            ; linea 68: asignacion
            Lea           R0, g_pila_datos
            Push          R0
            Cargar        R0, g_cima_pila
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 69: asignacion
            Cargar        R0, g_cima_pila
            CargarValor   R1, 1
            Sumar         R0, R1
            Almacenar     R0, g_cima_pila
r_apilar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int tope()   linea 73, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_tope:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 74: if
            Llamar        f_pila_vacia
            CmpInm        R0, 0
            SaltarSiCero  L6
            ; linea 75: print
            Lea           R0, s2
            Llamar        imprimir_texto
            ; linea 76: return
            CargarValor   R0, 999999
            Neg           R0
            Saltar        r_tope
L6:
            ; linea 78: return
            Lea           R0, g_pila_datos
            Push          R0
            Cargar        R0, g_cima_pila
            CargarValor   R1, 1
            Restar        R0, R1
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Saltar        r_tope
r_tope:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int desapilar()   linea 82, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_desapilar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 84: if
            Llamar        f_pila_vacia
            CmpInm        R0, 0
            SaltarSiCero  L7
            ; linea 85: print
            Lea           R0, s3
            Llamar        imprimir_texto
            ; linea 86: return
            CargarValor   R0, 999999
            Neg           R0
            Saltar        r_desapilar
L7:
            ; linea 88: asignacion
            Cargar        R0, g_cima_pila
            CargarValor   R1, 1
            Restar        R0, R1
            Almacenar     R0, g_cima_pila
            ; linea 89: asignacion
            Lea           R0, g_pila_datos
            Push          R0
            Cargar        R0, g_cima_pila
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 90: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Saltar        r_desapilar
r_desapilar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void pila_limpiar()   linea 94, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_pila_limpiar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 95: asignacion
            CargarValor   R0, 0
            Almacenar     R0, g_cima_pila
r_pila_limpiar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int cola_tamano()   linea 111, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_cola_tamano:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 112: return
            Cargar        R0, g_tam_cola
            Saltar        r_cola_tamano
r_cola_tamano:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; bool cola_vacia()   linea 115, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_cola_vacia:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 116: return
            Cargar        R0, g_tam_cola
            CmpInm        R0, 0
            SaltarSiNoCero L8
            CargarValor   R0, 1
            Saltar        L9
L8:
            CargarValor   R0, 0
L9:
            Saltar        r_cola_vacia
r_cola_vacia:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; bool cola_llena()   linea 119, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_cola_llena:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 120: return
            Cargar        R0, g_tam_cola
            CmpInm        R0, 64
            SaltarSiNoCero L10
            CargarValor   R0, 1
            Saltar        L11
L10:
            CargarValor   R0, 0
L11:
            Saltar        r_cola_llena
r_cola_llena:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void encolar(int x [R6+2])   linea 124, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_encolar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 126: if
            Llamar        f_cola_llena
            CmpInm        R0, 0
            SaltarSiCero  L12
            ; linea 127: print
            Lea           R0, s4
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 128: return
            Saltar        r_encolar
L12:
            ; linea 130: asignacion
            Cargar        R0, g_frente_cola
            Cargar        R1, g_tam_cola
            Sumar         R0, R1
            CargarValor   R1, 64
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 131: asignacion
            Lea           R0, g_cola_datos
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 132: asignacion
            Cargar        R0, g_tam_cola
            CargarValor   R1, 1
            Sumar         R0, R1
            Almacenar     R0, g_tam_cola
r_encolar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int frente()   linea 136, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_frente:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 137: if
            Llamar        f_cola_vacia
            CmpInm        R0, 0
            SaltarSiCero  L13
            ; linea 138: print
            Lea           R0, s5
            Llamar        imprimir_texto
            ; linea 139: return
            CargarValor   R0, 999999
            Neg           R0
            Saltar        r_frente
L13:
            ; linea 141: return
            Lea           R0, g_cola_datos
            Push          R0
            Cargar        R0, g_frente_cola
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Saltar        r_frente
r_frente:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int desencolar()   linea 145, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_desencolar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 147: if
            Llamar        f_cola_vacia
            CmpInm        R0, 0
            SaltarSiCero  L14
            ; linea 148: print
            Lea           R0, s6
            Llamar        imprimir_texto
            ; linea 149: return
            CargarValor   R0, 999999
            Neg           R0
            Saltar        r_desencolar
L14:
            ; linea 151: asignacion
            Lea           R0, g_cola_datos
            Push          R0
            Cargar        R0, g_frente_cola
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 152: asignacion
            Cargar        R0, g_frente_cola
            CargarValor   R1, 1
            Sumar         R0, R1
            CargarValor   R1, 64
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Almacenar     R0, g_frente_cola
            ; linea 153: asignacion
            Cargar        R0, g_tam_cola
            CargarValor   R1, 1
            Restar        R0, R1
            Almacenar     R0, g_tam_cola
            ; linea 154: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Saltar        r_desencolar
r_desencolar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void cola_limpiar()   linea 158, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_cola_limpiar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 159: asignacion
            CargarValor   R0, 0
            Almacenar     R0, g_frente_cola
            ; linea 160: asignacion
            CargarValor   R0, 0
            Almacenar     R0, g_tam_cola
r_cola_limpiar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int deque_tamano()   linea 178, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_deque_tamano:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 179: return
            Cargar        R0, g_tam_dq
            Saltar        r_deque_tamano
r_deque_tamano:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; bool deque_vacia()   linea 182, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_deque_vacia:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 183: return
            Cargar        R0, g_tam_dq
            CmpInm        R0, 0
            SaltarSiNoCero L15
            CargarValor   R0, 1
            Saltar        L16
L15:
            CargarValor   R0, 0
L16:
            Saltar        r_deque_vacia
r_deque_vacia:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; bool deque_llena()   linea 186, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_deque_llena:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 187: return
            Cargar        R0, g_tam_dq
            CmpInm        R0, 64
            SaltarSiNoCero L17
            CargarValor   R0, 1
            Saltar        L18
L17:
            CargarValor   R0, 0
L18:
            Saltar        r_deque_llena
r_deque_llena:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void deque_push_frente(int x [R6+2])   linea 191, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_deque_push_frente:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 192: if
            Llamar        f_deque_llena
            CmpInm        R0, 0
            SaltarSiCero  L19
            ; linea 193: print
            Lea           R0, s7
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 194: return
            Saltar        r_deque_push_frente
L19:
            ; linea 197: asignacion
            Cargar        R0, g_frente_dq
            CargarValor   R1, 64
            Sumar         R0, R1
            CargarValor   R1, 1
            Restar        R0, R1
            CargarValor   R1, 64
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Almacenar     R0, g_frente_dq
            ; linea 198: asignacion
            Lea           R0, g_dq_datos
            Push          R0
            Cargar        R0, g_frente_dq
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 199: asignacion
            Cargar        R0, g_tam_dq
            CargarValor   R1, 1
            Sumar         R0, R1
            Almacenar     R0, g_tam_dq
r_deque_push_frente:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void deque_push_fondo(int x [R6+2])   linea 203, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_deque_push_fondo:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 205: if
            Llamar        f_deque_llena
            CmpInm        R0, 0
            SaltarSiCero  L20
            ; linea 206: print
            Lea           R0, s8
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 207: return
            Saltar        r_deque_push_fondo
L20:
            ; linea 209: asignacion
            Cargar        R0, g_frente_dq
            Cargar        R1, g_tam_dq
            Sumar         R0, R1
            CargarValor   R1, 64
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 210: asignacion
            Lea           R0, g_dq_datos
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 211: asignacion
            Cargar        R0, g_tam_dq
            CargarValor   R1, 1
            Sumar         R0, R1
            Almacenar     R0, g_tam_dq
r_deque_push_fondo:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int deque_frente()   linea 215, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_deque_frente:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 216: if
            Llamar        f_deque_vacia
            CmpInm        R0, 0
            SaltarSiCero  L21
            ; linea 217: print
            Lea           R0, s9
            Llamar        imprimir_texto
            ; linea 218: return
            CargarValor   R0, 999999
            Neg           R0
            Saltar        r_deque_frente
L21:
            ; linea 220: return
            Lea           R0, g_dq_datos
            Push          R0
            Cargar        R0, g_frente_dq
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Saltar        r_deque_frente
r_deque_frente:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int deque_fondo()   linea 224, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_deque_fondo:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 226: if
            Llamar        f_deque_vacia
            CmpInm        R0, 0
            SaltarSiCero  L22
            ; linea 227: print
            Lea           R0, s10
            Llamar        imprimir_texto
            ; linea 228: return
            CargarValor   R0, 999999
            Neg           R0
            Saltar        r_deque_fondo
L22:
            ; linea 230: asignacion
            Cargar        R0, g_frente_dq
            Cargar        R1, g_tam_dq
            Sumar         R0, R1
            CargarValor   R1, 1
            Restar        R0, R1
            CargarValor   R1, 64
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 231: return
            Lea           R0, g_dq_datos
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Saltar        r_deque_fondo
r_deque_fondo:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int deque_pop_frente()   linea 235, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_deque_pop_frente:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 237: if
            Llamar        f_deque_vacia
            CmpInm        R0, 0
            SaltarSiCero  L23
            ; linea 238: print
            Lea           R0, s11
            Llamar        imprimir_texto
            ; linea 239: return
            CargarValor   R0, 999999
            Neg           R0
            Saltar        r_deque_pop_frente
L23:
            ; linea 241: asignacion
            Lea           R0, g_dq_datos
            Push          R0
            Cargar        R0, g_frente_dq
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 242: asignacion
            Cargar        R0, g_frente_dq
            CargarValor   R1, 1
            Sumar         R0, R1
            CargarValor   R1, 64
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Almacenar     R0, g_frente_dq
            ; linea 243: asignacion
            Cargar        R0, g_tam_dq
            CargarValor   R1, 1
            Restar        R0, R1
            Almacenar     R0, g_tam_dq
            ; linea 244: return
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Saltar        r_deque_pop_frente
r_deque_pop_frente:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int deque_pop_fondo()   linea 248, 1 palabra(s) de locales
; ---------------------------------------------------------------------
f_deque_pop_fondo:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 250: if
            Llamar        f_deque_vacia
            CmpInm        R0, 0
            SaltarSiCero  L24
            ; linea 251: print
            Lea           R0, s12
            Llamar        imprimir_texto
            ; linea 252: return
            CargarValor   R0, 999999
            Neg           R0
            Saltar        r_deque_pop_fondo
L24:
            ; linea 254: asignacion
            Cargar        R0, g_frente_dq
            Cargar        R1, g_tam_dq
            Sumar         R0, R1
            CargarValor   R1, 1
            Restar        R0, R1
            CargarValor   R1, 64
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 255: asignacion
            Cargar        R0, g_tam_dq
            CargarValor   R1, 1
            Restar        R0, R1
            Almacenar     R0, g_tam_dq
            ; linea 256: return
            Lea           R0, g_dq_datos
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Saltar        r_deque_pop_fondo
r_deque_pop_fondo:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; void deque_limpiar()   linea 260, 0 palabra(s) de locales
; ---------------------------------------------------------------------
f_deque_limpiar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 261: asignacion
            CargarValor   R0, 0
            Almacenar     R0, g_frente_dq
            ; linea 262: asignacion
            CargarValor   R0, 0
            Almacenar     R0, g_tam_dq
r_deque_limpiar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; int main()   linea 265, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor djl_sin_pila
            ; linea 271: print
            Lea           R0, s13
            Llamar        imprimir_texto
            ; linea 272: print
            Lea           R0, s14
            Llamar        imprimir_texto
            Llamar        f_pila_vacia
            Llamar        djl_imprimir_bool
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 273: llamada a apilar
            CargarValor   R0, 10
            Push          R0
            Llamar        f_apilar
            SumarInm      R7, 1
            ; linea 274: llamada a apilar
            CargarValor   R0, 20
            Push          R0
            Llamar        f_apilar
            SumarInm      R7, 1
            ; linea 275: llamada a apilar
            CargarValor   R0, 30
            Push          R0
            Llamar        f_apilar
            SumarInm      R7, 1
            ; linea 276: print
            Lea           R0, s16
            Llamar        imprimir_texto
            Llamar        f_pila_tamano
            Llamar        imprimir_entero
            Lea           R0, s17
            Llamar        imprimir_texto
            Llamar        f_tope
            Llamar        imprimir_entero
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 277: print
            Lea           R0, s18
            Llamar        imprimir_texto
            ; linea 278: while
            Saltar        L26
L25:
            ; linea 279: print
            Lea           R0, s19
            Llamar        imprimir_texto
            Llamar        f_desapilar
            Llamar        imprimir_entero
L26:
            Llamar        f_pila_vacia
            CmpInm        R0, 0
            SaltarSiCero  L25
L27:
            ; linea 281: print
            Lea           R0, s20
            Llamar        imprimir_texto
            Llamar        f_pila_tamano
            Llamar        imprimir_entero
            Lea           R0, s21
            Llamar        imprimir_texto
            Llamar        f_pila_vacia
            Llamar        djl_imprimir_bool
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 282: print
            Lea           R0, s22
            Llamar        imprimir_texto
            Llamar        f_desapilar
            Llamar        imprimir_entero
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 288: print
            Lea           R0, s23
            Llamar        imprimir_texto
            ; linea 289: print
            Lea           R0, s14
            Llamar        imprimir_texto
            Llamar        f_cola_vacia
            Llamar        djl_imprimir_bool
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 290: llamada a encolar
            CargarValor   R0, 1
            Push          R0
            Llamar        f_encolar
            SumarInm      R7, 1
            ; linea 291: llamada a encolar
            CargarValor   R0, 2
            Push          R0
            Llamar        f_encolar
            SumarInm      R7, 1
            ; linea 292: llamada a encolar
            CargarValor   R0, 3
            Push          R0
            Llamar        f_encolar
            SumarInm      R7, 1
            ; linea 293: print
            Lea           R0, s24
            Llamar        imprimir_texto
            Llamar        f_cola_tamano
            Llamar        imprimir_entero
            Lea           R0, s25
            Llamar        imprimir_texto
            Llamar        f_frente
            Llamar        imprimir_entero
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 294: print
            Lea           R0, s26
            Llamar        imprimir_texto
            ; linea 295: while
            Saltar        L29
L28:
            ; linea 296: print
            Lea           R0, s19
            Llamar        imprimir_texto
            Llamar        f_desencolar
            Llamar        imprimir_entero
L29:
            Llamar        f_cola_vacia
            CmpInm        R0, 0
            SaltarSiCero  L28
L30:
            ; linea 298: print
            Lea           R0, s20
            Llamar        imprimir_texto
            Llamar        f_cola_tamano
            Llamar        imprimir_entero
            Lea           R0, s21
            Llamar        imprimir_texto
            Llamar        f_cola_vacia
            Llamar        djl_imprimir_bool
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 299: print
            Lea           R0, s27
            Llamar        imprimir_texto
            Llamar        f_desencolar
            Llamar        imprimir_entero
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 301: print
            Lea           R0, s28
            Llamar        imprimir_texto
            ; linea 302: for
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L33
L31:
            ; linea 303: llamada a encolar
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 10
            Mult          R0, R1
            Push          R0
            Llamar        f_encolar
            SumarInm      R7, 1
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
            CmpInm        R0, 5
            SaltarSiMenorIgual L31
L34:
            ; linea 305: print
            Lea           R0, s29
            Llamar        imprimir_texto
            ; linea 306: print
            Lea           R0, s19
            Llamar        imprimir_texto
            Llamar        f_desencolar
            Llamar        imprimir_entero
            ; linea 307: print
            Lea           R0, s19
            Llamar        imprimir_texto
            Llamar        f_desencolar
            Llamar        imprimir_entero
            ; linea 308: llamada a encolar
            CargarValor   R0, 60
            Push          R0
            Llamar        f_encolar
            SumarInm      R7, 1
            ; linea 309: llamada a encolar
            CargarValor   R0, 70
            Push          R0
            Llamar        f_encolar
            SumarInm      R7, 1
            ; linea 310: print
            Lea           R0, s30
            Llamar        imprimir_texto
            ; linea 311: while
            Saltar        L36
L35:
            ; linea 312: print
            Lea           R0, s19
            Llamar        imprimir_texto
            Llamar        f_desencolar
            Llamar        imprimir_entero
L36:
            Llamar        f_cola_vacia
            CmpInm        R0, 0
            SaltarSiCero  L35
L37:
            ; linea 314: print
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 319: print
            Lea           R0, s31
            Llamar        imprimir_texto
            ; linea 320: print
            Lea           R0, s32
            Llamar        imprimir_texto
            Llamar        f_deque_vacia
            Llamar        djl_imprimir_bool
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 321: llamada a deque_push_fondo
            CargarValor   R0, 2
            Push          R0
            Llamar        f_deque_push_fondo
            SumarInm      R7, 1
            ; linea 322: llamada a deque_push_fondo
            CargarValor   R0, 3
            Push          R0
            Llamar        f_deque_push_fondo
            SumarInm      R7, 1
            ; linea 323: llamada a deque_push_frente
            CargarValor   R0, 1
            Push          R0
            Llamar        f_deque_push_frente
            SumarInm      R7, 1
            ; linea 324: llamada a deque_push_frente
            CargarValor   R0, 0
            Push          R0
            Llamar        f_deque_push_frente
            SumarInm      R7, 1
            ; linea 325: print
            Lea           R0, s33
            Llamar        imprimir_texto
            Llamar        f_deque_tamano
            Llamar        imprimir_entero
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 326: print
            Lea           R0, s34
            Llamar        imprimir_texto
            Llamar        f_deque_frente
            Llamar        imprimir_entero
            Lea           R0, s35
            Llamar        imprimir_texto
            Llamar        f_deque_fondo
            Llamar        imprimir_entero
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 327: print
            Lea           R0, s36
            Llamar        imprimir_texto
            ; linea 328: print
            Llamar        f_deque_pop_frente
            Llamar        imprimir_entero
            Lea           R0, s19
            Llamar        imprimir_texto
            Llamar        f_deque_pop_frente
            Llamar        imprimir_entero
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 329: print
            Lea           R0, s37
            Llamar        imprimir_texto
            ; linea 330: print
            Llamar        f_deque_pop_fondo
            Llamar        imprimir_entero
            Lea           R0, s19
            Llamar        imprimir_texto
            Llamar        f_deque_pop_fondo
            Llamar        imprimir_entero
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 331: print
            Lea           R0, s38
            Llamar        imprimir_texto
            Llamar        f_deque_tamano
            Llamar        imprimir_entero
            Lea           R0, s39
            Llamar        imprimir_texto
            Llamar        f_deque_vacia
            Llamar        djl_imprimir_bool
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 332: print
            Lea           R0, s40
            Llamar        imprimir_texto
            Llamar        f_deque_pop_frente
            Llamar        imprimir_entero
            Lea           R0, s35
            Llamar        imprimir_texto
            Llamar        f_deque_pop_fondo
            Llamar        imprimir_entero
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 336: print
            Lea           R0, s41
            Llamar        imprimir_texto
            ; linea 337: llamada a deque_push_frente
            CargarValor   R0, 7
            Push          R0
            Llamar        f_deque_push_frente
            SumarInm      R7, 1
            ; linea 338: llamada a deque_push_frente
            CargarValor   R0, 8
            Push          R0
            Llamar        f_deque_push_frente
            SumarInm      R7, 1
            ; linea 339: llamada a deque_push_frente
            CargarValor   R0, 9
            Push          R0
            Llamar        f_deque_push_frente
            SumarInm      R7, 1
            ; linea 340: while
            Saltar        L39
L38:
            ; linea 341: print
            Lea           R0, s19
            Llamar        imprimir_texto
            Llamar        f_deque_pop_frente
            Llamar        imprimir_entero
L39:
            Llamar        f_deque_vacia
            CmpInm        R0, 0
            SaltarSiCero  L38
L40:
            ; linea 343: print
            Lea           R0, s42
            Llamar        imprimir_texto
            ; linea 344: llamada a deque_push_fondo
            CargarValor   R0, 7
            Push          R0
            Llamar        f_deque_push_fondo
            SumarInm      R7, 1
            ; linea 345: llamada a deque_push_fondo
            CargarValor   R0, 8
            Push          R0
            Llamar        f_deque_push_fondo
            SumarInm      R7, 1
            ; linea 346: llamada a deque_push_fondo
            CargarValor   R0, 9
            Push          R0
            Llamar        f_deque_push_fondo
            SumarInm      R7, 1
            ; linea 347: while
            Saltar        L42
L41:
            ; linea 348: print
            Lea           R0, s19
            Llamar        imprimir_texto
            Llamar        f_deque_pop_frente
            Llamar        imprimir_entero
L42:
            Llamar        f_deque_vacia
            CmpInm        R0, 0
            SaltarSiCero  L41
L43:
            ; linea 350: print
            Lea           R0, s15
            Llamar        imprimir_texto
            ; linea 352: asignacion
            CargarValor   R0, 999999
            Neg           R0
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 353: if
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 999999
            Neg           R0
            Copiar        R1, R0
            Pop           R0
            Comparar      R0, R1
            SaltarSiNoCero L44
            ; linea 354: print
            Lea           R0, s43
            Llamar        imprimir_texto
L44:
            ; linea 356: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; variables globales
g_pila_datos:0, 0, 0, 0, 0, 0, 0, 0      ; int[64]
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
g_cima_pila:0      ; int
g_cola_datos:0, 0, 0, 0, 0, 0, 0, 0      ; int[64]
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
g_frente_cola:0      ; int
g_tam_cola: 0      ; int
g_dq_datos: 0, 0, 0, 0, 0, 0, 0, 0      ; int[64]
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
            0, 0, 0, 0, 0, 0, 0, 0
g_frente_dq:0      ; int
g_tam_dq:   0      ; int
; cadenas (un caracter por palabra y un 0 al final)
s1:         91, 112, 105, 108, 97, 93, 32, 100      ; "[pila] desbordamiento: no se pudo apilar "
            101, 115, 98, 111, 114, 100, 97, 109
            105, 101, 110, 116, 111, 58, 32, 110
            111, 32, 115, 101, 32, 112, 117, 100
            111, 32, 97, 112, 105, 108, 97, 114
            32, 0
s2:         91, 112, 105, 108, 97, 93, 32, 118      ; "[pila] vacia: tope() no esta definido\n"
            97, 99, 105, 97, 58, 32, 116, 111
            112, 101, 40, 41, 32, 110, 111, 32
            101, 115, 116, 97, 32, 100, 101, 102
            105, 110, 105, 100, 111, 10, 0
s3:         91, 112, 105, 108, 97, 93, 32, 118      ; "[pila] vacia: desapilar() no esta definido\n"
            97, 99, 105, 97, 58, 32, 100, 101
            115, 97, 112, 105, 108, 97, 114, 40
            41, 32, 110, 111, 32, 101, 115, 116
            97, 32, 100, 101, 102, 105, 110, 105
            100, 111, 10, 0
s4:         91, 99, 111, 108, 97, 93, 32, 100      ; "[cola] desbordamiento: no se pudo encolar "
            101, 115, 98, 111, 114, 100, 97, 109
            105, 101, 110, 116, 111, 58, 32, 110
            111, 32, 115, 101, 32, 112, 117, 100
            111, 32, 101, 110, 99, 111, 108, 97
            114, 32, 0
s5:         91, 99, 111, 108, 97, 93, 32, 118      ; "[cola] vacia: frente() no esta definido\n"
            97, 99, 105, 97, 58, 32, 102, 114
            101, 110, 116, 101, 40, 41, 32, 110
            111, 32, 101, 115, 116, 97, 32, 100
            101, 102, 105, 110, 105, 100, 111, 10
            0
s6:         91, 99, 111, 108, 97, 93, 32, 118      ; "[cola] vacia: desencolar() no esta definido\n"
            97, 99, 105, 97, 58, 32, 100, 101
            115, 101, 110, 99, 111, 108, 97, 114
            40, 41, 32, 110, 111, 32, 101, 115
            116, 97, 32, 100, 101, 102, 105, 110
            105, 100, 111, 10, 0
s7:         91, 100, 101, 113, 117, 101, 93, 32      ; "[deque] desbordamiento: no se pudo push_frente "
            100, 101, 115, 98, 111, 114, 100, 97
            109, 105, 101, 110, 116, 111, 58, 32
            110, 111, 32, 115, 101, 32, 112, 117
            100, 111, 32, 112, 117, 115, 104, 95
            102, 114, 101, 110, 116, 101, 32, 0
s8:         91, 100, 101, 113, 117, 101, 93, 32      ; "[deque] desbordamiento: no se pudo push_fondo "
            100, 101, 115, 98, 111, 114, 100, 97
            109, 105, 101, 110, 116, 111, 58, 32
            110, 111, 32, 115, 101, 32, 112, 117
            100, 111, 32, 112, 117, 115, 104, 95
            102, 111, 110, 100, 111, 32, 0
s9:         91, 100, 101, 113, 117, 101, 93, 32      ; "[deque] vacio: deque_frente() no esta definido\n"
            118, 97, 99, 105, 111, 58, 32, 100
            101, 113, 117, 101, 95, 102, 114, 101
            110, 116, 101, 40, 41, 32, 110, 111
            32, 101, 115, 116, 97, 32, 100, 101
            102, 105, 110, 105, 100, 111, 10, 0
s10:        91, 100, 101, 113, 117, 101, 93, 32      ; "[deque] vacio: deque_fondo() no esta definido\n"
            118, 97, 99, 105, 111, 58, 32, 100
            101, 113, 117, 101, 95, 102, 111, 110
            100, 111, 40, 41, 32, 110, 111, 32
            101, 115, 116, 97, 32, 100, 101, 102
            105, 110, 105, 100, 111, 10, 0
s11:        91, 100, 101, 113, 117, 101, 93, 32      ; "[deque] vacio: deque_pop_frente() no esta definido\n"
            118, 97, 99, 105, 111, 58, 32, 100
            101, 113, 117, 101, 95, 112, 111, 112
            95, 102, 114, 101, 110, 116, 101, 40
            41, 32, 110, 111, 32, 101, 115, 116
            97, 32, 100, 101, 102, 105, 110, 105
            100, 111, 10, 0
s12:        91, 100, 101, 113, 117, 101, 93, 32      ; "[deque] vacio: deque_pop_fondo() no esta definido\n"
            118, 97, 99, 105, 111, 58, 32, 100
            101, 113, 117, 101, 95, 112, 111, 112
            95, 102, 111, 110, 100, 111, 40, 41
            32, 110, 111, 32, 101, 115, 116, 97
            32, 100, 101, 102, 105, 110, 105, 100
            111, 10, 0
s13:        61, 61, 61, 61, 61, 32, 80, 73      ; "===== PILA (LIFO) =====\n"
            76, 65, 32, 40, 76, 73, 70, 79
            41, 32, 61, 61, 61, 61, 61, 10
            0
s14:        118, 97, 99, 105, 97, 32, 97, 108      ; "vacia al inicio = "
            32, 105, 110, 105, 99, 105, 111, 32
            61, 32, 0
s15:        10, 0      ; "\n"
s16:        97, 112, 105, 108, 101, 32, 49, 48      ; "apile 10, 20, 30 -> tamano = "
            44, 32, 50, 48, 44, 32, 51, 48
            32, 45, 62, 32, 116, 97, 109, 97
            110, 111, 32, 61, 32, 0
s17:        44, 32, 116, 111, 112, 101, 32, 61      ; ", tope = "
            32, 0
s18:        100, 101, 115, 97, 112, 105, 108, 97      ; "desapilando todo:"
            110, 100, 111, 32, 116, 111, 100, 111
            58, 0
s19:        32, 0      ; " "
s20:        10, 116, 97, 109, 97, 110, 111, 32      ; "\ntamano final = "
            102, 105, 110, 97, 108, 32, 61, 32
            0
s21:        44, 32, 118, 97, 99, 105, 97, 32      ; ", vacia = "
            61, 32, 0
s22:        101, 114, 114, 111, 114, 32, 97, 108      ; "error al desapilar de vacia: x = "
            32, 100, 101, 115, 97, 112, 105, 108
            97, 114, 32, 100, 101, 32, 118, 97
            99, 105, 97, 58, 32, 120, 32, 61
            32, 0
s23:        10, 61, 61, 61, 61, 61, 32, 67      ; "\n===== COLA CIRCULAR (FIFO) =====\n"
            79, 76, 65, 32, 67, 73, 82, 67
            85, 76, 65, 82, 32, 40, 70, 73
            70, 79, 41, 32, 61, 61, 61, 61
            61, 10, 0
s24:        101, 110, 99, 111, 108, 101, 32, 49      ; "encole 1, 2, 3 -> tamano = "
            44, 32, 50, 44, 32, 51, 32, 45
            62, 32, 116, 97, 109, 97, 110, 111
            32, 61, 32, 0
s25:        44, 32, 102, 114, 101, 110, 116, 101      ; ", frente = "
            32, 61, 32, 0
s26:        100, 101, 115, 101, 110, 99, 111, 108      ; "desencolando todo:"
            97, 110, 100, 111, 32, 116, 111, 100
            111, 58, 0
s27:        101, 114, 114, 111, 114, 32, 97, 108      ; "error al desencolar de vacia: x = "
            32, 100, 101, 115, 101, 110, 99, 111
            108, 97, 114, 32, 100, 101, 32, 118
            97, 99, 105, 97, 58, 32, 120, 32
            61, 32, 0
s28:        112, 114, 117, 101, 98, 97, 32, 100      ; "prueba del anillo (reuso de espacio):\n"
            101, 108, 32, 97, 110, 105, 108, 108
            111, 32, 40, 114, 101, 117, 115, 111
            32, 100, 101, 32, 101, 115, 112, 97
            99, 105, 111, 41, 58, 10, 0
s29:        32, 32, 101, 110, 99, 111, 108, 101      ; "  encole 10 20 30 40 50, saco 2:"
            32, 49, 48, 32, 50, 48, 32, 51
            48, 32, 52, 48, 32, 53, 48, 44
            32, 115, 97, 99, 111, 32, 50, 58
            0
s30:        10, 32, 32, 97, 104, 111, 114, 97      ; "\n  ahora quedan (debe salir 30 40 50 60 70):"
            32, 113, 117, 101, 100, 97, 110, 32
            40, 100, 101, 98, 101, 32, 115, 97
            108, 105, 114, 32, 51, 48, 32, 52
            48, 32, 53, 48, 32, 54, 48, 32
            55, 48, 41, 58, 0
s31:        10, 61, 61, 61, 61, 61, 32, 68      ; "\n===== DEQUE (cola doble) =====\n"
            69, 81, 85, 69, 32, 40, 99, 111
            108, 97, 32, 100, 111, 98, 108, 101
            41, 32, 61, 61, 61, 61, 61, 10
            0
s32:        118, 97, 99, 105, 111, 32, 97, 108      ; "vacio al inicio = "
            32, 105, 110, 105, 99, 105, 111, 32
            61, 32, 0
s33:        112, 117, 115, 104, 95, 102, 111, 110      ; "push_fondo 2,3 y push_frente 1,0 -> tamano = "
            100, 111, 32, 50, 44, 51, 32, 121
            32, 112, 117, 115, 104, 95, 102, 114
            101, 110, 116, 101, 32, 49, 44, 48
            32, 45, 62, 32, 116, 97, 109, 97
            110, 111, 32, 61, 32, 0
s34:        32, 32, 102, 114, 101, 110, 116, 101      ; "  frente = "
            32, 61, 32, 0
s35:        44, 32, 102, 111, 110, 100, 111, 32      ; ", fondo = "
            61, 32, 0
s36:        112, 111, 112, 95, 102, 114, 101, 110      ; "pop_frente (debe dar 0 1): "
            116, 101, 32, 40, 100, 101, 98, 101
            32, 100, 97, 114, 32, 48, 32, 49
            41, 58, 32, 0
s37:        112, 111, 112, 95, 102, 111, 110, 100      ; "pop_fondo  (debe dar 3 2): "
            111, 32, 32, 40, 100, 101, 98, 101
            32, 100, 97, 114, 32, 51, 32, 50
            41, 58, 32, 0
s38:        116, 97, 109, 97, 110, 111, 32, 102      ; "tamano final = "
            105, 110, 97, 108, 32, 61, 32, 0
s39:        44, 32, 118, 97, 99, 105, 111, 32      ; ", vacio = "
            61, 32, 0
s40:        101, 114, 114, 111, 114, 32, 97, 108      ; "error al pop de vacio: frente = "
            32, 112, 111, 112, 32, 100, 101, 32
            118, 97, 99, 105, 111, 58, 32, 102
            114, 101, 110, 116, 101, 32, 61, 32
            0
s41:        100, 101, 113, 117, 101, 32, 117, 115      ; "deque usado como PILA (push/pop por el frente): "
            97, 100, 111, 32, 99, 111, 109, 111
            32, 80, 73, 76, 65, 32, 40, 112
            117, 115, 104, 47, 112, 111, 112, 32
            112, 111, 114, 32, 101, 108, 32, 102
            114, 101, 110, 116, 101, 41, 58, 32
            0
s42:        10, 100, 101, 113, 117, 101, 32, 117      ; "\ndeque usado como COLA (push fondo, pop frente): "
            115, 97, 100, 111, 32, 99, 111, 109
            111, 32, 67, 79, 76, 65, 32, 40
            112, 117, 115, 104, 32, 102, 111, 110
            100, 111, 44, 32, 112, 111, 112, 32
            102, 114, 101, 110, 116, 101, 41, 58
            32, 0
s43:        102, 105, 110, 32, 100, 101, 32, 108      ; "fin de la demostracion\n"
            97, 32, 100, 101, 109, 111, 115, 116
            114, 97, 99, 105, 111, 110, 10, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
