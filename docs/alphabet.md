# Alphabetique et unités lexicales du mini-compilateur

## 1. Présentation

Ce document définit l'alphabet et les principales unités lexicales du
langage de pseudocode utilisé dans le projet 2 : mini-compilateur de
structures conditionnelles.

L'analyse lexicale est réalisée avec **Flex**. Elle lit le fichier
source, regroupe les caractères en lexèmes et associe à chaque lexème un
token. La vérification de l'organisation des tokens (par exemple, `Si`,
`Alors` et `FinSi`) relève ensuite de l'analyse syntaxique avec Bison.

## 2. Alphabet du langage

  Catégorie               Éléments                          Exemples
  ----------------------- --------------------------------- -----------------------------
  Lettres                 `A-Z`, `a-z`                      `a`, `B`, `z`
  Chiffres                `0-9`                             `0`, `7`, `25`
  Soulignement            `_`                               `_compteur`, `note_finale`
  Espaces                 espace, tabulation                séparation entre lexèmes
  Fin de ligne            retour à la ligne                 passage à la ligne suivante
  Comparaison             `<`, `>`, `=`, `<=`, `>=`, `<>`   `age >= 18`
  Logique                 `ET`, `OU`, `NON`                 `age >= 18 ET inscrit = 1`
  Arithmétique            `+`, `-`, `*`, `/`                `a + b`
  Séparateurs             `(`, `)`, `,`, `;`                `(a + b)`, `x;`
  Délimiteurs de chaîne   `"`                               `"Bonjour"`

Les espaces et tabulations séparent les lexèmes. Les retours à la ligne
sont suivis pour permettre l'affichage des numéros de ligne dans les
diagnostics.

## 3. Mots-clés réservés

  -----------------------------------------------------------------------
  Mot-clé                 Token                   Rôle
  ----------------------- ----------------------- -----------------------
  `Si`                    `SI`                    Introduit une structure
                                                  conditionnelle.

  `Alors`                 `ALORS`                 Introduit le bloc
                                                  exécuté si la condition
                                                  est vraie.

  `SinonSi`               `SINONSI`               Introduit une condition
                                                  alternative.

  `Sinon`                 `SINON`                 Introduit le bloc
                                                  alternatif.

  `FinSi`                 `FINSI`                 Termine une structure
                                                  conditionnelle.

  `ET`                    `ET`                    Conjonction logique.

  `OU`                    `OU`                    Disjonction logique.

  `NON`                   `NON`                   Négation logique.
  -----------------------------------------------------------------------

La reconnaissance des mots-clés est prévue comme insensible à la casse :
`Si`, `SI` et `si` désignent le même mot-clé.

## 4. Identificateurs et constantes

### 4.1 Identificateurs

Un identificateur désigne notamment le nom d'une variable.

Expression régulière :

``` regex
[a-zA-Z_][a-zA-Z0-9_]*
```

Un identificateur commence par une lettre ou un soulignement. Les
caractères suivants peuvent être des lettres, des chiffres ou des
soulignements.

Exemples valides : `age`, `note1`, `resultat`, `_compteur`,
`note_finale`.

Exemples invalides : `2age` (commence par un chiffre), `note-eleve`
(contient un tiret), `nom eleve` (contient un espace).

Un mot-clé reconnu comme tel n'est pas retourné comme identificateur.

### 4.2 Constantes entières

Expression régulière :

``` regex
[0-9]+
```

Exemples : `0`, `18`, `250`. Token : `ENTIER`.

### 4.3 Constantes réelles

Expression régulière :

``` regex
[0-9]+\.[0-9]+
```

Exemples : `12.5`, `0.75`, `100.0`. Token : `REEL`.

La règle des réels doit être placée avant celle des entiers dans
`lexer.l`.

### 4.4 Chaînes de caractères

Expression régulière :

``` regex
\"[^\"\n]*\"
```

Exemples : `"Bonjour"`, `"Condition valide"`. Token : `CHAINE`.

Cette règle reconnaît une chaîne entre guillemets doubles, sans
guillemet double ni retour à la ligne à l'intérieur.

## 5. Opérateurs

### 5.1 Opérateurs de comparaison

  Lexème   Token              Signification
  -------- ------------------ -----------------------
  `<`      `INFERIEUR`        Strictement inférieur
  `>`      `SUPERIEUR`        Strictement supérieur
  `<=`     `INFERIEUR_EGAL`   Inférieur ou égal
  `>=`     `SUPERIEUR_EGAL`   Supérieur ou égal
  `=`      `EGAL`             Égal
  `<>`     `DIFFERENT`        Différent

Les opérateurs composés (`<=`, `>=`, `<>`) doivent être reconnus avant
les opérateurs simples correspondants.

### 5.2 Opérateurs logiques

  Lexème   Token   Signification
  -------- ------- ---------------------
  `ET`     `ET`    Conjonction logique
  `OU`     `OU`    Disjonction logique
  `NON`    `NON`   Négation logique

Priorité logique prévue dans le projet : `NON` (priorité la plus
élevée), puis `ET`, puis `OU` (priorité la plus faible). Cette priorité
sera formalisée dans la grammaire ou les déclarations de précédence de
Bison.

