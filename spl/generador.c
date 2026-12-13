/* =====================================================================
 * generador.c - GENERACION DE CODIGO del compilador de DJL (Taller 02).
 *
 * Recorre el arbol que construyo el analizador sintactico y escribe un
 * programa en el lenguaje ensamblador del DJ-64, que el resto del SPL
 * preprocesa (#include "djl.asm"), ensambla, carga y ejecuta.
 *
 * Convenciones del codigo generado:
 *   R0      acumulador: toda expresion deja su valor en R0
 *   R1-R5   temporales (R1 = segundo operando)
 *   R6      puntero de marco (FP) de la funcion en ejecucion
 *   R7      puntero de pila (SP); crece hacia direcciones menores
 * Los valores intermedios se guardan en la pila (Push/Pop), asi que
 * ninguna llamada destruye un resultado parcial.
 *
 * Marco de una funcion (despues del prologo):
 *     R6+2 ...   parametros (el ultimo argumento queda en R6+2)
 *     R6+1       direccion de retorno (la apila Llamar)
 *     R6+0       R6 de quien llamo
 *     R6-1 ...   variables locales
 * Llamada:  Push arg1 ... Push argN;  Llamar f_nombre;  SumarInm R7, N
 * El valor de retorno vuelve en R0.
 *
 * float: IEEE 754 de 64 bits con las rutinas de fpu.asm (Tarea 17):
 * fpu_sumar, fpu_restar, fpu_mult, fpu_div, fpu_comparar, fpu_neg,
 * fpu_desde_entero, fpu_a_entero, fpu_imprimir. Reciben R0 y R1 y
 * conservan R1-R6.
 *
 * Etiquetas: f_<funcion>, r_<funcion> (su salida), g_<global>, L<n>
 * (saltos), k<n> (constantes de 64 bits) y s<n> (cadenas). Ninguna
 * choca con las de fpu.asm (fpu_*) ni con las de djl.asm (djl_*).
 *
 * Actores (proyecto): c<n>_<actor> es el constructor de la clase n,
 * m<n>_<mensaje> un manejador, x... su salida y t<n>_<actor> su tabla de
 * manejadores. Son funciones normales con un argumento mas, el primero: la
 * direccion del estado del actor. Los llama la libreria actores.asm, que
 * tambien hace crear, enviar y migrar (act_*).
 * ===================================================================== */
#include <stdarg.h>
#include <stdlib.h>
#include <string.h>
#include "djl.h"

#define MARGEN_PILA 64          /* palabras libres que pide el prologo: temporales y biblioteca */

static FILE *out;
static int etiquetas = 0;
static int decimales = 6;
static Simbolo *funcion = NULL;

/* break y continue: pila de ciclos abiertos */
static int romper_a[256], continuar_a[256], n_ciclos = 0;

/* constantes que no caben en una instruccion (reales y enteros grandes) */
typedef struct { uint64_t palabra; char *comentario; } Constante;
static Constante *constantes = NULL;
static int n_constantes = 0;
/* cadenas de print */
static char **cadenas = NULL;
static int n_cadenas = 0;

/* ------------------------------ emision ------------------------------ */
static void ins(const char *mnemonico, const char *formato, ...)
{
    fprintf(out, "            %s", mnemonico);
    if (formato) {
        int relleno = 14 - (int)strlen(mnemonico);
        fprintf(out, "%*s", relleno > 0 ? relleno : 1, "");
        va_list ap;
        va_start(ap, formato);
        vfprintf(out, formato, ap);
        va_end(ap);
    }
    fputc('\n', out);
}

static void comentario(const char *formato, ...)
{
    va_list ap;
    va_start(ap, formato);
    fprintf(out, "            ; ");
    vfprintf(out, formato, ap);
    fputc('\n', out);
    va_end(ap);
}

static int nueva_etiqueta(void) { return ++etiquetas; }
static void poner(int etiqueta) { fprintf(out, "L%d:\n", etiqueta); }

static int constante(uint64_t palabra, const char *texto)
{
    for (int i = 0; i < n_constantes; i++)
        if (constantes[i].palabra == palabra) return i + 1;
    constantes = realloc(constantes, (n_constantes + 1) * sizeof *constantes);
    constantes[n_constantes].palabra = palabra;
    constantes[n_constantes].comentario = strdup(texto ? texto : "");
    return ++n_constantes;
}

static int cadena(const char *lexema)
{
    for (int i = 0; i < n_cadenas; i++)
        if (strcmp(cadenas[i], lexema) == 0) return i + 1;
    cadenas = realloc(cadenas, (n_cadenas + 1) * sizeof *cadenas);
    cadenas[n_cadenas] = strdup(lexema);
    return ++n_cadenas;
}

