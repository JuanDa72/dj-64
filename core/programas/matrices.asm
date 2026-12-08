; =====================================================================
;  matrices.asm - Libreria reutilizable de matrices 2D en RAM
;  Arquitectura DJ-64 - Fase 5 (Tarea 29)
;
;  Inclusion mediante el preprocesador del SPL:
;      #include "matrices.asm"
;  (colocar al final del programa principal o luego de 'Saltar inicio';
;   tambien puede ensamblarse como modulo independiente para el enlazador).
;
;  Representacion (orden por filas / row-major):
;    Una matriz de dimensiones (filas x cols) ocupa (filas * cols)
;    palabras contiguas de 64 bits en RAM[base + i * cols + j],
;    para 0 <= i < filas y 0 <= j < cols.
;
;  Convencion de llamado (Llamar <rutina>):
;    - R7 es el puntero de pila (SP). Todas las subrutinas preservan
;      estrictamente R1..R6 y R7 mediante Push/Pop (y R0 en rutinas void).
;
;  Rutinas publicas:
;    mat_dir            (R0=base, R1=cols, R2=fila, R3=col) -> R0=direccion
;    mat_obtener        (R0=base, R1=cols, R2=fila, R3=col) -> R0=A[fila][col]
;    mat_asignar        (R0=base, R1=cols, R2=fila, R3=col, R4=val)
;    mat_recorrer_filas (R0=base, R1=filas, R2=cols, R3=dest) -> R0=suma
;    mat_recorrer_cols  (R0=base, R1=filas, R2=cols, R3=dest) -> R0=suma
;    mat_transponer     (R0=src, R1=dest, R2=filas, R3=cols)
;    mat_multiplicar    (R0=A, R1=B, R2=C, R3=filas_A, R4=cols_A, R5=cols_B)
;    mat_sumar          (R0=A, R1=B, R2=C, R3=filas, R4=cols)
;    mat_mult_vector    (R0=A, R1=x, R2=y, R3=filas, R4=cols)
;    mat_identidad      (R0=base, R1=n)
;    mat_imprimir       (R0=base, R1=filas, R2=cols)
; =====================================================================

.codigo
; Esta libreria se reutiliza uniendo su .asm con el del programa (modelo del
; Taller 1): el programa hace #include "matrices.asm" y el ensamblador ve todas
; las etiquetas juntas. Por eso no lleva .global/.externo y el .obj queda
; autocontenido, sin registros ;G ni ;X.

.equ MAT_PANTALLA_CAR, 0xFFFF0010

; ---------------------------------------------------------------------
; mat_dir: R0=base, R1=cols, R2=fila, R3=col -> R0=base + fila*cols + col
; ---------------------------------------------------------------------
mat_dir:        Push        R4
                Copiar      R4, R2
                Mult        R4, R1
                Sumar       R4, R3
                Sumar       R0, R4
                Pop         R4
                Ret

; ---------------------------------------------------------------------
; mat_obtener: R0=base, R1=cols, R2=fila, R3=col -> R0=A[fila][col]
; ---------------------------------------------------------------------
mat_obtener:    Push        R4
                Copiar      R4, R2
                Mult        R4, R1
                Sumar       R4, R3
                Sumar       R4, R0
                CargarIndR  R0, R4
                Pop         R4
                Ret

; ---------------------------------------------------------------------
; mat_asignar: R0=base, R1=cols, R2=fila, R3=col, R4=val -> A[fila][col]=val
; ---------------------------------------------------------------------
mat_asignar:    Push        R5
                Copiar      R5, R2
                Mult        R5, R1
                Sumar       R5, R3
                Sumar       R5, R0
                AlmacenarIndR R4, R5
                Pop         R5
                Ret

; ---------------------------------------------------------------------
; mat_recorrer_filas: recorre A(filas x cols) por filas (i=0..filas-1,
; j=0..cols-1). Si R3=dest != 0, copia la secuencia lineal a RAM[dest..].
; Retorna R0 = suma total de los elementos visitados.
; ---------------------------------------------------------------------
mat_recorrer_filas:
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                Push        R6
                CargarValor R4, 0               ; suma = 0
                CmpInm      R1, 0
                SaltarSiMenorIgual mat_rf_fin
                CmpInm      R2, 0
                SaltarSiMenorIgual mat_rf_fin
