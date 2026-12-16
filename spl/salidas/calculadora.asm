; =====================================================================
;  Generado por el compilador de DJL (Taller 02) a partir de /home/juanda/Documentos/lenguajes/lenguajes_repo/spl/salidas/calculadora.pp.djl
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
; int main()   linea 52, 2 palabra(s) de locales
; ---------------------------------------------------------------------
f_main:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 53: s = ...
            CargarValor   R0, 1
            Push          R0
            Copiar        R2, R7
            CargarIndR    R2, R2
            CargarValor   R0, 1
            CargarValor   R1, 0
            Llamar        act_crear
            SumarInm      R7, 1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            ; linea 54: c = ...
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
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 56: enviar pedir
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 5
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 57: enviar pedir
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 7
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 1
            Llamar        act_enviar
            SumarInm      R7, 2
            ; linea 59: return
            CargarValor   R0, 0
            Saltar        r_main
r_main:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Servidor()   linea 20, 0 palabra(s) de locales
; direccion del estado [R6+2]
; ---------------------------------------------------------------------
c1_Servidor:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
xc1_Servidor:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Servidor: recibir calcular(actor Cliente quien [R6+3], int n [R6+2])   linea 22, 2 palabra(s) de locales
; direccion del estado [R6+4]
; ---------------------------------------------------------------------
m1_calcular:
            Push          R6
            Copiar        R6, R7
            RestarInm     R7, 2
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 24: fact = ...
            CargarValor   R0, 1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
            ; linea 25: for
            CargarValor   R0, 2
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
            Saltar        L4
L2:
            ; linea 26: asignacion
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, -1
            CargarIndR    R1, R1
            Mult          R0, R1
            Copiar        R2, R6
            SumarInm      R2, -2
            AlmacenarIndR R0, R2
L3:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Sumar         R0, R1
            Copiar        R2, R6
            SumarInm      R2, -1
            AlmacenarIndR R0, R2
L4:
            Copiar        R0, R6
            SumarInm      R0, -1
            CargarIndR    R0, R0
            Copiar        R1, R6
            SumarInm      R1, 2
            CargarIndR    R1, R1
            Comparar      R0, R1
            SaltarSiMenorIgual L2
L5:
            ; linea 28: print
            Lea           R0, s1
            Llamar        imprimir_texto
            Cargar        R0, act_nodo
            Llamar        imprimir_entero
            Lea           R0, s2
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s3
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
            ; linea 29: enviar resultado
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            Copiar        R0, R6
            SumarInm      R0, -2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 1
            CargarValor   R1, 2
            Llamar        act_enviar
            SumarInm      R7, 3
xm1_calcular:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cliente(actor Servidor s [R6+2])   linea 33, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
c2_Cliente:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 34: servidor = ...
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
; actor Cliente: recibir pedir(int n [R6+2])   linea 37, 0 palabra(s) de locales
; direccion del estado [R6+3]
; ---------------------------------------------------------------------
m2_pedir:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 38: print
            Lea           R0, s5
            Llamar        imprimir_texto
            Cargar        R0, act_nodo
            Llamar        imprimir_entero
            Lea           R0, s6
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
            ; linea 39: asignacion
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
            ; linea 40: enviar calcular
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
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Push          R0
            CargarValor   R0, 0
            CargarValor   R1, 2
            Llamar        act_enviar
            SumarInm      R7, 3
xm2_pedir:
            Copiar        R7, R6
            Pop           R6
            Ret

; ---------------------------------------------------------------------
; actor Cliente: recibir resultado(int n [R6+3], int valor [R6+2])   linea 43, 0 palabra(s) de locales
; direccion del estado [R6+4]
; ---------------------------------------------------------------------
m2_resultado:
            Push          R6
            Copiar        R6, R7
            Cargar        R0, limite_pila
            Comparar      R7, R0
            SaltarSiMenor act_sin_pila
            ; linea 44: print
            Lea           R0, s5
            Llamar        imprimir_texto
            Cargar        R0, act_nodo
            Llamar        imprimir_entero
            Lea           R0, s7
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 3
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s8
            Llamar        imprimir_texto
            Copiar        R0, R6
            SumarInm      R0, 2
            CargarIndR    R0, R0
            Llamar        imprimir_entero
            Lea           R0, s4
            Llamar        imprimir_texto
            ; linea 45: asignacion
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CargarValor   R1, 1
            Restar        R0, R1
            Copiar        R2, R6
            SumarInm      R2, 4
            CargarIndR    R2, R2
            SumarInm      R2, 4
            AlmacenarIndR R0, R2
            ; linea 46: if
            Copiar        R0, R6
            SumarInm      R0, 4
            CargarIndR    R0, R0
            SumarInm      R0, 4
            CargarIndR    R0, R0
            CmpInm        R0, 0
            SaltarSiNoCero L6
            ; linea 47: print
            Lea           R0, s9
            Llamar        imprimir_texto
L6:
xm2_resultado:
            Copiar        R7, R6
            Pop           R6
            Ret

.datos
; actores: firma del programa y descriptores de las clases
act_firma:  0x865EB779302633F9
; palabras de estado, constructor, tabla de manejadores, cuantos
act_clases:
            3, c1_Servidor, t1_Servidor, 1
            5, c2_Cliente, t2_Cliente, 2
t1_Servidor:
            m1_calcular                    ; operacion 0
t2_Cliente:
            m2_pedir                       ; operacion 0
            m2_resultado                   ; operacion 1
; cadenas (un caracter por palabra y un 0 al final)
s1:         115, 101, 114, 118, 105, 100, 111, 114      ; "servidor (maquina "
            32, 40, 109, 97, 113, 117, 105, 110
            97, 32, 0
s2:         41, 58, 32, 99, 97, 108, 99, 117      ; "): calcule "
            108, 101, 32, 0
s3:         33, 32, 61, 32, 0      ; "! = "
s4:         10, 0      ; "\n"
s5:         99, 108, 105, 101, 110, 116, 101, 32      ; "cliente (maquina "
            40, 109, 97, 113, 117, 105, 110, 97
            32, 0
s6:         41, 58, 32, 112, 105, 100, 111, 32      ; "): pido el factorial de "
            101, 108, 32, 102, 97, 99, 116, 111
            114, 105, 97, 108, 32, 100, 101, 32
            0
s7:         41, 58, 32, 101, 108, 32, 102, 97      ; "): el factorial de "
            99, 116, 111, 114, 105, 97, 108, 32
            100, 101, 32, 0
s8:         32, 101, 115, 32, 0      ; " es "
s9:         99, 108, 105, 101, 110, 116, 101, 58      ; "cliente: no me quedan peticiones pendientes\n"
            32, 110, 111, 32, 109, 101, 32, 113
            117, 101, 100, 97, 110, 32, 112, 101
            116, 105, 99, 105, 111, 110, 101, 115
            32, 112, 101, 110, 100, 105, 101, 110
            116, 101, 115, 10, 0

; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)
#include "djl.asm"
; libreria de actores: buzon, despachador, red y migracion
#include "actores.asm"

.datos
limite_pila:    0                       ; la pila no puede bajar de aqui
