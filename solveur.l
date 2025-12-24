%{
#include <cstdlib>
#include <cstring>
#include "solveur.tab.h"
// Flex/lex analyseur pour les équations du projet.
// Tokens en français : NOMBRE, IDENT, FINLIGNE.
extern "C" int yywrap(void);
%}
%%
[0-9]+               { yylval.num = std::strtoll(yytext, nullptr, 10); return NOMBRE; }
[a-zA-Z][a-zA-Z0-9]* { yylval.id = strdup(yytext); return IDENT; }
"+"                 { return '+'; }
"-"                 { return '-'; }
"*"                 { return '*'; }
"/"                 { return '/'; }
"^"                 { return '^'; }
"="                 { return '='; }
"("                 { return '('; }
")"                 { return ')'; }
\r                  { /* ignorer CR */ }
\n                  { return FINLIGNE; }
[ \t]+              { /* ignorer espaces et tabs */ }
.                   { /* ignorer le reste */ }
%%
int yywrap(void) { return 1; }
