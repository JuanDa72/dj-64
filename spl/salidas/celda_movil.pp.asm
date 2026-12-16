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
; libreria de actores: buzon, despachador, red y migracion
; =====================================================================
;  actores.asm - Libreria de tiempo de ejecucion de los actores de DJL
;  Proyecto: modelo de actores distribuido y movil sobre el DJ-64
;
;  El compilador la incluye al final de todo programa que define actores.
;  La MISMA imagen se carga en las dos maquinas: las dos tienen el codigo
;  de todos los actores y por la red solo viajan datos. main() corre en la
;  maquina 1; la 2 arranca directamente en el despachador.
;
;  Despachador (cooperativo): repite { atender un paquete de la red;
;  sacar un mensaje del buzon y ejecutar su manejador hasta el final }.
;  Un manejador nunca se interrumpe: por eso el estado no necesita candados.
;
;  Identificador de un actor = maquina donde se creo * 1000000 + numero.
;  Lo asigna quien lo crea, asi que es unico sin preguntarle a la otra.
;
;  Memoria (por encima del programa y de la pila; nada de esto va en el .obj):
;     ACT_TABLA    256 entradas de 4 palabras: id, clase, maquina, estado
;                  La entrada de un actor que se fue guarda en que maquina
;                  esta: sus mensajes se reenvian.
;     ACT_COLA     buzon de la maquina: cola circular de 1024 mensajes de
;                  16 palabras:  id, operacion, n, n argumentos
;     ACT_ESTADOS  4096 palabras por entrada. Las 3 primeras son el
;                  encabezado: id, clase, maquina a la que pidio migrar
;
;  Datos que genera el compilador en .datos:
;     act_firma    numero que identifica el programa
;     act_clases   por clase: palabras de estado, constructor, tabla de
;                  manejadores, cantidad de manejadores
;
;  Paquetes de la red:  tipo, n, n palabras
;     1 MENSAJE  id, operacion, n, argumentos
;     2 CREAR    id, clase, argumentos del constructor
;     3 MIGRAR   id, clase, 0, variables de estado
;     4 FICHA    saldo, color             (deteccion de la terminacion)
;     5 FIN      0 normal, 1 por un error
;     6 HOLA     firma del programa       (el primero que envia cada una)
;
;  Terminacion: el programa acaba cuando ningun actor tiene trabajo y no
;  hay mensajes en camino. Con dos maquinas lo decide el algoritmo de
;  Safra (EWD 998): cada una lleva el saldo de paquetes 1-3 enviados menos
;  recibidos, y una ficha recorre las maquinas desocupadas sumandolos.
;
;  Convencion: R6 se conserva (lo usa el codigo generado como marco); R0 a
;  R5 se pueden perder.
; =====================================================================

.codigo
.equ ACT_RED_ENVIAR,   0xFFFF0030
.equ ACT_RED_RECIBIR,  0xFFFF0031
.equ ACT_RED_ESTADO,   0xFFFF0032
.equ ACT_RED_NODO,     0xFFFF0033
.equ ACT_RED_ESPERA,   0xFFFF0034
.equ ACT_PANTALLA,     0xFFFF0010

.equ ACT_TABLA,        0x00100000
.equ ACT_COLA,         0x00110000
.equ ACT_MENSAJE,      0x00120000       ; mensaje que se esta armando o recibiendo
.equ ACT_ESTADOS,      0x00200000
.equ ACT_MAX_ACTORES,  256
.equ ACT_MAX_COLA,     1024
.equ ACT_PAL_MENSAJE,  16
.equ ACT_PAL_ESTADO,   4096
.equ ACT_POR_MAQUINA,  1000000

; ---------------------------------------------------------------------
; act_inicio: deja la libreria en su estado inicial. No supone nada de la
; RAM: con RESET en la interfaz grafica la memoria conserva lo anterior.
; ---------------------------------------------------------------------
act_inicio:
            CargarValor R0, 0
            Almacenar R0, act_n
            Almacenar R0, act_creados
            Almacenar R0, act_cabeza
            Almacenar R0, act_pendientes
            Almacenar R0, act_saldo
            Almacenar R0, act_color
            Almacenar R0, act_ficha
            Almacenar R0, act_ficha_saldo
            CargarValor R1, 1
            Almacenar R1, act_ficha_color
            Cargar  R0, ACT_RED_NODO
            Almacenar R0, act_red           ; 0: una sola maquina
            CmpInm  R0, 0
            SaltarSiNoCero act_in_red
            Almacenar R1, act_nodo          ; sin red, esta es la maquina 1
            Ret
