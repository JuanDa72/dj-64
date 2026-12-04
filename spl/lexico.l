/* =====================================================================
 * lexico.l - MODULO DE ANALISIS LEXICO del compilador del lenguaje DJL
 * para el DJ-64 (Hunza DJ Systems), escrito en FLEX.
 * Taller 01 - Lenguajes de programacion (2025966) - Grupo 2 2026-2
 *
 * DJL es un lenguaje imperativo con palabras reservadas en ingles:
 * tipos int, float, bool, char, void; registros (TDA) con struct;
 * constantes con const; secuencia, seleccion (if/else) e iteracion
 * (while, do, for); arreglos y matrices (v[10], m[3][3]); funciones
 * (return) y entrada/salida (read, print).
 *
 * El analizador lee el programa YA PREPROCESADO y entrega la secuencia de
 * tokens. Cada token tiene una categoria (centenas) y un codigo:
 *     100 palabra reservada (101-119)    700 operador aritmetico (701-705)
 *     200 identificador                  800 operador relacional (801-806)
 *     300 constante entera               900 operador logico     (901-903)
 *     400 constante real                1000 asignacion          (1001)
 *     500 constante caracter            1100 delimitador         (1101-1109)
 *     600 constante cadena                 0 error lexico
 *
 * Al final se imprimen dos tablas, cada una sin repetir entradas:
 *   TABLA DE SIMBOLOS (identificadores): indice, nombre, categoria,
 *     longitud del lexema, usos y lineas donde aparece. Tipo de dato,
 *     ambito y direccion quedan reservados: el lexico no los puede saber;
 *     los llenan el analisis semantico y la generacion de codigo.
 *   TABLA DE CONSTANTES (literales enteros, reales, caracteres y cadenas):
 *     indice, tipo, lexema, valor y la palabra de 64 bits del DJ-64 que lo
 *     representa (complemento a 2, IEEE 754 o codigo del caracter; una
 *     cadena ocupa una palabra por caracter mas el 0 final), usos y lineas.
 *     Hay una entrada por VALOR distinto: 1e-12 y 0.000000000001 son la
 *     misma constante.
 * Cada identificador o constante lleva el indice de su entrada en la tabla
 * (columna TABLA: S3 = simbolo 3, C2 = constante 2), para que las fases
 * siguientes lleguen a ella desde el token.
 *
 * Uso:  ./lexico programa.djl [tokens.txt]
 *       (tokens.txt: "codigo linea entrada lexema" por token, para la
 *        fase 2; entrada es el indice en la tabla o 0 si no tiene)
 * ===================================================================== */
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <errno.h>

enum { KW = 100, ID = 200, ENTERO = 300, REAL = 400, CARACTER = 500,
       CADENA = 600, OP_ARIT = 700, OP_REL = 800, OP_LOG = 900,
       ASIGNACION = 1000, DELIM = 1100, ERROR = 0 };

static const char *RESERVADAS[] = {
    "int", "float", "bool", "char", "void", "struct", "const",
    "if", "else", "while", "do", "for", "break", "continue", "return",
    "read", "print", "true", "false" };
static const char *ARITMETICOS[]  = {"+", "-", "*", "/", "%"};
static const char *RELACIONALES[] = {"==", "!=", "<", "<=", ">", ">="};
static const char *LOGICOS[]      = {"&&", "||", "!"};
static const char *DELIMITADORES[] = {"(", ")", "[", "]", "{", "}", ";", ",", "."};

#define MAX_ID          31
#define MAX_SIMBOLOS    1000
#define MAX_CONSTANTES  1000

/* lineas distintas en que aparece un lexema (referencia cruzada) */
typedef struct { int *v; int n, cap; } Lineas;

/* TABLA DE SIMBOLOS: una entrada por identificador distinto */
typedef struct {
    int indice;                 /* numero del simbolo (S1, S2, ...): lo lleva cada token */
    char nombre[MAX_ID + 1];    /* lexema */
    int categoria;              /* categoria del token: ID (variable, funcion o campo lo decide la fase 2) */
    int longitud;               /* longitud del lexema */
    int usos;                   /* veces que aparece */
    Lineas lineas;              /* lineas donde aparece; la primera es la de su primera aparicion */
    /* reservados: el analizador lexico no puede llenarlos */
    const char *tipo;           /* tipo de dato (int, float, ...): analisis semantico */
    const char *ambito;         /* global o funcion donde se declara: analisis semantico */
    long direccion;             /* direccion en la memoria del DJ-64: generacion de codigo (-1: sin asignar) */
} Simbolo;