static int cabe_en_32(long long v) { return v >= -2147483648LL && v <= 2147483647LL; }

/* R<r> = constante entera v */
static void cargar_entero(int r, long long v)
{
    if (cabe_en_32(v)) ins("CargarValor", "R%d, %lld", r, v);
    else {
        char t[32];
        snprintf(t, sizeof t, "%lld", v);
        ins("Cargar", "R%d, k%d", r, constante((uint64_t)v, t));
    }
}

/* ---------------------------- expresiones ---------------------------- */
static void expresion(Nodo *e);
static void saltar_si(Nodo *e, int verdadero, int etiqueta);

/* operando que se puede cargar en un registro sin tocar R0 */
static int es_simple(const Nodo *e)
{
    switch (e->clase) {
    case N_ENTERO: case N_CARACTER: case N_LOGICO: return cabe_en_32(e->entero);
    case N_REAL: return 1;
    case N_VARIABLE: return (es_escalar(e->tipo) || e->tipo->clase == T_ACTOR) && !e->simbolo->por_referencia;
    default: return 0;
    }
}

/* R<r> = direccion del estado del actor en ejecucion */
static void direccion_estado(int r)
{
    ins("Copiar", "R%d, R6", r);
    ins("SumarInm", "R%d, %d", r, funcion->desp_estado);
    ins("CargarIndR", "R%d, R%d", r, r);
}

static int es_estado(const Simbolo *s) { return s->actor && s->clase == S_VARIABLE; }

static void cargar_simple(int r, Nodo *e)
{
    switch (e->clase) {
    case N_REAL:
        ins("Cargar", "R%d, k%d", r, constante(e->bits, e->texto));
        break;
    case N_VARIABLE:
        if (e->simbolo->global) ins("Cargar", "R%d, g_%s", r, e->simbolo->nombre);
        else if (es_estado(e->simbolo)) {
            direccion_estado(r);
            ins("SumarInm", "R%d, %d", r, e->simbolo->desplazamiento);
            ins("CargarIndR", "R%d, R%d", r, r);
        } else {
            ins("Copiar", "R%d, R6", r);
            ins("SumarInm", "R%d, %d", r, e->simbolo->desplazamiento);
            ins("CargarIndR", "R%d, R%d", r, r);
        }
        break;
    default:
        cargar_entero(r, e->entero);
    }
}

/* R0 = a ; R1 = b  (b se evalua sin perder a) */
static void dos_operandos(Nodo *a, Nodo *b)
{
    expresion(a);
    if (es_simple(b)) { cargar_simple(1, b); return; }
    ins("Push", "R0");
    expresion(b);
    ins("Copiar", "R1, R0");
    ins("Pop", "R0");
}

/* R0 = direccion de una variable, de un elemento de arreglo o de un campo */
static void direccion(Nodo *e)
{
    switch (e->clase) {
    case N_VARIABLE: {
        Simbolo *s = e->simbolo;
        if (s->global) { ins("Lea", "R0, g_%s", s->nombre); return; }
        if (es_estado(s)) {
            direccion_estado(0);
            ins("SumarInm", "R0, %d", s->desplazamiento);
            return;
        }
        ins("Copiar", "R0, R6");
        ins("SumarInm", "R0, %d", s->desplazamiento);
        if (s->por_referencia) ins("CargarIndR", "R0, R0");   /* el parametro guarda la direccion */
        return;
    }
    case N_INDICE: {
        int paso = tamano(e->tipo);                         /* palabras por elemento */
        direccion(e->a);
        if (e->b->clase == N_ENTERO) {                      /* indice constante */
            long long d = e->b->entero * paso;
            if (d) ins("SumarInm", "R0, %lld", d);
            return;
        }
        ins("Push", "R0");
        expresion(e->b);
        if (paso != 1) { ins("CargarValor", "R1, %d", paso); ins("Mult", "R0, R1"); }
        ins("Pop", "R1");
        ins("Sumar", "R0, R1");
        return;
    }
    case N_CAMPO:
        direccion(e->a);
        if (e->campo->desplazamiento) ins("SumarInm", "R0, %d", e->campo->desplazamiento);
        return;
    default:
        comentario("(direccion de una expresion que no es variable)");
    }
}

/* apila los argumentos para los parametros de f; devuelve cuantas palabras */
static int apilar_argumentos(Simbolo *f, Nodo *a)
{
    int apiladas = 0, i = 0;
    for (; a; a = a->sig, i++) {
        Simbolo *p = f->parametros[i];
        if (p->por_referencia) {                            /* arreglo: se pasa su direccion */
            direccion(a);
            ins("Push", "R0");
            apiladas++;
        } else if (p->tipo->clase == T_STRUCT) {            /* registro: se copia, palabra por palabra */
            int n = tamano(p->tipo);
            direccion(a);
            for (int k = n - 1; k >= 0; k--) {
                ins("Copiar", "R1, R0");
                if (k) ins("SumarInm", "R1, %d", k);
                ins("CargarIndR", "R1, R1");
                ins("Push", "R1");
            }
            apiladas += n;
        } else {
            expresion(a);
            ins("Push", "R0");
            apiladas++;
        }
    }
    return apiladas;
}

