/* =====================================================================
 * enlazador.l - ENLAZADOR-CARGADOR del DJ-64 (Hunza DJ Systems) en FLEX.
 * Fase 3 (Taller 1 adaptado a la arquitectura DJ-64 del Taller 2)
 *
 * Flex reconoce el nuevo formato de modulo objeto con secciones contiguas
 * y reubicacion en linea (sin tabla M al final):
 *     H nombre n_cod n_dat   encabezado con palabras de codigo y de datos
 *     ;G simbolo dir         definicion global exportada (.global)
 *     ;X simbolo dir         referencia externa (.externo)
 *     D                      inicio de la seccion de datos
 *       dir palabra          palabra fija
 *     R dir palabra          palabra reubicable localmente
 *     C                      inicio de la seccion de codigo
 *       dir palabra          instruccion fija
 *     R dir palabra          instruccion reubicable localmente
 *     E entrada              fin y punto de entrada relativo
 *
 * ENLAZADOR (une uno o varios modulos en un unico modulo contiguo):
 *   Al unir k modulos, todas las secciones C quedan primero (0..total_cod-1)
 *   y todas las secciones D quedan inmediatamente despues
 *   (total_cod..total_cod+total_dat-1), preservando exactamente la invariante
 *   del formato H nombre total_cod total_dat que esperan el Cargador y la GUI:
 *     - Si una direccion relativa d de m_k pertenecia a C (d < n_cod_k),
 *       su posicion enlazada es base_cod_k + d.
 *     - Si pertenecia a D (d >= n_cod_k), su posicion enlazada es
 *       total_cod + base_dat_k + (d - n_cod_k).
 *   Cada palabra marcada con R y cada referencia externa ;X recibe la nueva
 *   direccion relativa enlazada en sus 32 bits bajos y sale marcada con R en
 *   el modulo enlazado final (sin directivas ;G ni ;X pendientes).
 *
 * CARGADOR:
 *     LAD = direccion de carga
 *     Copia cada palabra en RAM[LAD + dir]; si lleva prefijo R, suma LAD a
 *     sus 32 bits inferiores en una sola pasada. CP = LAD + entrada.
 *     Escribe la imagen .hex con secciones D y C compatible con la GUI y CLI.
 *
 * EN EL FLUJO PRINCIPAL (spl.sh) cada programa llega ya unido a sus
 * librerias en UN solo .obj, sin ;G ni ;X, y este programa trabaja solo
 * como CARGADOR (-l LAD -x imagen.hex). Unir varios modulos con ;G y ;X
 * sigue disponible y se prueba aparte (pruebas/enlazador/), pero ya no es
 * el camino recomendado (CORRECCIONES_TALLER1.md, seccion 3.2).
 *
 * Uso:  ./enlazador -o enlazado.obj [-l LAD -x imagen.hex] a.obj b.obj ...
 * ===================================================================== */
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <unistd.h>

#define MAX_MODULOS  32
#define MAX_PALABRAS 65536
#define MAX_REG      65536
#define MAX_GLOBALES 2000
#define MASCARA32    0xFFFFFFFFULL

typedef struct { char simbolo[64]; uint32_t dir; } Ref;

typedef struct {
    char archivo[256], nombre[64];
    int n_cod, n_dat, tamano;
    int leidos_cod, leidos_dat;
    int tiene_h, tiene_e, seccion;     /* seccion: 0 ninguna, 'D' datos, 'C' codigo */
    uint32_t base_cod, base_dat, entrada;
    uint64_t *palabra;                 /* palabras del modulo (indice = dir relativa original) */
    char *definida;                    /* 1 si la palabra vino definida */
    char *reub;                        /* 1 si la palabra vino con prefijo R */
    int n_r_local;
    Ref *x;        int n_x;            /* referencias externas (;X) */
    Ref *g;        int n_g;            /* definiciones globales (;G) */
} Modulo;

static Modulo mod[MAX_MODULOS];
static int n_mod = 0, linea = 1, errores = 0;
static Modulo *actual;

/* tabla de simbolos globales (ESTAB): nombre -> direccion final en el enlazado */
static struct { char simbolo[64]; uint32_t dir; int modulo; } globales[MAX_GLOBALES];
static int n_glob = 0;

static void error(const char *fmt, const char *a, const char *b)
{
    fprintf(stderr, "error: ");
    fprintf(stderr, fmt, a, b);
    fputc('\n', stderr);
    errores++;
}

static void error_linea(const char *msg)
{
    char donde[300];
    snprintf(donde, sizeof donde, "%s:%d", actual->archivo, linea);
    error("%s: %s", donde, msg);
}

