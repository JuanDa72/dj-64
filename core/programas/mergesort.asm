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

#define N_INICIAL 9
#define POS_INS   4
#define VAL_INS   15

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
n_actual:   N_INICIAL
pos_ins:    POS_INS
val_ins:    VAL_INS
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

#include "vectores.asm"
