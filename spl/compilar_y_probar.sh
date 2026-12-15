#!/bin/bash
# Compila los modulos del SPL del DJ-64 (Talleres 01 y 02) y ejecuta los
# escenarios de prueba documentados en la experimentacion de cada taller:
#   1. Preprocesador:   #include anidado y #define; inclusion circular; errores;
#                       guarda de inclusion (un archivo pedido 3 veces se copia 1).
#   2. Ensamblador:     7 programas de las Tareas 10 y 17, comparados palabra
#                       por palabra con el ensamblador de Python; errores.
#   3. Enlazador de varios modulos (capacidad opcional, fuera del flujo
#                       principal): raiz_mod y brun_mod enlazados con fpu.obj,
#                       cargados en dos LAD distintas y ejecutados en el
#                       emulador; errores de enlace y modulo objeto mal formado.
#   4. Analizador lexico: tres programas DJL (tokens, tabla de simbolos y
#                       tabla de constantes) y un programa con errores.
#   5. SPL completo, flujo principal (./spl.sh): raiz y brun unidos con la
#                       FPU en un solo .obj sin ;G ni ;X, cargados y
#                       ejecutados; guarda de inclusion en ensamblador.
#   6. Compilador de DJL (Taller 02): siete programas compilados, ensamblados,
#                       cargados y ejecutados, con la pantalla comparada
#                       caracter por caracter con los mismos algoritmos en
#                       Python (pruebas/compilador/referencia.py); prueba de
#                       escritorio de euclides.djl; tabla de simbolos;
#                       errores lexicos, sintacticos y semanticos; gramatica
#                       E-BNF completa (gramatica/verificar_ebnf.py).
#   7. Actores (proyecto): red entre dos maquinas (core/pruebas_red.py) y los
#                       escenarios de pruebas/actores en dos emuladores
#                       (pruebas/actores/verificar_actores.py).
# Uso: ./compilar_y_probar.sh   (desde la carpeta spl/ o desde cualquier otra)
cd "$(dirname "$0")" || exit 1
PY=${PY:-python3}
S=salidas
# Fase 1: las pruebas por componente viven en la raiz, en ../pruebas/.
PR=../pruebas
# Fase 3: los ejemplos del SPL/DJL se agruparon por ejemplo en
# ../ejemplos/spl/<n>/ (cadena limpia: .djl/.pp.djl/.asm/.pp.asm/.obj/.hex/.lst)
# y las librerias del SPL en ../ejemplos/spl/_lib/ (djl.asm, fpu.asm, vectores,
# matrices, matematicas.djl). Los artefactos de VERIFICACION (.txt/.err/
# .python.txt/.escritorio) siguen siendo regenerables bajo salidas/.
EJ=../ejemplos/spl
LIB=../ejemplos/spl/_lib
mkdir -p $S
fallos=0
titulo() { echo; echo "########## $1"; }
ok()     { if [ "$1" -eq 0 ]; then echo "---------- OK"; else echo "---------- FALLA"; fallos=$((fallos + 1)); fi; }
espera_error() { if [ "$1" -ne 0 ]; then echo "---------- OK (se detecto el error, codigo de salida $1)"; else echo "---------- FALLA (no se detecto el error)"; fallos=$((fallos + 1)); fi; }
igual()  { if diff -q "$1" "$2" > /dev/null; then echo "---------- $3: OK"; else echo "---------- FALLA ($3)"; fallos=$((fallos + 1)); fi; }
sin_gx() {
	local n
	n=$(grep -c '^;[GX]' "$1")
	if [ "$n" -eq 0 ]; then echo "---------- $1 sin registros ;G ni ;X: OK"
	else echo "---------- FALLA ($1 tiene $n registros ;G/;X)"; fallos=$((fallos + 1)); fi
}

echo "== Compilando los modulos con flex y gcc"
for m in preprocesador ensamblador enlazador lexico; do
	flex -o $m.yy.c $m.l || exit 1
	gcc -Wall -Wextra -O2 $m.yy.c -o $m || exit 1
	echo "   $m.l -> ./$m"
