/* =====================================================================
 * djl.h - Estructuras compartidas del COMPILADOR de DJL para el DJ-64.
 * Taller 02 - Lenguajes de programacion (2025966) - Grupo 2 2026-2
 *
 *   lexico.l      analizador lexico (Taller 01, modo -DCOMPILADOR)
 *   compilador.y  analizador sintactico (Bison) y acciones semanticas
 *   semantico.c   tabla de simbolos con ambitos, tipos y comprobaciones
 *   generador.c   generacion de codigo ensamblador del DJ-64
 *
 * Cada produccion de la gramatica construye un nodo del arbol sintactico
 * y, al mismo tiempo, hace su accion semantica: declara o busca nombres,
 * calcula el tipo de la expresion e inserta conversiones (int -> float).
 * Si no hubo errores, el generador recorre el arbol y escribe el .asm.
 * ===================================================================== */
#ifndef DJL_H
#define DJL_H

#include <stdio.h>
#include <stdint.h>

/* ---------------------------- tipos de datos ---------------------------- */
typedef enum { T_ERROR, T_VOID, T_INT, T_FLOAT, T_BOOL, T_CHAR,
               T_CADENA, T_STRUCT, T_ARREGLO,
               T_ACTOR } Clase;  /* T_ACTOR: referencia a un actor (su identificador) */

typedef struct Tipo Tipo;
typedef struct Actor Actor;
typedef struct Campo {
    char *nombre;
    Tipo *tipo;
    int desplazamiento;          /* palabra donde empieza dentro del registro */
    struct Campo *sig;
} Campo;
typedef struct Estructura {
    char *nombre;
    Campo *campos;
    int tamano;                  /* palabras */
    int linea;
} Estructura;
struct Tipo {
    Clase clase;
    Tipo *elemento;              /* T_ARREGLO: tipo de cada elemento */
    int longitud;                /* T_ARREGLO: elementos (0 = parametro int v[]) */
    Estructura *estructura;      /* T_STRUCT */
    Actor *actor;                /* T_ACTOR */
};

/* --------------------------- tabla de simbolos --------------------------- */
typedef enum { S_VARIABLE, S_PARAMETRO, S_FUNCION } ClaseSimbolo;

typedef struct Nodo Nodo;
typedef struct Simbolo Simbolo;
struct Simbolo {
    char *nombre;
    ClaseSimbolo clase;
    Tipo *tipo;                  /* variable: su tipo; funcion: tipo de retorno */
    int constante;               /* declarada con const */
    int global;                  /* variable global: etiqueta g_nombre */
    int desplazamiento;          /* local o parametro: direccion = R6 + desplazamiento */
    int por_referencia;          /* parametro arreglo: la celda guarda su direccion */
    const char *ambito;          /* "global" o nombre de la funcion */
    int nivel;                   /* profundidad de bloque (0 = global) */
    int linea;                   /* linea de la declaracion */
    int entrada_lexica;          /* indice en la tabla de simbolos del lexico */
    int usos;
    long long valor;             /* const entera con valor conocido al compilar */
    int con_valor;
    /* funciones */
    struct Simbolo **parametros;
    int n_parametros;
    int definida;                /* 1 si ya tiene cuerpo (0: solo prototipo) */
    int marco;                   /* palabras de variables locales */
    Nodo *cuerpo;
    /* actores */
    Actor *actor;                /* variable de estado, constructor o manejador: de quien es */
    const char *etiqueta;        /* constructor y manejador: su etiqueta en ensamblador */
    int desp_estado;             /* constructor y manejador: R6 + esto guarda la direccion del estado */
    Simbolo *usa_global;         /* funcion: variable global que usa, directamente o no */
};

/* Definicion de un actor. El estado ocupa palabras seguidas, despues de un
   encabezado de 3 (id, clase, maquina a la que pidio migrar). El codigo de
   operacion de un mensaje es la posicion de su manejador en la lista. */
