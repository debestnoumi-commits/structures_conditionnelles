%option noyywrap yylineno

%{
    #include <stdio.h>
%}

LETTRE    [a-zA-Z_]
CHIFFRE   [0-9]
IDENT     {LETTRE}({LETTRE}|{CHIFFRE})*
ENTIER    {CHIFFRE}+
REEL      {CHIFFRE}+"."{CHIFFRE}+
CHAINE    \"[^\"\n]*\"

%%

[Ss][Ii][Nn][Oo][Nn][Ss][Ii] {
    printf("Ligne %d : SINONSI\n", yylineno);
}

[Ss][Ii] {
    printf("Ligne %d : SI\n", yylineno);
}

[Aa][Ll][Oo][Rr][Ss] {
    printf("Ligne %d : ALORS\n", yylineno);
}

[Ss][Ii][Nn][Oo][Nn] {
    printf("Ligne %d : SINON\n", yylineno);
}

[Ff][Ii][Nn][Ss][Ii] {
    printf("Ligne %d : FINSI\n", yylineno);
}

[Ee][Tt] {
    printf("Ligne %d : ET\n", yylineno);
}

[Oo][Uu] {
    printf("Ligne %d : OU\n", yylineno);
}

[Nn][Oo][Nn] {
    printf("Ligne %d : NON\n", yylineno);
}

"<=" {
    printf("Ligne %d : INFERIEUR_EGAL\n", yylineno);
}
">=" {
    printf("Ligne %d : SUPERIEUR_EGAL\n", yylineno);
}
"<>" {
    printf("Ligne %d : DIFFERENT\n", yylineno);
}
"<" {
    printf("Ligne %d : INFERIEUR\n", yylineno);
}
">" {
    printf("Ligne %d : SUPERIEUR\n", yylineno);
}
"=" {
    printf("Ligne %d : EGAL\n", yylineno);
}

"+" { printf("Ligne %d : PLUS\n", yylineno); }
"-" { printf("Ligne %d : MOINS\n", yylineno); }
"*" { printf("Ligne %d : MULTIPLICATION\n", yylineno); }
"/" { printf("Ligne %d : DIVISION\n", yylineno); }

"(" { printf("Ligne %d : PARENTHESE_OUVRANTE\n", yylineno); }
")" { printf("Ligne %d : PARENTHESE_FERMANTE\n", yylineno); }
"," { printf("Ligne %d : VIRGULE\n", yylineno); }
";" { printf("Ligne %d : POINT_VIRGULE\n", yylineno); }

{REEL} {
    printf("Ligne %d : REEL (%s)\n", yylineno, yytext);
}
{ENTIER} {
    printf("Ligne %d : ENTIER (%s)\n", yylineno, yytext);
}
{CHAINE} {
    printf("Ligne %d : CHAINE (%s)\n", yylineno, yytext);
}
{IDENT} {
    printf("Ligne %d : IDENTIFICATEUR (%s)\n", yylineno, yytext);
}

[ \t\r]+ {
    /* Ignorer les espaces et tabulations */
}
\n {
    /* Le compteur yylineno est géré par Flex */
}
. {
    printf("ERREUR LEXICALE ligne %d : caratere inconnu '%s'\n", yylineno, yytext);
}

%%

int main(void) {
    printf("=== DEBUT DE L'ANALYSE LEXICALE ===\n");
    yylex();
    printf("=== FIN DE L'ANALYSE LEXICALE ===\n");
    return 0;
}