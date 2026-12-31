# Automates finis de l'analyseur lexical

Projet 2 : Structures conditionnelles (mini-compilateur Flex / Bison)

Ce document présente les automates finis déterministes (AFD) qui correspondent aux expressions régulières définies dans `alphabet.md`. Flex les construit lui-même à partir de `lexer.l` ; ces automates servent à **expliquer et justifier** la reconnaissance des lexèmes.

## Conventions

Un automate est défini par A = (Q, Σ, δ, q0, F) :

- **Q** : ensemble des états
- **Σ** : alphabet d'entrée
- **δ** : fonction de transition
- **q0** : état initial
- **F** : ensemble des états finaux (acceptants)

Classes de caractères utilisées :

| Notation | Contenu |
| --- | --- |
| `L` | lettre `a-z`, `A-Z` ou soulignement `_` |
| `D` | chiffre `0-9` |
| `AUTRE` | tout caractère qui n'a pas de transition depuis l'état courant |

Règle générale : s'il n'existe pas de transition pour le caractère lu, l'automate s'arrête. Le lexème est accepté si l'état atteint est final, en appliquant la règle du **plus long lexème** (comportement de Flex). Sinon, c'est une erreur lexicale.

---

## Automate 1 : identificateur (`IDENTIFICATEUR`)

Expression régulière : `[a-zA-Z_][a-zA-Z0-9_]*`

**Définition formelle**

- Q = { q0, q1 }
- Σ = { L, D }
- q0 : état initial
- F = { q1 }

**Table de transitions**

| État | L | D |
| --- | --- | --- |
| → q0 | q1 | — |
| q1 (final) | q1 | q1 |

**Diagramme**

```mermaid
stateDiagram-v2
    [*] --> q0
    q0 --> q1 : L
    q1 --> q1 : L, D
    q1 --> [*]
```

**Exemples**

| Entrée | Parcours | Résultat |
| --- | --- | --- |
| `note1` | q0 -L→ q1 -L→ q1 -L→ q1 -L→ q1 -D→ q1 | accepté : `IDENTIFICATEUR` |
| `_compteur` | q0 -L→ q1 ... | accepté |
| `2age` | q0 -D→ aucune transition | rejeté comme identificateur (lu comme `ENTIER` puis `IDENTIFICATEUR`) |

**Mots-clés** : `Si`, `Alors`, `SinonSi`, `Sinon`, `FinSi`, `ET`, `OU`, `NON` ont la forme d'un identificateur. Dans `lexer.l`, leurs règles sont écrites **avant** celle de `IDENTIFICATEUR` : à longueur égale, Flex choisit la première règle. Pour un mot plus long qui commence par un mot-clé (`Sinon2`, `Sit`), le plus long lexème l'emporte et c'est un simple identificateur.

---

## Automate 2 : nombres (`ENTIER` et `REEL`)

Expressions régulières : `[0-9]+` et `[0-9]+\.[0-9]+`

**Définition formelle**

- Q = { q0, q1, q2, q3 }
- Σ = { D, `.` }
- q0 : état initial
- F = { q1, q3 } (q1 → `ENTIER`, q3 → `REEL`)

**Table de transitions**

| État | D | `.` |
| --- | --- | --- |
| → q0 | q1 | — |
| q1 (final, ENTIER) | q1 | q2 |
| q2 | q3 | — |
| q3 (final, REEL) | q3 | — |

**Diagramme**

```mermaid
stateDiagram-v2
    [*] --> q0
    q0 --> q1 : D
    q1 --> q1 : D
    q1 --> q2 : point
    q2 --> q3 : D
    q3 --> q3 : D
    q1 --> [*] : ENTIER
    q3 --> [*] : REEL
```

**Exemples**

| Entrée | Parcours | Résultat |
| --- | --- | --- |
| `18` | q0 → q1 → q1 | accepté : `ENTIER` |
| `12.5` | q0 → q1 → q1 → q2 → q3 | accepté : `REEL` |
| `12.` | q0 → q1 → q1 → q2 (non final) | `12` est reconnu comme `ENTIER`, puis `.` est une erreur lexicale |
| `.5` | q0 sans transition sur `.` | `.` est une erreur lexicale, puis `5` est un `ENTIER` |

---

## Automate 3 : opérateurs de comparaison

Lexèmes : `<`, `>`, `=`, `<=`, `>=`, `<>`

**Définition formelle**

- Q = { q0, qInf, qInfEgal, qDiff, qSup, qSupEgal, qEgal }
- Σ = { `<`, `>`, `=` }
- q0 : état initial
- F = { qInf, qInfEgal, qDiff, qSup, qSupEgal, qEgal }