done
echo "== Compilando el compilador de DJL con bison, flex y gcc"
bison -d -Wall -o compilador.tab.c compilador.y || exit 1
flex -o lexico.yy.c lexico.l || exit 1
gcc -Wall -Wextra -O2 -DCOMPILADOR -o compilador compilador.tab.c lexico.yy.c semantico.c generador.c || exit 1
echo "   compilador.y + lexico.l + semantico.c + generador.c -> ./compilador"
flex -o lexico.yy.c lexico.l && gcc -Wall -Wextra -O2 lexico.yy.c -o lexico || exit 1   # ./lexico del Taller 01

# ---------------------------------------------------------------- 1
titulo "1a. Preprocesador: heron.djl (#include de matematicas.djl y #define)"
./preprocesador -I $LIB $EJ/heron/heron.djl $S/heron.pp.djl; ok $?
head -12 $S/heron.pp.djl

titulo "1b. Preprocesador: inclusion circular (ciclo_a.djl -> ciclo_b.djl -> ciclo_a.djl)"
./preprocesador $PR/preprocesador/ciclo_a.djl $S/ciclo_a.pp.djl; espera_error $?

titulo "1c. Preprocesador: archivo inexistente, directiva desconocida y redefinicion"
./preprocesador $PR/preprocesador/errores.djl $S/errores.pp.djl; espera_error $?
cat $S/errores.pp.djl

titulo "1d. Preprocesador: guarda de inclusion (matematicas.djl se pide 3 veces y se copia 1)"
./preprocesador $PR/preprocesador/guarda.djl $S/guarda.pp.djl; ok $?
n=$(grep -c "float abs_f" $S/guarda.pp.djl)
if [ "$n" -eq 1 ]; then echo "---------- abs_f se define una sola vez en $S/guarda.pp.djl: OK"
else echo "---------- FALLA (abs_f se define $n veces)"; fallos=$((fallos + 1)); fi

# ---------------------------------------------------------------- 2
titulo "2a. Ensamblador: programas de las Tareas 10 y 11"
for p in fibonacci busqueda factorial perifericos raiz brun; do
	./preprocesador -I $LIB programas/$p.asm $S/$p.pp.asm 2>/dev/null &&
	./ensamblador $S/$p.pp.asm $S/$p.obj || fallos=$((fallos + 1))
done
# fpu.asm es libreria (Fase 3: vive en ejemplos/spl/_lib/); se ensambla aparte
# para la comparacion de 2b y el enlazador de 3.
./preprocesador -I $LIB $LIB/fpu.asm $S/fpu.pp.asm 2>/dev/null &&
	./ensamblador $S/fpu.pp.asm $S/fpu.obj || fallos=$((fallos + 1))
for p in raiz_mod brun_mod; do                    # solo para la prueba del enlazador (3)
	./preprocesador -I $LIB $PR/enlazador/$p.asm $S/$p.pp.asm 2>/dev/null &&
	./ensamblador $S/$p.pp.asm $S/$p.obj || fallos=$((fallos + 1))
done

titulo "2b. Ensamblador: comparacion con el ensamblador de la Tarea 10 (Python)"
$PY $PR/ensamblador/verificar.py ensamblador fibonacci busqueda factorial perifericos raiz brun fpu; ok $?

titulo "2c. Ensamblador: programa con errores ($PR/ensamblador/asm/errores.asm)"
./ensamblador $PR/ensamblador/asm/errores.asm $S/errores.obj; espera_error $?

# ---------------------------------------------------------------- 3
# Capacidad opcional, fuera del flujo principal: modulos ensamblados por
# separado (.externo / .global) y unidos por el enlazador con ;G y ;X.
titulo "3a. Enlazador de varios modulos (opcional): raiz_mod.obj + fpu.obj, LAD = 1000"
./enlazador -o $S/raiz_enlazado.obj -l 1000 -x $S/raiz_1000.hex $S/raiz_mod.obj $S/fpu.obj; ok $?
$PY $PR/ensamblador/verificar.py cargador $S/raiz_enlazado.obj $S/raiz_1000.hex 1000 || fallos=$((fallos + 1))
echo "---------- pantalla del DJ-64"
$PY correr_dj64.py $S/raiz_1000.hex | tee $S/raiz_1000.txt