static void registro_h(void);
static void registro_seccion(char cual);
static void registro_palabra(int es_reub);
static void registro_gx(int es_global);
static void registro_e(void);
%}

%option noyywrap nounput noinput

HEX     [0-9A-Fa-f]+
NUM     [0-9]+
NOMBRE  [A-Za-z_][A-Za-z0-9_]*
SEP     [ \t]+
OPT     [ \t]*

%%
^{OPT}H{SEP}{NOMBRE}{SEP}{NUM}{SEP}{NUM}{OPT}       { registro_h(); }
^{OPT}";G"{SEP}{NOMBRE}{SEP}{HEX}{OPT}              { registro_gx(1); }
^{OPT}";X"{SEP}{NOMBRE}{SEP}{HEX}{OPT}              { registro_gx(0); }
^{OPT}D{OPT}                                        { registro_seccion('D'); }
^{OPT}C{OPT}                                        { registro_seccion('C'); }
^{OPT}E{SEP}{HEX}{OPT}                              { registro_e(); }
^{OPT}R{SEP}{HEX}{SEP}{HEX}{OPT}                    { registro_palabra(1); }
^{OPT}{HEX}{SEP}{HEX}{OPT}                          { registro_palabra(0); }
";"[^\n]*                                           { /* comentario normal */ }
\n                                                  { linea++; }
[ \t\r]+                                            { /* espacios */ }
[^\n]+                                              { error_linea("registro mal formado"); }
%%

/* --------------------- acciones de los registros ---------------------- */
static int dentro(uint32_t dir)
{
    if (!actual->tiene_h) { error_linea("registro antes del encabezado H"); return 0; }
    if (dir >= (uint32_t)actual->tamano) { error_linea("direccion fuera del modulo"); return 0; }
    return 1;
}

static void registro_h(void)
{
    if (actual->tiene_h) { error_linea("hay dos encabezados H"); return; }
    const char *p = yytext + strspn(yytext, " \t") + 1;
    if (sscanf(p, "%63s %d %d", actual->nombre, &actual->n_cod, &actual->n_dat) != 3) {
        error_linea("encabezado H invalido");
        return;
    }
    actual->tamano = actual->n_cod + actual->n_dat;
    if (actual->n_cod < 0 || actual->n_dat < 0 || actual->tamano <= 0 || actual->tamano > MAX_PALABRAS) {
        error_linea("tamano de modulo no valido");
        actual->n_cod = actual->n_dat = actual->tamano = 0;
    }
    actual->tiene_h = 1;
    actual->palabra  = calloc(actual->tamano + 1, sizeof(uint64_t));
    actual->definida = calloc(actual->tamano + 1, 1);
    actual->reub     = calloc(actual->tamano + 1, 1);
    actual->x = malloc(MAX_REG * sizeof(Ref));
    actual->g = malloc(MAX_GLOBALES * sizeof(Ref));
}

static void registro_seccion(char cual)
{
    if (!actual->tiene_h) { error_linea("seccion antes del encabezado H"); return; }
    actual->seccion = cual;
}

static void registro_palabra(int es_reub)
{
    if (!actual->tiene_h) { error_linea("palabra antes del encabezado H"); return; }
    if (!actual->seccion) { error_linea("palabra fuera de una seccion D o C"); return; }
    const char *p = yytext + strspn(yytext, " \t");
    if (es_reub) p += 1;
    unsigned dir;
    unsigned long long w;
    sscanf(p, "%x %llx", &dir, &w);
    if (!dentro(dir)) return;
    if (actual->seccion == 'C' && dir >= (unsigned)actual->n_cod) {
        error_linea("direccion de codigo fuera del rango de C");
        return;
    }
    if (actual->seccion == 'D' && dir < (unsigned)actual->n_cod) {
        error_linea("direccion de datos fuera del rango de D");
        return;
    }
    if (actual->definida[dir]) { error_linea("la palabra se define dos veces"); return; }
    actual->palabra[dir] = w;
    actual->definida[dir] = 1;
    if (es_reub) { actual->reub[dir] = 1; actual->n_r_local++; }
    if (actual->seccion == 'C') actual->leidos_cod++;
    else                        actual->leidos_dat++;
}

static void registro_gx(int es_global)
{
    Ref r;
    unsigned dir;
    const char *p = yytext + strspn(yytext, " \t") + 2;
    sscanf(p, "%63s %x", r.simbolo, &dir);
    r.dir = dir;
    if (!dentro(dir)) return;
    if (es_global && actual->n_g < MAX_GLOBALES) actual->g[actual->n_g++] = r;
    if (!es_global && actual->n_x < MAX_REG)     actual->x[actual->n_x++] = r;
}

