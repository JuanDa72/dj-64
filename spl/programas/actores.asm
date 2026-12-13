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