act_in_red: Almacenar R0, act_nodo
            CmpInm  R0, 1
            SaltarSiNoCero act_in_hola
            Almacenar R1, act_ficha         ; la ficha empieza en la maquina 1
act_in_hola:
            CargarValor R0, 6               ; HOLA
            Lea     R4, act_firma
            CargarValor R5, 1
            Llamar  act_transmitir
act_in_espera:                              ; nadie empieza hasta que esten las dos
            Cargar  R0, ACT_RED_ESPERA      ; y se sepa que tienen el mismo programa
            CmpInm  R0, 3
            SaltarSiMenor act_in_espera
            Saltar  act_atender_red

; ---------------------------------------------------------------------
; act_transmitir: envia el paquete de tipo R0 con las R5 palabras que
; empiezan en R4
; ---------------------------------------------------------------------
act_transmitir:
            Almacenar R0, ACT_RED_ENVIAR
            Almacenar R5, ACT_RED_ENVIAR
            CmpInm  R0, 3                   ; los tipos 1-3 llevan trabajo: cuentan
            SaltarSiMayor act_tr_bucle
            Cargar  R1, act_saldo
            SumarInm R1, 1
            Almacenar R1, act_saldo
act_tr_bucle:
            CmpInm  R5, 0
            SaltarSiMenorIgual act_tr_fin
            CargarIndR R1, R4
            Almacenar R1, ACT_RED_ENVIAR
            SumarInm R4, 1
            RestarInm R5, 1
            Saltar  act_tr_bucle
act_tr_fin: Ret

; ---------------------------------------------------------------------
; act_error: muestra el texto R0, avisa a la otra maquina y se detiene
; ---------------------------------------------------------------------
act_error:
            Push    R0
            Lea     R0, act_txt_error
            Llamar  imprimir_texto
            Pop     R0
            Llamar  imprimir_texto
            CargarValor R0, 10
            Almacenar R0, ACT_PANTALLA
            Cargar  R0, act_red
            CmpInm  R0, 0
            SaltarSiCero act_er_parar
            CargarValor R0, 5               ; FIN, 1
            Lea     R4, act_uno
            CargarValor R5, 1
            Llamar  act_transmitir
act_er_parar:
            Parar

; act_sin_pila: como djl_sin_pila, pero ademas le avisa a la otra maquina
act_sin_pila:
            CargarValor R7, 0xF000
            Lea     R0, act_txt_pila
            Saltar  act_error

; act_validar: R2 debe ser esta maquina o la otra, si hay red. Conserva R2
act_validar:
            Cargar  R0, act_nodo
            Comparar R2, R0
            SaltarSiCero act_va_bien
            Cargar  R0, act_red
            CmpInm  R0, 0
            SaltarSiCero act_va_mal
            CmpInm  R2, 1
            SaltarSiMenor act_va_mal
            CmpInm  R2, 2
            SaltarSiMayor act_va_mal
act_va_bien:
            Ret
act_va_mal: Lea     R0, act_txt_maquina
            Saltar  act_error

; ---------------------------------------------------------------------
; Tabla de actores
; ---------------------------------------------------------------------
; act_buscar: R0 = id -> R1 = direccion de su entrada o 0. Usa R2 y R3
act_buscar:
            Cargar  R2, act_n
            CargarValor R1, ACT_TABLA
act_bu_bucle:
            CmpInm  R2, 0
            SaltarSiCero act_bu_no
            CargarIndR R3, R1
            Comparar R3, R0
            SaltarSiCero act_bu_fin
            SumarInm R1, 4
            RestarInm R2, 1
            Saltar  act_bu_bucle
act_bu_no:  CargarValor R1, 0
act_bu_fin: Ret

