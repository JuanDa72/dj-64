/* =====================================================================
 * semantico.c - ANALIZADOR SEMANTICO del compilador de DJL (Taller 02).
 *
 * Lo llaman las acciones de compilador.y, una vez por produccion:
 *   - tabla de simbolos con ambitos anidados (pila de simbolos: cada
 *     bloque { } abre un ambito; al cerrarlo sus nombres dejan de verse);
 *   - tipos: int, float, bool, char, struct y arreglos de cualquiera de
 *     ellos (de varias dimensiones);
 *   - comprobaciones: nombres declarados y sin repetir, tipos compatibles,
 *     indices enteros, campos existentes, llamadas con los argumentos
 *     correctos, break/continue dentro de un ciclo, return segun el tipo
 *     de la funcion, constantes que no se modifican, main presente;
 *   - conversiones implicitas: int/char/bool -> float con la FPU
 *     (fpu_desde_entero) y float -> int truncando (fpu_a_entero, con aviso);
 *   - direcciones: variables globales con etiqueta g_nombre; locales y
 *     parametros como desplazamiento respecto a R6 (marco de la funcion).
 * ===================================================================== */
#include <stdarg.h>
#include <stdlib.h>
#include <string.h>
#include "djl.h"

int errores_semanticos = 0;
Simbolo *funcion_actual = NULL;
int ciclos_abiertos = 0;
Elemento *globales = NULL, *funciones = NULL;

static int marco_actual = 0;                 /* palabras de locales de la funcion actual */

/* ------------------------------- mensajes ------------------------------- */
void error_semantico(int linea, const char *formato, ...)
{
    va_list ap;
    va_start(ap, formato);
    fprintf(stderr, "linea %d: error semantico: ", linea);
    vfprintf(stderr, formato, ap);
    fputc('\n', stderr);
    va_end(ap);
    errores_semanticos++;
}

void aviso_semantico(int linea, const char *formato, ...)
{
    va_list ap;
    va_start(ap, formato);
    fprintf(stderr, "linea %d: aviso: ", linea);
    vfprintf(stderr, formato, ap);
    fputc('\n', stderr);
    va_end(ap);
}

static void *nuevo(size_t n)
{
    void *p = calloc(1, n);
    if (!p) { perror("compilador"); exit(2); }
    return p;
}

/* -------------------------------- tipos -------------------------------- */
Tipo *tipo_basico(Clase c)
{
    static Tipo basicos[T_ARREGLO + 1];
    basicos[c].clase = c;
    return &basicos[c];
}

Tipo *tipo_arreglo(Tipo *elemento, int longitud)
{
    Tipo *t = nuevo(sizeof *t);
    t->clase = T_ARREGLO;
    t->elemento = elemento;
    t->longitud = longitud;
    return t;
}

static Estructura *estructuras[200];
static int n_estructuras = 0;
static Estructura *struct_actual = NULL;

static Estructura *buscar_struct(const char *nombre)
{
    for (int i = 0; i < n_estructuras; i++)
        if (strcmp(estructuras[i]->nombre, nombre) == 0) return estructuras[i];
    return NULL;
}

Tipo *tipo_struct(const char *nombre, int linea)
{
    Estructura *e = buscar_struct(nombre);
    if (!e) {
        error_semantico(linea, "el registro 'struct %s' no esta definido", nombre);
        return tipo_basico(T_ERROR);
    }
    Tipo *t = nuevo(sizeof *t);
    t->clase = T_STRUCT;
    t->estructura = e;
    return t;
}

int tamano(const Tipo *t)                        /* en palabras de 64 bits */
{
    switch (t->clase) {
    case T_STRUCT:  return t->estructura->tamano;
    case T_ARREGLO: return (t->longitud ? t->longitud : 1) * tamano(t->elemento);
    case T_VOID:    return 0;
    default:        return 1;
    }
}

int es_escalar(const Tipo *t)
{
    return t->clase == T_INT || t->clase == T_FLOAT || t->clase == T_BOOL || t->clase == T_CHAR;
}

static int es_entero(const Tipo *t)              /* int, char y bool se operan como enteros */
{
    return t->clase == T_INT || t->clase == T_CHAR || t->clase == T_BOOL;
}

int es_numerico(const Tipo *t) { return es_escalar(t); }

int mismo_tipo(const Tipo *a, const Tipo *b)
{
    if (a->clase != b->clase) return 0;
    if (a->clase == T_STRUCT) return a->estructura == b->estructura;
    if (a->clase == T_ARREGLO)
        return (a->longitud == b->longitud || !a->longitud || !b->longitud)
               && mismo_tipo(a->elemento, b->elemento);
    return 1;
}

