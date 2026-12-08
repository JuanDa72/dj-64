; =====================================================================
;  mergesort.asm - Problema 1 (Fase 5 / Tarea 29):
;  Gestion de lista (insercion, ordenamiento por mezclas y busqueda)
;  incluyendo la libreria "vectores.asm" mediante el preprocesador.
;
;  Flujo:
;    1. Parte con una lista de N_INICIAL elementos en RAM.
;    2. Inserta 'val_ins' en 'pos_ins' con vec_insertar -> n_actual.
;    3. Calcula la suma de control con vec_suma.
;    4. Ordena la lista ascendentemente con vec_mergesort (pila R7).
;    5. Busca 'clave_ok' y 'clave_no' con vec_buscar_binaria y vec_buscar_lineal.
; =====================================================================





.equ PANTALLA_CAR, 0xFFFF0010

inicio:     Lea         R0, txt_titulo
            Llamar      ms_imp_texto
            Lea         R0, txt_antes
            Llamar      ms_imp_texto
            Lea         R0, lista
            Cargar      R1, n_actual
            Llamar      vec_imprimir

            ; 1. Insercion en la lista: insertar val_ins en pos_ins
            Lea         R0, lista
            Cargar      R1, n_actual
            Cargar      R2, pos_ins
            Cargar      R3, val_ins
            Llamar      vec_insertar
            Almacenar   R0, n_actual

            Lea         R0, txt_ins
            Llamar      ms_imp_texto
            Lea         R0, lista
            Cargar      R1, n_actual
            Llamar      vec_imprimir

            ; 2. Suma total antes de ordenar
            Lea         R0, lista
            Cargar      R1, n_actual
            Llamar      vec_suma
            Almacenar   R0, suma_total

            ; 3. Ordenamiento por mezclas (MergeSort recursivo)
            Lea         R0, lista
            Cargar      R1, n_actual
            Llamar      vec_mergesort

            Lea         R0, txt_ord
            Llamar      ms_imp_texto
            Lea         R0, lista
            Cargar      R1, n_actual
            Llamar      vec_imprimir

            ; 4. Busqueda binaria (clave existente y ausente) y busqueda lineal
            Lea         R0, lista
            Cargar      R1, n_actual
            Cargar      R2, clave_ok
            Llamar      vec_buscar_binaria
            Almacenar   R0, idx_bin_ok

            Lea         R0, lista
            Cargar      R1, n_actual
            Cargar      R2, clave_no
            Llamar      vec_buscar_binaria
            Almacenar   R0, idx_bin_no

            Lea         R0, lista
            Cargar      R1, n_actual
            Cargar      R2, clave_ok
            Llamar      vec_buscar_lineal
            Almacenar   R0, idx_lin_ok

            Cargar      R0, idx_bin_ok
            Parar

ms_imp_texto:
            Push        R1
            Push        R2
            Copiar      R1, R0
ms_it_loop: CargarIndR  R2, R1
            CmpInm      R2, 0
            SaltarSiCero ms_it_fin
            Almacenar   R2, PANTALLA_CAR
            SumarInm    R1, 1
            Saltar      ms_it_loop
ms_it_fin:  Pop         R2
            Pop         R1
            Ret

.datos
n_actual:   9
pos_ins:    4
val_ins:    15
clave_ok:   27
clave_no:   99
suma_total: 0
idx_bin_ok: -1
idx_bin_no: -1
idx_lin_ok: -1
lista:      38, -5, 27, 43, 3, -5, 9, 82, 10, 0, 0, 0
txt_titulo: "=== Ordenamiento MergeSort (DJ-64) ===\n"
txt_antes:  "Lista inicial : "
txt_ins:    "Tras insertar : "
txt_ord:    "Lista ordenada: "

