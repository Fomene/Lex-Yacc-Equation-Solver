%{
#include <iostream>
#include <string>
#include <map>
#include <vector>
#include <cstdlib>
#include <cstdint>
#include <cstdio>
using namespace std;
extern int yylex();
extern int yyparse();
extern FILE *yyin;
int yyerror(const char *s);
// Table des variables déjà résolues et liste pour préserver l'ordre d'affichage.
static map<string, long long> symboles;
static vector<pair<string, long long>> affectations;
%}
%union {
    long long num;
    char* id;
    struct {
        long long coeff;
        char* nom;
    } lhs;
}
%token <num> NOMBRE
%token <id> IDENT
%token FINLIGNE
%type <lhs> gauche
%type <num> expr
%left '+' '-'
%left '*' '/'
%right '^'
%precedence UMINUS
%start input
/* Grammaire :
   input        -> (ligne)*
   ligne        -> gauche '=' expr fin_de_ligne
   fin_de_ligne -> FINLIGNE | (vide)
   gauche       -> IDENT
                 | NOMBRE IDENT
                 | IDENT IDENT      // le premier IDENT est un coefficient déjà résolu
   expr         -> expr '+' expr
                 | expr '-' expr
                 | expr '*' expr
                 | expr '/' expr
                 | expr '^' expr
                 | '-' expr         // négation unaire
                 | '(' expr ')'
                 | NOMBRE
                 | IDENT            // valeur déjà résolue
   Idée : chaque ligne isole une inconnue à gauche (coefficient optionnel)
   et calcule l’expression à droite en supposant que toute variable utilisée
   est déjà résolue dans une ligne précédente. */
%%
input
    : /* vide */
    | input ligne
    ;
ligne
    : gauche '=' expr fin_de_ligne
        {
            long long coeff = $1.coeff;
            string nom = $1.nom;
            free($1.nom);
            if (coeff == 0) {
                yyerror("Coefficient nul dans le terme gauche");
            } else {
                long long valeur = $3 / coeff; // Division entière
                symboles[nom] = valeur;
                affectations.push_back({nom, valeur});
            }
        }
    ;
fin_de_ligne
    : FINLIGNE
    | /* vide */
    ;
gauche
    : IDENT
        { $$.coeff = 1; $$.nom = $1; }
    | NOMBRE IDENT
        { $$.coeff = $1; $$.nom = $2; }
    | IDENT IDENT
        {
            auto it = symboles.find($1);
            if (it == symboles.end()) {
                yyerror("Variable non résolue utilisée comme coefficient");
                $$.coeff = 0;
            } else {
                $$.coeff = it->second;
            }
            free($1);
            $$.nom = $2;
        }
    ;
expr
    : expr '+' expr   { $$ = $1 + $3; }
    | expr '-' expr   { $$ = $1 - $3; }
    | expr '*' expr   { $$ = $1 * $3; }
    | expr '/' expr   { $$ = ($3 == 0) ? 0 : ($1 / $3); }
    | expr '^' expr   {
            long long res = 1;
            long long base = $1;
            long long expo = $3;
            for (long long i = 0; i < expo; ++i) res *= base;
            $$ = res;
        }
    | '-' expr %prec UMINUS { $$ = -$2; }
    | '(' expr ')'    { $$ = $2; }
    | NOMBRE          { $$ = $1; }
    | IDENT
        {
            auto it = symboles.find($1);
            if (it == symboles.end()) {
                yyerror("Variable non résolue dans l'expression");
                $$ = 0;
            } else {
                $$ = it->second;
            }
            free($1);
        }
    ;
%%
int main(int argc, char *argv[])
{
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            cerr << "Impossible d'ouvrir " << argv[1] << endl;
            return 1;
        }
    }
    yyparse(); // Analyse syntaxique
    for (size_t i = 0; i < affectations.size(); ++i) {
        cout << affectations[i].first << " = " << affectations[i].second;
        if (i + 1 < affectations.size()) cout << ' ';
    }
    if (!affectations.empty()) cout << '\n';
    return 0;
}
int yyerror(const char *s)
{
    cerr << "Erreur: " << s << endl;
    return 0;
}