mat_rf_fila:    Copiar      R5, R2              ; cols_rem = cols
mat_rf_col:     CargarIndR  R6, R0
                Sumar       R4, R6
                CmpInm      R3, 0
                SaltarSiCero mat_rf_sin_d
                AlmacenarIndR R6, R3
                SumarInm    R3, 1
mat_rf_sin_d:   SumarInm    R0, 1
                RestarInm   R5, 1
                SaltarSiPos mat_rf_col
                RestarInm   R1, 1
                SaltarSiPos mat_rf_fila
mat_rf_fin:     Copiar      R0, R4
                Pop         R6
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Ret

; ---------------------------------------------------------------------
; mat_recorrer_cols: recorre A(filas x cols) por columnas (j=0..cols-1,
; i=0..filas-1). Si R3=dest != 0, copia la secuencia lineal a RAM[dest..].
; Retorna R0 = suma total de los elementos visitados.
; ---------------------------------------------------------------------
mat_recorrer_cols:
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                Push        R6
                CargarValor R4, 0               ; suma = 0
                CmpInm      R1, 0
                SaltarSiMenorIgual mat_rc_fin
                CmpInm      R2, 0
                SaltarSiMenorIgual mat_rc_fin
                Copiar      R6, R2              ; cols_rem = cols
mat_rc_col:     Push        R1                  ; guardar filas
                Push        R6                  ; guardar cols_rem
                Copiar      R5, R0              ; ptr = col_ptr
mat_rc_fila:    CargarIndR  R6, R5
                Sumar       R4, R6
                CmpInm      R3, 0
                SaltarSiCero mat_rc_sin_d
                AlmacenarIndR R6, R3
                SumarInm    R3, 1
mat_rc_sin_d:   Sumar       R5, R2              ; ptr += cols (siguiente fila)
                RestarInm   R1, 1
                SaltarSiPos mat_rc_fila
                Pop         R6                  ; restaurar cols_rem
                Pop         R1                  ; restaurar filas
                SumarInm    R0, 1               ; col_ptr++
                RestarInm   R6, 1
                SaltarSiPos mat_rc_col
mat_rc_fin:     Copiar      R0, R4
                Pop         R6
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Ret

; ---------------------------------------------------------------------
; mat_transponer: R0=src, R1=dest, R2=filas, R3=cols -> dest = src^T
; (dest debe ser un bloque distinto de src)
; ---------------------------------------------------------------------
mat_transponer: Push        R0
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Copiar      R4, R1              ; dest
                Copiar      R1, R2              ; filas
                Copiar      R2, R3              ; cols
                Copiar      R3, R4              ; dest
                Llamar      mat_recorrer_cols
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Pop         R0
                Ret

; ---------------------------------------------------------------------
; mat_multiplicar: C = A * B
;   R0 = A (filas_A x cols_A)
;   R1 = B (cols_A x cols_B)
;   R2 = C (filas_A x cols_B, distinto de A y B)
;   R3 = filas_A (M), R4 = cols_A (K), R5 = cols_B (N)
; Todos los parametros e indices intermedios se preservan en pila (R7).
; ---------------------------------------------------------------------
mat_multiplicar:
                Push        R0                  ; [R7+6] = base_A
                Push        R1                  ; [R7+5] = base_B
                Push        R2                  ; [R7+4] = base_C
                Push        R3                  ; [R7+3] = M (filas_A)
                Push        R4                  ; [R7+2] = K (cols_A)
                Push        R5                  ; [R7+1] = N (cols_B)
                Push        R6                  ; [R7+0] = R6 guardado
                CmpInm      R3, 0
                SaltarSiMenorIgual mat_mul_fin
                CmpInm      R4, 0
                SaltarSiMenorIgual mat_mul_fin
                CmpInm      R5, 0
                SaltarSiMenorIgual mat_mul_fin
                Copiar      R1, R0              ; ptr_A_row = base_A (R2 ya es base_C)
                CargarValor R0, 0               ; i = 0