; =====================================================================
;  vectores.asm - Libreria reutilizable de vectores (listas) en RAM
;  Arquitectura DJ-64 - Fase 5 (Tarea 29)
;
;  Inclusion mediante el preprocesador del SPL:
;      #include "vectores.asm"
;  (colocar al final del programa principal o luego de 'Saltar inicio';
;   tambien puede ensamblarse como modulo independiente para el enlazador).
;
;  Representacion:
;    Arreglo contiguo de n enteros con signo de 64 bits en RAM[base .. base+n-1].
;
;  Convencion de llamado (Llamar <rutina>):
;    - R7 es el puntero de pila (SP). Todas las subrutinas preservan
;      estrictamente R1..R6 y R7 mediante Push/Pop (y R0 en rutinas void).
;    - Los argumentos se pasan en R0..R3 y el valor de retorno en R0.
;
;  Rutinas publicas:
;    vec_obtener        (R0=base, R1=n, R2=idx) -> R0=elem (0 si fuera de rango)
;    vec_asignar        (R0=base, R1=n, R2=idx, R3=val) -> R0=0 si ok, -1 error
;    vec_insertar       (R0=base, R1=n, R2=pos, R3=val) -> R0=n+1 si ok, -1 error
;    vec_eliminar       (R0=base, R1=n, R2=pos) -> R0=n-1 si ok, -1 error
;    vec_buscar_lineal  (R0=base, R1=n, R2=clave) -> R0=indice o -1
;    vec_buscar_binaria (R0=base, R1=n, R2=clave) -> R0=indice o -1
;    vec_mergesort      (R0=base, R1=n) -> ordena ascendentemente en sitio
;    vec_producto_punto (R0=base_a, R1=base_b, R2=n) -> R0=sum(a[i]*b[i])
;    vec_suma           (R0=base, R1=n) -> R0=sum(a[i])
;    vec_imprimir       (R0=base, R1=n) -> imprime "[a0, a1, ...]\n"
; =====================================================================

.codigo
; Esta libreria se reutiliza uniendo su .asm con el del programa (modelo del
; Taller 1): el programa hace #include "vectores.asm" y el ensamblador ve todas
; las etiquetas juntas. Por eso no lleva .global/.externo y el .obj queda
; autocontenido, sin registros ;G ni ;X.

.equ VEC_PANTALLA_CAR, 0xFFFF0010

; ---------------------------------------------------------------------
; vec_obtener: R0=base, R1=n, R2=idx -> R0=RAM[base+idx] (0 si invalido)
; ---------------------------------------------------------------------
vec_obtener:    Push        R1
                Push        R2
                Push        R3
                CmpInm      R1, 0
                SaltarSiMenorIgual vec_obt_fuera
                CmpInm      R2, 0
                SaltarSiMenor vec_obt_fuera
                Comparar    R2, R1
                SaltarSiMayorIgual vec_obt_fuera
                Copiar      R3, R0
                Sumar       R3, R2
                CargarIndR  R0, R3
                Saltar      vec_obt_fin
vec_obt_fuera:  CargarValor R0, 0
vec_obt_fin:    Pop         R3
                Pop         R2
                Pop         R1
                Ret

; ---------------------------------------------------------------------
; vec_asignar: R0=base, R1=n, R2=idx, R3=val -> R0=0 (ok) | -1 (error)
; ---------------------------------------------------------------------
vec_asignar:    Push        R1
                Push        R2
                Push        R3
                Push        R4
                CmpInm      R1, 0
                SaltarSiMenorIgual vec_asg_err
                CmpInm      R2, 0
                SaltarSiMenor vec_asg_err
                Comparar    R2, R1
                SaltarSiMayorIgual vec_asg_err
                Copiar      R4, R0
                Sumar       R4, R2
                AlmacenarIndR R3, R4
                CargarValor R0, 0
                Saltar      vec_asg_fin
vec_asg_err:    CargarValor R0, -1
vec_asg_fin:    Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Ret

; ---------------------------------------------------------------------
; vec_insertar: inserta R3=val en R2=pos (0 <= pos <= n) de un vector
; de tamano R1=n en R0=base. Desplaza n-1..pos hacia la derecha.
; Retorna R0 = n+1 (o -1 si n < 0, pos < 0 o pos > n).
; ---------------------------------------------------------------------
vec_insertar:   Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                Push        R6
                CmpInm      R1, 0
                SaltarSiMenor vec_ins_err
                CmpInm      R2, 0
                SaltarSiMenor vec_ins_err
                Comparar    R2, R1
                SaltarSiMayor vec_ins_err
                Copiar      R4, R1
                RestarInm   R4, 1               ; i = n - 1
vec_ins_bucle:  Comparar    R4, R2
                SaltarSiMenor vec_ins_poner     ; si i < pos, terminar corrimiento
                Copiar      R5, R0
                Sumar       R5, R4              ; base + i
                CargarIndR  R6, R5              ; vec[i]
                SumarInm    R5, 1               ; base + i + 1
                AlmacenarIndR R6, R5            ; vec[i + 1] = vec[i]
                RestarInm   R4, 1
                Saltar      vec_ins_bucle
