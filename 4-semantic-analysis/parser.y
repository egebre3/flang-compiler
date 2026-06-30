/* FLang Compiler
   Stage 4: Semantic Analysis
   Author: Eyob Gebreselassie

   Stage 4: Semantic Analysis Parser with semantic actions for static semantic errors */

%{
#include <string>
#include <vector>
#include <map>

using namespace std;

#include "types.h"
#include "listing.h"
#include "symbols.h"

int yylex();
Types find(Symbols<Types>& table, CharPtr identifier, string tableName);
void checkDuplicate(Symbols<Types>& table, CharPtr identifier, string tableName);
void yyerror(const char* message);

Symbols<Types> scalars;
Symbols<Types> lists;

%}

%define parse.error verbose

%union {
	CharPtr iden;
	Types type;
}

%token <iden> IDENTIFIER

%token <type> INT_LITERAL REAL_LITERAL CHAR_LITERAL

%token ADDOP MULOP REMOP EXPOP NEGOP RELOP ANDOP OROP NOTOP ARROW

%token BEGIN_ CASE CHARACTER ELSE ELSIF END ENDFOLD ENDIF ENDSWITCH FOLD
%token FUNCTION IF INTEGER IS LEFT LIST OF OTHERS REAL RETURNS RIGHT
%token SWITCH THEN WHEN

%type <type> function_header type body statement_ statement cases case elsifs
%type <type> condition and_condition not_condition relation
%type <type> expression term exponent unary primary
%type <type> list expressions list_choice

%%

function:
	function_header variables body
		{checkAssignment($1, $3, "Function Return");} ;

function_header:
	FUNCTION IDENTIFIER optional_parameters RETURNS type ';' {$$ = $5;} |
	error ';' {$$ = MISMATCH;} ;

optional_parameters:
	parameters |
	%empty ;

parameters:
	parameters ',' parameter |
	parameter ;

parameter:
	IDENTIFIER ':' type {scalars.insert($1, $3);} ;

type:
	INTEGER {$$ = INT_TYPE;} |
	REAL {$$ = REAL_TYPE;} |
	CHARACTER {$$ = CHAR_TYPE;} ;

variables:
	variables variable |
	%empty ;

variable:
	IDENTIFIER ':' type IS statement ';'
		{checkDuplicate(scalars, $1, "Scalar");
		 checkAssignment($3, $5, "Variable Initialization");
		 scalars.insert($1, $3);} |
	IDENTIFIER ':' LIST OF type IS list ';'
		{checkDuplicate(lists, $1, "List");
		 checkListType($5, $7);
		 lists.insert($1, $5);} |
	error ';' ;

list:
	'(' expressions ')' {$$ = $2;} ;

expressions:
	expressions ',' expression {$$ = checkList($1, $3);} |
	expression ;

body:
	BEGIN_ statement_ END ';' {$$ = $2;} ;

statement_:
	statement ';' |
	error ';' {$$ = MISMATCH;} ;

statement:
	expression |
	WHEN condition ',' expression ':' expression {$$ = checkWhen($4, $6);} |
	IF condition THEN statement_ elsifs ELSE statement_ ENDIF
		{$$ = checkIf(checkIf($4, $5), $7);} |
	SWITCH expression IS cases OTHERS ARROW statement ';' ENDSWITCH
		{$$ = checkSwitch($2, $4, $7);} |
	FOLD direction operator list_choice ENDFOLD {$$ = checkFold($4);} ;

elsifs:
	elsifs ELSIF condition THEN statement_ {$$ = checkIf($1, $5);} |
	%empty {$$ = NONE;} ;

cases:
	cases case {$$ = checkCases($1, $2);} |
	%empty {$$ = NONE;} ;

case:
	CASE INT_LITERAL ARROW statement ';' {$$ = $4;} |
	error ';' {$$ = MISMATCH;} ;

direction:
	LEFT |
	RIGHT ;

operator:
	ADDOP |
	MULOP ;

list_choice:
	list {$$ = $1;} |
	IDENTIFIER {$$ = find(lists, $1, "List");} ;

/* ---- Conditions ---- */
condition:
	condition OROP and_condition {$$ = $1;} |
	and_condition ;

and_condition:
	and_condition ANDOP not_condition {$$ = $1;} |
	not_condition ;

not_condition:
	NOTOP not_condition {$$ = $2;} |
	relation ;

relation:
	'(' condition ')' {$$ = $2;} |
	expression RELOP expression {$$ = checkRelational($1, $3);} ;

/* ---- Expressions ---- */
expression:
	expression ADDOP term {$$ = checkArithmetic($1, $3);} |
	term ;

term:
	term MULOP exponent {$$ = checkArithmetic($1, $3);} |
	term REMOP exponent {$$ = checkRemainder($1, $3);} |
	exponent ;

exponent:
	unary EXPOP exponent {$$ = checkArithmetic($1, $3);} |
	unary ;

unary:
	NEGOP unary {$$ = checkArithmetic($2, $2);} |
	primary ;

primary:
	'(' expression ')' {$$ = $2;} |
	INT_LITERAL |
	REAL_LITERAL |
	CHAR_LITERAL |
	IDENTIFIER '(' expression ')'
		{$$ = checkSubscript(find(lists, $1, "List"), $3);} |
	IDENTIFIER {$$ = find(scalars, $1, "Scalar");} ;

%%

// Looks an identifier up in a symbol table, reporting an undeclared error if it
// is not present.
Types find(Symbols<Types>& table, CharPtr identifier, string tableName)
{
	Types type;
	if (!table.find(identifier, type))
	{
		appendError(UNDECLARED, tableName + " " + identifier);
		return MISMATCH;
	}
	return type;
}

// Reports a duplicate-identifier error if the name is already declared in the
// given table.
void checkDuplicate(Symbols<Types>& table, CharPtr identifier, string tableName)
{
	Types type;
	if (table.find(identifier, type))
		appendError(DUPLICATE_IDENTIFIER, tableName + " " + identifier);
}

void yyerror(const char* message)
{
	appendError(SYNTAX, message);
}

int main(int argc, char *argv[])
{
	firstLine();
	yyparse();
	lastLine();
	return 0;
}