static void registro_e(void)
{
    unsigned e;
    const char *p = yytext + strspn(yytext, " \t") + 1;
    sscanf(p, "%x", &e);
    actual->entrada = e;
    actual->tiene_e = 1;
}

/* ----------------------------- enlazador ------------------------------ */
static int total_cod = 0, total_dat = 0, total = 0, n_reub_final = 0;
static uint64_t imagen[MAX_PALABRAS];
static char imagen_reub[MAX_PALABRAS];

static uint32_t mapear_dir(const Modulo *md, uint32_t dir_rel)
{
    if (dir_rel < (uint32_t)md->n_cod)
        return md->base_cod + dir_rel;
    return (uint32_t)total_cod + md->base_dat + (dir_rel - (uint32_t)md->n_cod);
}

static int buscar_global(const char *s)
{
    for (int i = 0; i < n_glob; i++)
        if (strcmp(globales[i].simbolo, s) == 0) return i;
    return -1;
}

static void primera_pasada(void)
{
    uint32_t bc = 0, bd = 0;
    for (int k = 0; k < n_mod; k++) {
        mod[k].base_cod = bc;
        mod[k].base_dat = bd;
        bc += mod[k].n_cod;
        bd += mod[k].n_dat;
    }
    total_cod = bc;
    total_dat = bd;
    total = total_cod + total_dat;
    if (total > MAX_PALABRAS) {
        error("el programa enlazado es demasiado grande%s%s", "", "");
        return;
    }
    for (int k = 0; k < n_mod; k++) {
        Modulo *md = &mod[k];
        for (int i = 0; i < md->n_g; i++) {
            int g = buscar_global(md->g[i].simbolo);
            if (g >= 0) {
                error("el simbolo global '%s' esta definido en dos modulos (%s)",
                      md->g[i].simbolo, md->archivo);
                continue;
            }
            snprintf(globales[n_glob].simbolo, 64, "%s", md->g[i].simbolo);
            globales[n_glob].dir = mapear_dir(md, md->g[i].dir);
            globales[n_glob++].modulo = k;
        }
    }
}

static void escribir_campo32(uint32_t donde, uint32_t nuevo_bajo)
{
    uint64_t w = imagen[donde];
    imagen[donde] = (w & ~MASCARA32) | (nuevo_bajo & MASCARA32);
}

static void segunda_pasada(void)
{
    for (int k = 0; k < n_mod; k++) {
        Modulo *md = &mod[k];
        for (int d = 0; d < md->tamano; d++) {
            uint32_t dest = mapear_dir(md, d);
            imagen[dest] = md->palabra[d];
            if (md->reub[d]) {
                uint32_t orig_target = (uint32_t)(md->palabra[d] & MASCARA32);
                uint32_t nuevo_target = mapear_dir(md, orig_target);
                escribir_campo32(dest, nuevo_target);
                if (!imagen_reub[dest]) { imagen_reub[dest] = 1; n_reub_final++; }
            }
        }
        for (int i = 0; i < md->n_x; i++) {
            int g = buscar_global(md->x[i].simbolo);
            if (g < 0) {
                error("referencia externa no resuelta: '%s' (usada en %s)",
                      md->x[i].simbolo, md->archivo);
                continue;
            }
            uint32_t dest = mapear_dir(md, md->x[i].dir);
            uint32_t actual32 = (uint32_t)(imagen[dest] & MASCARA32);
            escribir_campo32(dest, actual32 + globales[g].dir);
            if (!imagen_reub[dest]) { imagen_reub[dest] = 1; n_reub_final++; }
        }
    }
}

static void escribir_enlazado(const char *ruta)
{
    char nombre[256];
    const char *b = strrchr(ruta, '/');
    snprintf(nombre, sizeof nombre, "%s", b ? b + 1 : ruta);
    nombre[strcspn(nombre, ".")] = '\0';
    FILE *f = fopen(ruta, "w");
    if (!f) { perror(ruta); exit(2); }
    fprintf(f, "H %s %d %d\n", nombre, total_cod, total_dat);
    fprintf(f, "D\n");
    for (int i = 0; i < total_dat; i++) {
        int dir = total_cod + i;
        fprintf(f, "%s%08X %016llX\n", imagen_reub[dir] ? "R " : "  ",
                dir, (unsigned long long)imagen[dir]);
    }
    fprintf(f, "C\n");
    for (int i = 0; i < total_cod; i++)
        fprintf(f, "%s%08X %016llX\n", imagen_reub[i] ? "R " : "  ",
                i, (unsigned long long)imagen[i]);
    fprintf(f, "E %08X\n", mapear_dir(&mod[0], mod[0].entrada));
    fclose(f);
}