#define ENCABEZADO_ACTOR 3
#define MAX_ESTADO       4096    /* ACT_PAL_ESTADO en actores.asm */
#define MAX_ARGUMENTOS   13      /* palabras de argumentos que caben en un mensaje */
struct Actor {
    char *nombre;
    int numero;                  /* clase: 1, 2, ... en el orden en que se nombran */
    int definido, linea;         /* linea: la de la definicion o la del primer uso */
    int tamano;                  /* palabras de estado, con el encabezado */
    Simbolo *constructor;        /* sus parametros y, como cuerpo, los valores iniciales */
    Simbolo **manejadores;
    int n_manejadores;
    Actor *sig;
};

/* ----------------------- arbol sintactico abstracto ----------------------- */
typedef enum {
    /* expresiones */
    N_ENTERO, N_REAL, N_CARACTER, N_CADENA, N_LOGICO,
    N_VARIABLE, N_INDICE, N_CAMPO, N_LLAMADA,
    N_BINARIO, N_RELACIONAL, N_NEGATIVO, N_Y, N_O, N_NO, N_CONVERSION,
    N_CREAR, N_YO, N_AQUI,
    /* sentencias */
    N_BLOQUE, N_DECLARACION, N_ASIGNACION, N_SI, N_MIENTRAS, N_HACER, N_PARA,
    N_ROMPER, N_CONTINUAR, N_RETORNAR, N_IMPRIMIR, N_LEER, N_EXPRESION, N_VACIA,
    N_ENVIAR, N_MIGRAR
} TipoNodo;

struct Nodo {
    TipoNodo clase;
    int linea;
    Tipo *tipo;                  /* tipo de la expresion */
    int op;                      /* operador: codigo del token (701 '+', 803 '<', ...) */
    long long entero;            /* N_ENTERO, N_CARACTER, N_LOGICO */
    uint64_t bits;               /* N_REAL: patron IEEE 754 */
    char *texto;                 /* lexema (constantes, nombres) */
    int etiqueta;                /* N_REAL / N_CADENA / N_ENTERO grande: dato k<n> o s<n> */
    Simbolo *simbolo;            /* N_VARIABLE, N_LLAMADA, N_DECLARACION */
    Campo *campo;                /* N_CAMPO */
    Nodo *a, *b, *c, *d;         /* hijos (segun la clase) */
    Nodo *sig;                   /* siguiente en una lista (sentencias, argumentos) */
};

/* Lexema que el analizador lexico entrega con cada token (yylval.lex) */
typedef struct { char *texto; int linea; int entrada; } Lexema;

/* atributos de algunas producciones del analizador sintactico */
typedef struct { Lexema id; Nodo *dims; Nodo *inicial; } Declarador;          /* x[3] = expr */
typedef struct { Tipo *tipo; int constante; Nodo *nodos; } Declaraciones;     /* int a, b = 2 */
typedef struct { struct Simbolo **v; int n; } ListaParametros;

/* ---------------------------- semantico.c ---------------------------- */
extern int errores_semanticos;
extern int errores_sintacticos;          /* compilador.y */
extern Simbolo *funcion_actual;
extern int ciclos_abiertos;

void error_semantico(int linea, const char *formato, ...);
void aviso_semantico(int linea, const char *formato, ...);

Tipo *tipo_basico(Clase c);
Tipo *tipo_arreglo(Tipo *elemento, int longitud);
Tipo *tipo_struct(const char *nombre, int linea);
int tamano(const Tipo *t);
int es_escalar(const Tipo *t);
int es_numerico(const Tipo *t);
int mismo_tipo(const Tipo *a, const Tipo *b);
const char *nombre_tipo(const Tipo *t, char *buf, size_t n);

void abrir_ambito(void);
void cerrar_ambito(void);
Simbolo *buscar(const char *nombre);

/* estructuras (struct) */
void empezar_struct(Lexema id);
void agregar_campo(Tipo *t, Lexema id, Nodo *dims);
void terminar_struct(void);

