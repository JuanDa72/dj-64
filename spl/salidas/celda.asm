; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/celda.pp.djl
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
; int main()   linea 59, 5 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 5
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 60: celda = ...
            CargarValor   R0, 0
            Push          R0
            Cargar        R2, act_nodo
            CargarValor   R0, 1
            CargarValor   R1, 1
            Llamar        act_crear
            SumarInm      R7, 1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 60: total = ...
            CargarValor   R0, 0
            Push          R0
            Cargar        R2, act_nodo
            CargarValor   R0, 1
            CargarValor   R1, 1
            Llamar        act_crear
            SumarInm      R7, 1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 61: cliente = ...
            CargarValor   R0, 2
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R2, R7
            SumarInm      R2, 1
            CargarIndR    R2, R2
            CargarValor   R0, 2
            CargarValor   R1, 1
            Llamar        act_crear
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -3
            AlmacenarIndR R0, R2
            ; linea 62: a = ...
            CargarValor   R0, 1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R2, R7
            SumarInm      R2, 1
            CargarIndR    R2, R2
            CargarValor   R0, 3
            CargarValor   R1, 1
            Llamar        act_crear
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -4
            AlmacenarIndR R0, R2
            ; linea 62: b = ...
            CargarValor   R0, 2
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R2, R7
            SumarInm      R2, 1
            CargarIndR    R2, R2
            CargarValor   R0, 3
            CargarValor   R1, 1
            Llamar        act_crear
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -5
            AlmacenarIndR R0, R2
            ; linea 63: enviar empezar
            Copiar        R0, R6
            SumarInm      R0, -3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 10
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 64: enviar sumar
            Copiar        R0, R6
            SumarInm      R0, -5
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 12
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 65: enviar sumar
            Copiar        R0, R6
            SumarInm      R0, -4
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 12
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 66: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Celda(int inicial [R6+2])   linea 9, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
c1_Celda:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 10: valor = ...
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
xc1_Celda:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Celda: recibir fijar(int v [R6+2])   linea 14, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_fijar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 14: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
xm1_fijar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Celda: recibir consultar(actor Cliente quien [R6+2])   linea 16, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_consultar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 17: enviar respuesta
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
xm1_consultar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Celda: recibir sumar(int v [R6+3], int maquina [R6+2])   linea 20, 1 palabra(s) de locales
; direccion del estado [R6+4]
; ---------------------------------------------------------------------
m1_sumar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 22: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 3
            CargarIndR    R1, R1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 4
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
            ; linea 23: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 5
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 24: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 4
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
            ; linea 25: if
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 2
            CargarValor   R1, 12
            Mult          R0, R1
            Copiar        R1, R0
            Pop           R0
            Comparar      R0, R1
            SaltarSiNoCero L2
            ; linea 26: print
            Lea           R0, s1
            Llamar        imprimir_texto
            ; linea 27: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L5
L3:
            ; linea 27: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 5
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
L4:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L5:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 4
            CargarIndR    R1, R1
            SumarInm      R1, 4
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenor L3
L6:
            ; linea 28: print
            Lea           R0, s3
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
L2:
xm1_sumar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cliente(actor Celda c [R6+2])   linea 33, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
c2_Cliente:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 34: celda = ...
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
xc2_Cliente:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cliente: recibir empezar(int v [R6+2])   linea 37, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m2_empezar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 38: print
            Lea           R0, s4
            Llamar        imprimir_texto
            Cargar        R0, act_nodo
            Llamar        imprimir_entero
            Lea           R0, s5
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 39: enviar fijar
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 40: enviar consultar
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
xm2_empezar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cliente: recibir respuesta(int v [R6+2])   linea 43, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m2_respuesta:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 44: print
            Lea           R0, s6
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 45: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
            ; linea 46: if
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiMayorIgual L7
            ; linea 46: enviar empezar
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 2
            Mult          R0, R1
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
L7:
xm2_respuesta:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Sumador(actor Celda c [R6+2])   linea 50, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
c3_Sumador:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 51: celda = ...
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
xc3_Sumador:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Sumador: recibir sumar(int faltan [R6+2])   linea 52, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m3_sumar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 53: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L8
            ; linea 53: return
            Saltar        xm3_sumar
L8:
            ; linea 54: enviar sumar
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Cargar        R0, act_nodo
            Push          R0
            Cargar        R0, act_nodo
            Push          R0
            CargarValor   R0, 2
            CargarValor   R1, 2
            Llamar        act_enviar
            SumarInm      R7, 3
            ; linea 55: enviar sumar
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
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
xm3_sumar:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; actores: firma del programa y descriptores de las clases
act_firma:  0x9793A7E2FCEF386E
; palabras de estado, constructor, tabla de manejadores, cuantos
act_clases:
            29, c1_Celda, t1_Celda, 3
            5, c2_Cliente, t2_Cliente, 2
            4, c3_Sumador, t3_Sumador, 1
t1_Celda:
            m1_fijar                       ; operacion 0
            m1_consultar                   ; operacion 1
            m1_sumar                       ; operacion 2
t2_Cliente:
            m2_empezar                     ; operacion 0
            m2_respuesta                   ; operacion 1
t3_Sumador:
            m3_sumar                       ; operacion 0
; cadenas (un caracter por palabra y un 0 al final)
s1:         111, 114, 100, 101, 110, 32, 100, 101      ; "orden de llegada:"
            32, 108, 108, 101, 103, 97, 100, 97
            58, 0
s2:         32, 0      ; " "
s3:         10, 116, 111, 116, 97, 108, 58, 32      ; "\ntotal: "
            0
s4:         99, 108, 105, 101, 110, 116, 101, 32      ; "cliente en la maquina "
            101, 110, 32, 108, 97, 32, 109, 97
            113, 117, 105, 110, 97, 32, 0
s5:         58, 32, 102, 105, 106, 97, 114, 32      ; ": fijar "
            0
s6:         108, 97, 32, 99, 101, 108, 100, 97      ; "la celda vale "
            32, 118, 97, 108, 101, 32, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"
; libreria de actores: buzon, despachador, red y migracion
#include "actores.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