const char *nombre_tipo(const Tipo *t, char *buf, size_t n)
{
    static const char *nombres[] = {"<error>", "void", "int", "float", "bool", "char", "cadena"};
    if (t->clase == T_STRUCT) snprintf(buf, n, "struct %s", t->estructura->nombre);
    else if (t->clase == T_ARREGLO) {
        const Tipo *e = t;
        char dims[64] = "";
        while (e->clase == T_ARREGLO) {
            size_t l = strlen(dims);
            if (e->longitud) snprintf(dims + l, sizeof dims - l, "[%d]", e->longitud);
            else snprintf(dims + l, sizeof dims - l, "[]");
            e = e->elemento;
        }
        char base[48];
        nombre_tipo(e, base, sizeof base);
        snprintf(buf, n, "%s%s", base, dims);
    } else snprintf(buf, n, "%s", nombres[t->clase]);
    return buf;
}

/* ------------------------ tabla de simbolos (ambitos) ------------------------ */
#define MAX_PILA    4000
#define MAX_NIVELES 100
static Simbolo *pila[MAX_PILA];                  /* simbolos visibles, del mas externo al mas interno */
static int n_pila = 0;
static int inicio_nivel[MAX_NIVELES];            /* donde empieza cada ambito en la pila */
static int nivel = 0;
static Simbolo *todos[MAX_PILA];                 /* todos los simbolos declarados (para el listado) */
static int n_todos = 0;

void abrir_ambito(void)
{
    if (nivel + 1 == MAX_NIVELES) { error_semantico(lex_linea(), "demasiados bloques anidados"); return; }
    inicio_nivel[++nivel] = n_pila;
}

void cerrar_ambito(void)
{
    if (nivel == 0) return;
    n_pila = inicio_nivel[nivel--];
}

Simbolo *buscar(const char *nombre)
{
    for (int i = n_pila - 1; i >= 0; i--)        /* del ambito mas interno hacia afuera */
        if (strcmp(pila[i]->nombre, nombre) == 0) return pila[i];
    return NULL;
}

static void instalar(Simbolo *s)
{
    for (int i = inicio_nivel[nivel]; i < n_pila; i++)
        if (strcmp(pila[i]->nombre, s->nombre) == 0) {
            error_semantico(s->linea, "'%s' ya esta declarado en este ambito (linea %d)",
                            s->nombre, pila[i]->linea);
            return;
        }
    if (n_pila == MAX_PILA || n_todos == MAX_PILA) {
        error_semantico(s->linea, "demasiados simbolos");
        return;
    }
    s->nivel = nivel;
    pila[n_pila++] = s;
    todos[n_todos++] = s;
}

static Simbolo *simbolo(const char *nombre, ClaseSimbolo clase, Tipo *tipo, Lexema id)
{
    Simbolo *s = nuevo(sizeof *s);
    s->nombre = strdup(nombre);
    s->clase = clase;
    s->tipo = tipo;
    s->linea = id.linea;
    s->entrada_lexica = id.entrada;
    s->ambito = funcion_actual ? funcion_actual->nombre : "global";
    return s;
}

static void anexar(Elemento **lista, Simbolo *s, Nodo *inicial)
{
    Elemento *e = nuevo(sizeof *e);
    e->simbolo = s;
    e->inicial = inicial;
    while (*lista) lista = &(*lista)->sig;
    *lista = e;
}

/* --------------------------- registros (struct) --------------------------- */
void empezar_struct(Lexema id)
{
    if (buscar_struct(id.texto))
        error_semantico(id.linea, "el registro 'struct %s' ya esta definido", id.texto);
    if (n_estructuras == 200) { error_semantico(id.linea, "demasiados registros"); return; }
    struct_actual = nuevo(sizeof *struct_actual);
    struct_actual->nombre = strdup(id.texto);
    struct_actual->linea = id.linea;
    estructuras[n_estructuras++] = struct_actual;
}

void agregar_campo(Tipo *t, Lexema id, Nodo *dims)
{
    if (!struct_actual) return;
    if (t->clase == T_VOID) { error_semantico(id.linea, "el campo '%s' no puede ser void", id.texto); return; }
    if (t->clase == T_STRUCT && t->estructura == struct_actual) {
        error_semantico(id.linea, "'struct %s' no puede contenerse a si mismo (campo '%s')",
                        struct_actual->nombre, id.texto);
        return;
    }
    Tipo *tt = aplicar_dimensiones(t, dims, id.linea);
    Campo **c = &struct_actual->campos;
    for (; *c; c = &(*c)->sig)
        if (strcmp((*c)->nombre, id.texto) == 0) {
            error_semantico(id.linea, "el campo '%s' esta repetido en 'struct %s'",
                            id.texto, struct_actual->nombre);
            return;
        }
    Campo *nuevo_campo = nuevo(sizeof *nuevo_campo);
    nuevo_campo->nombre = strdup(id.texto);
    nuevo_campo->tipo = tt;
    nuevo_campo->desplazamiento = struct_actual->tamano;
    struct_actual->tamano += tamano(tt);
    *c = nuevo_campo;
}

