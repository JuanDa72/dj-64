/* =====================================================================
 * compilador.y - ANALIZADOR SINTACTICO Y SEMANTICO del compilador de DJL
 * para el DJ-64, escrito en YACC (GNU Bison).
 * Taller 02 - Lenguajes de programacion (2025966) - Grupo 2 2026-2
 *
 * Gramatica LALR(1) de DJL (la version E-BNF esta en gramatica/djl.ebnf).
 * Los tokens son los del analizador lexico del Taller 01 (lexico.l), con
 * sus MISMOS codigos (101 'int', 200 identificador, 701 '+', ...).
 *
 * Cada produccion tiene su accion semantica (funciones de semantico.c):
 * declara o busca nombres en la tabla de simbolos, calcula el tipo de las
 * expresiones, inserta conversiones y construye el arbol sintactico. Al
 * final, si no hubo errores, generador.c traduce el arbol a ensamblador
 * del DJ-64, que el resto del SPL ensambla, carga y ejecuta.
 *
 * Uso:  ./compilador programa.djl [-o programa.asm] [-l listado.txt]
 *                    [-d] [-t] [-p decimales]
 *   -o  archivo de salida (ensamblador del DJ-64); si falta, la salida estandar
 *   -l  listado: tokens, tablas del lexico y tabla de simbolos del compilador
 *   -d  prueba de escritorio: cada desplazamiento y reduccion del analizador
 *   -t  tabla de simbolos del compilador en la salida estandar
 *   -p  decimales con que print muestra los float (por omision 6)
 * ===================================================================== */
%{
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "djl.h"

extern FILE *yyin;
static int errores_sintacticos = 0;
static void yyerror(const char *msg);

/* prueba de escritorio (-d): se toma la traza de Bison y se reescribe como
   una tabla de pasos "desplazar token" / "reducir A -> alfa" */
static int traza_fprintf(FILE *f, const char *formato, ...);
#define YYFPRINTF traza_fprintf
%}