titulo "3b. El mismo programa cargado en LAD = 5000"
./enlazador -o $S/raiz_enlazado.obj -l 5000 -x $S/raiz_5000.hex $S/raiz_mod.obj $S/fpu.obj > /dev/null
$PY $PR/ensamblador/verificar.py cargador $S/raiz_enlazado.obj $S/raiz_5000.hex 5000 || fallos=$((fallos + 1))
$PY correr_dj64.py $S/raiz_5000.hex > $S/raiz_5000.txt
igual $S/raiz_1000.txt $S/raiz_5000.txt "misma pantalla que con LAD = 1000"

titulo "3c. Enlazador de varios modulos (opcional): brun_mod.obj (LIMITE = 10000) + fpu.obj, LAD = 1000"
./enlazador -o $S/brun_enlazado.obj -l 1000 -x $S/brun_1000.hex $S/brun_mod.obj $S/fpu.obj; ok $?
$PY $PR/ensamblador/verificar.py cargador $S/brun_enlazado.obj $S/brun_1000.hex 1000 || fallos=$((fallos + 1))
echo "---------- pantalla del DJ-64"
$PY correr_dj64.py $S/brun_1000.hex | tee $S/brun_1000.txt

titulo "3d. Enlazador: referencias externas sin resolver (raiz_mod.obj solo)"
./enlazador -o $S/x.obj $S/raiz_mod.obj 2> $S/enlace_errores.txt; rc=$?
head -4 $S/enlace_errores.txt; echo "   ... ($(wc -l < $S/enlace_errores.txt) lineas de error en total)"
espera_error $rc

titulo "3e. Enlazador: simbolo global definido dos veces (fpu.obj + fpu.obj)"
./enlazador -o $S/x.obj $S/raiz_mod.obj $S/fpu.obj $S/fpu.obj 2> $S/enlace_errores.txt; rc=$?
head -3 $S/enlace_errores.txt; echo "   ... ($(wc -l < $S/enlace_errores.txt) lineas de error en total)"
espera_error $rc

titulo "3f. Enlazador: modulo objeto mal formado ($PR/enlazador/obj/malo.obj)"
./enlazador -o $S/x.obj $PR/enlazador/obj/malo.obj; espera_error $?
rm -f $S/x.obj

# ---------------------------------------------------------------- 4
# heron es ejemplo del SPL (Fase 3: ejemplos/spl/heron/) e incluye matematicas.djl
# (en _lib/); matrices y estudiantes son las variantes lexicas del Taller 01 que
# siguen en pruebas/djl/.
for p in heron matrices estudiantes; do
	titulo "4. Analizador lexico: $p.djl (preprocesado)"
	if [ "$p" = heron ]; then
		./preprocesador -I $LIB $EJ/heron/heron.djl $S/heron.pp.djl 2>/dev/null
	else
		./preprocesador pruebas/djl/$p.djl $S/$p.pp.djl 2>/dev/null
	fi
	./lexico $S/$p.pp.djl $S/$p.tok > $S/$p.lex; ok $?
	sed -n 3,12p $S/$p.lex; echo "  ..."; sed -n '/^TABLA DE SIMBOLOS/,$p' $S/$p.lex
done

titulo "4d. Analizador lexico: programa con errores ($PR/lexico/errores.djl)"
./lexico $PR/lexico/errores.djl > $S/errores.lex 2>/dev/null; espera_error $?
grep "ERROR  " $S/errores.lex

