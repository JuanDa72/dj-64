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
#include "fpu.asm"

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