void terminar_struct(void) { struct_actual = NULL; }

/* ------------------------------ declaraciones ------------------------------ */
/* valor de una expresion entera que se conoce al compilar: literales,
   constantes declaradas con const y operaciones + - * / % entre ellas */
int evaluar_constante(Nodo *e, long long *v)
{
    long long a, b;
    switch (e->clase) {
    case N_ENTERO: case N_CARACTER: case N_LOGICO:
        *v = e->entero;
        return 1;
    case N_VARIABLE:
        if (!e->simbolo->con_valor) return 0;
        *v = e->simbolo->valor;
        return 1;
    case N_NEGATIVO:
        if (e->tipo->clase == T_FLOAT || !evaluar_constante(e->a, &a)) return 0;
        *v = (long long)(0ULL - (unsigned long long)a);     /* sin desbordar en C */
        return 1;
    case N_BINARIO:
        if (e->tipo->clase == T_FLOAT || !evaluar_constante(e->a, &a) || !evaluar_constante(e->b, &b))
            return 0;
        switch (e->op) {
        /* con 64 bits y sin signo, como el DJ-64; b = -1 va aparte porque
           -2^63 / -1 no cabe y detendria al compilador */
        case 701: *v = (long long)((unsigned long long)a + (unsigned long long)b); return 1;
        case 702: *v = (long long)((unsigned long long)a - (unsigned long long)b); return 1;
        case 703: *v = (long long)((unsigned long long)a * (unsigned long long)b); return 1;
        case 704: if (!b) return 0;
                  *v = b == -1 ? (long long)(0ULL - (unsigned long long)a) : a / b; return 1;
        case 705: if (!b) return 0;
                  *v = b == -1 ? 0 : a % b; return 1;
        }
        return 0;
    default:
        return 0;
    }
}

/* [tamano]: una expresion entera constante (literal, const o #define) */
Nodo *dimension(Nodo *lista, Nodo *tamano, int linea)
{
    int n = 0;
    for (Nodo *x = lista; x; x = x->sig) n++;
    if (n == 32) {                              /* aplicar_dimensiones guarda a lo mas 32 */
        error_semantico(linea, "un arreglo puede tener a lo mas 32 dimensiones");
        return lista;
    }
    Nodo *d = nodo(N_ENTERO, linea);
    long long v = 1;
    if (tamano->tipo->clase != T_ERROR && (!es_entero(tamano->tipo) || !evaluar_constante(tamano, &v)))
        error_semantico(linea, "la dimension de un arreglo debe ser una constante entera");
    else if (v <= 0 || v > 1000000) {
        error_semantico(linea, "la dimension de un arreglo debe estar entre 1 y 1000000 (es %lld)", v);
        v = 1;
    }
    d->entero = v;
    return encadenar(lista, d);
}

Tipo *aplicar_dimensiones(Tipo *base, Nodo *dims, int linea)
{
    (void)linea;
    int d[32], n = 0;
    for (Nodo *x = dims; x && n < 32; x = x->sig) d[n++] = (int)x->entero;
    Tipo *t = base;
    for (int i = n - 1; i >= 0; i--) t = tipo_arreglo(t, d[i]);   /* la primera dimension es la externa */
    return t;
}

Nodo *declarar_variable(int es_const, Tipo *t, Lexema id, Nodo *dims, Nodo *inicial)
{
    if (t->clase == T_VOID) {
        error_semantico(id.linea, "la variable '%s' no puede ser void", id.texto);
        t = tipo_basico(T_ERROR);
    }
    Tipo *tt = aplicar_dimensiones(t, dims, id.linea);
    Simbolo *s = simbolo(id.texto, S_VARIABLE, tt, id);
    s->constante = es_const;
    s->global = (funcion_actual == NULL);
    if (es_const && !inicial)
        error_semantico(id.linea, "la constante '%s' necesita un valor inicial", id.texto);
    if (inicial && tt->clase == T_ARREGLO) {
        error_semantico(id.linea, "el arreglo '%s' no se puede inicializar con una expresion", id.texto);
        inicial = NULL;
    }
    if (inicial) {
        if (tt->clase == T_STRUCT && !(inicial->tipo->clase == T_STRUCT && mismo_tipo(tt, inicial->tipo))) {
            if (inicial->tipo->clase != T_ERROR)
                error_semantico(id.linea, "'%s' solo se puede inicializar con otro registro del mismo tipo", id.texto);
        } else
            inicial = convertir(inicial, tt, id.linea, "la inicializacion");
    }
    long long v;
    if (es_const && inicial && es_entero(tt) && evaluar_constante(inicial, &v)) {
        s->valor = v;                           /* se puede usar en dimensiones */
        s->con_valor = 1;
    }
    if (!s->global) {                           /* local: debajo de R6, en el marco de la funcion */
        marco_actual += tamano(tt);
        s->desplazamiento = -marco_actual;
    }
    instalar(s);
    if (s->global) { anexar(&globales, s, inicial); return NULL; }
    Nodo *n = nodo(N_DECLARACION, id.linea);
    n->simbolo = s;
    n->a = inicial;
    return n;
}

