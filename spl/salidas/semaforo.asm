; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/semaforo.pp.djl
;  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)
; =====================================================================

inicio:
            Lea           R0, limite_pila
            SumarInm      R0, 64
            Almacenar     R0, limite_pila
            Llamar        act_inicio
            Cargar        R0, act_nodo
            CmpInm        R0, 1
            SaltarSiNoCero L1
            Llamar        f_main
L1:
            Saltar        act_despachador

; ---------------------------------------------------------------------
; int main()   linea 79, 5 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 5
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 81: s = ...
            Cargar        R2, act_nodo
            CargarValor   R0, 1
            CargarValor   R1, 0
            Llamar        act_crear
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 82: r = ...
            CargarValor   R0, 2
            CargarValor   R1, 3
            Mult          R0, R1
            Push          R0
            Cargar        R2, act_nodo
            CargarValor   R0, 3
            CargarValor   R1, 1
            Llamar        act_crear
            SumarInm      R7, 1
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 84: read
            Llamar        djl_leer_bool
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            Copiar        R2, R0
            Pop           R0
            AlmacenarIndR R0, R2
            ; linea 85: print
            Lea           R0, s1
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Llamar        djl_imprimir_bool
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 86: asignacion
            CargarValor   R0, 1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R2, R7
            SumarInm      R2, 3
            CargarIndR    R2, R2
            CargarValor   R0, 2
            CargarValor   R1, 3
            Llamar        act_crear
            SumarInm      R7, 4
            Copiar        R2, R6
            SumarInm      R2, -4
            AlmacenarIndR R0, R2
            ; linea 87: asignacion
            CargarValor   R0, 2
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R2, R7
            SumarInm      R2, 3
            CargarIndR    R2, R2
            CargarValor   R0, 2
            CargarValor   R1, 3
            Llamar        act_crear
            SumarInm      R7, 4
            Copiar        R2, R6
            SumarInm      R2, -5
            AlmacenarIndR R0, R2
            ; linea 88: enviar empezar
            Copiar        R0, R6
            SumarInm      R0, -5
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            ; linea 89: enviar empezar
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            ; linea 90: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Semaforo()   linea 11, 0 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
c1_Semaforo:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
xc1_Semaforo:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Semaforo: recibir adquirir(actor Cliente quien [R6+2])   linea 16, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_adquirir:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 17: if
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L2
            ; linea 18: asignacion
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
            ; linea 19: enviar permiso
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            Saltar        L3
L2:
            ; linea 21: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 4
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 12
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 3
            CargarIndR    R1, R1
            SumarInm      R1, 13
            CargarIndR    R1, R1
            Sumar         R0, R1
            CargarValor   R1, 8
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 22: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 13
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 13
            AlmacenarIndR R0, R2
L3:
xm1_adquirir:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Semaforo: recibir liberar()   linea 26, 0 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
m1_liberar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 27: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 13
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L4
            ; linea 27: asignacion
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, 2
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
            ; linea 27: return
            Saltar        xm1_liberar
L4:
            ; linea 28: enviar permiso
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 12
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            ; linea 29: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 12
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            CargarValor   R1, 8
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Copiar        R2, R6
            SumarInm      R2, 2
            CargarIndR    R2, R2
            SumarInm      R2, 12
            AlmacenarIndR R0, R2
            ; linea 30: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 13
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, 2
            CargarIndR    R2, R2
            SumarInm      R2, 13
            AlmacenarIndR R0, R2
xm1_liberar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cliente(actor Semaforo s [R6+4], actor Recurso r [R6+3], bool pedir [R6+2])   linea 55, 0 palabra(s) de locales
; direccion del estado [R6+5]
; ---------------------------------------------------------------------
c2_Cliente:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 56: semaforo = ...
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 5
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
            ; linea 57: recurso = ...
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 5
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
            ; linea 58: con_permiso = ...
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 5
            CargarIndR    R2, R2
            SumarInm      R2, 5
            AlmacenarIndR R0, R2
xc2_Cliente:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cliente: recibir empezar()   linea 61, 0 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
m2_empezar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 62: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 5
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiCero  L5
            ; linea 62: enviar adquirir
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            Saltar        L6
L5:
            ; linea 63: enviar permiso
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
L6:
xm2_empezar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cliente: recibir permiso()   linea 65, 0 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
m2_permiso:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 65: enviar entrar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            Cargar        R0, act_nodo
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 2
            Llamar        act_enviar
            SumarInm      R7, 3
xm2_permiso:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cliente: recibir trabajar(int faltan [R6+2])   linea 67, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m2_trabajar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 68: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiMenorIgual L7
            ; linea 68: enviar trabajar
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            CargarValor   R0, 2
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            Saltar        L8
L7:
            ; linea 69: enviar salir
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            Cargar        R0, act_nodo
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 2
            Llamar        act_enviar
            SumarInm      R7, 3
