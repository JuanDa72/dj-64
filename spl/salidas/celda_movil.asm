; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/celda_movil.pp.djl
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
; int main()   linea 69, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 70: celda = ...
            Cargar        R2, act_nodo
            CargarValor   R0, 1
            CargarValor   R1, 0
            Llamar        act_crear
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 71: guion = ...
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Cargar        R2, act_nodo
            CargarValor   R0, 2
            CargarValor   R1, 1
            Llamar        act_crear
            SumarInm      R7, 1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 72: print
            Lea           R0, s1
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 73: enviar seguir
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            ; linea 74: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Celda()   linea 10, 0 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
c1_Celda:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
xc1_Celda:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Celda: recibir fijar(int v [R6+2])   linea 15, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_fijar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 16: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 3
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 8
            CargarIndR    R0, R0
            CargarValor   R1, 5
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
            ; linea 17: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 8
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 8
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Pop           R2
            AlmacenarIndR R0, R2
            ; linea 18: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 8
            SumarInm      R0, 1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 8
            SumarInm      R0, 1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        fpu_desde_entero
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_sumar
            Pop           R2
            AlmacenarIndR R0, R2
xm1_fijar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Celda: recibir consultar(actor Guion quien [R6+2])   linea 20, 1 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_consultar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 21: ultimo = ...
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 22: if
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 8
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiMenorIgual L2
            ; linea 22: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 3
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 8
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            CargarValor   R1, 5
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L2:
            ; linea 23: enviar respuesta
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 8
            SumarInm      R0, 1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 8
            CargarIndR    R0, R0
            Llamar        fpu_desde_entero
            Copiar        R1, R0
            Pop           R0
            Llamar        fpu_div
            Push          R0
            Cargar        R0, act_nodo
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 3
            Llamar        act_enviar
            SumarInm      R7, 4
xm1_consultar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Celda: recibir mover(int maquina [R6+2])   linea 25, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_mover:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 26: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Cargar        R0, act_nodo
            Llamar        imprimir_entero
            Lea           R0, s3
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 8
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
            ; linea 27: migrar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 3
            CargarIndR    R1, R1
            Llamar        act_migrar
            ; linea 28: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 10
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 10
            AlmacenarIndR R0, R2
xm1_mover:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Celda: recibir mostrar()   linea 30, 1 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
m1_mostrar:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 1
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 32: print
            Lea           R0, s5
            Llamar        imprimir_texto
            Cargar        R0, act_nodo
            Llamar        imprimir_entero
            Lea           R0, s6
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s7
            Llamar        imprimir_texto
            ; linea 33: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L5
L3:
            ; linea 33: print
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s8
            Llamar        imprimir_texto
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
            CmpInm        R0, 5
            SaltarSiMenor L3
L6:
            ; linea 34: print
            Lea           R0, s9
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 10
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
xm1_mostrar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Guion(actor Celda c [R6+2])   linea 38, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
c2_Guion:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 39: celda = ...
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
xc2_Guion:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Guion: recibir respuesta(int ultimo [R6+4], float promedio [R6+3], int maquina [R6+2])   linea 42, 0 palabra(s) de locales
; direccion del estado [R6+5]
; ---------------------------------------------------------------------
m2_respuesta:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 43: print
            Lea           R0, s10
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 5
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s11
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s12
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarValor   R1, 6
            Llamar        fpu_imprimir
            Lea           R0, s13
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            CargarValor   R0, 10
            Llamar        djl_imprimir_caracter
            ; linea 45: enviar seguir
            Copiar        R0, R6
            SumarInm      R0, 5
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
xm2_respuesta:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Guion: recibir seguir()   linea 47, 0 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
m2_seguir:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 48: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 2
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
            ; linea 49: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CmpInm        R0, 1
            SaltarSiNoCero L7
            ; linea 50: enviar fijar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 10
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 51: enviar fijar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 25
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            Saltar        L8
L7:
            ; linea 52: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CmpInm        R0, 2
            SaltarSiNoCero L9
            ; linea 53: enviar mover
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 2
            Push          R0
            CargarValor   R0, 2
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 54: enviar fijar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 40
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            Saltar        L10
L9:
            ; linea 55: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CmpInm        R0, 3
            SaltarSiNoCero L11
            ; linea 56: enviar fijar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 57
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 57: enviar mostrar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 3
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            Saltar        L12
L11:
            ; linea 58: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CmpInm        R0, 4
            SaltarSiNoCero L13
            ; linea 59: enviar mover
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            Push          R0
            CargarValor   R0, 2
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 60: enviar fijar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 63
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            Saltar        L14
L13:
            ; linea 62: enviar mostrar
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 3
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            ; linea 63: return
            Saltar        xm2_seguir
L14:
L12:
L10:
L8:
            ; linea 65: enviar consultar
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
            CargarValor   R0, 1
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
xm2_seguir:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; actores: firma del programa y descriptores de las clases
act_firma:  0x142EDF9FBB7B098A
; palabras de estado, constructor, tabla de manejadores, cuantos
act_clases:
            11, c1_Celda, t1_Celda, 4
            5, c2_Guion, t2_Guion, 2
t1_Celda:
            m1_fijar                       ; operacion 0
            m1_consultar                   ; operacion 1
            m1_mover                       ; operacion 2
            m1_mostrar                     ; operacion 3
t2_Guion:
            m2_respuesta                   ; operacion 0
            m2_seguir                      ; operacion 1
; cadenas (un caracter por palabra y un 0 al final)
s1:         99, 101, 108, 100, 97, 32, 99, 114      ; "celda creada: "
            101, 97, 100, 97, 58, 32, 0
s2:         108, 97, 32, 99, 101, 108, 100, 97      ; "la celda sale de la maquina "
            32, 115, 97, 108, 101, 32, 100, 101
            32, 108, 97, 32, 109, 97, 113, 117
            105, 110, 97, 32, 0
s3:         32, 99, 111, 110, 32, 0      ; " con "
s4:         32, 118, 97, 108, 111, 114, 101, 115      ; " valores\n"
            10, 0
s5:         109, 97, 113, 117, 105, 110, 97, 32      ; "maquina "
            0
s6:         44, 32, 99, 101, 108, 100, 97, 32      ; ", celda "
            0
s7:         58, 32, 0      ; ": "
s8:         32, 0      ; " "
s9:         124, 32, 109, 117, 100, 97, 110, 122      ; "| mudanzas "
            97, 115, 32, 0
s10:        112, 97, 115, 111, 32, 0      ; "paso "
s11:        58, 32, 117, 108, 116, 105, 109, 111      ; ": ultimo "
            32, 0
s12:        44, 32, 112, 114, 111, 109, 101, 100      ; ", promedio "
            105, 111, 32, 0
s13:        44, 32, 108, 97, 32, 99, 101, 108      ; ", la celda esta en la maquina "
            100, 97, 32, 101, 115, 116, 97, 32
            101, 110, 32, 108, 97, 32, 109, 97
            113, 117, 105, 110, 97, 32, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"
; libreria de actores: buzon, despachador, red y migracion
#include "actores.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
