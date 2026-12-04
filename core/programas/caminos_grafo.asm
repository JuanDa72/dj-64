; =====================================================================
;  caminos_grafo.asm - Problema 2 (Fase 5 / Tarea 29):
;  Conteo de caminos de longitud K en un grafo dirigido mediante
;  potencias de su matriz de adyacencia (A^K), recorridos por filas y
;  columnas, producto matriz-vector y ordenamiento de alcanzabilidad.
; =====================================================================

#define N_NODOS 4

.equ PANTALLA_CAR, 0xFFFF0010

inicio:     Lea         R0, txt_titulo
            Llamar      cg_imp_texto

            ; 1. Inicializar mat_res = I_N
            Lea         R0, mat_res
            Cargar      R1, n_nodos
            Llamar      mat_identidad

            ; 2. Calcular A^K iterativamente (pasos = k_pasos)
            Cargar      R4, k_pasos
cg_bucle_k: CmpInm      R4, 0
            SaltarSiMenorIgual cg_fin_pot
            Lea         R0, mat_res
            Lea         R1, mat_ady
            Lea         R2, mat_tmp
            Cargar      R3, n_nodos
            Push        R4
            Cargar      R4, n_nodos
            Cargar      R5, n_nodos
            Llamar      mat_multiplicar         ; mat_tmp = mat_res * mat_ady
            Pop         R4
            ; Copiar mat_tmp -> mat_res usando mat_recorrer_filas
            Lea         R0, mat_tmp
            Cargar      R1, n_nodos
            Cargar      R2, n_nodos
            Lea         R3, mat_res
            Llamar      mat_recorrer_filas
            RestarInm   R4, 1
            Saltar      cg_bucle_k

cg_fin_pot: Lea         R0, txt_ak
            Llamar      cg_imp_texto
            Lea         R0, mat_res
            Cargar      R1, n_nodos
            Cargar      R2, n_nodos
            Llamar      mat_imprimir

            ; 3. Recorrido por filas y columnas de A^K
            Lea         R0, mat_res
            Cargar      R1, n_nodos
            Cargar      R2, n_nodos
            Lea         R3, rec_filas
            Llamar      mat_recorrer_filas
            Almacenar   R0, total_filas

            Lea         R0, mat_res
            Cargar      R1, n_nodos
            Cargar      R2, n_nodos
            Lea         R3, rec_cols
            Llamar      mat_recorrer_cols
            Almacenar   R0, total_cols

            ; 4. Caminos de longitud K desde cada nodo: salidas = A^K * unos
            Lea         R0, mat_res
            Lea         R1, vec_unos
            Lea         R2, vec_salidas
            Cargar      R3, n_nodos
            Cargar      R4, n_nodos
            Llamar      mat_mult_vector

            Lea         R0, txt_sal
            Llamar      cg_imp_texto
            Lea         R0, vec_salidas
            Cargar      R1, n_nodos
            Llamar      vec_imprimir

            ; 5. Copiar salidas a ranking y ordenar con MergeSort
            Cargar      R1, n_nodos
            CargarValor R2, 0
cg_cop_rk:  Comparar    R2, R1
            SaltarSiMayorIgual cg_ord_rk
            Lea         R0, vec_salidas
            Llamar      vec_obtener             ; R0 = vec_salidas[R2]
            Copiar      R3, R0                  ; val = R0
            Lea         R0, vec_ranking
            Llamar      vec_asignar             ; vec_ranking[R2] = val
            SumarInm    R2, 1
            Saltar      cg_cop_rk

cg_ord_rk:  Lea         R0, vec_ranking
            Cargar      R1, n_nodos
            Llamar      vec_mergesort

            Lea         R0, txt_rk
            Llamar      cg_imp_texto
            Lea         R0, vec_ranking
            Cargar      R1, n_nodos
            Llamar      vec_imprimir

            ; Retornar en R0 el total de caminos
            Cargar      R0, total_filas
            Parar

cg_imp_texto:
            Push        R1
            Push        R2
            Copiar      R1, R0
cg_it_loop: CargarIndR  R2, R1
            CmpInm      R2, 0
            SaltarSiCero cg_it_fin
            Almacenar   R2, PANTALLA_CAR
            SumarInm    R1, 1
            Saltar      cg_it_loop
cg_it_fin:  Pop         R2
            Pop         R1
            Ret

.datos
n_nodos:    N_NODOS
k_pasos:    3
total_filas: 0
total_cols: 0
vec_unos:   1, 1, 1, 1
vec_salidas: 0, 0, 0, 0
vec_ranking: 0, 0, 0, 0
; Matriz de adyacencia 4x4 del grafo dirigido
mat_ady:    0, 1, 1, 0,  0, 0, 1, 1,  1, 0, 0, 1,  0, 1, 0, 0
mat_res:    0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0
mat_tmp:    0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0
rec_filas:  0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0
rec_cols:   0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0,  0, 0, 0, 0
txt_titulo: "=== Caminos en Grafo Dirigido (A^K) ===\n"
txt_ak:     "Matriz A^K:\n"
txt_sal:    "Caminos por nodo : "
txt_rk:     "Conteos ordenados: "

#include "matrices.asm"
#include "vectores.asm"
