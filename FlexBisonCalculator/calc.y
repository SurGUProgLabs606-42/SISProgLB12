
%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

int yylex(void);
void yyerror(const char *s);

#define MAX_VARIABLES 100
#define MAX_NAME_LENGTH 32

typedef struct {
    char name[MAX_NAME_LENGTH];
    int value;
    int initialized;
} Variable;

Variable variables[MAX_VARIABLES];
int variable_count = 0;
int semantic_error = 0;

/* Поиск переменной или создание новой */
int get_symbol(const char *name) {
    for (int i = 0; i < variable_count; i++) {
        if (strcmp(variables[i].name, name) == 0) {
            return i;
        }
    }

    if (variable_count >= MAX_VARIABLES) {
        fprintf(stderr, "Ошибка: превышено количество переменных.\n");
        return 0;
    }

    int index = variable_count++;

    strncpy(variables[index].name, name, MAX_NAME_LENGTH - 1);
    variables[index].name[MAX_NAME_LENGTH - 1] = '\0';
    variables[index].value = 0;
    variables[index].initialized = 0;

    return index;
}
%}

%define parse.error detailed

%token NUMBER
%token ID
%token MOD

%left '+' '-'
%left '*' '/' MOD
%precedence UMINUS

%%

input:
    %empty
    | input line
;

line:
    '\n'
    | ID '=' expr '\n' {
        if (!semantic_error) {
            variables[$1].value = $3;
            variables[$1].initialized = 1;

            printf("Переменная %s = %d\n",
                   variables[$1].name, $3);
        }

        semantic_error = 0;
    }
    | expr '\n' {
        if (!semantic_error) {
            printf("Результат: %d\n", $1);
        }

        semantic_error = 0;
    }
    | error '\n' {
        yyerrok;
        semantic_error = 0;
    }
;

expr:
    NUMBER {
        $$ = $1;
    }
    | ID {
        if (variables[$1].initialized) {
            $$ = variables[$1].value;
        } else {
            fprintf(stderr, "Ошибка: переменная %s не объявлена.\n",
                    variables[$1].name);

            semantic_error = 1;
            $$ = 0;
        }
    }
    | expr '+' expr {
        $$ = $1 + $3;
    }
    | expr '-' expr {
        $$ = $1 - $3;
    }
    | expr '*' expr {
        $$ = $1 * $3;
    }
    | expr '/' expr {
        if ($3 == 0) {
            fprintf(stderr, "Ошибка: деление на ноль.\n");
            semantic_error = 1;
            $$ = 0;
        } else {
            $$ = $1 / $3;
        }
    }
    | expr MOD expr {
        if ($3 == 0) {
            fprintf(stderr, "Ошибка: остаток от деления на ноль.\n");
            semantic_error = 1;
            $$ = 0;
        } else {
            $$ = $1 % $3;
        }
    }
    | '-' expr %prec UMINUS {
        $$ = -$2;
    }
    | '(' expr ')' {
        $$ = $2;
    }
;

%%

void yyerror(const char *s) {
    fprintf(stderr,
            "Ошибка синтаксиса: выражение неполное или содержит "
            "неверную последовательность операторов (%s).\n", s);
}

int main(void) {
    printf("Калькулятор Flex + Bison\n");
    printf("Введите выражение (Ctrl+D для выхода):\n");

    return yyparse();
}
