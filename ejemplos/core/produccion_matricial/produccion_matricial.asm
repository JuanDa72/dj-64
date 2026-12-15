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

#define M_PROD 3
#define K_INS  4
#define P_PROV 3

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
m_prod:     M_PROD
k_ins:      K_INS
p_prov:     P_PROV
n_costos:   P_PROV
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

#include "matrices.asm"
#include "vectores.asm"