Simbolo *nuevo_parametro(Tipo *t, Lexema id, int arreglo, Nodo *dims)
{
    Tipo *tt = t;
    if (t->clase == T_VOID) {
        error_semantico(id.linea, "el parametro '%s' no puede ser void", id.texto);
        tt = tipo_basico(T_ERROR);
    } else if (arreglo)                         /* int v[] o int m[][N]: se pasa la direccion */
        tt = tipo_arreglo(aplicar_dimensiones(t, dims, id.linea), 0);
    Simbolo *s = simbolo(id.texto, S_PARAMETRO, tt, id);
    s->por_referencia = arreglo;
    return s;
}

Simbolo **agregar_parametro(Simbolo **lista, int *n, Simbolo *p)
{
    lista = realloc(lista, (*n + 1) * sizeof *lista);
    lista[(*n)++] = p;
    return lista;
}

Firma *firma(Tipo *retorno, Lexema id, Simbolo **params, int n)
{
    Firma *f = nuevo(sizeof *f);
    f->retorno = retorno;
    f->id = id;
    f->params = params;
    f->n = n;
    return f;
}

static int misma_firma(Simbolo *f, Firma *g)
{
    if (!mismo_tipo(f->tipo, g->retorno) || f->n_parametros != g->n) return 0;
    for (int i = 0; i < g->n; i++)
        if (!mismo_tipo(f->parametros[i]->tipo, g->params[i]->tipo)) return 0;
    return 1;
}

void declarar_funcion(Firma *g, int con_cuerpo)
{
    char b[64];
    if (g->retorno->clase == T_STRUCT || g->retorno->clase == T_ARREGLO) {
        error_semantico(g->id.linea, "la funcion '%s' no puede devolver %s (solo valores simples)",
                        g->id.texto, nombre_tipo(g->retorno, b, sizeof b));
        g->retorno = tipo_basico(T_ERROR);
    }
    Simbolo *f = buscar(g->id.texto);
    if (f && f->clase != S_FUNCION) {
        error_semantico(g->id.linea, "'%s' ya esta declarado como variable (linea %d)", g->id.texto, f->linea);
        f = NULL;
    }
    if (f) {                                     /* ya habia un prototipo o una definicion */
        if (!misma_firma(f, g))
            error_semantico(g->id.linea, "la funcion '%s' no coincide con su declaracion de la linea %d",
                            g->id.texto, f->linea);
        if (con_cuerpo && f->definida)
            error_semantico(g->id.linea, "la funcion '%s' ya esta definida (linea %d)", g->id.texto, f->linea);
    } else {
        f = simbolo(g->id.texto, S_FUNCION, g->retorno, g->id);
        f->ambito = "global";
        instalar(f);
    }
    if (!con_cuerpo) {                           /* prototipo: solo la firma */
        if (!f->parametros) { f->parametros = g->params; f->n_parametros = g->n; }
        return;
    }
    f->definida = 1;
    f->linea = g->id.linea;
    f->parametros = g->params;                   /* los nombres de la definicion */
    f->n_parametros = g->n;
    funcion_actual = f;
    marco_actual = 0;
    ciclos_abiertos = 0;
    abrir_ambito();
    /* los argumentos se apilan en orden: el ultimo queda junto a la direccion de
       retorno. Marco:  R6+0 = R6 anterior, R6+1 = retorno, R6+2.. = parametros */
    int desp = 2;
    for (int i = g->n - 1; i >= 0; i--) {
        Simbolo *p = g->params[i];
        p->desplazamiento = desp;
        p->ambito = f->nombre;
        desp += p->por_referencia ? 1 : tamano(p->tipo);
        instalar(p);
    }
}

void terminar_funcion(Nodo *cuerpo)
{
    Simbolo *f = funcion_actual;
    if (!f) return;
    f->cuerpo = cuerpo;
    f->marco = marco_actual;
    cerrar_ambito();
    anexar(&funciones, f, NULL);
    funcion_actual = NULL;
}

void verificar_programa(void)
{
    Simbolo *m = buscar("main");
    if (!m || m->clase != S_FUNCION || !m->definida)
        error_semantico(lex_linea(), "el programa no tiene funcion main()");
    else if (m->n_parametros != 0 || (m->tipo->clase != T_INT && m->tipo->clase != T_VOID))
        error_semantico(m->linea, "main debe declararse como 'int main()' o 'void main()'");
    for (int i = 0; i < n_todos; i++)
        if (todos[i]->clase == S_FUNCION && !todos[i]->definida && todos[i]->usos > 0)
            error_semantico(todos[i]->linea, "la funcion '%s' se usa pero no se define", todos[i]->nombre);
}

