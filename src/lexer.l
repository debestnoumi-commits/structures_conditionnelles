%option noyywrap nounput noinput yylineno case-insensitive

%{
#include <stdio.h>

int lex_errors = 0;   /* nombre d'erreurs lexicales detectees */

#ifdef MODE_BISON
    #include "parser.tab.h"
    #define TOKEN(t)      return t
    #define TOKEN_VAL(t)  return t
#else
    #define TOKEN(t)      printf("Ligne %d : %s\n", yylineno, #t)
    #define TOKEN_VAL(t)  printf("Ligne %d : %s (%s)\n", yylineno, #t, yytext)
#endif
%}

LETTRE    [a-zA-Z_]
CHIFFRE   [0-9]
IDENT     {LETTRE}({LETTRE}|{CHIFFRE})*
ENTIER    {CHIFFRE}+
REEL      {CHIFFRE}+"."{CHIFFRE}+
CHAINE    \"[^\"\n]*\"

%%

 /* ---- Structure du programme ---- */
"algorithme"    { TOKEN(ALGORITHME); }
"variables"     { TOKEN(VARIABLES); }
"debut"         { TOKEN(DEBUT); }
"fin"           { TOKEN(FIN); }

 /* ---- Types ---- */
"entier"        { TOKEN(TYPE_ENTIER); }
"reel"          { TOKEN(TYPE_REEL); }

 /* ---- Entrees / sorties ---- */
"lire"          { TOKEN(LIRE); }
"ecrire"        { TOKEN(ECRIRE); }

 /* ---- Structures conditionnelles ---- */
"sinonsi"       { TOKEN(SINONSI); }
"sinon"         { TOKEN(SINON); }
"si"            { TOKEN(SI); }
"alors"         { TOKEN(ALORS); }
"finsi"         { TOKEN(FINSI); }

 /* ---- Operateurs logiques ---- */
"et"            { TOKEN(ET); }
"ou"            { TOKEN(OU); }
"non"           { TOKEN(NON); }

 /* ---- Affectation (avant "<") ---- */
"<-"            { TOKEN(AFFECTATION); }

 /* ---- Comparaisons (composes avant simples) ---- */
"<="            { TOKEN(INFERIEUR_EGAL); }
">="            { TOKEN(SUPERIEUR_EGAL); }
"<>"            { TOKEN(DIFFERENT); }
"<"             { TOKEN(INFERIEUR); }
">"             { TOKEN(SUPERIEUR); }
"="             { TOKEN(EGAL); }

 /* ---- Operateurs arithmetiques ---- */
"+"             { TOKEN(PLUS); }
"-"             { TOKEN(MOINS); }
"*"             { TOKEN(MULTIPLICATION); }
"/"             { TOKEN(DIVISION); }

 /* ---- Separateurs ---- */
"("             { TOKEN(PARENTHESE_OUVRANTE); }
")"             { TOKEN(PARENTHESE_FERMANTE); }
","             { TOKEN(VIRGULE); }
";"             { TOKEN(POINT_VIRGULE); }
":"             { TOKEN(DEUX_POINTS); }

 /* ---- Constantes et identificateurs ---- */
{REEL}          { TOKEN_VAL(REEL); }
{ENTIER}        { TOKEN_VAL(ENTIER); }
{CHAINE}        { TOKEN_VAL(CHAINE); }
{IDENT}         { TOKEN_VAL(IDENTIFICATEUR); }

 /* ---- Blancs ---- */
[ \t\r]+        { /* ignores */ }
\n              { /* yylineno est mis a jour par Flex */ }

 /* ---- Erreur lexicale ---- */
.               {
                    fprintf(stderr, "ERREUR LEXICALE ligne %d : caractere inconnu '%s'\n",
                            yylineno, yytext);
                    lex_errors++;
                }

%%

#ifndef MODE_BISON
int main(void) {
    printf("=== DEBUT DE L'ANALYSE LEXICALE ===\n");
    yylex();
    printf("=== FIN DE L'ANALYSE LEXICALE ===\n");
    return lex_errors ? 1 : 0;
}
#endif