/* argumentos y llamada a una funcion; el resultado queda en R0 */
static void llamada(Nodo *e)
{
    int apiladas = apilar_argumentos(e->simbolo, e->a);
    ins("Llamar", "f_%s", e->simbolo->nombre);
    if (apiladas) ins("SumarInm", "R7, %d", apiladas);     /* se descartan los argumentos */
}

/* crear A(args) en m: el identificador del actor nuevo queda en R0 */
static void creacion(Nodo *e)
{
    Actor *a = e->tipo->actor;
    if (e->a) { expresion(e->a); ins("Push", "R0"); }
    int n = apilar_argumentos(a->constructor, e->b);
    if (e->a) {                                             /* la maquina quedo debajo de los argumentos */
        ins("Copiar", "R2, R7");
        if (n) ins("SumarInm", "R2, %d", n);
        ins("CargarIndR", "R2, R2");
    } else
        ins("Cargar", "R2, act_nodo");
    ins("CargarValor", "R0, %d", a->numero);
    ins("CargarValor", "R1, %d", n);
    ins("Llamar", "act_crear");
    if (n + (e->a != NULL)) ins("SumarInm", "R7, %d", n + (e->a != NULL));
}

static void expresion(Nodo *e)
{
    switch (e->clase) {
    case N_ENTERO: case N_CARACTER: case N_LOGICO:
        cargar_entero(0, e->entero);
        return;
    case N_REAL:
        ins("Cargar", "R0, k%d", constante(e->bits, e->texto));
        return;
    case N_CADENA:
        ins("Lea", "R0, s%d", cadena(e->texto));
        return;
    case N_VARIABLE:
        if (es_simple(e)) { cargar_simple(0, e); return; }
        direccion(e);
        ins("CargarIndR", "R0, R0");
        return;
    case N_INDICE: case N_CAMPO:
        direccion(e);
        ins("CargarIndR", "R0, R0");
        return;
    case N_LLAMADA:
        llamada(e);
        return;
    case N_CREAR:
        creacion(e);
        return;
    case N_YO:                                              /* la primera palabra del estado */
        direccion_estado(0);
        ins("CargarIndR", "R0, R0");
        return;
    case N_AQUI:
        ins("Cargar", "R0, act_nodo");
        return;
    case N_BINARIO:
        dos_operandos(e->a, e->b);
        if (e->tipo->clase == T_FLOAT) {
            static const char *rutina[] = {"fpu_sumar", "fpu_restar", "fpu_mult", "fpu_div"};
            ins("Llamar", "%s", rutina[e->op - 701]);
            return;
        }
        switch (e->op) {
        case 701: ins("Sumar", "R0, R1"); break;
        case 702: ins("Restar", "R0, R1"); break;
        case 703: ins("Mult", "R0, R1"); break;
        case 704: ins("Div", "R0, R1"); break;
        case 705:                                           /* a % b = a - (a / b) * b */
            ins("Copiar", "R2, R0");
            ins("Div", "R2, R1");
            ins("Mult", "R2, R1");
            ins("Restar", "R0, R2");
            break;
        }
        return;
    case N_NEGATIVO:
        expresion(e->a);
        if (e->tipo->clase == T_FLOAT) ins("Llamar", "fpu_neg");
        else ins("Neg", "R0");
        return;
    case N_CONVERSION: {
        Clase o = e->a->tipo->clase, d = e->tipo->clase;
        expresion(e->a);
        if (d == T_FLOAT) ins("Llamar", "fpu_desde_entero");
        else if (o == T_FLOAT && d == T_BOOL) {             /* x != 0.0 */
            int l = nueva_etiqueta();
            ins("CargarValor", "R1, 0");
            ins("Llamar", "fpu_comparar");
            ins("CargarValor", "R0, 1");
            ins("SaltarSiNoCero", "L%d", l);
            ins("CargarValor", "R0, 0");
            poner(l);
        } else if (o == T_FLOAT) ins("Llamar", "fpu_a_entero");
        else if (d == T_BOOL) {                             /* x != 0 */
            int l = nueva_etiqueta();
            ins("CmpInm", "R0, 0");
            ins("CargarValor", "R0, 1");
            ins("SaltarSiNoCero", "L%d", l);
            ins("CargarValor", "R0, 0");
            poner(l);
        }
        return;
    }
    case N_RELACIONAL: case N_Y: case N_O: case N_NO: {    /* valor logico: 1 o 0 */
        int falso = nueva_etiqueta(), fin = nueva_etiqueta();
        saltar_si(e, 0, falso);
        ins("CargarValor", "R0, 1");
        ins("Saltar", "L%d", fin);
        poner(falso);
        ins("CargarValor", "R0, 0");
        poner(fin);
        return;
    }
    default:
        comentario("(expresion no soportada)");
    }
}