; act_registrar: el actor R0 de clase R4 esta en la maquina R5. Usa su
; entrada si ya la tenia (un actor que regresa). R1 = entrada
act_registrar:
            Llamar  act_buscar
            CmpInm  R1, 0
            SaltarSiNoCero act_rg_maquina
            Cargar  R2, act_n
            CmpInm  R2, ACT_MAX_ACTORES
            SaltarSiMayorIgual act_rg_lleno
            Copiar  R3, R2
            SumarInm R3, 1
            Almacenar R3, act_n
            CargarValor R1, 4               ; R1 = ACT_TABLA + 4 * indice
            Mult    R1, R2
            SumarInm R1, ACT_TABLA
            CargarValor R3, ACT_PAL_ESTADO  ; R3 = ACT_ESTADOS + 4096 * indice
            Mult    R3, R2
            SumarInm R3, ACT_ESTADOS
            AlmacenarIndR R0, R1
            Copiar  R2, R1
            SumarInm R2, 1
            AlmacenarIndR R4, R2
            SumarInm R2, 2
            AlmacenarIndR R3, R2
act_rg_maquina:
            Copiar  R2, R1
            SumarInm R2, 2
            AlmacenarIndR R5, R2
            Ret
act_rg_lleno:
            Lea     R0, act_txt_actores
            Saltar  act_error

; act_clase: R0 = clase (1, 2, ...) -> R2 = direccion de su descriptor
act_clase:
            CargarValor R2, 4
            RestarInm R0, 1
            Mult    R0, R2
            Lea     R2, act_clases
            Sumar   R2, R0
            Ret

; ---------------------------------------------------------------------
; act_invocar: llama al constructor o manejador cuya direccion esta en R2,
; para el actor de la entrada R1, con R4 argumentos. El primero esta en la
; direccion R3 y los demas cada R5 palabras (1: buzon, -1: pila).
; El codigo generado espera en la pila:  estado, argumentos, retorno
; ---------------------------------------------------------------------
act_invocar:
            Push    R6
            Copiar  R6, R7
            SumarInm R1, 3
            CargarIndR R1, R1
            Push    R1                      ; direccion del estado
act_iv_bucle:
            CmpInm  R4, 0
            SaltarSiCero act_iv_llamar
            CargarIndR R0, R3
            Push    R0
            Sumar   R3, R5
            RestarInm R4, 1
            Saltar  act_iv_bucle
act_iv_llamar:
            Llamar  act_saltar
            Copiar  R7, R6                  ; quita los argumentos
            Pop     R6
            Ret
act_saltar: Push    R2                      ; el DJ-64 no tiene llamada indirecta:
            Ret                             ; se apila el destino y Ret salta a el

; ---------------------------------------------------------------------
; act_construir: pone en cero el estado del actor de la entrada R1, llena
; su encabezado y ejecuta el constructor (R3, R4 y R5 como en act_invocar)
; ---------------------------------------------------------------------
act_construir:
            Push    R1
            Push    R3
            Push    R4
            Push    R5
            Copiar  R5, R1
            CargarIndR R3, R5               ; R3 = id
            SumarInm R5, 1
            CargarIndR R4, R5               ; R4 = clase
            SumarInm R5, 2
            CargarIndR R5, R5               ; R5 = estado
            Copiar  R0, R4
            Llamar  act_clase               ; R2 = descriptor
            AlmacenarIndR R3, R5
            Copiar  R1, R5
            SumarInm R1, 1
            AlmacenarIndR R4, R1
            CargarIndR R3, R2
            RestarInm R3, 2                 ; quedan tamano - 2 palabras, en cero
            CargarValor R0, 0
act_co_cero:
            SumarInm R1, 1
            AlmacenarIndR R0, R1
            RestarInm R3, 1
            SaltarSiNoCero act_co_cero
            SumarInm R2, 1
            CargarIndR R2, R2               ; R2 = constructor
            Pop     R5
            Pop     R4
            Pop     R3
            Pop     R1
            Saltar  act_invocar

; ---------------------------------------------------------------------
; act_crear: crea un actor de clase R0 en la maquina R2 y deja su id en R0.
; Los R1 argumentos del constructor estan en la pila (los quita quien llama).
; Marco: R6+1 retorno, R6+2 ultimo argumento ... R6+1+n el primero
; ---------------------------------------------------------------------
act_crear:
            Push    R6
            Copiar  R6, R7
            Push    R0                      ; R6-1 = clase
            Push    R1                      ; R6-2 = n
            Llamar  act_validar
            Copiar  R5, R2                  ; R5 = maquina
            Cargar  R0, act_creados
            SumarInm R0, 1
            Almacenar R0, act_creados
            Cargar  R1, act_nodo
            CargarValor R3, ACT_POR_MAQUINA
            Mult    R1, R3
            Sumar   R0, R1
            Push    R0                      ; R6-3 = id
            Copiar  R4, R6
            RestarInm R4, 1
            CargarIndR R4, R4
            Llamar  act_registrar           ; R1 = entrada
            Copiar  R4, R6
            RestarInm R4, 2
            CargarIndR R4, R4               ; R4 = n
            Copiar  R3, R6
            SumarInm R3, 1
            Sumar   R3, R4                  ; R3 = direccion del primer argumento
            Cargar  R0, act_nodo
            Comparar R5, R0
            CargarValor R5, -1
            SaltarSiNoCero act_cr_remoto
            Llamar  act_construir
            Saltar  act_cr_fin