/* ------------------------------- expresiones ------------------------------- */
Nodo *nodo(TipoNodo clase, int linea)
{
    Nodo *n = nuevo(sizeof *n);
    n->clase = clase;
    n->linea = linea;
    n->tipo = tipo_basico(T_VOID);
    return n;
}

static Nodo *nodo_error(int linea)
{
    Nodo *n = nodo(N_ENTERO, linea);
    n->tipo = tipo_basico(T_ERROR);
    return n;
}

Nodo *encadenar(Nodo *lista, Nodo *e)
{
    if (!lista) return e;
    if (!e) return lista;
    Nodo *x = lista;
    while (x->sig) x = x->sig;
    x->sig = e;
    return lista;
}

Nodo *constante_entera(Lexema l)
{
    Nodo *n = nodo(N_ENTERO, l.linea);
    n->entero = strtoll(l.texto, NULL, 10);
    n->texto = l.texto;
    n->tipo = tipo_basico(T_INT);
    return n;
}

Nodo *constante_real(Lexema l)
{
    Nodo *n = nodo(N_REAL, l.linea);
    double d = strtod(l.texto, NULL);
    memcpy(&n->bits, &d, sizeof d);
    n->texto = l.texto;
    n->tipo = tipo_basico(T_FLOAT);
    return n;
}

int codigo_de_escape(const char *s, int *largo)  /* 'a', '\n', ... -> codigo */
{
    *largo = 1;
    if (s[0] != '\\') return (unsigned char)s[0];
    *largo = 2;
    switch (s[1]) {
    case 'n': return '\n';
    case 't': return '\t';
    case 'r': return '\r';
    case '0': return 0;
    default:  return (unsigned char)s[1];        /* \\  \'  \" */
    }
}

Nodo *constante_caracter(Lexema l)
{
    Nodo *n = nodo(N_CARACTER, l.linea);
    int largo;
    n->entero = codigo_de_escape(l.texto + 1, &largo);
    n->texto = l.texto;
    n->tipo = tipo_basico(T_CHAR);
    return n;
}

Nodo *constante_cadena(Lexema l)
{
    Nodo *n = nodo(N_CADENA, l.linea);
    n->texto = l.texto;
    n->tipo = tipo_basico(T_CADENA);
    return n;
}

Nodo *constante_logica(int valor, int linea)
{
    Nodo *n = nodo(N_LOGICO, linea);
    n->entero = valor;
    n->tipo = tipo_basico(T_BOOL);
    return n;
}

Nodo *usar_variable(Lexema id)
{
    Simbolo *s = buscar(id.texto);
    if (!s) {
        error_semantico(id.linea, "'%s' no esta declarado", id.texto);
        return nodo_error(id.linea);
    }
    if (s->clase == S_FUNCION) {
        error_semantico(id.linea, "'%s' es una funcion: para llamarla escriba %s(...)", id.texto, id.texto);
        return nodo_error(id.linea);
    }
    s->usos++;
    Nodo *n = nodo(N_VARIABLE, id.linea);
    n->simbolo = s;
    n->texto = id.texto;
    n->tipo = s->tipo;
    return n;
}

Nodo *indexar(Nodo *var, Nodo *indice, int linea)
{
    if (var->tipo->clase == T_ERROR) return var;
    if (var->tipo->clase != T_ARREGLO) {
        error_semantico(linea, "se indexa algo que no es un arreglo (o sobran indices)");
        return nodo_error(linea);
    }
    if (indice->tipo->clase == T_FLOAT)
        error_semantico(linea, "el indice de un arreglo debe ser entero, no float");
    else if (!es_entero(indice->tipo) && indice->tipo->clase != T_ERROR)
        error_semantico(linea, "el indice de un arreglo debe ser entero");
    Nodo *n = nodo(N_INDICE, linea);
    n->a = var;
    n->b = indice;
    n->tipo = var->tipo->elemento;
    return n;
}

Nodo *acceder_campo(Nodo *var, Lexema campo)
{
    if (var->tipo->clase == T_ERROR) return var;
    if (var->tipo->clase != T_STRUCT) {
        error_semantico(campo.linea, "'.%s': se pide un campo de algo que no es un registro", campo.texto);
        return nodo_error(campo.linea);
    }
    for (Campo *c = var->tipo->estructura->campos; c; c = c->sig)
        if (strcmp(c->nombre, campo.texto) == 0) {
            Nodo *n = nodo(N_CAMPO, campo.linea);
            n->a = var;
            n->campo = c;
            n->tipo = c->tipo;
            return n;
        }
    error_semantico(campo.linea, "'struct %s' no tiene el campo '%s'",
                    var->tipo->estructura->nombre, campo.texto);
    return nodo_error(campo.linea);
}

static int es_designador(const Nodo *e)          /* variable, elemento o campo */
{
    return e->clase == N_VARIABLE || e->clase == N_INDICE || e->clase == N_CAMPO;
}