/* salto condicional: ir a la etiqueta si el valor logico de e es 'verdadero'.
   && y || se evaluan en cortocircuito (sin calcular 0/1). */
static void saltar_si(Nodo *e, int verdadero, int etiqueta)
{
    switch (e->clase) {
    case N_LOGICO:
        if ((e->entero != 0) == verdadero) ins("Saltar", "L%d", etiqueta);
        return;
    case N_NO:
        saltar_si(e->a, !verdadero, etiqueta);
        return;
    case N_Y:
        if (!verdadero) { saltar_si(e->a, 0, etiqueta); saltar_si(e->b, 0, etiqueta); }
        else {
            int sigue = nueva_etiqueta();
            saltar_si(e->a, 0, sigue);
            saltar_si(e->b, 1, etiqueta);
            poner(sigue);
        }
        return;
    case N_O:
        if (verdadero) { saltar_si(e->a, 1, etiqueta); saltar_si(e->b, 1, etiqueta); }
        else {
            int sigue = nueva_etiqueta();
            saltar_si(e->a, 1, sigue);
            saltar_si(e->b, 0, etiqueta);
            poner(sigue);
        }
        return;
    case N_RELACIONAL:
        if (e->a->tipo->clase == T_FLOAT) {
            /* fpu_comparar: R0 = -1 (a<b), 0 (a=b), 1 (a>b) o 2 (NaN); banderas como CmpInm R0, 0 */
            dos_operandos(e->a, e->b);
            ins("Llamar", "fpu_comparar");
            switch (e->op) {
            case 801: ins(verdadero ? "SaltarSiCero" : "SaltarSiNoCero", "L%d", etiqueta); break;
            case 802: ins(verdadero ? "SaltarSiNoCero" : "SaltarSiCero", "L%d", etiqueta); break;
            case 803: ins(verdadero ? "SaltarSiNeg" : "SaltarSiMayorIgual", "L%d", etiqueta); break;
            case 804: ins(verdadero ? "SaltarSiMenorIgual" : "SaltarSiMayor", "L%d", etiqueta); break;
            case 805:
                ins("CmpInm", "R0, 1");
                ins(verdadero ? "SaltarSiCero" : "SaltarSiNoCero", "L%d", etiqueta);
                break;
            case 806:
                if (verdadero) {                            /* R0 = 0 o R0 = 1 */
                    ins("SaltarSiCero", "L%d", etiqueta);
                    ins("CmpInm", "R0, 1");
                    ins("SaltarSiCero", "L%d", etiqueta);
                } else {                                    /* R0 = -1 o NaN */
                    ins("SaltarSiNeg", "L%d", etiqueta);
                    ins("CmpInm", "R0, 2");
                    ins("SaltarSiCero", "L%d", etiqueta);
                }
                break;
            }
            return;
        } else {
            static const char *si_verdad[] = {"SaltarSiCero", "SaltarSiNoCero", "SaltarSiMenor",
                                              "SaltarSiMenorIgual", "SaltarSiMayor", "SaltarSiMayorIgual"};
            static const char *si_falso[]  = {"SaltarSiNoCero", "SaltarSiCero", "SaltarSiMayorIgual",
                                              "SaltarSiMayor", "SaltarSiMenorIgual", "SaltarSiMenor"};
            Nodo *b = e->b;
            if ((b->clase == N_ENTERO || b->clase == N_CARACTER || b->clase == N_LOGICO) && cabe_en_32(b->entero)) {
                expresion(e->a);
                ins("CmpInm", "R0, %lld", b->entero);
            } else {
                dos_operandos(e->a, b);
                ins("Comparar", "R0, R1");
            }
            int k = e->op - 801;
            ins(verdadero ? si_verdad[k] : si_falso[k], "L%d", etiqueta);
            return;
        }
    default:
        expresion(e);
        if (e->tipo->clase == T_FLOAT) {                    /* verdadero si es distinto de 0.0 */
            ins("CargarValor", "R1, 0");
            ins("Llamar", "fpu_comparar");
        } else
            ins("CmpInm", "R0, 0");
        ins(verdadero ? "SaltarSiNoCero" : "SaltarSiCero", "L%d", etiqueta);
    }
}

