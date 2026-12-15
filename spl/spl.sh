#!/bin/bash
# =====================================================================
# spl.sh - ORQUESTADOR del SPL del DJ-64 (Talleres 01 y 02).
#
# Programas DJL (Taller 02): primero se compilan a ensamblador
#
#   programa.djl --preprocesador--> programa.pp.djl  #include y #define
#                --compilador-----> programa.asm     analisis lexico, sintactico,
#                                                    semantico y generacion de codigo
#
# y el programa.asm generado sigue el mismo camino que un programa en
# ensamblador (el .asm generado incluye "djl.asm", que trae la FPU).
#
# Une un programa en ensamblador con las librerias que incluye y produce
# UN SOLO modulo objeto autocontenido, sin registros ;G ni ;X. Despues lo
# carga en memoria y, si se pide, lo ejecuta en el emulador del DJ-64:
#
#   programa.asm --preprocesador--> programa.pp.asm  cada #include se copia una vez
#                --union----------> programa.pp.asm  sin .global ni .externo
#                --ensamblador----> programa.obj     H/D/C/R/E, sin ;G ni ;X
#                --cargador-------> programa.hex     imagen en memoria desde LAD
#                --DJ-64----------> pantalla         (solo con -e)
#
# Por que se quitan .global y .externo: sirven para ensamblar modulos por
# separado y unirlos despues con el enlazador (en el .obj, ;G exporta un
# simbolo y ;X pide uno de otro modulo). Aqui todas las librerias ya
# quedaron en el mismo texto, asi que el ensamblador ve todas las etiquetas
# y las resuelve el mismo. fpu.asm conserva sus .global porque el enlace de
# varios modulos se sigue probando aparte (pruebas/enlazador/).
# Las lineas quitadas quedan vacias para no mover la numeracion.
#
# Uso:  ./spl.sh [-l LAD] [-o carpeta] [-p decimales] [-e | -r [-t]] programa.djl|programa.asm
#   -l LAD      direccion de carga en hexadecimal (por omision 1000)
#   -o carpeta  donde se escriben los resultados (por omision salidas/)
#   -p N        decimales con que print muestra los float (DJL; por omision 6)
#   -e          ejecutar el programa en el emulador del DJ-64 (lo que el
#               programa lea con read sale de la entrada estandar)
#   -r          ejecutarlo en DOS maquinas DJ-64 unidas por la red (programas
#               con actores): cada linea sale con M1 | o M2 |, y la pantalla de
#               cada una queda en carpeta/programa.m1.txt y .m2.txt
#   -t          con -r: mostrar los paquetes que pasan por la red
# Los mensajes de cada etapa salen por la salida de errores; con -e, la
# salida estandar es solo la pantalla del DJ-64.
# =====================================================================
AQUI=$(cd "$(dirname "$0")" && pwd)
PY=${PY:-python3}
LAD=1000
SALIDA="$AQUI/salidas"
EJECUTAR=0
TRAZA=
DECIMALES=6

uso()   { echo "uso: $0 [-l LAD] [-o carpeta] [-p decimales] [-e | -r [-t]] programa.djl|programa.asm" >&2; exit 2; }
etapa() { echo "== $*" >&2; }
falla() { echo "spl.sh: $*" >&2; exit 1; }

while getopts "l:o:p:ert" op; do
	case $op in
		l) LAD=$OPTARG ;;
		o) SALIDA=$OPTARG ;;
		p) DECIMALES=$OPTARG ;;
		e) EJECUTAR=1 ;;
		r) EJECUTAR=2 ;;
		t) TRAZA=--traza ;;
		*) uso ;;
	esac
done
shift $((OPTIND - 1))
[ $# -eq 1 ] || uso
FUENTE=$1

[[ $LAD =~ ^[0-9A-Fa-f]+$ ]] || falla "la LAD debe ser un numero hexadecimal (se recibio '$LAD')"
[ -f "$FUENTE" ] || falla "no existe el archivo '$FUENTE'"
case "$FUENTE" in
	*.asm|*.djl) ;;
	*) falla "se esperaba un programa DJL (.djl) o en ensamblador (.asm): '$FUENTE'" ;;
esac

# compila con flex y gcc los modulos que falten o que cambiaron
for m in preprocesador ensamblador enlazador; do
	if [ ! -x "$AQUI/$m" ] || [ "$AQUI/$m.l" -nt "$AQUI/$m" ]; then
		etapa "Compilando $m.l"
		flex -o "$AQUI/$m.yy.c" "$AQUI/$m.l" &&
		gcc -Wall -Wextra -O2 "$AQUI/$m.yy.c" -o "$AQUI/$m" || falla "no se pudo compilar $m.l"
	fi