# ---------------------------------------------------------------- 5
# Flujo principal: ./spl.sh une el programa con sus librerias (#include),
# quita .global y .externo y produce UN solo .obj sin ;G ni ;X, que el
# cargador pone en memoria. Para comparar, antes se carga el .obj de 2a,
# que es el del flujo anterior (con registros ;G).
flujo_principal() {    # $1: letra de la prueba, $2: programa
	./enlazador -o $S/anterior.obj -l 1000 -x $S/anterior.hex $S/$2.obj > /dev/null
	titulo "5$1. SPL completo (flujo principal): ./spl.sh -e programas/$2.asm, con #include \"fpu.asm\""
	./spl.sh -o $S -e programas/$2.asm > $S/$2.txt; ok $?
	echo "---------- pantalla del DJ-64"
	cat $S/$2.txt
	sin_gx $S/$2.obj
	igual $S/$2.hex $S/anterior.hex "imagen .hex identica a la del flujo anterior (.obj con ;G)"
	rm -f $S/anterior.obj $S/anterior.hex
}
flujo_principal a raiz
igual $S/raiz.txt $S/raiz_1000.txt "misma pantalla que con la FPU enlazada como modulo aparte (3a)"
flujo_principal b brun

titulo "5c. El raiz.obj del flujo principal en el Cargador oficial de core/dj64 y en la GUI"
$PY $PR/ensamblador/verificar.py cargador $S/raiz.obj $S/raiz.hex 1000 || fallos=$((fallos + 1))
$PY correr_dj64.py $S/raiz.obj 3000 > $S/raiz_3000.txt; ok $?
igual $S/raiz_3000.txt $S/raiz.txt "raiz.obj cargado directo con LAD = 0x3000 da la misma pantalla"

titulo "5d. Guarda de inclusion en ensamblador: doble_inclusion.asm pide fpu.asm dos veces"
./spl.sh -o $S -e $PR/ensamblador/asm/doble_inclusion.asm > $S/doble_inclusion.txt; ok $?
echo "---------- pantalla del DJ-64"
cat $S/doble_inclusion.txt

# ---------------------------------------------------------------- 6
# Taller 02: el compilador de DJL. ./spl.sh compila el .djl a ensamblador y
# sigue el flujo principal (5) hasta ejecutarlo en el DJ-64; lo que el
# programa lee con read sale de ejemplos/spl/<programa>/<programa>.entrada.
# Fase 3: la fuente y la CADENA LIMPIA del ejemplo (.pp.djl/.asm/.pp.asm/.obj/
# .hex/.lst) viven en ejemplos/spl/<p>/ y ahi las escribe spl.sh (-o). Los
# artefactos de VERIFICACION (.txt pantalla, .err, .python.txt, .escritorio,
# errores_*.txt) son regenerables y se quedan en salidas/compilador/.
SC=$S/compilador
mkdir -p $SC $SC/taller01
for p in euclides estadistica matrices estudiantes primos recursion mcd; do
	e=$EJ/$p/$p.entrada; [ -f $e ] || e=/dev/null
	titulo "6a. Compilador DJL: ./spl.sh -e $EJ/$p/$p.djl < $e"
	./spl.sh -o $EJ/$p -e $EJ/$p/$p.djl < $e > $SC/$p.txt 2> $SC/$p.err; ok $?
	grep "^compilador:\|instrucciones ejecutadas" $SC/$p.err
	echo "---------- pantalla del DJ-64"
	cat $SC/$p.txt
	$PY $PR/compilador/referencia.py $p < $e > $SC/$p.python.txt
	igual $SC/$p.txt $SC/$p.python.txt "pantalla identica a la del mismo algoritmo en Python"
done

titulo "6b. Programas DJL del Taller 01: heron (ejemplos/spl, con #include) y matrices (pruebas/djl)"
./spl.sh -o $EJ/heron -e $EJ/heron/heron.djl < /dev/null 2> /dev/null; ok $?
./spl.sh -o $SC/taller01 -e pruebas/djl/matrices.djl < /dev/null 2> /dev/null; ok $?