Nodo *llamar(Lexema id, Nodo *args)
{
    Simbolo *f = buscar(id.texto);
    if (!f) { error_semantico(id.linea, "la funcion '%s' no esta declarada", id.texto); return nodo_error(id.linea); }
    if (f->clase != S_FUNCION) {
        error_semantico(id.linea, "'%s' no es una funcion", id.texto);
        return nodo_error(id.linea);
    }
    f->usos++;
    int n = 0;
    for (Nodo *a = args; a; a = a->sig) n++;
    if (n != f->n_parametros) {
        error_semantico(id.linea, "'%s' espera %d argumento(s) y recibe %d", id.texto, f->n_parametros, n);
        return nodo_error(id.linea);
    }
    Nodo *lista = NULL, *a = args;
    char contexto[96], b1[64], b2[64];
    for (int i = 0; i < n; i++) {
        Nodo *sig = a->sig;
        a->sig = NULL;
        Simbolo *p = f->parametros[i];
        snprintf(contexto, sizeof contexto, "el argumento %d de '%s'", i + 1, id.texto);
        if (p->por_referencia || p->tipo->clase == T_STRUCT) {     /* arreglo o registro */
            if (a->tipo->clase != T_ERROR && (!es_designador(a) || !mismo_tipo(p->tipo, a->tipo)))
                error_semantico(id.linea, "%s debe ser una variable de tipo %s (es %s)", contexto,
                                nombre_tipo(p->tipo, b1, sizeof b1), nombre_tipo(a->tipo, b2, sizeof b2));
        } else
            a = convertir(a, p->tipo, id.linea, contexto);
        lista = encadenar(lista, a);
        a = sig;
    }
    Nodo *c = nodo(N_LLAMADA, id.linea);
    c->simbolo = f;
    c->texto = id.texto;
    c->a = lista;
    c->tipo = f->tipo;
    return c;
}

static const char *operador(int op)
{
    switch (op) {
    case 701: return "+";  case 702: return "-";  case 703: return "*";
    case 704: return "/";  case 705: return "%";
    case 801: return "=="; case 802: return "!="; case 803: return "<";
    case 804: return "<="; case 805: return ">";  case 806: return ">=";
    case 901: return "&&"; case 902: return "||"; case 903: return "!";
    }
    return "?";
}

Nodo *binario(int op, Nodo *a, Nodo *b, int linea)
{
    if (a->tipo->clase == T_ERROR || b->tipo->clase == T_ERROR) return nodo_error(linea);
    if (!es_numerico(a->tipo) || !es_numerico(b->tipo)) {
        char b1[64], b2[64];
        error_semantico(linea, "operandos no validos para '%s' (%s y %s)", operador(op),
                        nombre_tipo(a->tipo, b1, sizeof b1), nombre_tipo(b->tipo, b2, sizeof b2));
        return nodo_error(linea);
    }
    Tipo *t = (a->tipo->clase == T_FLOAT || b->tipo->clase == T_FLOAT) ? tipo_basico(T_FLOAT)
                                                                        : tipo_basico(T_INT);
    if (op == 705 && t->clase == T_FLOAT) {
        error_semantico(linea, "'%%' solo se aplica a enteros");
        return nodo_error(linea);
    }
    Nodo *n = nodo(N_BINARIO, linea);
    n->op = op;
    n->a = convertir(a, t, linea, "la operacion");
    n->b = convertir(b, t, linea, "la operacion");
    n->tipo = t;
    return n;
}

Nodo *relacional(int op, Nodo *a, Nodo *b, int linea)
{
    if (a->tipo->clase == T_ERROR || b->tipo->clase == T_ERROR) return nodo_error(linea);
    if (!es_numerico(a->tipo) || !es_numerico(b->tipo)) {
        char b1[64], b2[64];
        error_semantico(linea, "no se pueden comparar %s y %s con '%s'",
                        nombre_tipo(a->tipo, b1, sizeof b1), nombre_tipo(b->tipo, b2, sizeof b2), operador(op));
        return nodo_error(linea);
    }
    Nodo *n = nodo(N_RELACIONAL, linea);
    n->op = op;
    if (a->tipo->clase == T_FLOAT || b->tipo->clase == T_FLOAT) {   /* comparacion con la FPU */
        n->a = convertir(a, tipo_basico(T_FLOAT), linea, "la comparacion");
        n->b = convertir(b, tipo_basico(T_FLOAT), linea, "la comparacion");
    } else {
        n->a = a;
        n->b = b;
    }
    n->tipo = tipo_basico(T_BOOL);
    return n;
}

Nodo *condicion(Nodo *e, const char *contexto)
{
    if (e->tipo->clase != T_ERROR && !es_escalar(e->tipo)) {
        char b[64];
        error_semantico(e->linea, "%s debe ser un valor simple (int, float, bool o char), no %s",
                        contexto, nombre_tipo(e->tipo, b, sizeof b));
    }
    return e;
}