act_cr_remoto:                              ; paquete CREAR: id, clase, argumentos
            CargarValor R1, ACT_MENSAJE
            Copiar  R2, R6
            RestarInm R2, 3
            CargarIndR R0, R2
            AlmacenarIndR R0, R1
            SumarInm R1, 1
            SumarInm R2, 2
            CargarIndR R0, R2
            AlmacenarIndR R0, R1
            Copiar  R5, R4
            SumarInm R5, 2                  ; R5 = palabras del paquete
            Llamar  act_copiar_pila
            CargarValor R0, 2
            CargarValor R4, ACT_MENSAJE
            Llamar  act_transmitir
act_cr_fin: Copiar  R0, R6
            RestarInm R0, 3
            CargarIndR R0, R0
            Copiar  R7, R6
            Pop     R6
            Ret

; act_copiar_pila: copia R4 argumentos de la pila (el primero en R3, los
; demas hacia abajo) a las direcciones que siguen a R1
act_copiar_pila:
            CmpInm  R4, 0
            SaltarSiCero act_cp_fin
            CargarIndR R0, R3
            SumarInm R1, 1
            AlmacenarIndR R0, R1
            RestarInm R3, 1
            RestarInm R4, 1
            Saltar  act_copiar_pila
act_cp_fin: Ret

; ---------------------------------------------------------------------
; act_enviar: operacion R0 con R1 argumentos. En la pila: id del destino y
; los argumentos. No espera a que se procese: vuelve apenas queda en el
; buzon o en la red.
; ---------------------------------------------------------------------
act_enviar:
            Copiar  R3, R7                  ; R7+0 retorno, R7+1 ultimo argumento ...
            Sumar   R3, R1
            SumarInm R3, 1                  ; R3 = direccion del id del destino
            Copiar  R4, R1
            CargarValor R1, ACT_MENSAJE
            CargarIndR R2, R3
            AlmacenarIndR R2, R1
            RestarInm R3, 1
            SumarInm R1, 1
            AlmacenarIndR R0, R1
            SumarInm R1, 1
            AlmacenarIndR R4, R1
            Llamar  act_copiar_pila
            CargarValor R4, ACT_MENSAJE
            Saltar  act_entregar

; ---------------------------------------------------------------------
; act_entregar: lleva el mensaje que empieza en R4 a donde esta su actor: al
; buzon de esta maquina o, por la red, a la otra
; ---------------------------------------------------------------------
act_entregar:
            CargarIndR R0, R4
            Llamar  act_buscar
            CmpInm  R1, 0
            SaltarSiCero act_en_ajeno
            SumarInm R1, 2
            CargarIndR R2, R1               ; R2 = maquina donde esta
            Saltar  act_en_maquina
act_en_ajeno:                               ; no lo conozco: va a donde se creo
            Copiar  R2, R0
            CargarValor R1, ACT_POR_MAQUINA
            Div     R2, R1
            Cargar  R1, act_nodo
            Comparar R2, R1
            SaltarSiCero act_en_nadie       ; seria de esta maquina y no existe
            CmpInm  R2, 1
            SaltarSiMenor act_en_nadie
            CmpInm  R2, 2
            SaltarSiMayor act_en_nadie
            Cargar  R1, act_red
            CmpInm  R1, 0
            SaltarSiCero act_en_nadie
act_en_maquina:
            Cargar  R1, act_nodo
            Comparar R2, R1
            SaltarSiCero act_encolar
            Copiar  R5, R4
            SumarInm R5, 2
            CargarIndR R5, R5
            SumarInm R5, 3                  ; id, operacion, n y los argumentos
            CargarValor R0, 1               ; MENSAJE
            Saltar  act_transmitir