/* ----------------------------- sentencias ----------------------------- */
static void sentencia(Nodo *s);

/* etiqueta a la que salta return */
static const char *salida_de(const Simbolo *f)
{
    static char b[100];
    if (f->etiqueta) snprintf(b, sizeof b, "x%s", f->etiqueta);
    else snprintf(b, sizeof b, "r_%s", f->nombre);
    return b;
}

/* copia 'palabras' palabras de la direccion R1 a la direccion R2 */
static void copiar_bloque(int palabras)
{
    if (palabras <= 6) {
        for (int k = 0; k < palabras; k++) {
            ins("CargarIndR", "R0, R1");
            ins("AlmacenarIndR", "R0, R2");
            if (k + 1 < palabras) { ins("SumarInm", "R1, 1"); ins("SumarInm", "R2, 1"); }
        }
        return;
    }
    int l = nueva_etiqueta();
    ins("CargarValor", "R3, %d", palabras);
    poner(l);
    ins("CargarIndR", "R0, R1");
    ins("AlmacenarIndR", "R0, R2");
    ins("SumarInm", "R1, 1");
    ins("SumarInm", "R2, 1");
    ins("RestarInm", "R3, 1");
    ins("SaltarSiNoCero", "L%d", l);
}

/* destino = valor (el valor ya viene convertido al tipo del destino) */
static void asignacion(Nodo *destino, Nodo *valor)
{
    if (destino->tipo->clase == T_STRUCT) {                 /* registro completo */
        direccion(destino);
        ins("Push", "R0");
        direccion(valor);
        ins("Copiar", "R1, R0");
        ins("Pop", "R2");
        copiar_bloque(tamano(destino->tipo));
        return;
    }
    if (destino->clase == N_VARIABLE && !destino->simbolo->por_referencia) {
        Simbolo *v = destino->simbolo;
        expresion(valor);
        if (v->global) ins("Almacenar", "R0, g_%s", v->nombre);
        else if (es_estado(v)) {
            direccion_estado(2);
            ins("SumarInm", "R2, %d", v->desplazamiento);
            ins("AlmacenarIndR", "R0, R2");
        } else {
            ins("Copiar", "R2, R6");
            ins("SumarInm", "R2, %d", v->desplazamiento);
            ins("AlmacenarIndR", "R0, R2");
        }
        return;
    }
    direccion(destino);
    ins("Push", "R0");
    expresion(valor);
    ins("Pop", "R2");
    ins("AlmacenarIndR", "R0, R2");
}

/* guarda R0 en un designador (para read) */
static void guardar_r0(Nodo *destino)
{
    if (destino->clase == N_VARIABLE && destino->simbolo->global) {
        ins("Almacenar", "R0, g_%s", destino->simbolo->nombre);
        return;
    }
    ins("Push", "R0");
    direccion(destino);
    ins("Copiar", "R2, R0");
    ins("Pop", "R0");
    ins("AlmacenarIndR", "R0, R2");
}

static void imprimir_valor(Nodo *a)
{
    switch (a->tipo->clase) {
    case T_CADENA:
        ins("Lea", "R0, s%d", cadena(a->texto));
        ins("Llamar", "imprimir_texto");
        break;
    case T_FLOAT:
        expresion(a);
        ins("CargarValor", "R1, %d", decimales);
        ins("Llamar", "fpu_imprimir");
        break;
    case T_CHAR:
        expresion(a);
        ins("Llamar", "djl_imprimir_caracter");
        break;
    case T_BOOL:
        expresion(a);
        ins("Llamar", "djl_imprimir_bool");
        break;
    default:
        expresion(a);
        ins("Llamar", "imprimir_entero");
    }
}

static void ciclo(int romper, int continuar, Nodo *cuerpo)
{
    romper_a[n_ciclos] = romper;
    continuar_a[n_ciclos++] = continuar;
    sentencia(cuerpo);
    n_ciclos--;
}