Nodo *logico(int op, Nodo *a, Nodo *b, int linea)
{
    Nodo *n = nodo(op == 901 ? N_Y : op == 902 ? N_O : N_NO, linea);
    n->op = op;
    n->a = condicion(a, "el operando de un operador logico");
    if (b) n->b = condicion(b, "el operando de un operador logico");
    n->tipo = tipo_basico(T_BOOL);
    return n;
}

Nodo *negativo(Nodo *a, int linea)
{
    if (a->tipo->clase == T_ERROR) return a;
    if (!es_numerico(a->tipo)) {
        error_semantico(linea, "el '-' unario solo se aplica a numeros");
        return nodo_error(linea);
    }
    Nodo *n = nodo(N_NEGATIVO, linea);
    n->a = convertir(a, a->tipo->clase == T_FLOAT ? tipo_basico(T_FLOAT) : tipo_basico(T_INT), linea, "el '-'");
    n->tipo = n->a->tipo;
    return n;
}

Nodo *convertir(Nodo *e, Tipo *destino, int linea, const char *contexto)
{
    Clase o = e->tipo->clase, d = destino->clase;
    if (o == T_ERROR || d == T_ERROR || mismo_tipo(e->tipo, destino)) return e;
    if (es_escalar(e->tipo) && es_escalar(destino)) {
        if (es_entero(e->tipo) && (d == T_INT || d == T_CHAR)) return e;   /* misma representacion */
        Nodo *n = nodo(N_CONVERSION, linea);
        n->a = e;
        n->tipo = destino;
        if (o == T_FLOAT && d != T_BOOL)
            aviso_semantico(linea, "en %s el valor float se trunca a %s", contexto, d == T_INT ? "int" : "char");
        return n;
    }
    char b1[64], b2[64];
    if (o == T_CADENA)
        error_semantico(linea, "una cadena solo puede usarse dentro de print (en %s)", contexto);
    else
        error_semantico(linea, "en %s no se puede convertir %s a %s", contexto,
                        nombre_tipo(e->tipo, b1, sizeof b1), nombre_tipo(destino, b2, sizeof b2));
    return nodo_error(linea);
}

/* -------------------------------- sentencias -------------------------------- */
static Simbolo *raiz(Nodo *e)                    /* variable de la que sale un designador */
{
    while (e && (e->clase == N_INDICE || e->clase == N_CAMPO)) e = e->a;
    return (e && e->clase == N_VARIABLE) ? e->simbolo : NULL;
}

static void verificar_destino(Nodo *d, const char *que)
{
    Simbolo *s = raiz(d);
    if (s && s->constante)
        error_semantico(d->linea, "no se puede %s la constante '%s'", que, s->nombre);
    if (d->tipo->clase == T_ARREGLO)
        error_semantico(d->linea, "no se puede %s un arreglo completo (hay que hacerlo elemento por elemento)", que);
}

Nodo *asignar(Nodo *destino, Nodo *valor, int linea)
{
    Nodo *n = nodo(N_ASIGNACION, linea);
    n->a = destino;
    n->b = valor;
    if (destino->tipo->clase == T_ERROR || valor->tipo->clase == T_ERROR) return n;
    verificar_destino(destino, "asignar a");
    if (destino->tipo->clase == T_STRUCT) {
        char b1[64], b2[64];
        if (!mismo_tipo(destino->tipo, valor->tipo) || !es_designador(valor))
            error_semantico(linea, "no se puede asignar %s a un %s",
                            nombre_tipo(valor->tipo, b1, sizeof b1), nombre_tipo(destino->tipo, b2, sizeof b2));
        return n;
    }
    if (destino->tipo->clase != T_ARREGLO)
        n->b = convertir(valor, destino->tipo, linea, "la asignacion");
    return n;
}

Nodo *sentencia_llamada(Nodo *llamada)
{
    Nodo *n = nodo(N_EXPRESION, llamada->linea);
    n->a = llamada;
    return n;
}

Nodo *si(Nodo *cond, Nodo *entonces, Nodo *sino, int linea)
{
    Nodo *n = nodo(N_SI, linea);
    n->a = condicion(cond, "la condicion del if");
    n->b = entonces;
    n->c = sino;
    return n;
}

Nodo *mientras(Nodo *cond, Nodo *cuerpo, int linea)
{
    Nodo *n = nodo(N_MIENTRAS, linea);
    n->a = condicion(cond, "la condicion del while");
    n->b = cuerpo;
    return n;
}

Nodo *hacer(Nodo *cuerpo, Nodo *cond, int linea)
{
    Nodo *n = nodo(N_HACER, linea);
    n->a = cuerpo;
    n->b = condicion(cond, "la condicion del do-while");
    return n;
}