/* TABLA DE CONSTANTES: una entrada por literal de valor distinto */
typedef struct {
    int indice;                 /* numero de la constante (C1, C2, ...): lo lleva cada token */
    int tipo;                   /* ENTERO, REAL, CARACTER o CADENA */
    char *lexema;               /* como aparece la primera vez */
    uint64_t palabra;           /* su valor en una palabra del DJ-64 (no se usa en cadenas) */
    int palabras;               /* palabras de memoria que ocupa: 1, o una por caracter mas el 0 */
    int usos;
    Lineas lineas;
} Constante;

static Simbolo simbolos[MAX_SIMBOLOS];        static int n_simbolos = 0;
static Constante constantes[MAX_CONSTANTES];  static int n_constantes = 0;

static int linea = 1, columna = 1, col_token = 1;
/* cuenta[c]: tokens de la categoria c*100 (los errores se cuentan en 'errores') */
static int cuenta[12], errores = 0, linea_comentario = 0, col_comentario = 0;
static FILE *archivo_tokens = NULL;

#define YY_USER_ACTION  { col_token = columna; columna += yyleng; }

static int indice(const char **tabla, int n, const char *lexema)
{
    for (int i = 0; i < n; i++)
        if (strcmp(tabla[i], lexema) == 0) return i + 1;
    return 0;
}
#define CODIGO(tabla, base) ((base) + indice(tabla, sizeof tabla / sizeof tabla[0], yytext))

static void token(int categoria, int codigo, int entrada);
static void error_lexico(const char *msg);
static void identificador(void);
static void entero(void);
static void constante(int tipo);
%}

%option noyywrap nounput noinput
%x COMENTARIO

DIGITO      [0-9]
LETRA       [A-Za-z_]
ID          {LETRA}({LETRA}|{DIGITO})*
ENTERO      {DIGITO}+
EXPONENTE   [eE][+-]?{DIGITO}+
REAL        {DIGITO}+"."{DIGITO}+{EXPONENTE}?|{DIGITO}+{EXPONENTE}
ESCAPE      \\[ntr0\\'"]
CARACTER    \'([^'\\\n]|{ESCAPE})\'
CADENA      \"([^"\\\n]|{ESCAPE})*\"
RESERVADA   int|float|bool|char|void|struct|const|if|else|while|do|for|break|continue|return|read|print|true|false

%%
[ \t\r]+                    { /* espacios */ }
\n                          { linea++; columna = 1; }
"//"[^\n]*                  { /* comentario de linea */ }
"/*"                        { linea_comentario = linea; col_comentario = col_token; BEGIN(COMENTARIO); }
<COMENTARIO>"*/"            { BEGIN(INITIAL); }
<COMENTARIO>\n              { linea++; columna = 1; }
<COMENTARIO>[^*\n]+|"*"     { /* dentro del comentario */ }
<COMENTARIO><<EOF>>         { linea = linea_comentario; col_token = col_comentario;
                              error_lexico("comentario /* sin cerrar"); yyterminate(); }

{RESERVADA}                 { token(KW, CODIGO(RESERVADAS, KW), 0); }
{ID}                        { identificador(); }
{REAL}                      { constante(REAL); }
{ENTERO}                    { entero(); }
{CARACTER}                  { constante(CARACTER); }
{CADENA}                    { constante(CADENA); }

"+"|"-"|"*"|"/"|"%"         { token(OP_ARIT, CODIGO(ARITMETICOS, OP_ARIT), 0); }
"=="|"!="|"<"|"<="|">"|">=" { token(OP_REL, CODIGO(RELACIONALES, OP_REL), 0); }
"&&"|"||"|"!"               { token(OP_LOG, CODIGO(LOGICOS, OP_LOG), 0); }
"="                         { token(ASIGNACION, ASIGNACION + 1, 0); }
"("|")"|"["|"]"|"{"|"}"|";"|","|"." { token(DELIM, CODIGO(DELIMITADORES, DELIM), 0); }

    /* ---------------- errores lexicos ---------------- */
{DIGITO}+{LETRA}({LETRA}|{DIGITO})*  { error_lexico("numero mal formado (un identificador no puede empezar con digito)"); }
{DIGITO}+"."                { error_lexico("real incompleto: faltan digitos despues del punto"); }
{DIGITO}+("."{DIGITO}+)?[eE][+-]?   { error_lexico("real incompleto: faltan digitos en el exponente"); }
\"([^"\n])*\"               { error_lexico("secuencia de escape no valida en la cadena"); }
\"([^"\\\n]|\\.)*           { error_lexico("cadena sin cerrar"); }
\'[^'\n]*\'?                { error_lexico("constante caracter mal formada"); }
"&"|"|"                     { error_lexico("operador incompleto (use && o ||)"); }
"#"[^\n]*                   { error_lexico("directiva sin preprocesar (use el preprocesador)"); }
.                           { error_lexico("caracter no valido"); }
%%