act_en_nadie:
            Lea     R0, act_txt_nadie
            Saltar  act_error

; act_encolar: copia el mensaje que empieza en R4 al final del buzon
act_encolar:
            Cargar  R1, act_pendientes
            CmpInm  R1, ACT_MAX_COLA
            SaltarSiMayorIgual act_ec_lleno
            Cargar  R2, act_cabeza
            Sumar   R2, R1
            AndInm  R2, 1023                ; modulo ACT_MAX_COLA
            SumarInm R1, 1
            Almacenar R1, act_pendientes
            CargarValor R1, ACT_PAL_MENSAJE
            Mult    R2, R1
            SumarInm R2, ACT_COLA           ; R2 = lugar en la cola
            Copiar  R1, R4
            SumarInm R1, 2
            CargarIndR R1, R1
            SumarInm R1, 3                  ; R1 = palabras del mensaje
act_ec_bucle:
            CargarIndR R0, R4
            AlmacenarIndR R0, R2
            SumarInm R4, 1
            SumarInm R2, 1
            RestarInm R1, 1
            SaltarSiNoCero act_ec_bucle
            Ret
act_ec_lleno:
            Lea     R0, act_txt_buzon
            Saltar  act_error

; act_desencolar: saca el primer mensaje. R4 = su direccion en la cola (no
; se sobrescribe hasta que se encolen otros)
act_desencolar:
            Cargar  R0, act_cabeza
            CargarValor R4, ACT_PAL_MENSAJE
            Mult    R4, R0
            SumarInm R4, ACT_COLA
            SumarInm R0, 1
            AndInm  R0, 1023
            Almacenar R0, act_cabeza
            Cargar  R0, act_pendientes
            RestarInm R0, 1
            Almacenar R0, act_pendientes
            Ret

; ---------------------------------------------------------------------
; act_migrar: el actor cuyo estado esta en R1 pide pasar a la maquina R0.
; Solo se anota: el traslado se hace cuando el manejador termina.
; ---------------------------------------------------------------------
act_migrar:
            Copiar  R2, R0
            Llamar  act_validar
            Cargar  R0, act_nodo
            Comparar R2, R0
            SaltarSiNoCero act_mi_anotar
            CargarValor R2, 0               ; ya esta ahi
act_mi_anotar:
            SumarInm R1, 2
            AlmacenarIndR R2, R1
            Ret

; act_mudar: lleva el actor de la entrada R1 a la maquina R2: primero su
; estado y despues, en orden, los mensajes que lo esperaban en el buzon.
; Desde aqui su entrada apunta a la otra maquina.
act_mudar:
            Copiar  R3, R1
            SumarInm R3, 2
            AlmacenarIndR R2, R3            ; entrada.maquina = destino
            SumarInm R3, 1
            CargarIndR R4, R3               ; R4 = estado
            Copiar  R3, R4
            SumarInm R3, 2
            CargarValor R0, 0
            AlmacenarIndR R0, R3            ; ya no hay migracion pedida
            RestarInm R3, 1
            CargarIndR R0, R3
            Llamar  act_clase
            CargarIndR R5, R2               ; R5 = palabras de estado
            CargarValor R0, 3               ; MIGRAR
            Llamar  act_transmitir
            Cargar  R5, act_pendientes      ; una vuelta a la cola: lo del actor
act_mu_bucle:                               ; sale por la red y lo demas se vuelve
            CmpInm  R5, 0                   ; a encolar en el mismo orden
            SaltarSiCero act_mu_fin
            Push    R5
            Llamar  act_desencolar
            Llamar  act_entregar
            Pop     R5
            RestarInm R5, 1
            Saltar  act_mu_bucle
act_mu_fin: Ret