vec_ins_poner:  Copiar      R5, R0
                Sumar       R5, R2              ; base + pos
                AlmacenarIndR R3, R5            ; vec[pos] = val
                Copiar      R0, R1
                SumarInm    R0, 1               ; nuevo tamano = n + 1
                Saltar      vec_ins_fin
vec_ins_err:    CargarValor R0, -1
vec_ins_fin:    Pop         R6
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Ret

; ---------------------------------------------------------------------
; vec_eliminar: elimina el elemento en R2=pos (0 <= pos < n) del vector
; en R0=base de tamano R1=n, desplazando pos+1..n-1 a la izquierda.
; Retorna R0 = n-1 (o -1 si fuera de rango).
; ---------------------------------------------------------------------
vec_eliminar:   Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                Push        R6
                CmpInm      R1, 0
                SaltarSiMenorIgual vec_eli_err
                CmpInm      R2, 0
                SaltarSiMenor vec_eli_err
                Comparar    R2, R1
                SaltarSiMayorIgual vec_eli_err
                Copiar      R3, R1
                RestarInm   R3, 1               ; limite = n - 1
                Copiar      R4, R2              ; i = pos
vec_eli_bucle:  Comparar    R4, R3
                SaltarSiMayorIgual vec_eli_listo
                Copiar      R5, R0
                Sumar       R5, R4
                SumarInm    R5, 1               ; base + i + 1
                CargarIndR  R6, R5              ; vec[i + 1]
                RestarInm   R5, 1               ; base + i
                AlmacenarIndR R6, R5            ; vec[i] = vec[i + 1]
                SumarInm    R4, 1
                Saltar      vec_eli_bucle
vec_eli_listo:  Copiar      R0, R3              ; nuevo tamano = n - 1
                Saltar      vec_eli_fin
vec_eli_err:    CargarValor R0, -1
vec_eli_fin:    Pop         R6
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Ret

; ---------------------------------------------------------------------
; vec_buscar_lineal: R0=base, R1=n, R2=clave -> R0=indice o -1
; ---------------------------------------------------------------------
vec_buscar_lineal:
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                CargarValor R3, 0               ; i = 0
vec_bl_bucle:   Comparar    R3, R1
                SaltarSiMayorIgual vec_bl_no
                Copiar      R4, R0
                Sumar       R4, R3
                CargarIndR  R5, R4
                Comparar    R5, R2
                SaltarSiCero vec_bl_si
                SumarInm    R3, 1
                Saltar      vec_bl_bucle
vec_bl_si:      Copiar      R0, R3
                Saltar      vec_bl_fin
vec_bl_no:      CargarValor R0, -1
vec_bl_fin:     Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Ret

; ---------------------------------------------------------------------
; vec_buscar_binaria: R0=base, R1=n, R2=clave -> R0=indice o -1
; (requiere vector ordenado en forma ascendente)
; ---------------------------------------------------------------------
vec_buscar_binaria:
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                Push        R6
                CmpInm      R1, 0
                SaltarSiMenorIgual vec_bb_no
                CargarValor R3, 0               ; izq = 0
                Copiar      R4, R1
                RestarInm   R4, 1               ; der = n - 1
vec_bb_bucle:   Comparar    R3, R4
                SaltarSiMayor vec_bb_no
                Copiar      R5, R4
                Restar      R5, R3
                DespInm     R5, 1
                Sumar       R5, R3              ; med = izq + ((der - izq) >> 1)
                Copiar      R6, R0
                Sumar       R6, R5
                CargarIndR  R6, R6              ; vec[med]
                Comparar    R6, R2
                SaltarSiCero vec_bb_si
                SaltarSiMenor vec_bb_der
                Copiar      R4, R5
                RestarInm   R4, 1               ; der = med - 1
                Saltar      vec_bb_bucle
vec_bb_der:     Copiar      R3, R5
                SumarInm    R3, 1               ; izq = med + 1
                Saltar      vec_bb_bucle
vec_bb_si:      Copiar      R0, R5
                Saltar      vec_bb_fin
vec_bb_no:      CargarValor R0, -1
vec_bb_fin:     Pop         R6
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Ret

