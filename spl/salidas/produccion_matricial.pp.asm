; =====================================================================
;  produccion_matricial.asm - Problema 3 (Fase 5 / Tarea 29):
;  Planificacion de costos de produccion con matrices y vectores:
;    - U (M_PROD x K_INS): consumo de materias primas por producto
;    - W (K_INS x P_PROV): precios unitarios por proveedor
;    - F (M_PROD x P_PROV): costos fijos de envio
;    - d (M_PROD): demanda de cada producto
;  Calcula C = U * W + F, transpone C^T, obtiene costos totales
;  por proveedor t = C^T * d, verifica con producto punto, inserta
;  un costo de contingencia, ordena con MergeSort y busca el optimo.
; =====================================================================





.equ PANTALLA_CAR, 0xFFFF0010

inicio:     Lea         R0, txt_titulo
            Llamar      pm_imp_texto

            ; 1. UW = U * W  (3x4 * 4x3 -> 3x3)
            Lea         R0, mat_U
            Lea         R1, mat_W
            Lea         R2, mat_UW
            Cargar      R3, m_prod
            Cargar      R4, k_ins
            Cargar      R5, p_prov
            Llamar      mat_multiplicar

            ; 2. C = UW + F
            Lea         R0, mat_UW
            Lea         R1, mat_F
            Lea         R2, mat_C
            Cargar      R3, m_prod
            Cargar      R4, p_prov
            Llamar      mat_sumar

            Lea         R0, txt_matc
            Llamar      pm_imp_texto
            Lea         R0, mat_C
            Cargar      R1, m_prod
            Cargar      R2, p_prov
            Llamar      mat_imprimir

            ; 3. Transponer C -> C_T (p_prov x m_prod)
            Lea         R0, mat_C
            Lea         R1, mat_CT
            Cargar      R2, m_prod
            Cargar      R3, p_prov
            Llamar      mat_transponer

            ; 4. t = C_T * d (costo total del lote para cada proveedor)
            Lea         R0, mat_CT
            Lea         R1, vec_d
            Lea         R2, vec_totales
            Cargar      R3, p_prov
            Cargar      R4, m_prod
            Llamar      mat_mult_vector

            Lea         R0, txt_tot
            Llamar      pm_imp_texto
            Lea         R0, vec_totales
            Cargar      R1, p_prov
            Llamar      vec_imprimir

            ; 5. Verificar proveedor 0 con producto punto directo (fila 0 de C_T . d)
            Lea         R0, mat_CT
            Lea         R1, vec_d
            Cargar      R2, m_prod
            Llamar      vec_producto_punto
            Almacenar   R0, pp_prov0

            ; 6. Insertar costo de contingencia al final y ordenar con MergeSort
            Lea         R0, vec_totales
            Cargar      R1, n_costos
            Cargar      R2, n_costos
            Cargar      R3, costo_contingencia
            Llamar      vec_insertar
            Almacenar   R0, n_costos

            Lea         R0, vec_totales
            Cargar      R1, n_costos
            Llamar      vec_mergesort

            Lea         R0, txt_ord
            Llamar      pm_imp_texto
            Lea         R0, vec_totales
            Cargar      R1, n_costos
            Llamar      vec_imprimir

            ; 7. Menor costo en indice 0 y busqueda binaria del costo contingencia
            Lea         R0, vec_totales
            Cargar      R1, n_costos
            CargarValor R2, 0
            Llamar      vec_obtener
            Almacenar   R0, costo_minimo

            Lea         R0, vec_totales
            Cargar      R1, n_costos
            Cargar      R2, costo_contingencia
            Llamar      vec_buscar_binaria
            Almacenar   R0, idx_contingencia

            Cargar      R0, costo_minimo
            Parar

pm_imp_texto:
            Push        R1
            Push        R2
            Copiar      R1, R0
pm_it_loop: CargarIndR  R2, R1
            CmpInm      R2, 0
            SaltarSiCero pm_it_fin
            Almacenar   R2, PANTALLA_CAR
            SumarInm    R1, 1
            Saltar      pm_it_loop
pm_it_fin:  Pop         R2
            Pop         R1
            Ret

.datos
m_prod:     3
k_ins:      4
p_prov:     3
n_costos:   3
costo_contingencia: 950
pp_prov0:   0
costo_minimo: 0
idx_contingencia: -1
; U (3x4): consumo de 4 insumos por 3 productos
mat_U:      2, 1, 0, 3,  1, 4, 2, 1,  3, 0, 5, 2
; W (4x3): precios por insumo para 3 proveedores
mat_W:      10, 12,  9,  5,  4,  6,  8,  7,  9,  3,  5,  4
; F (3x3): costos fijos por producto y proveedor
mat_F:      15, 10, 20,  12, 18, 10,  25, 15, 12
; d (3): demanda de produccion por producto
vec_d:      10, 5, 8
mat_UW:     0, 0, 0,  0, 0, 0,  0, 0, 0
mat_C:      0, 0, 0,  0, 0, 0,  0, 0, 0
mat_CT:     0, 0, 0,  0, 0, 0,  0, 0, 0
vec_totales: 0, 0, 0, 0
txt_titulo: "=== Planificacion Matricial de Produccion ===\n"
txt_matc:   "Matriz de costos C = U*W + F:\n"
txt_tot:    "Costos por proveedor: "
txt_ord:    "Costos ordenados    : "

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
