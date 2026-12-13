
%option noyywrap

%{
#include <stdlib.h>
#include "calc.tab.h"

int get_symbol(const char *name);
%}

%%

[0-9]+      { yylval = atoi(yytext); return NUMBER; }
[a-zA-Z_][a-zA-Z0-9_]* {
    yylval = get_symbol(yytext);
    return ID;
}

[-+*/()=]   { return yytext[0]; }
"%"         { return MOD; }

[ \t]       { /* Игнорируем пробелы и табуляции */ }
\n          { return '\n'; }

.           { return yytext[0]; }

%%
