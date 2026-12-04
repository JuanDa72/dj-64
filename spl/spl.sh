#!/bin/bash
# =====================================================================
# spl.sh - ORQUESTADOR del SPL del DJ-64: flujo principal del Taller 01.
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
# Programas DJL (.djl): todavia no existe el compilador DJL -> ensamblador
# (Taller 02). Mientras tanto se usan ./preprocesador y ./lexico. Como se
# reutilizaran las librerias DJL ya compiladas esta en
# CORRECCIONES_TALLER1.md, seccion 2.
#
# Uso:  ./spl.sh [-l LAD] [-o carpeta] [-e] programa.asm
#   -l LAD      direccion de carga en hexadecimal (por omision 1000)
#   -o carpeta  donde se escriben los resultados (por omision salidas/)
#   -e          ejecutar el programa en el emulador del DJ-64
# Los mensajes de cada etapa salen por la salida de errores; con -e, la
# salida estandar es solo la pantalla del DJ-64.
# =====================================================================
AQUI=$(cd "$(dirname "$0")" && pwd)
PY=${PY:-python3}
LAD=1000
SALIDA="$AQUI/salidas"
EJECUTAR=0

uso()   { echo "uso: $0 [-l LAD] [-o carpeta] [-e] programa.asm" >&2; exit 2; }
etapa() { echo "== $*" >&2; }
falla() { echo "spl.sh: $*" >&2; exit 1; }

while getopts "l:o:e" op; do
	case $op in
		l) LAD=$OPTARG ;;
		o) SALIDA=$OPTARG ;;
		e) EJECUTAR=1 ;;
		*) uso ;;
	esac
done
shift $((OPTIND - 1))
[ $# -eq 1 ] || uso
FUENTE=$1

[[ $LAD =~ ^[0-9A-Fa-f]+$ ]] || falla "la LAD debe ser un numero hexadecimal (se recibio '$LAD')"
[ -f "$FUENTE" ] || falla "no existe el archivo '$FUENTE'"
case "$FUENTE" in
	*.asm) ;;
	*.djl) falla "'$FUENTE' es un programa DJL y aun no existe el compilador DJL -> ensamblador (Taller 02).
  Por ahora:  ./preprocesador $FUENTE salida.pp.djl   y   ./lexico salida.pp.djl
  Como se reutilizaran las librerias DJL: CORRECCIONES_TALLER1.md, seccion 2." ;;
	*) falla "se esperaba un programa en ensamblador (.asm): '$FUENTE'" ;;
esac

# compila con flex y gcc los modulos que falten o que cambiaron
for m in preprocesador ensamblador enlazador; do
	if [ ! -x "$AQUI/$m" ] || [ "$AQUI/$m.l" -nt "$AQUI/$m" ]; then
		etapa "Compilando $m.l"
		flex -o "$AQUI/$m.yy.c" "$AQUI/$m.l" &&
		gcc -Wall -Wextra -O2 "$AQUI/$m.yy.c" -o "$AQUI/$m" || falla "no se pudo compilar $m.l"
	fi
done

mkdir -p "$SALIDA" || falla "no se puede crear la carpeta '$SALIDA'"
NOMBRE=$(basename "$FUENTE" .asm)
PP="$SALIDA/$NOMBRE.pp.asm"
OBJ="$SALIDA/$NOMBRE.obj"
HEX="$SALIDA/$NOMBRE.hex"

etapa "1. Preprocesador: $FUENTE -> $PP"
"$AQUI/preprocesador" "$FUENTE" "$PP" || falla "el preprocesador encontro errores"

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
fi
exit 0
