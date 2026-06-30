/* FLang Compiler
   Stage 3: Interpreter
   Author: Eyob Gebreselassie

   Stage 3: Interpreter Parser with semantic actions for the interpreter */

%{

#include <iostream>
#include <cmath>
#include <cstdlib>
#include <string>
#include <vector>
#include <map>

using namespace std;

#include "values.h"
#include "listing.h"
#include "symbols.h"

int yylex();
void yyerror(const char* message);
double extract_element(CharPtr list_name, double subscript);

Symbols<double> scalars;
Symbols<vector<double>*> lists;
double result;

// Values of the function's parameters, taken from the command line, plus the
// index of the next one to bind as the parameter declarations are parsed.
double* args;
int nextParameter = 0;

%}

%define parse.error verbose

%union {
	CharPtr iden;
	Operators oper;
	double value;
	vector<double>* list;
}

%token <iden> IDENTIFIER

%token <value> INT_LITERAL REAL_LITERAL CHAR_LITERAL

%token <oper> ADDOP MULOP REMOP RELOP

%token EXPOP NEGOP ANDOP OROP NOTOP ARROW

%token BEGIN_ CASE CHARACTER ELSE ELSIF END ENDFOLD ENDIF ENDSWITCH FOLD
%token FUNCTION IF INTEGER IS LEFT LIST OF OTHERS REAL RETURNS RIGHT
%token SWITCH THEN WHEN

%type <value> body statement_ statement cases case elsifs direction
%type <value> condition and_condition not_condition relation
%type <value> expression term exponent unary primary
%type <oper> operator
%type <list> list expressions list_choice

%%

function:
	function_header variables body ';' {result = $3;} ;

function_header:
	FUNCTION IDENTIFIER optional_parameters RETURNS type ';' |
	error ';' ;

optional_parameters:
	parameters |
	%empty ;

parameters:
	parameters ',' parameter |
	parameter ;

parameter:
	IDENTIFIER ':' type {scalars.insert($1, args[nextParameter++]);} ;

type:
	INTEGER |
	REAL |
	CHARACTER ;

variables:
	variables variable |
	%empty ;

variable:
	IDENTIFIER ':' type IS statement ';' {scalars.insert($1, $5);} |
	IDENTIFIER ':' LIST OF type IS list ';' {lists.insert($1, $7);} |
	error ';' ;

list:
	'(' expressions ')' {$$ = $2;} ;

expressions:
	expressions ',' expression {$1->push_back($3); $$ = $1;} |
	expression {$$ = new vector<double>(); $$->push_back($1);} ;

body:
	BEGIN_ statement_ END {$$ = $2;} ;

statement_:
	statement ';' |
	error ';' {$$ = 0;} ;

statement:
	expression |
	WHEN condition ',' expression ':' expression {$$ = $2 ? $4 : $6;} |
	IF condition THEN statement_ elsifs ELSE statement_ ENDIF
		{$$ = $2 ? $4 : (!isnan($5) ? $5 : $7);} |
	SWITCH expression IS cases OTHERS ARROW statement ';' ENDSWITCH
		{$$ = !isnan($4) ? $4 : $7;} |
	FOLD direction operator list_choice ENDFOLD
		{$$ = evaluateFold($2, $3, $4);} ;

elsifs:
	elsifs ELSIF condition THEN statement_
		{$$ = !isnan($1) ? $1 : ($3 ? $5 : NAN);} |
	%empty {$$ = NAN;} ;

cases:
	cases case {$$ = !isnan($1) ? $1 : $2;} |
	%empty {$$ = NAN;} ;

case:
	CASE INT_LITERAL ARROW statement ';' {$$ = $<value>-2 == $2 ? $4 : NAN;} |
	error ';' {$$ = NAN;} ;

direction:
	LEFT {$$ = 0;} |
	RIGHT {$$ = 1;} ;

operator:
	ADDOP |
	MULOP ;

list_choice:
	list {$$ = $1;} |
	IDENTIFIER
		{if (!lists.find($1, $$)) {appendError(UNDECLARED, $1); $$ = new vector<double>();}} ;

/* ---- Conditions: | (lowest) < & < ! (highest) ---- */
condition:
	condition OROP and_condition {$$ = $1 || $3;} |
	and_condition ;

and_condition:
	and_condition ANDOP not_condition {$$ = $1 && $3;} |
	not_condition ;

not_condition:
	NOTOP not_condition {$$ = !$2;} |
	relation ;

relation:
	'(' condition ')' {$$ = $2;} |
	expression RELOP expression {$$ = evaluateRelational($1, $2, $3);} ;

/* ---- Expressions: + - (lowest) < * / % < ^ < ~ (highest) ---- */
expression:
	expression ADDOP term {$$ = evaluateArithmetic($1, $2, $3);} |
	term ;

term:
	term MULOP exponent {$$ = evaluateArithmetic($1, $2, $3);} |
	term REMOP exponent {$$ = evaluateArithmetic($1, $2, $3);} |
	exponent ;

exponent:
	unary EXPOP exponent {$$ = pow($1, $3);} |
	unary ;

unary:
	NEGOP unary {$$ = -$2;} |
	primary ;

primary:
	'(' expression ')' {$$ = $2;} |
	INT_LITERAL |
	REAL_LITERAL |
	CHAR_LITERAL |
	IDENTIFIER '(' expression ')' {$$ = extract_element($1, $3);} |
	IDENTIFIER {if (!scalars.find($1, $$)) appendError(UNDECLARED, $1);} ;

%%

void yyerror(const char* message)
{
	// Re-capitalize bison's lower-case message to the required form.
	string msg(message);
	size_t pos = msg.find("syntax error");
	if (pos != string::npos)
		msg.replace(pos, 12, "Syntax Error");
	pos = msg.find("unexpected");
	if (pos != string::npos)
		msg.replace(pos, 10, "Unexpected");
	appendError(SYNTAX, msg);
}

double extract_element(CharPtr list_name, double subscript)
{
	vector<double>* list;
	if (lists.find(list_name, list))
		return (*list)[subscript];
	appendError(UNDECLARED, list_name);
	return NAN;
}

int main(int argc, char *argv[])
{
	// The command-line arguments after the program name are the function's
	// parameters.  Convert each to a double so the parameter semantic action
	// can bind them in declaration order.
	args = new double[argc > 0 ? argc : 1];
	for (int i = 1; i < argc; i++)
		args[i - 1] = atof(argv[i]);

	firstLine();
	yyparse();
	if (lastLine() == 0)
		cout << "Result = " << result << endl;
	return 0;
}