L8:
xm2_trabajar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cliente: recibir afuera()   linea 71, 0 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
m2_afuera:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 72: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 5
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiCero  L9
            ; linea 72: enviar liberar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
L9:
            ; linea 73: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 6
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 2
            CargarIndR    R2, R2
            SumarInm      R2, 6
            AlmacenarIndR R0, R2
            ; linea 74: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 6
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMayorIgual L10
            ; linea 74: enviar empezar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            Saltar        L11
L10:
            ; linea 75: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Cargar        R0, act_nodo
            Llamar        imprimir_entero
            Lea           R0, s3
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 6
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
L11:
xm2_afuera:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Recurso(int esperados [R6+2])   linea 34, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
c3_Recurso:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 35: total = ...
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 6
            AlmacenarIndR R0, R2
xc3_Recurso:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Recurso: recibir entrar(actor Cliente quien [R6+3], int maquina [R6+2])   linea 37, 0 palabra(s) de locales
; direccion del estado [R6+4]
; ---------------------------------------------------------------------
m3_entrar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 38: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 4
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
            ; linea 39: if
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 4
            CargarIndR    R1, R1
            SumarInm      R1, 4
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenorIgual L12
            ; linea 39: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 4
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
L12:
            ; linea 40: print
            Lea           R0, s5
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s6
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s7
            Llamar        imprimir_texto
            ; linea 41: enviar trabajar
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 25
            Push          R0
            CargarValor   R0, 2
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
xm3_entrar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Recurso: recibir salir(actor Cliente quien [R6+3], int maquina [R6+2])   linea 44, 0 palabra(s) de locales
; direccion del estado [R6+4]
; ---------------------------------------------------------------------
m3_salir:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 45: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, 4
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
            ; linea 46: print
            Lea           R0, s8
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 47: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 5
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 4
            CargarIndR    R2, R2
            SumarInm      R2, 5
            AlmacenarIndR R0, R2
            ; linea 48: enviar afuera
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 3
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            ; linea 49: if
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 5
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 4
            CargarIndR    R1, R1
            SumarInm      R1, 6
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiNoCero L13
            ; linea 50: print
            Lea           R0, s9
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 5
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s10
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
L13:
xm3_salir:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; actores: firma del programa y descriptores de las clases
act_firma:  0xAE2A1B1548916043
; palabras de estado, constructor, tabla de manejadores, cuantos
act_clases:
            14, c1_Semaforo, t1_Semaforo, 2
            7, c2_Cliente, t2_Cliente, 4
            7, c3_Recurso, t3_Recurso, 2
t1_Semaforo:
            m1_adquirir                    ; operacion 0
            m1_liberar                     ; operacion 1
t2_Cliente:
            m2_empezar                     ; operacion 0
            m2_permiso                     ; operacion 1
            m2_trabajar                    ; operacion 2
            m2_afuera                      ; operacion 3
t3_Recurso:
            m3_entrar                      ; operacion 0
            m3_salir                       ; operacion 1
; cadenas (un caracter por palabra y un 0 al final)
s1:         99, 111, 110, 32, 115, 101, 109, 97      ; "con semaforo: "
            102, 111, 114, 111, 58, 32, 0
s2:         99, 108, 105, 101, 110, 116, 101, 32      ; "cliente de la maquina "
            100, 101, 32, 108, 97, 32, 109, 97
            113, 117, 105, 110, 97, 32, 0
s3:         58, 32, 0      ; ": "
s4:         32, 114, 111, 110, 100, 97, 115, 10      ; " rondas\n"
            0
s5:         101, 110, 116, 114, 97, 32, 101, 108      ; "entra el cliente de la maquina "
            32, 99, 108, 105, 101, 110, 116, 101
            32, 100, 101, 32, 108, 97, 32, 109
            97, 113, 117, 105, 110, 97, 32, 0
s6:         32, 40, 97, 100, 101, 110, 116, 114      ; " (adentro: "
            111, 58, 32, 0
s7:         41, 10, 0      ; ")\n"
s8:         115, 97, 108, 101, 32, 32, 101, 108      ; "sale  el cliente de la maquina "
            32, 99, 108, 105, 101, 110, 116, 101
            32, 100, 101, 32, 108, 97, 32, 109
            97, 113, 117, 105, 110, 97, 32, 0
s9:         117, 115, 111, 115, 58, 32, 0      ; "usos: "
s10:        44, 32, 109, 97, 120, 105, 109, 111      ; ", maximo adentro a la vez: "
            32, 97, 100, 101, 110, 116, 114, 111
            32, 97, 32, 108, 97, 32, 118, 101
            122, 58, 32, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"
; libreria de actores: buzon, despachador, red y migracion
#include "actores.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