/* actores */
extern Actor *actores;           /* en el orden de su numero de clase */
Tipo *tipo_actor(Lexema id);
void empezar_actor(Lexema id);
void parametros_actor(ListaParametros p);
void agregar_estado(Nodo *declaraciones);
void empezar_manejador(Lexema id, ListaParametros p);
void terminar_manejador(Nodo *cuerpo);
void terminar_actor(void);
Nodo *crear_actor(Lexema id, Nodo *args, Nodo *maquina);
Nodo *enviar(Nodo *destino, Lexema operacion, Nodo *args, int linea);
Nodo *migrar(Nodo *maquina, int linea);
Nodo *yo(int linea);
Nodo *aqui(int linea);

/* declaraciones */
Nodo *dimension(Nodo *lista, Nodo *tamano, int linea);
int evaluar_constante(Nodo *e, long long *v);
Tipo *aplicar_dimensiones(Tipo *base, Nodo *dims, int linea);
Nodo *declarar_variable(int es_const, Tipo *t, Lexema id, Nodo *dims, Nodo *inicial);
Simbolo *nuevo_parametro(Tipo *t, Lexema id, int arreglo, Nodo *dims);
Simbolo **agregar_parametro(Simbolo **lista, int *n, Simbolo *p);
typedef struct { Tipo *retorno; Lexema id; Simbolo **params; int n; } Firma;
Firma *firma(Tipo *retorno, Lexema id, Simbolo **params, int n);
void declarar_funcion(Firma *f, int con_cuerpo);
void terminar_funcion(Nodo *cuerpo);
void verificar_programa(void);

/* expresiones */
Nodo *nodo(TipoNodo clase, int linea);
Nodo *constante_entera(Lexema l);
Nodo *constante_real(Lexema l);
Nodo *constante_caracter(Lexema l);
Nodo *constante_cadena(Lexema l);
Nodo *constante_logica(int valor, int linea);
Nodo *usar_variable(Lexema id);
Nodo *indexar(Nodo *var, Nodo *indice, int linea);
Nodo *acceder_campo(Nodo *var, Lexema campo);
Nodo *llamar(Lexema id, Nodo *args);
Nodo *binario(int op, Nodo *a, Nodo *b, int linea);
Nodo *relacional(int op, Nodo *a, Nodo *b, int linea);
Nodo *logico(int op, Nodo *a, Nodo *b, int linea);
Nodo *negativo(Nodo *a, int linea);
Nodo *convertir(Nodo *e, Tipo *destino, int linea, const char *contexto);
Nodo *condicion(Nodo *e, const char *contexto);
Nodo *encadenar(Nodo *lista, Nodo *e);
int codigo_de_escape(const char *s, int *largo);
void recuperar_nivel_global(void);

/* sentencias */
Nodo *asignar(Nodo *destino, Nodo *valor, int linea);
Nodo *sentencia_llamada(Nodo *llamada);
Nodo *si(Nodo *cond, Nodo *entonces, Nodo *sino, int linea);
Nodo *mientras(Nodo *cond, Nodo *cuerpo, int linea);
Nodo *hacer(Nodo *cuerpo, Nodo *cond, int linea);
Nodo *para(Nodo *ini, Nodo *cond, Nodo *paso, Nodo *cuerpo, int linea);
Nodo *romper(int linea, int es_continuar);
Nodo *retornar(Nodo *valor, int linea);
Nodo *imprimir(Nodo *args, int linea);
Nodo *leer(Nodo *vars, int linea);
Nodo *bloque(Nodo *sentencias, int linea);

/* programa completo: variables globales y funciones en orden */
typedef struct Elemento { Simbolo *simbolo; Nodo *inicial; struct Elemento *sig; } Elemento;
extern Elemento *globales;       /* variables globales (con su valor inicial) */
extern Elemento *funciones;      /* funciones definidas */
void imprimir_tabla(FILE *f);    /* tabla de simbolos del compilador */

/* ---------------------------- generador.c ---------------------------- */
void generar(FILE *salida, const char *fuente, int decimales);

/* ------------------------------ lexico.l ------------------------------ */
int yylex(void);
int lex_linea(void);
int lex_errores(void);
const char *lex_texto(void);
void lex_listar(FILE *f, const char *nombre);
void lex_tablas(void);

#endif