static const char *nombre_categoria(int c)
{
    static const char *n[] = {"ERROR", "PALABRA_RESERVADA", "IDENTIFICADOR",
        "CONSTANTE_ENTERA", "CONSTANTE_REAL", "CONSTANTE_CARACTER",
        "CONSTANTE_CADENA", "OP_ARITMETICO", "OP_RELACIONAL", "OP_LOGICO",
        "ASIGNACION", "DELIMITADOR"};
    return n[c / 100];
}

/* entrada: indice del identificador o de la constante en su tabla (0: no tiene) */
static void token(int categoria, int codigo, int entrada)
{
    cuenta[categoria / 100]++;
    printf("%5d %4d  %-22.22s %-19s %5d", linea, col_token, yytext,
           nombre_categoria(categoria), codigo);
    if (entrada) printf("  %c%d", categoria == ID ? 'S' : 'C', entrada);
    putchar('\n');
    if (archivo_tokens)
        fprintf(archivo_tokens, "%d %d %d %s\n", codigo, linea, entrada, yytext);
}

static void error_lexico(const char *msg)
{
    const char *lexema = (YY_START == COMENTARIO) ? "/*" : yytext;
    errores++;
    printf("%5d %4d  %-22.22s %-19s %5d  <- %s\n", linea, col_token, lexema,
           "ERROR", 0, msg);
    fprintf(stderr, "linea %d, columna %d: error lexico: %s: %s\n",
            linea, col_token, msg, lexema);
}

/* agrega la linea actual a la lista, sin repetirla (las lineas llegan en orden) */
static void anotar_linea(Lineas *l)
{
    if (l->n > 0 && l->v[l->n - 1] == linea) return;
    if (l->n == l->cap) {
        l->cap = l->cap ? 2 * l->cap : 4;
        l->v = realloc(l->v, l->cap * sizeof *l->v);
    }
    l->v[l->n++] = linea;
}

/* identificador: se valida la longitud y se instala en la tabla de simbolos */
static void identificador(void)
{
    if (yyleng > MAX_ID) { error_lexico("identificador de mas de 31 caracteres"); return; }
    int i;
    for (i = 0; i < n_simbolos; i++)                    /* busqueda lineal */
        if (strcmp(simbolos[i].nombre, yytext) == 0) break;
    if (i == n_simbolos) {                              /* primera aparicion */
        if (n_simbolos == MAX_SIMBOLOS) { token(ID, ID, 0); return; }   /* tabla llena */
        Simbolo *s = &simbolos[n_simbolos++];
        s->indice = n_simbolos;
        strcpy(s->nombre, yytext);
        s->categoria = ID;
        s->longitud = yyleng;
        s->tipo = s->ambito = NULL;                     /* reservados para fases posteriores */
        s->direccion = -1;
    }
    simbolos[i].usos++;
    anotar_linea(&simbolos[i].lineas);
    token(ID, ID, simbolos[i].indice);
}

/* constante entera: debe caber en una palabra del DJ-64 (64 bits con signo) */
static void entero(void)
{
    errno = 0;
    strtoll(yytext, NULL, 10);
    if (errno == ERANGE) { error_lexico("constante entera fuera de rango (64 bits)"); return; }
    constante(ENTERO);
}

/* codigo de un caracter escrito como 'a' o con escape ('\n', '\0', ...) */
static int codigo_caracter(const char *s)
{
    if (s[0] != '\\') return (unsigned char)s[0];
    switch (s[1]) {
    case 'n': return '\n';
    case 't': return '\t';
    case 'r': return '\r';
    case '0': return 0;
    default:  return (unsigned char)s[1];              /* \\  \'  \" */
    }
}

/* literal: se calcula la palabra de 64 bits que lo representa en el DJ-64 y
   se instala en la tabla de constantes, una sola vez por valor */
static void constante(int tipo)
{
    uint64_t palabra = 0;
    int palabras = 1;
    if (tipo == ENTERO)                                 /* complemento a 2 */
        palabra = (uint64_t)strtoll(yytext, NULL, 10);
    else if (tipo == REAL) {                            /* patron IEEE 754 de doble precision */
        double d = strtod(yytext, NULL);
        memcpy(&palabra, &d, sizeof palabra);
    } else if (tipo == CARACTER)                        /* codigo del caracter */
        palabra = (uint64_t)codigo_caracter(yytext + 1);
    else                                                /* cadena: un caracter por palabra + el 0 */
        for (int k = 1; k < yyleng - 1; k++) {
            if (yytext[k] == '\\') k++;
            palabras++;
        }

    int i;
    for (i = 0; i < n_constantes; i++) {                /* busqueda lineal por valor */
        Constante *c = &constantes[i];
        if (c->tipo == tipo && (tipo == CADENA ? strcmp(c->lexema, yytext) == 0
                                               : c->palabra == palabra))
            break;
    }
    if (i == n_constantes) {                            /* valor nuevo */
        if (n_constantes == MAX_CONSTANTES) { token(tipo, tipo, 0); return; }   /* tabla llena */
        Constante *c = &constantes[n_constantes++];
        c->indice = n_constantes;
        c->tipo = tipo;
        c->lexema = strdup(yytext);
        c->palabra = palabra;
        c->palabras = palabras;
    }
    constantes[i].usos++;
    anotar_linea(&constantes[i].lineas);
    token(tipo, tipo, constantes[i].indice);
}

