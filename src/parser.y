%{
#include <stdio.h>
#include <stdlib.h>

extern int yylex(void);
extern int yylineno;
extern FILE *yyin;
extern int lex_errors;

int nb_si = 0;          /* nombre de structures Si reconnues */
int syntax_errors = 0;

void yyerror(const char *msg);
%}

%define parse.error verbose

%token ALGORITHME VARIABLES DEBUT FIN
%token TYPE_ENTIER TYPE_REEL
%token LIRE ECRIRE
%token SI ALORS SINONSI SINON FINSI
%token ET OU NON
%token AFFECTATION
%token INFERIEUR INFERIEUR_EGAL SUPERIEUR SUPERIEUR_EGAL EGAL DIFFERENT
%token PLUS MOINS MULTIPLICATION DIVISION
%token PARENTHESE_OUVRANTE PARENTHESE_FERMANTE VIRGULE POINT_VIRGULE DEUX_POINTS
%token IDENTIFICATEUR ENTIER REEL CHAINE

/* Priorites : du plus faible au plus fort */
%left OU
%left ET
%right NON
%left PLUS MOINS
%left MULTIPLICATION DIVISION

%start programme

%%

programme
    : ALGORITHME IDENTIFICATEUR declarations DEBUT liste_instructions FIN
    ;

declarations
    : /* vide */
    | VARIABLES liste_declarations
    ;

liste_declarations
    : declaration
    | liste_declarations declaration
    ;

declaration
    : liste_identificateurs DEUX_POINTS type POINT_VIRGULE
    ;

liste_identificateurs
    : IDENTIFICATEUR
    | liste_identificateurs VIRGULE IDENTIFICATEUR
    ;

type
    : TYPE_ENTIER
    | TYPE_REEL
    ;

liste_instructions
    : /* vide */
    | liste_instructions instruction
    ;

instruction
    : affectation
    | lecture
    | ecriture
    | condition
    ;

affectation
    : IDENTIFICATEUR AFFECTATION expression POINT_VIRGULE
    ;

lecture
    : LIRE PARENTHESE_OUVRANTE IDENTIFICATEUR PARENTHESE_FERMANTE POINT_VIRGULE
    ;

ecriture
    : ECRIRE PARENTHESE_OUVRANTE liste_arguments PARENTHESE_FERMANTE POINT_VIRGULE
    ;

liste_arguments
    : expression
    | liste_arguments VIRGULE expression
    ;

/* Structure conditionnelle (imbriquable) */
condition
    : SI condition_logique ALORS liste_instructions
      branches_sinonsi branche_sinon FINSI POINT_VIRGULE
        { nb_si++; }
    ;

branches_sinonsi
    : /* vide */
    | branches_sinonsi SINONSI condition_logique ALORS liste_instructions
    ;

branche_sinon
    : /* vide */
    | SINON liste_instructions
    ;

condition_logique
    : condition_logique OU condition_logique
    | condition_logique ET condition_logique
    | NON condition_logique
    | PARENTHESE_OUVRANTE condition_logique PARENTHESE_FERMANTE
    | comparaison
    ;

comparaison
    : expression operateur_comparaison expression
    ;

operateur_comparaison
    : INFERIEUR | INFERIEUR_EGAL | SUPERIEUR | SUPERIEUR_EGAL | EGAL | DIFFERENT
    ;

expression
    : expression PLUS expression
    | expression MOINS expression
    | expression MULTIPLICATION expression
    | expression DIVISION expression
    | PARENTHESE_OUVRANTE expression PARENTHESE_FERMANTE
    | IDENTIFICATEUR
    | ENTIER
    | REEL
    | CHAINE
    ;

%%

void yyerror(const char *msg) {
    fprintf(stderr, "ERREUR SYNTAXIQUE ligne %d : %s\n", yylineno, msg);
    syntax_errors++;
}

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) { perror(argv[1]); return 2; }
    }
    int r = yyparse();
    if (r == 0 && lex_errors == 0 && syntax_errors == 0) {
        printf("VALIDE : %d structure(s) Si reconnue(s)\n", nb_si);
        return 0;
    }
    printf("INVALIDE\n");
    return 1;
}