static void sentencia(Nodo *s)
{
    if (!s) return;
    switch (s->clase) {
    case N_BLOQUE:
        for (Nodo *x = s->a; x; x = x->sig) sentencia(x);
        return;
    case N_DECLARACION:
        if (s->a) {
            Nodo v = {0};
            v.clase = N_VARIABLE;
            v.simbolo = s->simbolo;
            v.tipo = s->simbolo->tipo;
            comentario("linea %d: %s = ...", s->linea, s->simbolo->nombre);
            asignacion(&v, s->a);
        }
        return;
    case N_ASIGNACION:
        comentario("linea %d: asignacion", s->linea);
        asignacion(s->a, s->b);
        return;
    case N_EXPRESION:
        if (s->a->clase == N_CREAR) comentario("linea %d: crear %s", s->linea, s->a->texto);
        else comentario("linea %d: llamada a %s", s->linea, s->a->simbolo->nombre);
        expresion(s->a);
        return;
    case N_SI: {
        int sino = nueva_etiqueta();
        comentario("linea %d: if", s->linea);
        saltar_si(s->a, 0, sino);
        sentencia(s->b);
        if (s->c) {
            int fin = nueva_etiqueta();
            ins("Saltar", "L%d", fin);
            poner(sino);
            sentencia(s->c);
            poner(fin);
        } else
            poner(sino);
        return;
    }
    case N_MIENTRAS: {                                      /* la condicion va al final del ciclo */
        int cuerpo = nueva_etiqueta(), cond = nueva_etiqueta(), fin = nueva_etiqueta();
        comentario("linea %d: while", s->linea);
        ins("Saltar", "L%d", cond);
        poner(cuerpo);
        ciclo(fin, cond, s->b);
        poner(cond);
        saltar_si(s->a, 1, cuerpo);
        poner(fin);
        return;
    }
    case N_HACER: {
        int cuerpo = nueva_etiqueta(), cond = nueva_etiqueta(), fin = nueva_etiqueta();
        comentario("linea %d: do-while", s->linea);
        poner(cuerpo);
        ciclo(fin, cond, s->a);
        poner(cond);
        saltar_si(s->b, 1, cuerpo);
        poner(fin);
        return;
    }
    case N_PARA: {
        int cuerpo = nueva_etiqueta(), paso = nueva_etiqueta(), cond = nueva_etiqueta(), fin = nueva_etiqueta();
        comentario("linea %d: for", s->linea);
        if (s->a) asignacion(s->a->a, s->a->b);
        ins("Saltar", "L%d", cond);
        poner(cuerpo);
        ciclo(fin, paso, s->d);
        poner(paso);
        if (s->c) asignacion(s->c->a, s->c->b);
        poner(cond);
        if (s->b) saltar_si(s->b, 1, cuerpo);
        else ins("Saltar", "L%d", cuerpo);
        poner(fin);
        return;
    }
    case N_ROMPER:
        if (n_ciclos) ins("Saltar", "L%d", romper_a[n_ciclos - 1]);
        return;
    case N_CONTINUAR:
        if (n_ciclos) ins("Saltar", "L%d", continuar_a[n_ciclos - 1]);
        return;
    case N_RETORNAR:
        comentario("linea %d: return", s->linea);
        if (s->a) expresion(s->a);
        ins("Saltar", "%s", salida_de(funcion));
        return;
    case N_ENVIAR: {
        comentario("linea %d: enviar %s", s->linea, s->texto);
        expresion(s->a);
        ins("Push", "R0");
        int n = apilar_argumentos(s->simbolo, s->b);
        ins("CargarValor", "R0, %d", s->op);
        ins("CargarValor", "R1, %d", n);
        ins("Llamar", "act_enviar");
        ins("SumarInm", "R7, %d", n + 1);
        return;
    }
    case N_MIGRAR:
        comentario("linea %d: migrar", s->linea);
        expresion(s->a);
        direccion_estado(1);
        ins("Llamar", "act_migrar");
        return;
    case N_IMPRIMIR:
        comentario("linea %d: print", s->linea);
        for (Nodo *a = s->a; a; a = a->sig) imprimir_valor(a);
        return;
    case N_LEER:
        comentario("linea %d: read", s->linea);
        for (Nodo *v = s->a; v; v = v->sig) {
            switch (v->tipo->clase) {
            case T_FLOAT: ins("Llamar", "djl_leer_real"); break;
            case T_CHAR:  ins("Llamar", "djl_leer_caracter"); break;
            case T_BOOL:  ins("Llamar", "djl_leer_bool"); break;
            default:      ins("Llamar", "djl_leer_entero");
            }
            guardar_r0(v);
        }
        return;
    default:
        return;
    }
}

/* ----------------------------- programa ----------------------------- */
/* valor de 64 bits de un inicializador constante (para ponerlo en .datos) */
static int valor_constante(Nodo *e, uint64_t *palabra)
{
    if (!e) return 0;
    switch (e->clase) {
    case N_ENTERO: case N_CARACTER: case N_LOGICO:
        *palabra = (uint64_t)e->entero;
        return 1;
    case N_REAL:
        *palabra = e->bits;
        return 1;
    case N_NEGATIVO:
        if (!valor_constante(e->a, palabra)) return 0;
        if (e->tipo->clase == T_FLOAT) *palabra ^= 0x8000000000000000ULL;
        else *palabra = 0 - *palabra;
        return 1;
    case N_CONVERSION:
        if (e->tipo->clase == T_FLOAT && e->a->tipo->clase != T_FLOAT && valor_constante(e->a, palabra)) {
            double d = (double)(int64_t)*palabra;
            memcpy(palabra, &d, sizeof d);
            return 1;
        }
        return 0;
    default:
        return 0;
    }
}