; ---------------------------------------------------------------------
; vec_mergesort: R0=base, R1=n
; Ordena ascendentemente el vector usando el algoritmo de las mezclas
; (MergeSort recursivo). Todos los marcos y el bufer temporal de mezcla
; se gestionan exclusivamente en la pila R7 mediante Push y Pop.
; Preserva R0..R6 y R7.
; ---------------------------------------------------------------------
vec_mergesort:  Push        R0
                Push        R1
                Push        R2
                CmpInm      R1, 1
                SaltarSiMenorIgual vec_ms_salir
                Copiar      R2, R1
                RestarInm   R2, 1               ; der = n - 1
                CargarValor R1, 0               ; izq = 0
                Llamar      vec_ms_rec
vec_ms_salir:   Pop         R2
                Pop         R1
                Pop         R0
                Ret

; vec_ms_rec (interna): R0=base, R1=izq, R2=der
vec_ms_rec:     Comparar    R1, R2
                SaltarSiMayorIgual vec_ms_rec_fin
                Push        R1                  ; guarda izq del marco
                Push        R2                  ; guarda der del marco
                Push        R3                  ; guarda med del llamador
                Copiar      R3, R2
                Restar      R3, R1
                DespInm     R3, 1
                Sumar       R3, R1              ; med = izq + ((der - izq) >> 1)
                Push        R2
                Copiar      R2, R3              ; subproblema izquierdo [izq..med]
                Llamar      vec_ms_rec
                Pop         R2
                Push        R1
                Copiar      R1, R3
                SumarInm    R1, 1               ; subproblema derecho [med+1..der]
                Llamar      vec_ms_rec
                Pop         R1
                Llamar      vec_mezclar         ; mezcla [izq..med] y [med+1..der]
                Pop         R3
                Pop         R2
                Pop         R1
vec_ms_rec_fin: Ret

; vec_mezclar (interna): R0=base, R1=izq, R2=der, R3=med
; Apila la sublista izquierda A[med..izq] en orden inverso sobre R7
; (quedando A[izq] en el tope) y mezcla establemente en sitio con A[med+1..der].
vec_mezclar:    Push        R0
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                Push        R6
                ; 1. Apilar A[med], A[med-1], ..., A[izq]
                Copiar      R4, R0
                Sumar       R4, R3              ; R4 = base + med
                Copiar      R6, R3
                Restar      R6, R1
                SumarInm    R6, 1               ; R6 = lenL = med - izq + 1
vec_mz_apilar:  CargarIndR  R5, R4
                Push        R5
                RestarInm   R4, 1
                RestarInm   R6, 1
                SaltarSiPos vec_mz_apilar
                ; 2. Configurar punteros para mezclar en RAM
                Copiar      R6, R3
                Restar      R6, R1
                SumarInm    R6, 1               ; R6 = remL (elementos restantes en pila)
                Sumar       R2, R0              ; R2 = ptr_fin = base + der
                Sumar       R1, R0              ; R1 = base + izq
                Sumar       R3, R0
                SumarInm    R3, 1               ; R3 = base + med + 1
                Copiar      R0, R1              ; R0 = ptr_k = base + izq
                Copiar      R1, R3              ; R1 = ptr_j = base + med + 1
vec_mz_bucle:   CmpInm      R6, 0
                SaltarSiMenorIgual vec_mz_fin   ; derecha ya quedo ordenada en su sitio
                Comparar    R1, R2
                SaltarSiMayor vec_mz_cola_l     ; se agoto la mitad derecha
                CargarIndR  R4, R7              ; R4 = L[tope] sin extraer aun
                CargarIndR  R5, R1              ; R5 = A[j]
                Comparar    R4, R5
                SaltarSiMayor vec_mz_toma_r     ; estable: L[i] <= A[j] toma L[i]
                Pop         R4
                AlmacenarIndR R4, R0
                SumarInm    R0, 1
                RestarInm   R6, 1
                Saltar      vec_mz_bucle
vec_mz_toma_r:  AlmacenarIndR R5, R0
                SumarInm    R0, 1
                SumarInm    R1, 1
                Saltar      vec_mz_bucle
vec_mz_cola_l:  CmpInm      R6, 0
                SaltarSiMenorIgual vec_mz_fin
                Pop         R4
                AlmacenarIndR R4, R0
                SumarInm    R0, 1
                RestarInm   R6, 1
                Saltar      vec_mz_cola_l