titulo "6c. Prueba de escritorio (-d) del analisis sintactico de euclides.djl"
./preprocesador $EJ/euclides/euclides.djl $SC/euclides.pp.djl 2> /dev/null
./compilador -d $SC/euclides.pp.djl -o $SC/euclides.asm > $SC/euclides.escritorio; ok $?
sed -n 1,25p $SC/euclides.escritorio; echo "  ..."; tail -4 $SC/euclides.escritorio
if tail -1 $SC/euclides.escritorio | grep -q aceptar; then echo "---------- la gramatica acepta euclides.djl: OK"
else echo "---------- FALLA (euclides.djl no fue aceptado)"; fallos=$((fallos + 1)); fi

titulo "6d. Tabla de simbolos del compilador (-t) de euclides.djl"
./compilador -t $SC/euclides.pp.djl -o $SC/euclides.asm; ok $?

titulo "6e. Errores semanticos (pruebas/compilador/errores_semanticos.djl): 20 errores y 1 aviso"
./compilador $PR/compilador/errores_semanticos.djl -o $SC/x.asm 2> $SC/errores_semanticos.txt; rc=$?
cat $SC/errores_semanticos.txt; espera_error $rc
n=$(grep -c "error semantico" $SC/errores_semanticos.txt)
if [ "$n" -eq 20 ]; then echo "---------- se informaron los 20 errores semanticos: OK"
else echo "---------- FALLA (se informaron $n errores semanticos, no 20)"; fallos=$((fallos + 1)); fi

titulo "6f. Errores sintacticos (pruebas/compilador/errores_sintacticos.djl): uno por linea, sin cascada"
./compilador $PR/compilador/errores_sintacticos.djl -o $SC/x.asm 2> $SC/errores_sintacticos.txt; rc=$?
cat $SC/errores_sintacticos.txt; espera_error $rc
n=$(grep -c "error sintactico" $SC/errores_sintacticos.txt)
if [ "$n" -eq 7 ]; then echo "---------- se informaron los 7 errores sintacticos: OK"
else echo "---------- FALLA (se informaron $n errores sintacticos, no 7)"; fallos=$((fallos + 1)); fi

titulo "6g. Errores lexicos en el compilador ($PR/lexico/errores.djl, el del Taller 01)"
./compilador $PR/lexico/errores.djl -o $SC/x.asm 2> $SC/errores_compilador.txt; rc=$?
tail -3 $SC/errores_compilador.txt; espera_error $rc
rm -f $SC/x.asm

titulo "6h. Gramatica E-BNF (gramatica/djl.ebnf): cada no terminal definido y alcanzable"
$PY $PR/gramatica/verificar_ebnf.py $PR/gramatica/djl.ebnf; ok $?

titulo "6i. Bordes de los 64 bits (limites.djl) y falta de pila (sin_pila.djl, local_enorme.djl)"
./spl.sh -o $EJ/limites -e $EJ/limites/limites.djl > $SC/limites.txt 2> $SC/limites.err; ok $?
cat $SC/limites.txt
igual $SC/limites.txt $EJ/limites/limites.esperado "el entero mas pequeno se calcula y se muestra bien"
for p in sin_pila local_enorme; do
	./spl.sh -o $EJ/$p -e $EJ/$p/$p.djl > $SC/$p.txt 2> $SC/$p.err
	if grep -q "se acabo la pila" $SC/$p.txt; then echo "---------- $p.djl se detiene con el mensaje de falta de pila: OK"
	else echo "---------- FALLA ($p.djl no informo la falta de pila)"; fallos=$((fallos + 1)); fi
done

# ---------------------------------------------------------------- 7
titulo "7a. Red entre dos maquinas DJ-64 (core/pruebas_red.py)"
$PY $PR/red/pruebas_red.py; ok $?

titulo "7b. Actores: escenarios en dos maquinas (pruebas/actores/verificar_actores.py)"
$PY $PR/actores/verificar_actores.py 2; ok $?

echo
echo "== Pruebas que fallaron: $fallos"
[ "$fallos" -eq 0 ]