static void datos_palabras(const char *etiqueta, uint64_t *v, int n, const char *nota)
{
    for (int i = 0; i < n; i += 8) {
        if (i == 0) fprintf(out, "%-12s", etiqueta);
        else fprintf(out, "            ");
        for (int k = i; k < n && k < i + 8; k++) {
            int64_t x = (int64_t)v[k];
            if (x >= -1000000000LL && x <= 1000000000LL)    /* enteros pequenos en decimal */
                fprintf(out, "%s%lld", k == i ? "" : ", ", (long long)x);
            else
                fprintf(out, "%s0x%016llX", k == i ? "" : ", ", (unsigned long long)v[k]);
        }
        if (i == 0 && nota) fprintf(out, "      ; %s", nota);
        fputc('\n', out);
    }
}

/* prologo, cuerpo y epilogo de una funcion, de un manejador o de un constructor */
static void emitir_funcion(Simbolo *f)
{
    char b[64];
    funcion = f;
    fprintf(out, "\n; ---------------------------------------------------------------------\n");
    if (!f->actor) fprintf(out, "; %s %s(", nombre_tipo(f->tipo, b, sizeof b), f->nombre);
    else if (f == f->actor->constructor) fprintf(out, "; actor %s(", f->nombre);
    else fprintf(out, "; actor %s: recibir %s(", f->actor->nombre, f->nombre);
    for (int i = 0; i < f->n_parametros; i++) {
        Simbolo *p = f->parametros[i];
        fprintf(out, "%s%s %s [R6%+d]", i ? ", " : "", nombre_tipo(p->tipo, b, sizeof b),
                p->nombre, p->desplazamiento);
    }
    fprintf(out, ")   linea %d, %d palabra(s) de locales\n", f->linea, f->marco);
    if (f->actor) fprintf(out, "; direccion del estado [R6%+d]\n", f->desp_estado);
    fprintf(out, "; ---------------------------------------------------------------------\n");
    if (f->etiqueta) fprintf(out, "%s:\n", f->etiqueta);
    else fprintf(out, "f_%s:\n", f->nombre);
    ins("Push", "R6");
    ins("Copiar", "R6, R7");
    if (f->marco) ins("RestarInm", "R7, %d", f->marco);
    ins("Cargar", "R0, limite_pila");
    ins("Comparar", "R7, R0");
    ins("SaltarSiMenor", actores ? "act_sin_pila" : "djl_sin_pila");     /* avisa a la otra maquina */
    for (Nodo *x = f->cuerpo; x; x = x->sig) sentencia(x);  /* constructor: una lista de declaraciones */
    fprintf(out, "%s:\n", salida_de(f));
    ins("Copiar", "R7, R6");
    ins("Pop", "R6");
    ins("Ret", NULL);
}

/* ------------------------------ actores ------------------------------ */
static uint64_t mezclar(uint64_t h, const char *texto)      /* FNV-1a de 64 bits */
{
    do h = (h ^ (unsigned char)*texto) * 0x100000001B3ULL; while (*texto++);
    return h;
}

/* lo que las dos maquinas deben tener igual para entenderse: las clases, su
   estado y los mensajes con sus tipos */
static uint64_t firma_del_programa(void)
{
    uint64_t h = 0xCBF29CE484222325ULL;
    char b[64];
    for (Actor *a = actores; a; a = a->sig) {
        h = mezclar(h, a->nombre);
        snprintf(b, sizeof b, "%d", a->tamano);
        h = mezclar(h, b);
        for (int i = -1; i < a->n_manejadores; i++) {
            Simbolo *m = i < 0 ? a->constructor : a->manejadores[i];
            h = mezclar(h, m->nombre);
            for (int k = 0; k < m->n_parametros; k++)
                h = mezclar(h, nombre_tipo(m->parametros[k]->tipo, b, sizeof b));
        }
    }
    return h;
}

static void tablas_de_actores(void)
{
    fprintf(out, "; actores: firma del programa y descriptores de las clases\n");
    fprintf(out, "act_firma:  0x%016llX\n", (unsigned long long)firma_del_programa());
    fprintf(out, "; palabras de estado, constructor, tabla de manejadores, cuantos\n");
    fprintf(out, "act_clases:\n");
    for (Actor *a = actores; a; a = a->sig)
        fprintf(out, "            %d, %s, t%d_%s, %d\n", a->tamano, a->constructor->etiqueta,
                a->numero, a->nombre, a->n_manejadores);
    for (Actor *a = actores; a; a = a->sig) {
        fprintf(out, "t%d_%s:\n", a->numero, a->nombre);
        for (int i = 0; i < a->n_manejadores; i++)
            fprintf(out, "            %-30s ; operacion %d\n", a->manejadores[i]->etiqueta, i);
        if (!a->n_manejadores) fprintf(out, "            0\n");
    }
}