### 5.3 Opérateurs arithmétiques

  Lexème   Token              Signification
  -------- ------------------ ----------------
  `+`      `PLUS`             Addition
  `-`      `MOINS`            Soustraction
  `*`      `MULTIPLICATION`   Multiplication
  `/`      `DIVISION`         Division

Ces opérateurs sont reconnus lexicalement. Leur utilisation exacte dans
les expressions sera définie par la grammaire syntaxique.

## 6. Séparateurs

  -----------------------------------------------------------------------
  Lexème                  Token                   Rôle
  ----------------------- ----------------------- -----------------------
  `(`                     `PARENTHESE_OUVRANTE`   Ouvre un groupe
                                                  d'expression.

  `)`                     `PARENTHESE_FERMANTE`   Ferme un groupe
                                                  d'expression.

  `,`                     `VIRGULE`               Sépare des éléments.

  `;`                     `POINT_VIRGULE`         Termine ou sépare une
                                                  instruction selon la
                                                  grammaire retenue.
  -----------------------------------------------------------------------

## 7. Espaces et numéros de ligne

-   Les espaces, tabulations et retours chariot sont ignorés comme
    séparateurs.
-   Les retours à la ligne sont suivis afin de fournir le numéro de
    ligne dans les diagnostics.
-   L'option Flex `%option yylineno` permet d'utiliser `yylineno` pour
    connaître le numéro de ligne courant.

## 8. Tableau récapitulatif des tokens

  -----------------------------------------------------------------------
  Catégorie                           Tokens
  ----------------------------------- -----------------------------------
  Mots-clés conditionnels             `SI`, `ALORS`, `SINONSI`, `SINON`,
                                      `FINSI`

  Opérateurs logiques                 `ET`, `OU`, `NON`

  Identificateurs                     `IDENTIFICATEUR`

  Constantes                          `ENTIER`, `REEL`, `CHAINE`

  Comparaison                         `INFERIEUR`, `SUPERIEUR`,
                                      `INFERIEUR_EGAL`, `SUPERIEUR_EGAL`,
                                      `EGAL`, `DIFFERENT`

  Arithmétique                        `PLUS`, `MOINS`, `MULTIPLICATION`,
                                      `DIVISION`

  Séparateurs                         `PARENTHESE_OUVRANTE`,
                                      `PARENTHESE_FERMANTE`, `VIRGULE`,
                                      `POINT_VIRGULE`
  -----------------------------------------------------------------------

Les espaces et tabulations ne produisent pas de token. Un caractère qui
ne correspond à aucune règle connue doit déclencher un diagnostic
d'erreur lexicale avec son numéro de ligne.

## 9. Exemple de découpage lexical

Fichier source :

``` text
Si age < 18 OU note >= 10 Alors
    resultat = 1;
FinSi
```

Séquence de tokens attendue :

  Lexème       Token
  ------------ ------------------
  `Si`         `SI`
  `age`        `IDENTIFICATEUR`
  `<`          `INFERIEUR`
  `18`         `ENTIER`
  `OU`         `OU`
  `note`       `IDENTIFICATEUR`
  `>=`         `SUPERIEUR_EGAL`
  `10`         `ENTIER`
  `Alors`      `ALORS`
  `resultat`   `IDENTIFICATEUR`
  `=`          `EGAL`
  `1`          `ENTIER`
  `;`          `POINT_VIRGULE`
  `FinSi`      `FINSI`

L'analyse lexicale ne décide pas si cette séquence respecte toute la
grammaire. Elle fournit les tokens à l'analyseur syntaxique.

## 10. Règles de conception à respecter dans `lexer.l`

1.  Déclarer les définitions régulières avant le premier `%%`.
2.  Placer les mots-clés avant la règle générale des identificateurs.
3.  Placer les opérateurs composés avant les opérateurs simples.
4.  Placer la règle des nombres réels avant celle des entiers.
5.  Ignorer les espaces et tabulations.
6.  Suivre les numéros de ligne avec `yylineno`.
7.  Prévoir une règle finale pour signaler les caractères inconnus.
8.  Lors de l'intégration avec Bison, inclure l'en-tête généré par Bison
    et retourner les tokens au lieu de simplement les afficher.

## 11. Points à confirmer avec le groupe

Les choix ci-dessous doivent être confirmés collectivement avant de
figer la grammaire :

-   Les mots-clés sont-ils tous insensibles à la casse ?
-   Les chaînes de caractères sont-elles nécessaires dans les conditions
    ou seulement dans les instructions ?
-   Les opérateurs arithmétiques sont-ils autorisés dans les expressions
    conditionnelles ?
-   Le point-virgule est-il obligatoire après chaque instruction ?
-   Quelle syntaxe sera utilisée pour les déclarations de variables et
    les types ?
-   Quelle convention sera utilisée pour les commentaires dans les
    fichiers pseudocode ?

Tant que ces points ne sont pas validés, ils ne doivent pas être
considérés comme des règles syntaxiques définitives.

## 12. Conclusion

Ce document constitue la base lexicale du mini-compilateur. Il décrit
les caractères, les mots-clés, les identificateurs, les constantes, les
opérateurs et les séparateurs que Flex doit reconnaître.

La prochaine étape consiste à définir la grammaire formelle et les
productions BNF qui permettront à Bison de vérifier les structures
conditionnelles simples, multiples et imbriquées.
