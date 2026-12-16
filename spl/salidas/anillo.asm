; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/anillo.pp.djl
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
; int main()   linea 19, 6 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 6
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 22: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -6
            AlmacenarIndR R0, R2
            Saltar        L4
L2:
            ; linea 22: asignacion
            Copiar        R0, R6
            SumarInm      R0, -5
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -6
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -6
            CargarIndR    R0, R0
            Push          R0
            Cargar        R2, act_nodo
            CargarValor   R0, 1
            CargarValor   R1, 1
            Llamar        act_crear
            SumarInm      R7, 1
            Pop           R2
            AlmacenarIndR R0, R2
L3:
            Copiar        R0, R6
            SumarInm      R0, -6
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -6
            AlmacenarIndR R0, R2
L4:
            Copiar        R0, R6
            SumarInm      R0, -6
            CargarIndR    R0, R0
            CmpInm        R0, 5
            SaltarSiMenor L2
L5:
            ; linea 23: for
            CargarValor   R0, 0
            Copiar        R2, R6
            SumarInm      R2, -6
            AlmacenarIndR R0, R2
            Saltar        L8
L6:
            ; linea 23: enviar enlazar
            Copiar        R0, R6
            SumarInm      R0, -5
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -6
            CargarIndR    R0, R0
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -5
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -6
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            CargarValor   R1, 5
            Copiar        R2, R0
            Div           R2, R1
            Mult          R2, R1
            Restar        R0, R2
            Pop           R1
            Sumar         R0, R1
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
L7:
            Copiar        R0, R6
            SumarInm      R0, -6
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -6
            AlmacenarIndR R0, R2
L8:
            Copiar        R0, R6
            SumarInm      R0, -6
            CargarIndR    R0, R0
            CmpInm        R0, 5
            SaltarSiMenor L6
L9:
            ; linea 24: enviar testigo
            Copiar        R0, R6
            SumarInm      R0, -5
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1002
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 25: print
            Lea           R0, s1
            Llamar        imprimir_texto
            ; linea 26: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Puesto(int n [R6+2])   linea 5, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
c1_Puesto:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 6: numero = ...
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
xc1_Puesto:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Puesto: recibir enlazar(actor Puesto otro [R6+2])   linea 8, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_enlazar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 8: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 5
            AlmacenarIndR R0, R2
xm1_enlazar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Puesto: recibir testigo(int faltan [R6+2])   linea 9, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_testigo:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 10: asignacion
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
            ; linea 11: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L10
            ; linea 12: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s3
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
            ; linea 13: return
            Saltar        xm1_testigo
L10:
            ; linea 15: enviar testigo
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 5
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
xm1_testigo:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; actores: firma del programa y descriptores de las clases
act_firma:  0x6C80C2228C756A66
; palabras de estado, constructor, tabla de manejadores, cuantos
act_clases:
            6, c1_Puesto, t1_Puesto, 2
t1_Puesto:
            m1_enlazar                     ; operacion 0
            m1_testigo                     ; operacion 1
; cadenas (un caracter por palabra y un 0 al final)
s1:         109, 97, 105, 110, 32, 116, 101, 114      ; "main termino\n"
            109, 105, 110, 111, 10, 0
s2:         101, 108, 32, 116, 101, 115, 116, 105      ; "el testigo termina en el puesto "
            103, 111, 32, 116, 101, 114, 109, 105
            110, 97, 32, 101, 110, 32, 101, 108
            32, 112, 117, 101, 115, 116, 111, 32
            0
s3:         32, 40, 0      ; " ("
s4:         32, 112, 97, 115, 101, 115, 41, 10      ; " pases)\n"
            0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"
; libreria de actores: buzon, despachador, red y migracion
#include "actores.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