done
# el compilador de DJL (Taller 02): Bison + el lexico del Taller 01 en modo compilador
FUENTES_COMPILADOR="compilador.y lexico.l semantico.c generador.c djl.h"
compilar_compilador=0
[ -x "$AQUI/compilador" ] || compilar_compilador=1
for f in $FUENTES_COMPILADOR; do [ "$AQUI/$f" -nt "$AQUI/compilador" ] && compilar_compilador=1; done
if [ $compilar_compilador -eq 1 ]; then
	etapa "Compilando el compilador de DJL (bison + flex + gcc)"
	( cd "$AQUI" &&
	  bison -d -o compilador.tab.c compilador.y &&
	  flex -o lexico.yy.c lexico.l &&
	  gcc -Wall -Wextra -O2 -DCOMPILADOR -o compilador compilador.tab.c lexico.yy.c semantico.c generador.c ) ||
		falla "no se pudo compilar el compilador de DJL"
fi

mkdir -p "$SALIDA" || falla "no se puede crear la carpeta '$SALIDA'"
case "$FUENTE" in
	*.djl) NOMBRE=$(basename "$FUENTE" .djl) ;;
	*)     NOMBRE=$(basename "$FUENTE" .asm) ;;
esac
PP="$SALIDA/$NOMBRE.pp.asm"
OBJ="$SALIDA/$NOMBRE.obj"
HEX="$SALIDA/$NOMBRE.hex"

if [[ "$FUENTE" == *.djl ]]; then
	PPDJL="$SALIDA/$NOMBRE.pp.djl"
	ASM="$SALIDA/$NOMBRE.asm"
	etapa "0a. Preprocesador: $FUENTE -> $PPDJL"
	# Fase 3: las librerias DJL (p. ej. matematicas.djl) viven en ejemplos/spl/_lib/
	"$AQUI/preprocesador" -I "$AQUI/../ejemplos/spl/_lib" "$FUENTE" "$PPDJL" || falla "el preprocesador encontro errores"
	etapa "0b. Compilador DJL: $PPDJL -> $ASM (listado en $SALIDA/$NOMBRE.lst)"
	"$AQUI/compilador" "$PPDJL" -o "$ASM" -l "$SALIDA/$NOMBRE.lst" -p "$DECIMALES" ||
		falla "el compilador encontro errores (las lineas son las de $PPDJL)"
	FUENTE="$ASM"
fi

etapa "1. Preprocesador: $FUENTE -> $PP"
# Las librerias del SPL (djl.asm, fpu.asm, vectores.asm, matrices.asm) viven en
# ejemplos/spl/_lib/ (Fase 3). El preprocesador las resuelve por -I; tambien se
# deja programas/ por si quedan fuentes .asm que incluyan librerias desde alli.
LIB_SPL="$AQUI/../ejemplos/spl/_lib"
"$AQUI/preprocesador" -I "$LIB_SPL" -I "$AQUI/programas" "$FUENTE" "$PP" || falla "el preprocesador encontro errores"

etapa "2. Union: el programa y sus librerias quedaron en $PP; se quitan .global y .externo"
ENLACE='^[[:space:]]*\.(global|externo)([[:space:]]|$)'
n=$(grep -ciE "$ENLACE" "$PP")
sed -E -i "s/$ENLACE.*//I" "$PP" || falla "no se pudo escribir $PP"
etapa "   $n linea(s) .global/.externo quitada(s)"

etapa "3. Ensamblador: $PP -> $OBJ"
"$AQUI/ensamblador" "$PP" "$OBJ" || falla "el ensamblador encontro errores (las lineas son las de $PP)"
if grep -q '^;[GX]' "$OBJ"; then falla "$OBJ quedo con registros ;G o ;X"; fi
etapa "   $OBJ es autocontenido: sin registros ;G ni ;X"

etapa "4. Cargador (enlazador -x): LAD = $LAD -> $HEX"
# con un solo modulo, el 'enlazado' que escribe -o es igual al .obj de entrada
"$AQUI/enlazador" -o "$OBJ" -l "$LAD" -x "$HEX" "$OBJ" >&2 || falla "el cargador encontro errores"

if [ $EJECUTAR -eq 1 ]; then
	etapa "5. DJ-64: se ejecuta $HEX"
	"$PY" "$AQUI/correr_dj64.py" "$HEX" || falla "la ejecucion en el DJ-64 fallo"
elif [ $EJECUTAR -eq 2 ]; then
	etapa "5. Dos DJ-64 unidos por la red: se ejecuta $HEX en los dos"
	"$PY" "$AQUI/correr_red.py" $TRAZA --guardar "$SALIDA/$NOMBRE" "$HEX" || falla "la ejecucion en las dos maquinas fallo"
fi
exit 0