%code requires { #include "djl.h" }

%define parse.error custom
%define parse.lac full
%define parse.trace

%union {
    Lexema lex;
    Nodo *nodo;
    Tipo *tipo;
    Simbolo *simbolo;
    Firma *firma;
    Declarador declarador;
    Declaraciones declaraciones;
    ListaParametros parametros;
}

/* ----------------- tokens: los codigos del lexico del Taller 01 ----------------- */
%token TK_FIN 0 "fin del archivo"
%token <lex> TK_INT 101 "int" TK_FLOAT 102 "float" TK_BOOL 103 "bool" TK_CHAR 104 "char" TK_VOID 105 "void"
%token <lex> TK_STRUCT 106 "struct" TK_CONST 107 "const" TK_IF 108 "if" TK_ELSE 109 "else"
%token <lex> TK_WHILE 110 "while" TK_DO 111 "do" TK_FOR 112 "for" TK_BREAK 113 "break"
%token <lex> TK_CONTINUE 114 "continue" TK_RETURN 115 "return" TK_READ 116 "read" TK_PRINT 117 "print"
%token <lex> TK_TRUE 118 "true" TK_FALSE 119 "false"
%token <lex> TK_ACTOR 120 "actor" TK_RECIBIR 121 "recibir" TK_CREAR 122 "crear" TK_EN 123 "en"
%token <lex> TK_ENVIAR 124 "enviar" TK_MIGRAR 125 "migrar" TK_YO 126 "yo" TK_AQUI 127 "aqui"
%token <lex> TK_ID 200 "identificador"
%token <lex> TK_CTE_ENTERA 300 "constante entera" TK_CTE_REAL 400 "constante real"
%token <lex> TK_CTE_CARACTER 500 "constante caracter" TK_CTE_CADENA 600 "constante cadena"
%token <lex> TK_MAS 701 "+" TK_MENOS 702 "-" TK_POR 703 "*" TK_ENTRE 704 "/" TK_MODULO 705 "%"
%token <lex> TK_IGUAL 801 "==" TK_DISTINTO 802 "!=" TK_MENOR 803 "<" TK_MENOR_IGUAL 804 "<="
%token <lex> TK_MAYOR 805 ">" TK_MAYOR_IGUAL 806 ">="
%token <lex> TK_Y 901 "&&" TK_O 902 "||" TK_NO 903 "!"
%token <lex> TK_ASIGNAR 1001 "="
%token <lex> TK_PAR_IZQ 1101 "(" TK_PAR_DER 1102 ")" TK_COR_IZQ 1103 "[" TK_COR_DER 1104 "]"
%token <lex> TK_LLAVE_IZQ 1105 "{" TK_LLAVE_DER 1106 "}" TK_PUNTO_Y_COMA 1107 ";" TK_COMA 1108 "," TK_PUNTO 1109 "."

%type <tipo> tipo
%type <nodo> dimensiones declaracion items item sentencia bloque cuerpo
%type <nodo> asignacion asignacion_opc expresion_opc expresion conjuncion igualdad
%type <nodo> relacion suma termino factor primario variable llamada
%type <nodo> argumentos argumentos_opc variables creacion carga
%type <declarador> declarador
%type <declaraciones> declaradores
%type <parametros> parametros parametros_opc parametros_actor
%type <simbolo> parametro
%type <firma> encabezado

/* el else se asocia con el if mas cercano */
%precedence SIN_ELSE
%precedence "else"

%start programa

%%

/* ============================ programa ============================ */
programa
    : elementos                                     { verificar_programa(); }
    ;

elementos
    : %empty
    | elementos elemento
    ;

elemento
    : definicion_struct
    | declaracion                                   { /* variable global: ya esta en la tabla */ }
    | funcion
    | definicion_actor
    | error ";"                                     { yyerrok; recuperar_nivel_global(); }
    | error bloque                                  { yyerrok; recuperar_nivel_global(); }
    ;

/* ======================= registros (TDA struct) ======================= */
definicion_struct
    : "struct" "identificador" "{"                  { empezar_struct($2); }
      campos "}" ";"                                { terminar_struct(); }
    ;

campos
    : campo
    | campos campo
    ;

campo
    : tipo "identificador" dimensiones ";"          { agregar_campo($1, $2, $3); }
    ;

/* ============================== actores ==============================
   actor Celda(int inicial) {                    parametros del constructor
       int valor = inicial;                      estado privado
       recibir fijar(int v) { valor = v; }       manejador de un mensaje
   }                                                                        */
definicion_actor
    : "actor" "identificador"                       { empezar_actor($2); }
      parametros_actor "{"                          { parametros_actor($4); }
      miembros "}"                                  { terminar_actor(); }
    ;

parametros_actor
    : %empty                                        { $$.v = NULL; $$.n = 0; }
    | "(" parametros_opc ")"                        { $$ = $2; }
    ;

miembros
    : %empty
    | miembros miembro
    ;

miembro
    : declaracion                                   { agregar_estado($1); }
    | "recibir" "identificador" "(" parametros_opc ")"
                                                    { empezar_manejador($2, $4); }
      cuerpo                                        { terminar_manejador($7); }
    | error ";"                                     { yyerrok; }
    | error bloque                                  { yyerrok; }
    ;

/* ============================ declaraciones ============================ */
declaracion
    : declaradores ";"                              { $$ = $1.nodos; }
    ;

declaradores
    : tipo declarador                               { $$.tipo = $1; $$.constante = 0;
                                                      $$.nodos = declarar_variable(0, $1, $2.id, $2.dims, $2.inicial); }
    | "const" tipo declarador                       { $$.tipo = $2; $$.constante = 1;
                                                      $$.nodos = declarar_variable(1, $2, $3.id, $3.dims, $3.inicial); }
    | declaradores "," declarador                   { $$ = $1;
                                                      $$.nodos = encadenar($1.nodos,
                                                          declarar_variable($1.constante, $1.tipo, $3.id, $3.dims, $3.inicial)); }
    ;

declarador
    : "identificador" dimensiones                   { $$.id = $1; $$.dims = $2; $$.inicial = NULL; }
    | "identificador" dimensiones "=" expresion     { $$.id = $1; $$.dims = $2; $$.inicial = $4; }
    ;

dimensiones
    : %empty                                        { $$ = NULL; }
    | dimensiones "[" expresion "]"                 { $$ = dimension($1, $3, $2.linea); }
    ;

tipo
    : "int"                                         { $$ = tipo_basico(T_INT); }
    | "float"                                       { $$ = tipo_basico(T_FLOAT); }
    | "bool"                                        { $$ = tipo_basico(T_BOOL); }
    | "char"                                        { $$ = tipo_basico(T_CHAR); }
    | "void"                                        { $$ = tipo_basico(T_VOID); }
    | "struct" "identificador"                      { $$ = tipo_struct($2.texto, $2.linea); }
    | "actor" "identificador"                       { $$ = tipo_actor($2); }
    ;

/* ============================== funciones ============================== */
funcion
    : encabezado ";"                                { declarar_funcion($1, 0); }   /* prototipo */
    | encabezado                                    { declarar_funcion($1, 1); }
      cuerpo                                        { terminar_funcion($3); }
    ;

encabezado
    : tipo "identificador" "(" parametros_opc ")"   { $$ = firma($1, $2, $4.v, $4.n); }
    ;

parametros_opc
    : %empty                                        { $$.v = NULL; $$.n = 0; }
    | parametros
    ;

parametros
    : parametro                                     { $$.v = NULL; $$.n = 0; $$.v = agregar_parametro($$.v, &$$.n, $1); }
    | parametros "," parametro                      { $$ = $1; $$.v = agregar_parametro($$.v, &$$.n, $3); }
    ;

parametro
    : tipo "identificador"                          { $$ = nuevo_parametro($1, $2, 0, NULL); }
    | tipo "identificador" "[" "]" dimensiones      { $$ = nuevo_parametro($1, $2, 1, $5); }
    ;

cuerpo
    : "{" items "}"                                 { $$ = bloque($2, $1.linea); }
    ;

/* ============================== sentencias ============================== */
bloque
    : "{"                                           { abrir_ambito(); }
      items "}"                                     { cerrar_ambito(); $$ = bloque($3, $1.linea); }
    ;

items
    : %empty                                        { $$ = NULL; }
    | items item                                    { $$ = encadenar($1, $2); }
    ;

item
    : declaracion
    | sentencia
    | error ";"                                     { yyerrok; $$ = NULL; }
    | error bloque                                  { yyerrok; $$ = NULL; }
    ;

sentencia
    : bloque
    | asignacion ";"
    | llamada ";"                                   { $$ = sentencia_llamada($1); }
    | creacion ";"                                  { $$ = sentencia_llamada($1); }
    | "enviar" "(" expresion "," "identificador" carga ")" ";"
                                                    { $$ = enviar($3, $5, $6, $1.linea); }
    | "migrar" "(" expresion ")" ";"                { $$ = migrar($3, $1.linea); }
    | "if" "(" expresion ")" sentencia %prec SIN_ELSE
                                                    { $$ = si($3, $5, NULL, $1.linea); }
    | "if" "(" expresion ")" sentencia "else" sentencia
                                                    { $$ = si($3, $5, $7, $1.linea); }
    | "while" "(" expresion ")" ciclo sentencia     { ciclos_abiertos--; $$ = mientras($3, $6, $1.linea); }
    | "do" ciclo sentencia "while" "(" expresion ")" ";"
                                                    { ciclos_abiertos--; $$ = hacer($3, $6, $1.linea); }
    | "for" "(" asignacion_opc ";" expresion_opc ";" asignacion_opc ")" ciclo sentencia
                                                    { ciclos_abiertos--; $$ = para($3, $5, $7, $10, $1.linea); }
    | "break" ";"                                   { $$ = romper($1.linea, 0); }
    | "continue" ";"                                { $$ = romper($1.linea, 1); }
    | "return" ";"                                  { $$ = retornar(NULL, $1.linea); }
    | "return" expresion ";"                        { $$ = retornar($2, $1.linea); }
    | "print" "(" argumentos_opc ")" ";"            { $$ = imprimir($3, $1.linea); }
    | "read" "(" variables ")" ";"                  { $$ = leer($3, $1.linea); }
    | ";"                                           { $$ = nodo(N_VACIA, $1.linea); }
    ;

ciclo                                               /* marca: se entra al cuerpo de un ciclo */
    : %empty                                        { if (++ciclos_abiertos > 256)   /* pila de etiquetas del generador */
                                                          error_semantico(lex_linea(), "demasiados ciclos anidados (a lo mas 256)"); }
    ;

asignacion
    : variable "=" expresion                        { $$ = asignar($1, $3, $2.linea); }
    ;

asignacion_opc
    : %empty                                        { $$ = NULL; }
    | asignacion
    ;

expresion_opc
    : %empty                                        { $$ = NULL; }
    | expresion
    ;

/* ============================== expresiones ==============================
   Un nivel por precedencia, de menor a mayor: || && (== !=) (< <= > >=)
   (+ -) (* / %) (- ! unarios). Todos los binarios asocian a la izquierda;
   los relacionales y de igualdad no se encadenan (a < b < c es un error). */
expresion
    : expresion "||" conjuncion                     { $$ = logico(902, $1, $3, $2.linea); }
    | conjuncion
    | creacion                                      /* aqui, para que "en" tome i % 2 + 1 completo */
    ;

conjuncion
    : conjuncion "&&" igualdad                      { $$ = logico(901, $1, $3, $2.linea); }
    | igualdad
    ;

igualdad
    : relacion
    | relacion "==" relacion                        { $$ = relacional(801, $1, $3, $2.linea); }
    | relacion "!=" relacion                        { $$ = relacional(802, $1, $3, $2.linea); }
    ;

relacion
    : suma
    | suma "<" suma                                 { $$ = relacional(803, $1, $3, $2.linea); }
    | suma "<=" suma                                { $$ = relacional(804, $1, $3, $2.linea); }
    | suma ">" suma                                 { $$ = relacional(805, $1, $3, $2.linea); }
    | suma ">=" suma                                { $$ = relacional(806, $1, $3, $2.linea); }
    ;

suma
    : suma "+" termino                              { $$ = binario(701, $1, $3, $2.linea); }
    | suma "-" termino                              { $$ = binario(702, $1, $3, $2.linea); }
    | termino
    ;

termino
    : termino "*" factor                            { $$ = binario(703, $1, $3, $2.linea); }
    | termino "/" factor                            { $$ = binario(704, $1, $3, $2.linea); }
    | termino "%" factor                            { $$ = binario(705, $1, $3, $2.linea); }
    | factor
    ;

factor
    : "-" factor                                    { $$ = negativo($2, $1.linea); }
    | "!" factor                                    { $$ = logico(903, $2, NULL, $1.linea); }
    | primario
    ;

primario
    : "constante entera"                            { $$ = constante_entera($1); }
    | "constante real"                              { $$ = constante_real($1); }
    | "constante caracter"                          { $$ = constante_caracter($1); }
    | "constante cadena"                            { $$ = constante_cadena($1); }
    | "true"                                        { $$ = constante_logica(1, $1.linea); }
    | "false"                                       { $$ = constante_logica(0, $1.linea); }
    | "yo"                                          { $$ = yo($1.linea); }
    | "aqui"                                        { $$ = aqui($1.linea); }
    | variable
    | llamada
    | "(" expresion ")"                             { $$ = $2; }
    ;

variable
    : "identificador"                               { $$ = usar_variable($1); }
    | variable "[" expresion "]"                    { $$ = indexar($1, $3, $2.linea); }
    | variable "." "identificador"                  { $$ = acceder_campo($1, $3); }
    ;

llamada
    : "identificador" "(" argumentos_opc ")"        { $$ = llamar($1, $3); }
    ;

creacion                                            /* sin "en": en esta misma maquina */
    : "crear" "identificador" "(" argumentos_opc ")"
                                                    { $$ = crear_actor($2, $4, NULL); }
    | "crear" "identificador" "(" argumentos_opc ")" "en" suma
                                                    { $$ = crear_actor($2, $4, $7); }
    ;

carga                                               /* argumentos de un mensaje */
    : %empty                                        { $$ = NULL; }
    | "," argumentos                                { $$ = $2; }
    ;

argumentos_opc
    : %empty                                        { $$ = NULL; }
    | argumentos
    ;

argumentos
    : expresion
    | argumentos "," expresion                      { $$ = encadenar($1, $3); }
    ;

variables
    : variable
    | variables "," variable                        { $$ = encadenar($1, $3); }
    ;

%%

/* ------------------------------ errores ------------------------------ */
static void yyerror(const char *msg)
{
    fprintf(stderr, "linea %d: error sintactico: %s\n", lex_linea(), msg);
    errores_sintacticos++;
}

/* los simbolos de una palabra van entre comillas: "]", "while" */
static void simbolo_en_mensaje(yysymbol_kind_t s)
{
    const char *n = yysymbol_name(s);
    if (strchr(n, ' ') || !strcmp(n, "identificador")) fprintf(stderr, "%s", n);
    else fprintf(stderr, "\"%s\"", n);
}

static FILE *salida_traza;                     /* prueba de escritorio (-d), mas abajo */
static void paso(const char *accion);

/* " y se esperaba A, B o C" (con mas_operador: " y se esperaba A, B, C o un operador") */
static void listar_esperados(const yysymbol_kind_t *v, int n, int mas_operador)
{
    for (int i = 0; i < n; i++) {
        fprintf(stderr, "%s", i == 0 ? " y se esperaba " : (i == n - 1 && !mas_operador) ? " o " : ", ");
        simbolo_en_mensaje(v[i]);
    }
    if (mas_operador) fprintf(stderr, "%s", n ? " o un operador" : " y se esperaba un operador");
}

/* mensaje en espanol: que se encontro y que se esperaba */
static int yyreport_syntax_error(const yypcontext_t *ctx)
{
    yysymbol_kind_t encontrado = yypcontext_token(ctx);
    yysymbol_kind_t esperados[YYNTOKENS], otros[YYNTOKENS];
    int n = yypcontext_expected_tokens(ctx, esperados, YYNTOKENS);
    int linea = (encontrado == YYSYMBOL_YYEOF) ? lex_linea() : yylval.lex.linea;
    int expresion = 0, sentencia = 0, definicion = 0, miembro = 0, operador = 0, n_otros = 0;
    for (int i = 0; i < n; i++) {
        yysymbol_kind_t e = esperados[i];
        if (e == YYSYMBOL_TK_CTE_ENTERA) expresion = 1;
        if (e == YYSYMBOL_TK_IF) sentencia = 1;
        if (e == YYSYMBOL_TK_STRUCT) definicion = 1;
        if (e == YYSYMBOL_TK_RECIBIR) miembro = 1;
        if (e >= YYSYMBOL_TK_MAS && e <= YYSYMBOL_TK_O) operador = 1;   /* + ... || */
        else otros[n_otros++] = e;
    }
    fprintf(stderr, "linea %d: error sintactico: se encontro ", linea);
    simbolo_en_mensaje(encontrado);
    if (encontrado == YYSYMBOL_TK_ID || (encontrado >= YYSYMBOL_TK_CTE_ENTERA && encontrado <= YYSYMBOL_TK_CTE_CADENA))
        fprintf(stderr, " %s", lex_texto());
    if (n <= 7)                                 /* pocos: se nombran todos */
        listar_esperados(esperados, n, 0);
    else if (operador && n_otros <= 6)          /* despues de un operando */
        listar_esperados(otros, n_otros, 1);
    else if (sentencia)
        fprintf(stderr, " y se esperaba una sentencia o una declaracion");
    else if (expresion)
        fprintf(stderr, " y se esperaba una expresion");
    else if (miembro)                           /* dentro de un actor */
        fprintf(stderr, " y se esperaba una variable de estado o 'recibir'");
    else if (definicion)
        fprintf(stderr, " y se esperaba una definicion (struct, actor, declaracion o funcion)");
    else {
        listar_esperados(esperados, 6, 0);
        fprintf(stderr, " ...");
    }
    fputc('\n', stderr);
    if (salida_traza) paso("ERROR: ninguna accion con este preanalisis; empieza la recuperacion");
    errores_sintacticos++;
    return 0;
}

/* ------------------------- prueba de escritorio ------------------------- */
/* Con -d se activa la traza de Bison (yydebug) y cada linea que escribe
   llega a traza_fprintf. linea_de_traza la convierte en un paso de la
   prueba de escritorio: la pila de simbolos (cima a la derecha), el
   simbolo de preanalisis y la accion (desplazar, reducir con la regla,
   recuperar de un error). La pila la lleva este codigo: desplazar apila el
   token, reducir A -> alfa desapila |alfa| simbolos y apila A. */
static FILE *salida_traza = NULL;
static int pasos = 0;
static char traza[4096];
static int largo_traza = 0;
static char derecha[2048];                     /* lado derecho de la reduccion en curso */
static int largo_derecha = 0;                  /* |alfa|: simbolos de ese lado derecho */
static char *pila_simbolos[10000];
static int cima = 0;
static char preanalisis[64] = "";

static void nombre_simbolo(const char *s, char *nombre, size_t n)
{
    /* s = 'token "int" ()', 'token int ()' o 'nterm tipo ()': el nombre del simbolo */
    const char *p = strchr(s, ' ');
    p = p ? p + 1 : s;
    const char *fin = (*p == '"') ? strchr(p + 1, '"') + 1 : strstr(p, " (");
    size_t largo = fin ? (size_t)(fin - p) : strlen(p);
    if (largo >= n) largo = n - 1;
    memcpy(nombre, p, largo);
    nombre[largo] = 0;
}

static void apilar(const char *nombre)
{
    if (cima < (int)(sizeof pila_simbolos / sizeof *pila_simbolos)) pila_simbolos[cima++] = strdup(nombre);
}

static void desapilar(int n)
{
    while (n-- > 0 && cima > 0) free(pila_simbolos[--cima]);
}

/* un paso: pila antes de la accion | preanalisis | accion */
static void paso(const char *accion)
{
    char pila[4096] = "$";
    for (int i = 0; i < cima; i++) {
        strncat(pila, " ", sizeof pila - strlen(pila) - 1);
        strncat(pila, pila_simbolos[i], sizeof pila - strlen(pila) - 1);
    }
    const char *vista = pila;
    size_t largo = strlen(pila);
    if (largo > 40) vista = pila + largo - 37;   /* solo la parte de arriba */
    fprintf(salida_traza, "%6d  %s%-*s  %-14s  %s\n", ++pasos, largo > 40 ? "..." : "",
            largo > 40 ? 37 : 40, vista, preanalisis[0] ? preanalisis : "-", accion);
}

/* el lexema del token que acaba de leer el lexico (palabras y signos: su nombre) */
static void lexema_actual(const char *nombre, char *destino, size_t n)
{
    const char *t = yylval.lex.texto;
    snprintf(destino, n, "%.40s", t && strcmp(nombre, "fin del archivo") ? t : nombre);
}

static void linea_de_traza(const char *l)
{
    char nombre[256], accion[2400];
    if (!strncmp(l, "Next token is ", 14)) {
        nombre_simbolo(l + 14, nombre, sizeof nombre);
        lexema_actual(nombre, preanalisis, sizeof preanalisis);
    } else if (!strncmp(l, "Shifting token ", 15)) {
        nombre_simbolo(l + 9, nombre, sizeof nombre);
        if (strcmp(nombre, "error")) {
            snprintf(accion, sizeof accion, "desplazar %s", nombre);
            paso(accion);
            preanalisis[0] = 0;                     /* el preanalisis se consumio */
        } else
            paso("recuperar: se apila el simbolo error");
        apilar(nombre);
    } else if (!strncmp(l, "Reducing stack ", 15)) {
        derecha[0] = 0;
        largo_derecha = 0;
    } else if (!strncmp(l, "   $", 4)) {
        const char *igual = strstr(l, " = ");
        if (!igual) return;
        nombre_simbolo(igual + 3, nombre, sizeof nombre);
        size_t usado = strlen(derecha);
        snprintf(derecha + usado, sizeof derecha - usado, " %s", nombre);
        largo_derecha++;
    } else if (!strncmp(l, "-> $$ = ", 8)) {
        nombre_simbolo(l + 8, nombre, sizeof nombre);
        snprintf(accion, sizeof accion, "reducir   %s ->%s", nombre, derecha[0] ? derecha : " (vacio)");
        paso(accion);
        desapilar(largo_derecha);
        apilar(nombre);
    } else if (!strncmp(l, "Error: popping ", 15)) {
        nombre_simbolo(l + 15, nombre, sizeof nombre);
        snprintf(accion, sizeof accion, "recuperar: se desapila %s", nombre);
        paso(accion);
        desapilar(1);
    } else if (!strncmp(l, "Error: discarding ", 18)) {
        nombre_simbolo(l + 18, nombre, sizeof nombre);
        snprintf(accion, sizeof accion, "recuperar: se descarta %s", nombre);
        paso(accion);
        preanalisis[0] = 0;
    }
}

static int traza_fprintf(FILE *f, const char *formato, ...)
{
    (void)f;
    if (!salida_traza) return 0;
    va_list ap;
    va_start(ap, formato);
    int libre = (int)sizeof traza - largo_traza;
    int n = vsnprintf(traza + largo_traza, libre, formato, ap);
    va_end(ap);
    largo_traza += (n < libre) ? n : libre - 1;
    char *nl;
    while ((nl = strchr(traza, '\n'))) {
        *nl = 0;
        linea_de_traza(traza);
        largo_traza -= (int)(nl + 1 - traza);
        memmove(traza, nl + 1, largo_traza + 1);
    }
    return n;
}

/* -------------------------------- main -------------------------------- */
static int contar(Elemento *e) { int n = 0; for (; e; e = e->sig) n++; return n; }
static int contar_actores(void) { int n = 0; for (Actor *a = actores; a; a = a->sig) n++; return n; }

int main(int argc, char **argv)
{
    const char *entrada = NULL, *salida = NULL, *listado = NULL;
    int decimales = 6, tabla = 0;
    for (int i = 1; i < argc; i++) {
        if (!strcmp(argv[i], "-o") && i + 1 < argc) salida = argv[++i];
        else if (!strcmp(argv[i], "-l") && i + 1 < argc) listado = argv[++i];
        else if (!strcmp(argv[i], "-p") && i + 1 < argc) decimales = atoi(argv[++i]);
        else if (!strcmp(argv[i], "-d")) salida_traza = stdout;
        else if (!strcmp(argv[i], "-t")) tabla = 1;
        else if (argv[i][0] != '-' && !entrada) entrada = argv[i];
        else {
            fprintf(stderr, "uso: %s programa.djl [-o programa.asm] [-l listado.txt] [-d] [-t] [-p decimales]\n", argv[0]);
            return 2;
        }
    }
    if (!entrada) {
        fprintf(stderr, "uso: %s programa.djl [-o programa.asm] [-l listado.txt] [-d] [-t] [-p decimales]\n", argv[0]);
        return 2;
    }
    if (!(yyin = fopen(entrada, "r"))) { perror(entrada); return 2; }
    FILE *archivo_listado = NULL;
    if (listado && !(archivo_listado = fopen(listado, "w"))) { perror(listado); return 2; }
    lex_listar(archivo_listado, entrada);

    if (salida_traza) {
        printf("PRUEBA DE ESCRITORIO: analisis sintactico LALR(1) de %s\n", entrada);
        printf("La pila tiene la cima a la derecha ($ es el fondo); de una pila larga se\n"
               "muestra solo la parte de arriba. Preanalisis: el siguiente token (- si no\n"
               "hizo falta leerlo para decidir la accion).\n\n");
        printf("  paso  %-40s  %-14s  %s\n", "pila", "preanalisis", "accion");
        yydebug = 1;
    }
    int r = yyparse();
    fclose(yyin);
    if (salida_traza) {
        paso(r == 0 && !errores_sintacticos ? "aceptar" : "rechazar");
        yydebug = 0;
    }

    if (archivo_listado) {
        lex_tablas();
        imprimir_tabla(archivo_listado);
        fclose(archivo_listado);
    }
    if (tabla) imprimir_tabla(stdout);

    int lexicos = lex_errores();
    if (r != 0 || lexicos || errores_sintacticos || errores_semanticos) {
        fprintf(stderr, "compilador: %s: %d error(es) lexico(s), %d sintactico(s) y %d semantico(s); "
                "no se genera codigo\n", entrada, lexicos, errores_sintacticos, errores_semanticos);
        return 1;
    }
    FILE *f = stdout;
    if (salida && !(f = fopen(salida, "w"))) { perror(salida); return 2; }
    generar(f, entrada, decimales);
    if (f != stdout) fclose(f);
    fprintf(stderr, "compilador: %s -> %s: %d funcion(es), %d variable(s) global(es), ",
            entrada, salida ? salida : "(salida estandar)", contar(funciones), contar(globales));
    if (actores) fprintf(stderr, "%d actor(es), ", contar_actores());
    fprintf(stderr, "0 errores\n");
    return 0;
}