static void imprimir_lineas(const Lineas *l)
{
    for (int k = 0; k < l->n; k++)
        printf("%s%d", k ? ", " : "", l->v[k]);
    putchar('\n');
}

static void imprimir_simbolos(void)
{
    printf("\nTABLA DE SIMBOLOS (identificadores, sin repetir)\n");
    printf("  #  %-31s %-14s %4s %5s  %-5s %-7s %-4s %s\n", "NOMBRE", "CATEGORIA",
           "LONG", "USOS", "TIPO", "AMBITO", "DIR", "LINEAS");
    for (int i = 0; i < n_simbolos; i++) {
        Simbolo *s = &simbolos[i];
        char dir[20] = "-";
        if (s->direccion >= 0) snprintf(dir, sizeof dir, "%08lX", (unsigned long)s->direccion);
        printf("%3d  %-31s %-14s %4d %5d  %-5s %-7s %-4s ", s->indice, s->nombre,
               nombre_categoria(s->categoria), s->longitud, s->usos,
               s->tipo ? s->tipo : "-", s->ambito ? s->ambito : "-", dir);
        imprimir_lineas(&s->lineas);
    }
    printf("  (TIPO, AMBITO y DIR los llenan el analisis semantico y la generacion de codigo)\n");
}

static void imprimir_constantes(void)
{
    printf("\nTABLA DE CONSTANTES (literales, una entrada por valor distinto)\n");
    printf("  #  %-9s %-22s %-22s %-16s %5s  %s\n", "TIPO", "LEXEMA", "VALOR",
           "PALABRA DJ-64", "USOS", "LINEAS");
    for (int i = 0; i < n_constantes; i++) {
        Constante *c = &constantes[i];
        char valor[40], palabra[40];
        const char *tipo = "CADENA";
        if (c->tipo == ENTERO) {
            tipo = "ENTERA";
            snprintf(valor, sizeof valor, "%lld", (long long)c->palabra);
        } else if (c->tipo == REAL) {
            double d;
            memcpy(&d, &c->palabra, sizeof d);
            tipo = "REAL";
            snprintf(valor, sizeof valor, "%.15g", d);
        } else if (c->tipo == CARACTER) {
            tipo = "CARACTER";
            snprintf(valor, sizeof valor, "%d", (int)c->palabra);
        } else
            snprintf(valor, sizeof valor, "%d caracteres", c->palabras - 1);
        if (c->tipo == CADENA) snprintf(palabra, sizeof palabra, "%d palabras", c->palabras);
        else snprintf(palabra, sizeof palabra, "%016llX", (unsigned long long)c->palabra);
        printf("%3d  %-9s %-22.22s %-22s %-16s %5d  ", c->indice, tipo, c->lexema,
               valor, palabra, c->usos);
        imprimir_lineas(&c->lineas);
    }
}

int main(int argc, char **argv)
{
    if (argc < 2) {
        fprintf(stderr, "uso: %s programa.djl [tokens.txt]\n", argv[0]);
        return 2;
    }
    if (!(yyin = fopen(argv[1], "r"))) { perror(argv[1]); return 2; }
    if (argc > 2 && !(archivo_tokens = fopen(argv[2], "w"))) { perror(argv[2]); return 2; }

    printf("Analisis lexico de %s\n\n", argv[1]);
    printf("LINEA  COL  LEXEMA                 CATEGORIA          CODIGO  TABLA\n");
    printf("-----  ---  ---------------------- ------------------ ------  -----\n");
    yylex();
    fclose(yyin);
    if (archivo_tokens) fclose(archivo_tokens);

    imprimir_simbolos();
    imprimir_constantes();

    printf("\nRESUMEN\n");
    int total = 0;
    for (int c = 1; c <= 11; c++) {
        printf("  %-20s %5d\n", nombre_categoria(c * 100), cuenta[c]);
        total += cuenta[c];
    }
    printf("  %-20s %5d\n  %-20s %5d\n", "TOTAL DE TOKENS", total, "ERRORES LEXICOS", errores);
    return errores ? 1 : 0;
}