**Table de transitions**

| État | `<` | `>` | `=` | Token si final |
| --- | --- | --- | --- | --- |
| → q0 | qInf | qSup | qEgal | — |
| qInf | — | qDiff | qInfEgal | `INFERIEUR` |
| qInfEgal | — | — | — | `INFERIEUR_EGAL` |
| qDiff | — | — | — | `DIFFERENT` |
| qSup | — | — | qSupEgal | `SUPERIEUR` |
| qSupEgal | — | — | — | `SUPERIEUR_EGAL` |
| qEgal | — | — | — | `EGAL` |

**Diagramme**

```mermaid
stateDiagram-v2
    [*] --> q0
    q0 --> qInf : inf
    q0 --> qSup : sup
    q0 --> qEgal : egal
    qInf --> qInfEgal : egal
    qInf --> qDiff : sup
    qSup --> qSupEgal : egal
    qInf --> [*] : INFERIEUR
    qInfEgal --> [*] : INFERIEUR_EGAL
    qDiff --> [*] : DIFFERENT
    qSup --> [*] : SUPERIEUR
    qSupEgal --> [*] : SUPERIEUR_EGAL
    qEgal --> [*] : EGAL
```

Légende : `inf` = `<`, `sup` = `>`, `egal` = `=`.

**Exemples**

| Entrée | Parcours | Résultat |
| --- | --- | --- |
| `<` seul | q0 → qInf | `INFERIEUR` |
| `<=` | q0 → qInf → qInfEgal | `INFERIEUR_EGAL` (plus long lexème) |
| `<>` | q0 → qInf → qDiff | `DIFFERENT` |
| `>=` | q0 → qSup → qSupEgal | `SUPERIEUR_EGAL` |
| `=` | q0 → qEgal | `EGAL` |

---

## Automate 4 : chaîne de caractères (`CHAINE`)

Expression régulière : `\"[^\"\n]*\"`

**Définition formelle**

- Q = { q0, q1, q2 }
- Σ = { `"`, `C` } avec `C` = tout caractère sauf `"` et le retour à la ligne
- q0 : état initial
- F = { q2 }

**Table de transitions**

| État | `"` | `C` |
| --- | --- | --- |
| → q0 | q1 | — |
| q1 | q2 | q1 |
| q2 (final) | — | — |

**Diagramme**

```mermaid
stateDiagram-v2
    [*] --> q0
    q0 --> q1 : guillemet
    q1 --> q1 : C
    q1 --> q2 : guillemet
    q2 --> [*] : CHAINE
```

**Exemples**

| Entrée | Parcours | Résultat |
| --- | --- | --- |
| `"Bonjour"` | q0 → q1 → q1 ... → q2 | accepté : `CHAINE` |
| `""` | q0 → q1 → q2 | accepté : chaîne vide |
| `"Admis` + fin de ligne | q0 → q1 → q1 ... puis retour à la ligne : aucune transition, q1 non final | rejeté, le `"` est signalé comme caractère inconnu |

---

## Automate 5 (complément) : opérateurs arithmétiques et séparateurs

Lexèmes : `+ - * /` et `( ) , ;`

- Q = { q0, qf }, F = { qf }
- δ(q0, c) = qf pour chaque symbole c de l'ensemble ci-dessus, sans autre transition.

Chaque symbole produit son propre token (`PLUS`, `MOINS`, `MULTIPLICATION`, `DIVISION`, `PARENTHESE_OUVRANTE`, `PARENTHESE_FERMANTE`, `VIRGULE`, `POINT_VIRGULE`).

---

## Gestion des blancs et des erreurs

- **Blancs** : espace, tabulation et `\r` ne produisent aucun token. Le retour à la ligne `\n` ne produit pas de token non plus, mais incrémente `yylineno`.
- **Erreur lexicale** : tout caractère qui ne peut commencer aucun des automates ci-dessus déclenche la règle `.` de `lexer.l`, avec le numéro de ligne.

## Lien avec `lexer.l`

| Automate | Définition Flex |
| --- | --- |
| Identificateur | `IDENT {LETTRE}({LETTRE}\|{CHIFFRE})*` |
| Nombres | `ENTIER {CHIFFRE}+` et `REEL {CHIFFRE}+"."{CHIFFRE}+` |
| Comparaisons | règles littérales `"<="`, `">="`, `"<>"`, `"<"`, `">"`, `"="` |
| Chaîne | `CHAINE \"[^\"\n]*\"` |

Flex fusionne toutes ces règles en un seul automate. Il lit le plus long préfixe possible. À longueur égale, il applique la règle écrite en premier.