mat_mul_i:      CargarValor R3, 0               ; j = 0
mat_mul_j:      Push        R0                  ; guarda i          (offsets +4)
                Push        R1                  ; guarda ptr_A_row
                Push        R2                  ; guarda ptr_C
                Push        R3                  ; guarda j
                Copiar      R0, R1              ; ptr_A = ptr_A_row
                Copiar      R5, R7
                SumarInm    R5, 9
                CargarIndR  R1, R5              ; base_B
                Sumar       R1, R3              ; ptr_B = base_B + j
                Copiar      R5, R7
                SumarInm    R5, 6
                CargarIndR  R3, R5              ; rem_k = K
                Copiar      R5, R7
                SumarInm    R5, 5
                CargarIndR  R4, R5              ; stride_B = N
                CargarValor R2, 0               ; sum = 0
mat_mul_k:      CargarIndR  R5, R0
                CargarIndR  R6, R1
                Mult        R5, R6
                Sumar       R2, R5
                SumarInm    R0, 1               ; ptr_A++
                Sumar       R1, R4              ; ptr_B += N
                RestarInm   R3, 1
                SaltarSiPos mat_mul_k
                Pop         R3                  ; j
                Pop         R4                  ; ptr_C
                AlmacenarIndR R2, R4            ; C[i][j] = sum
                SumarInm    R4, 1               ; ptr_C++
                Copiar      R2, R4
                Pop         R1                  ; ptr_A_row
                Pop         R0                  ; i
                SumarInm    R3, 1               ; j++
                Copiar      R5, R7
                SumarInm    R5, 1
                CargarIndR  R6, R5              ; N
                Comparar    R3, R6
                SaltarSiMenor mat_mul_j
                Copiar      R5, R7
                SumarInm    R5, 2
                CargarIndR  R6, R5              ; K
                Sumar       R1, R6              ; ptr_A_row += K
                SumarInm    R0, 1               ; i++
                Copiar      R5, R7
                SumarInm    R5, 3
                CargarIndR  R6, R5              ; M
                Comparar    R0, R6
                SaltarSiMenor mat_mul_i
mat_mul_fin:    Pop         R6
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Pop         R0
                Ret

; ---------------------------------------------------------------------
; mat_sumar: C = A + B
;   R0 = A, R1 = B, R2 = C, R3 = filas, R4 = cols
; ---------------------------------------------------------------------
mat_sumar:      Push        R0
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                Push        R6
                CmpInm      R3, 0
                SaltarSiMenorIgual mat_sum_fin
                CmpInm      R4, 0
                SaltarSiMenorIgual mat_sum_fin
                Mult        R3, R4              ; total = filas * cols
mat_sum_bucle:  CargarIndR  R5, R0
                CargarIndR  R6, R1
                Sumar       R5, R6
                AlmacenarIndR R5, R2
                SumarInm    R0, 1
                SumarInm    R1, 1
                SumarInm    R2, 1
                RestarInm   R3, 1
                SaltarSiPos mat_sum_bucle
mat_sum_fin:    Pop         R6
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Pop         R0
                Ret

; ---------------------------------------------------------------------
; mat_mult_vector: y = A * x
;   R0 = A (filas x cols), R1 = x (cols), R2 = y (filas),
;   R3 = filas, R4 = cols
; ---------------------------------------------------------------------
mat_mult_vector:
                Push        R0                  ; [R7+6] = base_A
                Push        R1                  ; [R7+5] = base_x
                Push        R2                  ; [R7+4] = base_y
                Push        R3                  ; [R7+3] = filas
                Push        R4                  ; [R7+2] = cols
                Push        R5                  ; [R7+1]
                Push        R6                  ; [R7+0]
                CmpInm      R3, 0
                SaltarSiMenorIgual mat_mv_fin
                CmpInm      R4, 0
                SaltarSiMenorIgual mat_mv_fin
mat_mv_i:       Push        R3                  ; guarda filas_rem (offsets +1)
                Copiar      R5, R7
                SumarInm    R5, 6
                CargarIndR  R1, R5              ; ptr_x = base_x
                Copiar      R5, R7
                SumarInm    R5, 3
                CargarIndR  R4, R5              ; rem_k = cols
                CargarValor R3, 0               ; sum = 0
mat_mv_k:       CargarIndR  R5, R0
                CargarIndR  R6, R1
                Mult        R5, R6
                Sumar       R3, R5
                SumarInm    R0, 1               ; ptr_A++
                SumarInm    R1, 1               ; ptr_x++
                RestarInm   R4, 1
                SaltarSiPos mat_mv_k
                AlmacenarIndR R3, R2            ; *ptr_y = sum
                SumarInm    R2, 1               ; ptr_y++
                Pop         R3                  ; filas_rem
                RestarInm   R3, 1
                SaltarSiPos mat_mv_i
