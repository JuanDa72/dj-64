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
 *     parametros como desplazamiento respecto a R6 (marco de la funcion);
 *   - actores (proyecto): estado privado, manejadores de mensajes, crear,
 *     enviar y migrar. Un actor no puede tocar variables globales, ni
 *     directamente ni por medio de una funcion: solo comparte mensajes.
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

Actor *actores = NULL;
static Actor *actor_actual = NULL;           /* actor que se esta definiendo */

/* llamadas entre funciones: para saber si un actor llega a una global */
typedef struct Arco { Simbolo *quien, *a_quien; int linea; struct Arco *sig; } Arco;
static Arco *arcos = NULL;
/* crear y enviar que nombran un actor aun sin definir: se revisan al final */
typedef struct Pendiente { Nodo *nodo; struct Pendiente *sig; } Pendiente;
static Pendiente *pendientes = NULL;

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
    if (a->clase == T_ACTOR) return a->actor == b->actor;
    if (a->clase == T_ARREGLO)
        return (a->longitud == b->longitud || !a->longitud || !b->longitud)
               && mismo_tipo(a->elemento, b->elemento);
    return 1;
}

const char *nombre_tipo(const Tipo *t, char *buf, size_t n)
{
    static const char *nombres[] = {"<error>", "void", "int", "float", "bool", "char", "cadena"};
    if (t->clase == T_STRUCT) snprintf(buf, n, "struct %s", t->estructura->nombre);
    else if (t->clase == T_ACTOR) snprintf(buf, n, "actor %s", t->actor->nombre);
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

static void anotar(Simbolo *s)                  /* solo para el listado: no es un nombre visible */
{
    s->nivel = nivel;
    if (n_todos < MAX_PILA) todos[n_todos++] = s;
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
    int de_estado = actor_actual && funcion_actual == actor_actual->constructor;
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
    if (de_estado) {                            /* estado de un actor: dentro de su bloque */
        s->actor = actor_actual;
        s->desplazamiento = actor_actual->tamano;
        if (tamano(tt) > MAX_ESTADO - actor_actual->tamano)
            error_semantico(id.linea, "el estado del actor '%s' ocupa mas de %d palabras",
                            actor_actual->nombre, MAX_ESTADO - ENCABEZADO_ACTOR);
        else
            actor_actual->tamano += tamano(tt);
    } else if (!s->global) {                    /* local: debajo de R6, en el marco de la funcion */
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

/* empieza el cuerpo de una funcion: abre su ambito y da direccion a sus
   parametros. Los argumentos se apilan en orden: el ultimo queda junto a la
   direccion de retorno. Marco:  R6+0 = R6 anterior, R6+1 = retorno, R6+2..
   = parametros; en un manejador sigue la direccion del estado del actor */
static void abrir_marco(Simbolo *f, Simbolo **params, int n)
{
    f->parametros = params;
    f->n_parametros = n;
    funcion_actual = f;
    marco_actual = 0;
    ciclos_abiertos = 0;
    abrir_ambito();
    int desp = 2;
    for (int i = n - 1; i >= 0; i--) {
        Simbolo *p = params[i];
        p->desplazamiento = desp;
        p->ambito = f->nombre;
        desp += p->por_referencia ? 1 : tamano(p->tipo);
        instalar(p);
    }
    f->desp_estado = desp;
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
    abrir_marco(f, g->params, g->n);             /* los nombres de la definicion */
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

static void verificar_actores(void);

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
    verificar_actores();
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
    if (funcion_actual && s->global && !s->constante) {
        if (funcion_actual->actor)
            error_semantico(id.linea, "un actor no puede usar la variable global '%s': solo su estado y los mensajes", id.texto);
        else if (!funcion_actual->usa_global)
            funcion_actual->usa_global = s;
    }
    if (actor_actual && s->clase == S_PARAMETRO && s->nivel == 1 && funcion_actual != actor_actual->constructor) {
        error_semantico(id.linea, "'%s' es un parametro de creacion de '%s': guardelo en una variable de estado",
                        id.texto, actor_actual->nombre);
        return nodo_error(id.linea);
    }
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

/* argumentos de una llamada, de crear o de un mensaje: cantidad y tipos. Deja
   en *args la lista ya convertida; devuelve 0 si la cantidad no coincide */
static int revisar_argumentos(Simbolo *f, Nodo **args, int linea)
{
    int n = 0;
    for (Nodo *a = *args; a; a = a->sig) n++;
    if (n != f->n_parametros) {
        error_semantico(linea, "'%s' espera %d argumento(s) y recibe %d", f->nombre, f->n_parametros, n);
        return 0;
    }
    Nodo *lista = NULL, *a = *args;
    char contexto[96], b1[64], b2[64];
    for (int i = 0; i < n; i++) {
        Nodo *sig = a->sig;
        a->sig = NULL;
        Simbolo *p = f->parametros[i];
        snprintf(contexto, sizeof contexto, "el argumento %d de '%s'", i + 1, f->nombre);
        if (p->por_referencia || p->tipo->clase == T_STRUCT) {     /* arreglo o registro */
            if (a->tipo->clase != T_ERROR && (!es_designador(a) || !mismo_tipo(p->tipo, a->tipo)))
                error_semantico(linea, "%s debe ser una variable de tipo %s (es %s)", contexto,
                                nombre_tipo(p->tipo, b1, sizeof b1), nombre_tipo(a->tipo, b2, sizeof b2));
        } else
            a = convertir(a, p->tipo, linea, contexto);
        lista = encadenar(lista, a);
        a = sig;
    }
    *args = lista;
    return 1;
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
    if (funcion_actual) {
        Arco *x = nuevo(sizeof *x);
        *x = (Arco){funcion_actual, f, id.linea, arcos};
        arcos = x;
    }
    if (!revisar_argumentos(f, &args, id.linea)) return nodo_error(id.linea);
    Nodo *c = nodo(N_LLAMADA, id.linea);
    c->simbolo = f;
    c->texto = id.texto;
    c->a = args;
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
    int referencias = a->tipo->clase == T_ACTOR && mismo_tipo(a->tipo, b->tipo) && op <= 802;   /* == y != */
    if (!referencias && (!es_numerico(a->tipo) || !es_numerico(b->tipo))) {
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
        if (a->tipo->clase != T_ERROR && a->tipo->clase != T_CADENA && a->tipo->clase != T_ACTOR
            && !es_escalar(a->tipo)) {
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

/* -------------------------------- actores -------------------------------- */
static Actor *buscar_actor(Lexema id)            /* si es la primera vez que se nombra, lo anota */
{
    Actor **a = &actores;
    int n = 1;
    for (; *a; a = &(*a)->sig, n++)
        if (strcmp((*a)->nombre, id.texto) == 0) return *a;
    Actor *x = nuevo(sizeof *x);
    x->nombre = strdup(id.texto);
    x->numero = n;
    x->linea = id.linea;
    return *a = x;
}

Tipo *tipo_actor(Lexema id)                      /* puede nombrar un actor que se define despues */
{
    Tipo *t = nuevo(sizeof *t);
    t->clase = T_ACTOR;
    t->actor = buscar_actor(id);
    return t;
}

static const char *etiqueta_actor(char letra, Actor *a, const char *nombre)
{
    char b[80];
    snprintf(b, sizeof b, "%c%d_%s", letra, a->numero, nombre);
    return strdup(b);
}

/* lo que viaja en un mensaje se copia: sin arreglos (serian una direccion de
   la memoria de otra maquina) y a lo mas MAX_ARGUMENTOS palabras */
static void revisar_carga(const char *nombre, ListaParametros p, int linea)
{
    int palabras = 0;
    for (int i = 0; i < p.n; i++) {
        palabras += tamano(p.v[i]->tipo);
        if (p.v[i]->por_referencia)
            error_semantico(p.v[i]->linea, "'%s' no puede recibir el arreglo '%s': los actores no comparten memoria",
                            nombre, p.v[i]->nombre);
    }
    if (palabras > MAX_ARGUMENTOS)
        error_semantico(linea, "los argumentos de '%s' ocupan %d palabras (a lo mas %d)", nombre, palabras, MAX_ARGUMENTOS);
}

void empezar_actor(Lexema id)
{
    Actor *a = buscar_actor(id);
    if (a->definido) {
        error_semantico(id.linea, "el actor '%s' ya esta definido (linea %d)", id.texto, a->linea);
        a = nuevo(sizeof *a);                    /* se analiza, pero no reemplaza al primero */
        a->nombre = strdup(id.texto);
    }
    a->definido = 1;
    a->linea = id.linea;
    a->tamano = ENCABEZADO_ACTOR;
    Simbolo *c = simbolo(id.texto, S_FUNCION, tipo_basico(T_VOID), id);
    c->actor = a;
    c->definida = 1;
    c->etiqueta = etiqueta_actor('c', a, a->nombre);
    anotar(c);
    a->constructor = c;
    actor_actual = a;
}

void parametros_actor(ListaParametros p)
{
    revisar_carga(actor_actual->nombre, p, actor_actual->linea);
    abrir_marco(actor_actual->constructor, p.v, p.n);
}

void agregar_estado(Nodo *declaraciones)         /* el constructor da los valores iniciales */
{
    if (actor_actual)
        actor_actual->constructor->cuerpo = encadenar(actor_actual->constructor->cuerpo, declaraciones);
}

void empezar_manejador(Lexema id, ListaParametros p)
{
    Actor *a = actor_actual;
    if (!a) return;
    Simbolo *m = simbolo(id.texto, S_FUNCION, tipo_basico(T_VOID), id);
    m->actor = a;
    m->definida = 1;
    m->etiqueta = etiqueta_actor('m', a, id.texto);
    revisar_carga(id.texto, p, id.linea);
    anotar(m);
    int repetido = 0;
    for (int i = 0; i < a->n_manejadores; i++)
        if (strcmp(a->manejadores[i]->nombre, id.texto) == 0) {
            error_semantico(id.linea, "el actor '%s' ya recibe el mensaje '%s' (linea %d)",
                            a->nombre, id.texto, a->manejadores[i]->linea);
            repetido = 1;
        }
    if (!repetido) a->manejadores = agregar_parametro(a->manejadores, &a->n_manejadores, m);
    abrir_marco(m, p.v, p.n);
}

void terminar_manejador(Nodo *cuerpo)
{
    if (!actor_actual) return;
    funcion_actual->cuerpo = cuerpo;
    funcion_actual->marco = marco_actual;
    cerrar_ambito();
    funcion_actual = actor_actual->constructor;
    marco_actual = 0;
    ciclos_abiertos = 0;
}

void terminar_actor(void)
{
    if (!actor_actual) return;
    cerrar_ambito();
    actor_actual->definido = 2;
    actor_actual = NULL;
    funcion_actual = NULL;
}

static int revisar_maquina(Nodo *m, int linea, const char *donde)
{
    if (m->tipo->clase == T_ERROR || es_entero(m->tipo)) return 1;
    char b[64];
    error_semantico(linea, "la maquina de '%s' debe ser un entero, no %s", donde, nombre_tipo(m->tipo, b, sizeof b));
    return 0;
}

/* crear o enviar cuando ya se conoce el actor completo */
static void resolver(Nodo *n)
{
    Actor *a = n->clase == N_CREAR ? n->tipo->actor : n->a->tipo->actor;
    if (a->definido != 2) return;
    if (n->clase == N_CREAR) {
        a->constructor->usos++;
        revisar_argumentos(a->constructor, &n->b, n->linea);
        return;
    }
    for (int i = 0; i < a->n_manejadores; i++)
        if (strcmp(a->manejadores[i]->nombre, n->texto) == 0) {
            n->op = i;
            n->simbolo = a->manejadores[i];
            n->simbolo->usos++;
            revisar_argumentos(n->simbolo, &n->b, n->linea);
            return;
        }
    error_semantico(n->linea, "el actor '%s' no recibe el mensaje '%s'", a->nombre, n->texto);
}

static void resolver_o_aplazar(Nodo *n, Actor *a)
{
    if (a->definido == 2) { resolver(n); return; }
    Pendiente **p = &pendientes;
    while (*p) p = &(*p)->sig;
    *p = nuevo(sizeof **p);
    (*p)->nodo = n;
}

Nodo *crear_actor(Lexema id, Nodo *args, Nodo *maquina)
{
    Nodo *n = nodo(N_CREAR, id.linea);
    n->texto = id.texto;
    n->a = maquina;
    n->b = args;
    n->tipo = tipo_actor(id);
    if (!funcion_actual)
        error_semantico(id.linea, "'crear' solo puede usarse dentro de una funcion o de un actor");
    if (maquina) revisar_maquina(maquina, id.linea, "crear");
    resolver_o_aplazar(n, n->tipo->actor);
    return n;
}

Nodo *enviar(Nodo *destino, Lexema operacion, Nodo *args, int linea)
{
    Nodo *n = nodo(N_ENVIAR, linea);
    n->texto = operacion.texto;
    n->a = destino;
    n->b = args;
    if (destino->tipo->clase == T_ERROR) return n;
    if (destino->tipo->clase != T_ACTOR) {
        char b[64];
        error_semantico(linea, "el destino de 'enviar' debe ser un actor, no %s", nombre_tipo(destino->tipo, b, sizeof b));
        return n;
    }
    resolver_o_aplazar(n, destino->tipo->actor);
    return n;
}

Nodo *migrar(Nodo *maquina, int linea)
{
    Nodo *n = nodo(N_MIGRAR, linea);
    n->a = maquina;
    if (!actor_actual || funcion_actual == actor_actual->constructor)
        error_semantico(linea, "'migrar' solo puede usarse dentro de un manejador (recibir)");
    revisar_maquina(maquina, linea, "migrar");
    return n;
}

Nodo *yo(int linea)
{
    if (!actor_actual) {
        error_semantico(linea, "'yo' solo puede usarse dentro de un actor");
        return nodo_error(linea);
    }
    Nodo *n = nodo(N_YO, linea);
    Tipo *t = nuevo(sizeof *t);
    t->clase = T_ACTOR;
    t->actor = actor_actual;
    n->tipo = t;
    return n;
}

Nodo *aqui(int linea)
{
    Nodo *n = nodo(N_AQUI, linea);
    n->tipo = tipo_basico(T_INT);
    if (!actores)
        error_semantico(linea, "'aqui' solo tiene sentido en un programa con actores");
    return n;
}

/* al final del programa: lo que necesitaba conocer todos los actores y funciones */
static void verificar_actores(void)
{
    for (Actor *a = actores; a; a = a->sig)
        if (!a->definido) error_semantico(a->linea, "el actor '%s' se usa pero no se define", a->nombre);
    for (Pendiente *p = pendientes; p; p = p->sig) resolver(p->nodo);

    /* una funcion usa una global si llama a otra que la usa (hasta que no cambie nada) */
    for (int cambio = 1; cambio; ) {
        cambio = 0;
        for (Arco *x = arcos; x; x = x->sig)
            if (!x->quien->actor && !x->quien->usa_global && x->a_quien->usa_global) {
                x->quien->usa_global = x->a_quien->usa_global;
                cambio = 1;
            }
    }
    for (Arco *x = arcos; x; x = x->sig)
        if (x->quien->actor && x->a_quien->usa_global)
            error_semantico(x->linea, "un actor no puede llamar a '%s': esa funcion usa la variable global '%s'",
                            x->a_quien->nombre, x->a_quien->usa_global->nombre);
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
        const char *clase = s->clase == S_FUNCION && s->actor
                            ? (s == s->actor->constructor ? "actor" : "manejador")
                          : s->actor ? (s->constante ? "constante" : "estado")
                          : s->clase == S_FUNCION ? "funcion" : s->clase == S_PARAMETRO ? "parametro"
                          : s->constante ? "constante" : "variable";
        if (s->clase == S_FUNCION && s->actor) snprintf(dir, sizeof dir, "%.31s (marco %d)", s->etiqueta, s->marco);
        else if (s->actor) snprintf(dir, sizeof dir, "estado+%d", s->desplazamiento);
        else if (s->clase == S_FUNCION) snprintf(dir, sizeof dir, "f_%s (marco %d)", s->nombre, s->marco);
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
    if (actores) {
        fprintf(f, "\nACTORES\n");
        for (Actor *x = actores; x; x = x->sig) {
            fprintf(f, "  %d. actor %s: %d palabra(s) de estado, %d con el encabezado\n", x->numero, x->nombre,
                    x->tamano - ENCABEZADO_ACTOR, x->tamano);
            for (int i = 0; i < x->n_manejadores; i++)
                fprintf(f, "      operacion %-3d %s\n", i, x->manejadores[i]->nombre);
        }
    }
}

/* recuperacion de un error sintactico fuera de una funcion: se cierran
   los ambitos que hayan quedado abiertos */
void recuperar_nivel_global(void)
{
    while (nivel > 0) cerrar_ambito();
    funcion_actual = NULL;
    actor_actual = NULL;
    ciclos_abiertos = 0;
}