vec_mz_fin:     Pop         R6
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Pop         R0
                Ret

; ---------------------------------------------------------------------
; vec_producto_punto: R0=base_a, R1=base_b, R2=n -> R0=sum(a[i]*b[i])
; ---------------------------------------------------------------------
vec_producto_punto:
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                CargarValor R3, 0               ; acumulador = 0
                CmpInm      R2, 0
                SaltarSiMenorIgual vec_pp_fin
vec_pp_bucle:   CargarIndR  R4, R0
                CargarIndR  R5, R1
                Mult        R4, R5
                Sumar       R3, R4
                SumarInm    R0, 1
                SumarInm    R1, 1
                RestarInm   R2, 1
                SaltarSiPos vec_pp_bucle
vec_pp_fin:     Copiar      R0, R3
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Ret

; ---------------------------------------------------------------------
; vec_suma: R0=base, R1=n -> R0=sum(a[i])
; ---------------------------------------------------------------------
vec_suma:       Push        R1
                Push        R2
                Push        R3
                CargarValor R2, 0
                CmpInm      R1, 0
                SaltarSiMenorIgual vec_sm_fin
vec_sm_bucle:   CargarIndR  R3, R0
                Sumar       R2, R3
                SumarInm    R0, 1
                RestarInm   R1, 1
                SaltarSiPos vec_sm_bucle
vec_sm_fin:     Copiar      R0, R2
                Pop         R3
                Pop         R2
                Pop         R1
                Ret

; ---------------------------------------------------------------------
; vec_imprimir: R0=base, R1=n -> imprime "[a0, a1, ...]\n" en pantalla
; ---------------------------------------------------------------------
vec_imprimir:   Push        R0
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Copiar      R2, R0              ; ptr = base
                Copiar      R3, R1              ; n restante
                CargarValor R4, 91              ; '['
                Almacenar   R4, VEC_PANTALLA_CAR
                CmpInm      R3, 0
                SaltarSiMenorIgual vec_imp_cierre
vec_imp_bucle:  CargarIndR  R0, R2
                Llamar      vec_imp_entero
                SumarInm    R2, 1
                RestarInm   R3, 1
                SaltarSiMenorIgual vec_imp_cierre
                CargarValor R4, 44              ; ','
                Almacenar   R4, VEC_PANTALLA_CAR
                CargarValor R4, 32              ; ' '
                Almacenar   R4, VEC_PANTALLA_CAR
                Saltar      vec_imp_bucle
vec_imp_cierre: CargarValor R4, 93              ; ']'
                Almacenar   R4, VEC_PANTALLA_CAR
                CargarValor R4, 10              ; '\n'
                Almacenar   R4, VEC_PANTALLA_CAR
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Pop         R0
                Ret

; vec_imp_entero (interna): imprime entero con signo R0 sin desbordar en -2^63
vec_imp_entero: Push        R0
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                CargarValor R3, 0               ; contador de digitos apilados
                CargarValor R5, 10
                CmpInm      R0, 0
                SaltarSiMayorIgual vec_ie_bucle
                CargarValor R4, 45              ; '-'
                Almacenar   R4, VEC_PANTALLA_CAR
                Copiar      R1, R0
                Div         R1, R5              ; q = x / 10 (<= 0)
                Copiar      R2, R1
                Mult        R2, R5              ; q * 10
                Copiar      R4, R0
                Restar      R4, R2              ; rem (<= 0)
                Neg         R4                  ; primer digito positivo
                Push        R4
                SumarInm    R3, 1
                Copiar      R0, R1
                Neg         R0                  ; -q (>= 0, seguro incluso para -2^63)
                CmpInm      R0, 0
                SaltarSiCero vec_ie_pop
vec_ie_bucle:   Copiar      R1, R0
                Div         R1, R5              ; q = n / 10
                Copiar      R2, R1
                Mult        R2, R5
                Copiar      R4, R0
                Restar      R4, R2              ; digito = n - q*10
                Push        R4
                SumarInm    R3, 1
                Copiar      R0, R1
                CmpInm      R0, 0
                SaltarSiNoCero vec_ie_bucle
vec_ie_pop:     Pop         R4
                SumarInm    R4, 48              ; '0' + digito
                Almacenar   R4, VEC_PANTALLA_CAR
                RestarInm   R3, 1
                SaltarSiPos vec_ie_pop
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Pop         R0
                Ret