Nodo *para(Nodo *ini, Nodo *cond, Nodo *paso, Nodo *cuerpo, int linea)
{
    Nodo *n = nodo(N_PARA, linea);
    n->a = ini;
    n->b = cond ? condicion(cond, "la condicion del for") : NULL;
    n->c = paso;
    n->d = cuerpo;
    return n;
}

Nodo *romper(int linea, int es_continuar)
{
    /* tras un error de sintaxis el ciclo pudo descartarse: no se informa */
    if (ciclos_abiertos == 0 && !errores_sintacticos)
        error_semantico(linea, "'%s' solo puede usarse dentro de un ciclo", es_continuar ? "continue" : "break");
    return nodo(es_continuar ? N_CONTINUAR : N_ROMPER, linea);
}

Nodo *retornar(Nodo *valor, int linea)
{
    Nodo *n = nodo(N_RETORNAR, linea);
    Simbolo *f = funcion_actual;
    if (!f) return n;
    if (f->tipo->clase == T_VOID && valor) {
        error_semantico(linea, "la funcion void '%s' no puede devolver un valor", f->nombre);
        return n;
    }
    if (f->tipo->clase != T_VOID && f->tipo->clase != T_ERROR && !valor) {
        error_semantico(linea, "la funcion '%s' debe devolver un valor", f->nombre);
        return n;
    }
    if (valor) n->a = convertir(valor, f->tipo, linea, "el valor de return");
    return n;
}

Nodo *imprimir(Nodo *args, int linea)
{
    for (Nodo *a = args; a; a = a->sig)
        if (a->tipo->clase != T_ERROR && a->tipo->clase != T_CADENA && !es_escalar(a->tipo)) {
            char b[64];
            error_semantico(linea, "print no puede mostrar un valor de tipo %s", nombre_tipo(a->tipo, b, sizeof b));
        }
    Nodo *n = nodo(N_IMPRIMIR, linea);
    n->a = args;
    return n;
}

Nodo *leer(Nodo *vars, int linea)
{
    for (Nodo *v = vars; v; v = v->sig) {
        if (v->tipo->clase == T_ERROR) continue;
        verificar_destino(v, "leer en");
        if (!es_escalar(v->tipo)) {
            char b[64];
            error_semantico(linea, "read solo lee valores simples, no %s", nombre_tipo(v->tipo, b, sizeof b));
        }
    }
    Nodo *n = nodo(N_LEER, linea);
    n->a = vars;
    return n;
}

Nodo *bloque(Nodo *sentencias, int linea)
{
    Nodo *n = nodo(N_BLOQUE, linea);
    n->a = sentencias;
    return n;
}

/* -------------------------- listado de la tabla -------------------------- */
void imprimir_tabla(FILE *f)
{
    char b[64], dir[48];
    fprintf(f, "\nTABLA DE SIMBOLOS DEL COMPILADOR (analisis semantico)\n");
    fprintf(f, "  #  %-20s %-10s %-22s %-14s %3s %-24s %5s %4s %s\n", "NOMBRE", "CLASE", "TIPO",
            "AMBITO", "NIV", "DIRECCION", "LINEA", "USOS", "LEXICO");
    for (int i = 0; i < n_todos; i++) {
        Simbolo *s = todos[i];
        const char *clase = s->clase == S_FUNCION ? "funcion" : s->clase == S_PARAMETRO ? "parametro"
                          : s->constante ? "constante" : "variable";
        if (s->clase == S_FUNCION) snprintf(dir, sizeof dir, "f_%s (marco %d)", s->nombre, s->marco);
        else if (s->global) snprintf(dir, sizeof dir, "g_%s", s->nombre);
        else snprintf(dir, sizeof dir, "R6%+d%s", s->desplazamiento, s->por_referencia ? " (ref)" : "");
        fprintf(f, "%3d  %-20s %-10s %-22s %-14s %3d %-24s %5d %4d S%d\n", i + 1, s->nombre, clase,
                nombre_tipo(s->tipo, b, sizeof b), s->ambito, s->nivel, dir, s->linea, s->usos,
                s->entrada_lexica);
    }
    if (n_estructuras) {
        fprintf(f, "\nREGISTROS (struct)\n");
        for (int i = 0; i < n_estructuras; i++) {
            Estructura *e = estructuras[i];
            fprintf(f, "  struct %s: %d palabra(s)\n", e->nombre, e->tamano);
            for (Campo *c = e->campos; c; c = c->sig)
                fprintf(f, "      +%-3d %-20s %s\n", c->desplazamiento, c->nombre, nombre_tipo(c->tipo, b, sizeof b));
        }
    }
}

/* recuperacion de un error sintactico fuera de una funcion: se cierran
   los ambitos que hayan quedado abiertos */
void recuperar_nivel_global(void)
{
    while (nivel > 0) cerrar_ambito();
    funcion_actual = NULL;
    ciclos_abiertos = 0;
}
