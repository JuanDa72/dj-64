; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/banco.pp.djl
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
; int main()   linea 74, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 75: c1 = ...
            CargarValor   R0, 1
            Push          R0
            CargarValor   R0, 1000
            Push          R0
            Cargar        R2, act_nodo
            CargarValor   R0, 1
            CargarValor   R1, 2
            Llamar        act_crear
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 76: c2 = ...
            CargarValor   R0, 2
            Push          R0
            CargarValor   R0, 1000
            Push          R0
            Cargar        R2, act_nodo
            CargarValor   R0, 1
            CargarValor   R1, 2
            Llamar        act_crear
            SumarInm      R7, 2
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 79: enviar enlazar
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 80: enviar enlazar
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 83: enviar interes_inicial
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            ; linea 84: enviar interes_inicial
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
            ; linea 87: enviar transferir
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 300
            Push          R0
            CargarValor   R0, 2
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 88: enviar transferir
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 200
            Push          R0
            CargarValor   R0, 2
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 91: print
            Lea           R0, s1
            Llamar        imprimir_texto
            ; linea 92: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cuenta(int id [R6+3], int saldo_inicial [R6+2])   linea 25, 0 palabra(s) de locales
; direccion del estado [R6+4]
; ---------------------------------------------------------------------
c1_Cuenta:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 26: id_cuenta = ...
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 4
            CargarIndR    R2, R2
            SumarInm      R2, 3
            AlmacenarIndR R0, R2
            ; linea 27: saldo = ...
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Copiar        R2, R6
            SumarInm      R2, 4
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
xc1_Cuenta:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cuenta: recibir interes_inicial()   linea 36, 0 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
m1_interes_inicial:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 37: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CargarValor   R1, 10
            Mult          R0, R1
            CargarValor   R1, 100
            Div           R0, R1
            Copiar        R1, R0
            Pop           R0
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 2
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
            ; linea 38: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s3
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
xm1_interes_inicial:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cuenta: recibir enlazar(actor Cuenta quien [R6+2])   linea 42, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_enlazar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 43: asignacion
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
; actor Cuenta: recibir transferir(int monto [R6+2])   linea 47, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_transferir:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 48: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
            ; linea 49: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s5
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s6
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s7
            Llamar        imprimir_texto
            ; linea 50: enviar depositar
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 5
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 3
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 51: asignacion
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 6
            AlmacenarIndR R0, R2
            ; linea 52: enviar revisar_fin
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 4
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
xm1_transferir:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cuenta: recibir depositar(int monto [R6+2])   linea 56, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m1_depositar:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 57: asignacion
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
            ; linea 58: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s8
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s6
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s7
            Llamar        imprimir_texto
            ; linea 59: asignacion
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, 3
            CargarIndR    R2, R2
            SumarInm      R2, 7
            AlmacenarIndR R0, R2
            ; linea 60: enviar revisar_fin
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 4
            CargarValor   R1, 0
            Llamar        act_enviar
            SumarInm      R7, 1
xm1_depositar:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cuenta: recibir revisar_fin()   linea 64, 0 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
m1_revisar_fin:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 65: if
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 6
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiCero  L2
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 7
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiCero  L2
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 8
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L2
            ; linea 66: asignacion
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, 2
            CargarIndR    R2, R2
            SumarInm      R2, 8
            AlmacenarIndR R0, R2
            ; linea 67: asignacion
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CargarValor   R1, 10
            Mult          R0, R1
            CargarValor   R1, 100
            Div           R0, R1
            Copiar        R1, R0
            Pop           R0
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, 2
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
            ; linea 68: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s9
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
            ; linea 69: print
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s10
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
L2:
xm1_revisar_fin:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; actores: firma del programa y descriptores de las clases
act_firma:  0x20C36EEDC3119B53
; palabras de estado, constructor, tabla de manejadores, cuantos
act_clases:
            9, c1_Cuenta, t1_Cuenta, 5
t1_Cuenta:
            m1_interes_inicial             ; operacion 0
            m1_enlazar                     ; operacion 1
            m1_transferir                  ; operacion 2
            m1_depositar                   ; operacion 3
            m1_revisar_fin                 ; operacion 4
; cadenas (un caracter por palabra y un 0 al final)
s1:         109, 97, 105, 110, 32, 116, 101, 114      ; "main termino\n"
            109, 105, 110, 111, 10, 0
s2:         99, 117, 101, 110, 116, 97, 32, 0      ; "cuenta "
s3:         58, 32, 105, 110, 116, 101, 114, 101      ; ": interes inicial, saldo = "
            115, 32, 105, 110, 105, 99, 105, 97
            108, 44, 32, 115, 97, 108, 100, 111
            32, 61, 32, 0
s4:         10, 0      ; "\n"
s5:         58, 32, 101, 110, 118, 105, 97, 32      ; ": envia "
            0
s6:         32, 40, 115, 97, 108, 100, 111, 32      ; " (saldo = "
            61, 32, 0
s7:         41, 10, 0      ; ")\n"
s8:         58, 32, 114, 101, 99, 105, 98, 101      ; ": recibe "
            32, 0
s9:         58, 32, 105, 110, 116, 101, 114, 101      ; ": interes final,  saldo = "
            115, 32, 102, 105, 110, 97, 108, 44
            32, 32, 115, 97, 108, 100, 111, 32
            61, 32, 0
s10:        58, 32, 83, 65, 76, 68, 79, 32      ; ": SALDO FINAL = "
            70, 73, 78, 65, 76, 32, 61, 32
            0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"
; libreria de actores: buzon, despachador, red y migracion
#include "actores.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