mat_mv_fin:     Pop         R6
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Pop         R0
                Ret

; ---------------------------------------------------------------------
; mat_identidad: R0=base, R1=n -> inicializa la matriz identidad I_n
; ---------------------------------------------------------------------
mat_identidad:  Push        R0
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                CmpInm      R1, 0
                SaltarSiMenorIgual mat_id_fin
                Copiar      R5, R0              ; ptr = base
                CargarValor R2, 0               ; i = 0
mat_id_i:       CargarValor R3, 0               ; j = 0
mat_id_j:       CargarValor R4, 0
                Comparar    R2, R3
                SaltarSiNoCero mat_id_pon
                CargarValor R4, 1
mat_id_pon:     AlmacenarIndR R4, R5
                SumarInm    R5, 1
                SumarInm    R3, 1
                Comparar    R3, R1
                SaltarSiMenor mat_id_j
                SumarInm    R2, 1
                Comparar    R2, R1
                SaltarSiMenor mat_id_i
mat_id_fin:     Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Pop         R0
                Ret

; ---------------------------------------------------------------------
; mat_imprimir: R0=base, R1=filas, R2=cols -> imprime fila por fila
; ---------------------------------------------------------------------
mat_imprimir:   Push        R0
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                CmpInm      R1, 0
                SaltarSiMenorIgual mat_imp_fin
                CmpInm      R2, 0
                SaltarSiMenorIgual mat_imp_fin
                Copiar      R3, R0              ; ptr = base
                Copiar      R4, R1              ; filas_rem = filas
mat_imp_fila:   CargarValor R0, 124             ; '|'
                Almacenar   R0, MAT_PANTALLA_CAR
                CargarValor R0, 32              ; ' '
                Almacenar   R0, MAT_PANTALLA_CAR
                Copiar      R5, R2              ; cols_rem = cols
mat_imp_col:    CargarIndR  R0, R3
                Llamar      mat_imp_entero
                CargarValor R0, 32              ; ' '
                Almacenar   R0, MAT_PANTALLA_CAR
                SumarInm    R3, 1
                RestarInm   R5, 1
                SaltarSiPos mat_imp_col
                CargarValor R0, 124             ; '|'
                Almacenar   R0, MAT_PANTALLA_CAR
                CargarValor R0, 10              ; '\n'
                Almacenar   R0, MAT_PANTALLA_CAR
                RestarInm   R4, 1
                SaltarSiPos mat_imp_fila
mat_imp_fin:    Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Pop         R0
                Ret

; mat_imp_entero (interna): imprime entero con signo R0 sin depender de fpu.asm
mat_imp_entero: Push        R0
                Push        R1
                Push        R2
                Push        R3
                Push        R4
                Push        R5
                CargarValor R3, 0
                CargarValor R5, 10
                CmpInm      R0, 0
                SaltarSiMayorIgual mat_ie_bucle
                CargarValor R4, 45              ; '-'
                Almacenar   R4, MAT_PANTALLA_CAR
                Copiar      R1, R0
                Div         R1, R5
                Copiar      R2, R1
                Mult        R2, R5
                Copiar      R4, R0
                Restar      R4, R2
                Neg         R4
                Push        R4
                SumarInm    R3, 1
                Copiar      R0, R1
                Neg         R0
                CmpInm      R0, 0
                SaltarSiCero mat_ie_pop
mat_ie_bucle:   Copiar      R1, R0
                Div         R1, R5
                Copiar      R2, R1
                Mult        R2, R5
                Copiar      R4, R0
                Restar      R4, R2
                Push        R4
                SumarInm    R3, 1
                Copiar      R0, R1
                CmpInm      R0, 0
                SaltarSiNoCero mat_ie_bucle
mat_ie_pop:     Pop         R4
                SumarInm    R4, 48
                Almacenar   R4, MAT_PANTALLA_CAR
                RestarInm   R3, 1
                SaltarSiPos mat_ie_pop
                Pop         R5
                Pop         R4
                Pop         R3
                Pop         R2
                Pop         R1
                Pop         R0
                Ret