; ---------------------------------------------------------------------
; act_despachador: el ciclo principal de cada maquina
; ---------------------------------------------------------------------
act_despachador:
            Llamar  act_atender_red
            Cargar  R0, act_pendientes
            CmpInm  R0, 0
            SaltarSiCero act_ocioso
            Llamar  act_desencolar          ; R4 = mensaje
            CargarIndR R0, R4
            Llamar  act_buscar              ; R1 = entrada (el buzon solo tiene
            Push    R1                      ;      mensajes de actores de aqui)
            Copiar  R0, R1
            SumarInm R0, 1
            CargarIndR R0, R0
            Llamar  act_clase
            SumarInm R2, 2
            CargarIndR R2, R2               ; R2 = tabla de manejadores
            SumarInm R4, 1
            CargarIndR R0, R4
            Sumar   R2, R0
            CargarIndR R2, R2               ; R2 = manejador de la operacion
            SumarInm R4, 1
            Copiar  R3, R4
            SumarInm R3, 1                  ; R3 = primer argumento
            CargarIndR R4, R4               ; R4 = n
            CargarValor R5, 1
            Llamar  act_invocar
            Pop     R1
            Copiar  R2, R1                  ; pidio migrar?
            SumarInm R2, 3
            CargarIndR R2, R2
            SumarInm R2, 2
            CargarIndR R2, R2
            CmpInm  R2, 0
            SaltarSiCero act_despachador
            Llamar  act_mudar
            Saltar  act_despachador

; ---------------------------------------------------------------------
; act_ocioso: no hay mensajes. Sin red, el programa termino. Con red, se
; descansa un momento y, si sigue sin llegar nada, se mueve la ficha de
; Safra. El descanso va primero para que la ficha no viaje con cada mensaje.
; ---------------------------------------------------------------------
act_ocioso:
            Cargar  R0, act_red
            CmpInm  R0, 0
            SaltarSiCero act_parar
            Cargar  R0, ACT_RED_ESPERA      ; llego algo: todavia hay que hacer
            CmpInm  R0, 0
            SaltarSiNoCero act_despachador
            Cargar  R0, act_ficha
            CmpInm  R0, 0
            SaltarSiCero act_despachador    ; la ficha la tiene la otra
            Cargar  R1, act_ficha_saldo     ; R1 = saldo de las dos
            Cargar  R0, act_saldo
            Sumar   R1, R0
            Cargar  R2, act_ficha_color     ; R2 = 0 si nadie recibio trabajo
            Cargar  R0, act_color
            Or      R2, R0
            Cargar  R0, act_nodo
            CmpInm  R0, 1
            SaltarSiNoCero act_oc_pasar
            Copiar  R0, R1
            Or      R0, R2                  ; maquina 1: saldo 0 y todo blanco = fin
            CmpInm  R0, 0
            SaltarSiCero act_oc_fin
            CargarValor R1, 0               ; si no, la ronda empieza de nuevo
            CargarValor R2, 0
act_oc_pasar:
            Almacenar R1, act_ficha_saldo
            Almacenar R2, act_ficha_color
            CargarValor R0, 0
            Almacenar R0, act_ficha
            Almacenar R0, act_color
            CargarValor R0, 4               ; FICHA
            Lea     R4, act_ficha_saldo
            CargarValor R5, 2
            Llamar  act_transmitir
            Saltar  act_despachador
act_oc_fin: CargarValor R0, 5               ; FIN, 0
            Lea     R4, act_cero
            CargarValor R5, 1
            Llamar  act_transmitir
act_parar:  Parar

; ---------------------------------------------------------------------
; act_atender_red: procesa un paquete, si ha llegado alguno. No se lee mas
; si el buzon esta lleno: lo demas espera en la cola del adaptador.
; ---------------------------------------------------------------------
act_atender_red:
            Cargar  R0, act_red
            CmpInm  R0, 0
            SaltarSiCero act_ar_nada
            Cargar  R0, ACT_RED_ESTADO
            CmpInm  R0, 2
            SaltarSiMenor act_ar_nada
            Cargar  R0, act_pendientes
            CmpInm  R0, ACT_MAX_COLA
            SaltarSiMayorIgual act_ar_nada
            Cargar  R4, ACT_RED_RECIBIR     ; R4 = tipo
            Cargar  R5, ACT_RED_RECIBIR     ; R5 = palabras
act_ar_completo:
            Cargar  R0, ACT_RED_ESPERA      ; espera a que llegue entero
            Comparar R0, R5
            SaltarSiMenor act_ar_completo
            CmpInm  R4, 3
            SaltarSiMayor act_ar_control
            Cargar  R0, act_saldo           ; trajo trabajo: cuenta y marca
            RestarInm R0, 1
            Almacenar R0, act_saldo
            CargarValor R0, 1
            Almacenar R0, act_color
            CmpInm  R4, 1
            SaltarSiCero act_ar_mensaje
            CmpInm  R4, 2
            SaltarSiCero act_ar_crear
            Saltar  act_ar_migrar
