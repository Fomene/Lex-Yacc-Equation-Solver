# 🧮 Solveur d'Équations Arithmétiques (Lex & Yacc)

Ce projet implémente un interpréteur capable de résoudre des équations arithmétiques à partir de fichiers texte. Il repose sur une architecture de compilation classique utilisant **Flex** pour l'analyse lexicale et **Yacc (Bison)** pour l'analyse syntaxique.

## 📋 Description du Projet
L'objectif est de traiter des équations de la forme :  
`<terme_gauche> = <expression_arithmétique>`

Le programme identifie l'inconnue, calcule la valeur de l'expression à droite et résout l'équation, même si l'inconnue possède un coefficient (numérique ou variable déjà résolue).



## ✨ Fonctionnalités
* **Calcul complet** : Supporte l'addition (`+`), la soustraction (`-`), la multiplication (`*`), la division entière (`/`) et l'exponentiation (`^`).
* **Gestion des variables** : Stockage des variables résolues dans une table de symboles pour une réutilisation immédiate.
* **Coefficients complexes** : Supporte des coefficients de type `5 pqr = ...` ou `abc xyz = ...` (où `abc` est une variable connue).
* **Ordre de conservation** : Les résultats sont affichés dans l'ordre exact de leur apparition dans le fichier source.
* **Priorité des opérations** : Gestion stricte de la précédence des opérateurs et des parenthèses.

## 🏗️ Structure du Dépôt
* **`solveur.l`** : Définition des expressions régulières pour capturer les jetons (nombres, identifiants, opérateurs).
* **`solveur.y`** : Grammaire hors-contexte et actions C++ pour le calcul et la gestion de la table des symboles.
* **`makefile1`** : Script de compilation automatisé utilisant `clang++`.
* **`input.1in` / `input.2in`** : Jeux de tests fournis pour valider le comportement du solveur.

## 🚀 Installation et Utilisation

### Prérequis
Vous devez disposer des outils suivants :
* `flex`
* `bison` (ou `yacc`)
* Un compilateur C++ (`clang++` ou `g++`)

### Compilation
Pour générer l'exécutable, utilisez la commande suivante :
```bash
make -f makefile1