void generar(FILE *salida, const char *fuente, int dec)
{
    out = salida;
    decimales = dec;
    char b[64];
    fprintf(out, "; =====================================================================\n");
    fprintf(out, ";  Generado por el compilador de DJL (Taller 02) a partir de %s\n", fuente);
    fprintf(out, ";  R0 acumulador, R1-R5 temporales, R6 marco (FP), R7 pila (SP)\n");
    fprintf(out, "; =====================================================================\n\n");

    /* arranque: valores iniciales que no son constantes, luego main */
    fprintf(out, "inicio:\n");
    ins("Lea", "R0, limite_pila");
    ins("SumarInm", "R0, %d", MARGEN_PILA);
    ins("Almacenar", "R0, limite_pila");
    if (actores) ins("Llamar", "act_inicio");
    for (Elemento *g = globales; g; g = g->sig) {
        uint64_t w;
        if (!g->inicial || valor_constante(g->inicial, &w)) continue;
        Nodo v = {0};
        v.clase = N_VARIABLE;
        v.simbolo = g->simbolo;
        v.tipo = g->simbolo->tipo;
        comentario("valor inicial de %s", g->simbolo->nombre);
        asignacion(&v, g->inicial);
    }
    if (actores) {                                          /* main solo corre en la maquina 1 */
        int l = nueva_etiqueta();
        ins("Cargar", "R0, act_nodo");
        ins("CmpInm", "R0, 1");
        ins("SaltarSiNoCero", "L%d", l);
        ins("Llamar", "f_main");
        poner(l);
        ins("Saltar", "act_despachador");
    } else {
        ins("Llamar", "f_main");
        ins("Parar", NULL);
    }

    for (Elemento *f = funciones; f; f = f->sig) emitir_funcion(f->simbolo);
    for (Actor *a = actores; a; a = a->sig) {
        emitir_funcion(a->constructor);
        for (int i = 0; i < a->n_manejadores; i++) emitir_funcion(a->manejadores[i]);
    }

    fprintf(out, "\n.datos\n");
    if (globales) fprintf(out, "; variables globales\n");
    for (Elemento *g = globales; g; g = g->sig) {
        Simbolo *s = g->simbolo;
        int n = tamano(s->tipo);
        uint64_t *v = calloc(n ? n : 1, sizeof *v);
        uint64_t w;
        if (g->inicial && valor_constante(g->inicial, &w)) v[0] = w;
        char etiqueta[64], nota[96];
        snprintf(etiqueta, sizeof etiqueta, "g_%s:", s->nombre);
        snprintf(nota, sizeof nota, "%s%s", s->constante ? "const " : "", nombre_tipo(s->tipo, b, sizeof b));
        datos_palabras(etiqueta, v, n ? n : 1, nota);
        free(v);
    }
    if (actores) tablas_de_actores();
    if (n_constantes) fprintf(out, "; constantes de 64 bits\n");
    for (int i = 0; i < n_constantes; i++) {
        char etiqueta[32];
        snprintf(etiqueta, sizeof etiqueta, "k%d:", i + 1);
        datos_palabras(etiqueta, &constantes[i].palabra, 1, constantes[i].comentario);
    }
    if (n_cadenas) fprintf(out, "; cadenas (un caracter por palabra y un 0 al final)\n");
    for (int i = 0; i < n_cadenas; i++) {
        const char *t = cadenas[i];
        size_t largo = strlen(t);
        uint64_t *v = calloc(largo + 1, sizeof *v);
        int n = 0;
        for (size_t k = 1; k + 1 < largo; ) {               /* sin las comillas */
            int paso;
            v[n++] = (uint64_t)codigo_de_escape(t + k, &paso);
            k += paso;
        }
        v[n++] = 0;
        char etiqueta[32];
        snprintf(etiqueta, sizeof etiqueta, "s%d:", i + 1);
        datos_palabras(etiqueta, v, n, t);
        free(v);
    }
    fprintf(out, "\n; libreria de tiempo de ejecucion de DJL (incluye la FPU de la Tarea 17)\n");
    fprintf(out, "#include \"djl.asm\"\n");
    if (actores) {
        fprintf(out, "; libreria de actores: buzon, despachador, red y migracion\n");
        fprintf(out, "#include \"actores.asm\"\n");
    }
    /* va de ultima: su direccion es el final del programa en memoria */
    fprintf(out, "\n.datos\nlimite_pila:    0                       ; la pila no puede bajar de aqui\n");
}