act_ar_control:
            CmpInm  R4, 4
            SaltarSiCero act_ar_ficha
            CmpInm  R4, 5
            SaltarSiCero act_ar_fin
            CmpInm  R4, 6
            SaltarSiCero act_ar_hola
            Lea     R0, act_txt_paquete
            Saltar  act_error
act_ar_nada:
            Ret

act_ar_mensaje:
            CargarValor R4, ACT_MENSAJE
            Llamar  act_recibir
            CargarValor R4, ACT_MENSAJE
            Saltar  act_entregar

act_ar_crear:
            Push    R5
            CargarValor R4, ACT_MENSAJE
            Llamar  act_recibir
            CargarValor R4, ACT_MENSAJE
            CargarIndR R0, R4
            SumarInm R4, 1
            CargarIndR R4, R4
            Cargar  R5, act_nodo
            Llamar  act_registrar           ; R1 = entrada
            Pop     R4
            RestarInm R4, 2                 ; argumentos
            CargarValor R3, ACT_MENSAJE
            SumarInm R3, 2
            CargarValor R5, 1
            Saltar  act_construir

act_ar_migrar:
            Push    R5
            Cargar  R0, ACT_RED_RECIBIR     ; id
            Cargar  R4, ACT_RED_RECIBIR     ; clase
            Cargar  R5, act_nodo
            Llamar  act_registrar           ; R1 = entrada: ahora esta aqui
            Copiar  R2, R1
            SumarInm R2, 3
            CargarIndR R2, R2               ; R2 = estado
            AlmacenarIndR R0, R2
            SumarInm R2, 1
            AlmacenarIndR R4, R2
            SumarInm R2, 1
            Copiar  R4, R2
            Pop     R5
            RestarInm R5, 2
            Saltar  act_recibir             ; el resto del estado

act_ar_ficha:
            CargarValor R5, 2
            Lea     R4, act_ficha_saldo
            Llamar  act_recibir
            CargarValor R0, 1
            Almacenar R0, act_ficha
            Ret

act_ar_fin: Cargar  R0, ACT_RED_RECIBIR
            CmpInm  R0, 0
            SaltarSiCero act_parar
            Lea     R0, act_txt_otra
            Llamar  imprimir_texto
            Parar

act_ar_hola:
            Cargar  R0, ACT_RED_RECIBIR
            Cargar  R1, act_firma
            Comparar R0, R1
            SaltarSiCero act_ar_nada
            Lea     R0, act_txt_firma
            Saltar  act_error

; act_recibir: lee R5 palabras de la red y las guarda desde R4
act_recibir:
            CmpInm  R5, 0
            SaltarSiMenorIgual act_re_fin
            Cargar  R0, ACT_RED_RECIBIR
            AlmacenarIndR R0, R4
            SumarInm R4, 1
            RestarInm R5, 1
            Saltar  act_recibir
act_re_fin: Ret

.datos
act_nodo:         0                         ; numero de esta maquina
act_red:          0                         ; 0 si no hay otra maquina
act_n:            0                         ; entradas usadas en ACT_TABLA
act_creados:      0                         ; actores creados por esta maquina
act_cabeza:       0                         ; primer mensaje del buzon
act_pendientes:   0                         ; mensajes en el buzon
act_saldo:        0                         ; Safra: enviados - recibidos
act_color:        0                         ; Safra: 1 si recibio trabajo
act_ficha:        0                         ; 1 si la ficha esta aqui
act_ficha_saldo:  0                         ; contenido de la ficha (2 palabras)
act_ficha_color:  0
act_cero:         0
act_uno:          1
act_txt_error:    "\n*** ACTORES: "
act_txt_maquina:  "no existe esa maquina (o no hay red con la otra)"
act_txt_actores:  "demasiados actores (a lo mas 256)"
act_txt_nadie:    "mensaje a un actor que no existe (referencia sin crear)"
act_txt_buzon:    "buzon lleno (1024 mensajes sin atender)"
act_txt_paquete:  "llego un paquete desconocido por la red"
act_txt_firma:    "las dos maquinas no tienen el mismo programa"
act_txt_pila:     "se acabo la pila (recursion muy profunda o variables locales muy grandes)"
act_txt_otra:     "\n*** ACTORES: la otra maquina se detuvo por un error\n"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