/* ------------------------------ cargador ------------------------------ */
static void cargar(uint32_t LAD, const char *ruta)
{
    static uint64_t ram[MAX_PALABRAS];
    for (int i = 0; i < total; i++) {
        uint64_t w = imagen[i];
        if (imagen_reub[i])
            w = (w & ~MASCARA32) | ((w + LAD) & MASCARA32);
        ram[i] = w;
    }
    uint32_t CP = LAD + mapear_dir(&mod[0], mod[0].entrada);
    FILE *f = fopen(ruta, "w");
    if (!f) { perror(ruta); exit(2); }
    fprintf(f, "; imagen cargada en LAD = %08X, %d palabras (%d codigo, %d datos)\n",
            LAD, total, total_cod, total_dat);
    fprintf(f, "; CP %08X\n", CP);
    fprintf(f, "D\n");
    for (int i = 0; i < total_dat; i++) {
        int dir = total_cod + i;
        fprintf(f, "%08X  %016llX\n", LAD + dir, (unsigned long long)ram[dir]);
    }
    fprintf(f, "C\n");
    for (int i = 0; i < total_cod; i++)
        fprintf(f, "%08X  %016llX\n", LAD + i, (unsigned long long)ram[i]);
    fclose(f);
    printf("Cargador: LAD = %08X, CP = %08X, imagen en %s\n", LAD, CP, ruta);
}

int main(int argc, char **argv)
{
    const char *salida = NULL, *hex = NULL;
    long LAD = -1;
    int op;
    while ((op = getopt(argc, argv, "o:l:x:")) != -1) {
        if (op == 'o') salida = optarg;
        else if (op == 'l') LAD = strtol(optarg, NULL, 16);
        else if (op == 'x') hex = optarg;
        else return 2;
    }
    if (!salida || optind == argc || (hex && LAD < 0)) {
        fprintf(stderr, "uso: %s -o enlazado.obj [-l LAD -x imagen.hex] a.obj b.obj ...\n", argv[0]);
        return 2;
    }

    for (int i = optind; i < argc && n_mod < MAX_MODULOS; i++) {
        actual = &mod[n_mod++];
        snprintf(actual->archivo, sizeof actual->archivo, "%s", argv[i]);
        if (!(yyin = fopen(argv[i], "r"))) { perror(argv[i]); return 2; }
        linea = 1;
        yyrestart(yyin);
        yylex();
        fclose(yyin);
        if (!actual->tiene_h) { error("%s: falta el encabezado H%s", argv[i], ""); return 1; }
        if (!actual->tiene_e) error("%s: falta el registro E (fin de modulo)%s", argv[i], "");
        if (actual->leidos_cod != actual->n_cod || actual->leidos_dat != actual->n_dat) {
            char msg[120];
            snprintf(msg, sizeof msg,
                     "el encabezado declara %d de codigo y %d de datos, pero hay %d y %d",
                     actual->n_cod, actual->n_dat, actual->leidos_cod, actual->leidos_dat);
            error("%s: %s", argv[i], msg);
        }
    }
    if (errores) { fprintf(stderr, "%d error(es) al leer los modulos\n", errores); return 1; }

    primera_pasada();
    if (!errores) segunda_pasada();
    if (errores) { fprintf(stderr, "%d error(es): no se genero el programa enlazado\n", errores); return 1; }

    printf("Enlazador: %d modulo(s), %d palabras (%d codigo + %d datos)\n",
           n_mod, total, total_cod, total_dat);
    printf("  %-14s %-10s %-10s %-8s %-8s %s\n",
           "MODULO", "BASE_COD", "BASE_DAT", "CODIGO", "DATOS", "ARCHIVO");
    for (int k = 0; k < n_mod; k++)
        printf("  %-14s %08X   %08X   %-8d %-8d %s\n",
               mod[k].nombre, mod[k].base_cod, total_cod + mod[k].base_dat,
               mod[k].n_cod, mod[k].n_dat, mod[k].archivo);
    printf("  %d simbolos globales, %d palabras marcadas con R para reubicar al cargar\n",
           n_glob, n_reub_final);
    escribir_enlazado(salida);
    printf("  modulo enlazado en %s\n", salida);
    if (hex) cargar((uint32_t)LAD, hex);
    return 0;
}
