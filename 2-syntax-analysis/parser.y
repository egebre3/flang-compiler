/* FLang Compiler
   Stage 2: Syntax Analysis
   Author: Eyob Gebreselassie

   Stage 2: Syntax Analysis Parser */

%{

#include <string>

using namespace std;

#include "listing.h"

int yylex();
void yyerror(const char* message);

%}

%define parse.error verbose

/* Literals and identifiers */
%token IDENTIFIER INT_LITERAL REAL_LITERAL CHAR_LITERAL

/* Operators.  RELOP covers all relational operators; the arithmetic and
   logical operators are individual tokens so the grammar can encode their
   precedence and associativity. */
%token ADDOP MULOP REMOP EXPOP NEGOP RELOP ANDOP OROP NOTOP ARROW

/* Reserved words.  CASE is declared before OTHERS so that, in bison's
   "expecting" diagnostics, the pair is reported as "CASE or OTHERS". */
%token BEGIN_ CASE CHARACTER ELSE ELSIF END ENDFOLD ENDIF ENDSWITCH FOLD
%token FUNCTION IF INTEGER IS LEFT LIST OF OTHERS REAL RETURNS RIGHT
%token SWITCH THEN WHEN

%%

function:
	function_header variables body ;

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
	IDENTIFIER ':' type ;

type:
	INTEGER |
	REAL |
	CHARACTER ;

variables:
	variables variable |
	%empty ;

variable:
	IDENTIFIER ':' type IS statement ';' |
	IDENTIFIER ':' LIST OF type IS list ';' |
	error ';' ;

list:
	'(' expressions ')' ;

expressions:
	expressions ',' expression |
	expression ;

body:
	BEGIN_ statement_ END ';' ;

statement_:
	statement ';' |
	error ';' ;

statement:
	expression |
	WHEN condition ',' expression ':' expression |
	IF condition THEN statement_ elsifs ELSE statement_ ENDIF |
	SWITCH expression IS cases OTHERS ARROW statement ';' ENDSWITCH |
	FOLD direction operator list_choice ENDFOLD ;

elsifs:
	elsifs ELSIF condition THEN statement_ |
	%empty ;

cases:
	cases case |
	%empty ;

case:
	CASE INT_LITERAL ARROW statement ';' |
	error ';' ;

direction:
	LEFT |
	RIGHT ;

operator:
	ADDOP |
	MULOP ;

list_choice:
	list |
	IDENTIFIER ;

/* ---- Conditions: precedence | (lowest) < & < ! (highest) ---- */
condition:
	condition OROP and_condition |
	and_condition ;

and_condition:
	and_condition ANDOP not_condition |
	not_condition ;

not_condition:
	NOTOP not_condition |
	relation ;

relation:
	'(' condition ')' |
	expression RELOP expression ;

/* ---- Expressions: precedence + - (lowest) < * / % < ^ < ~ (highest).
   All binary operators are left associative except ^ which is right
   associative; ~ is unary.  Precedence and associativity are expressed
   purely through the grammar (no %left / %prec directives). ---- */
expression:
	expression ADDOP term |
	term ;

term:
	term MULOP exponent |
	term REMOP exponent |
	exponent ;

exponent:
	unary EXPOP exponent |
	unary ;

unary:
	NEGOP unary |
	primary ;

primary:
	'(' expression ')' |
	INT_LITERAL |
	REAL_LITERAL |
	CHAR_LITERAL |
	IDENTIFIER '(' expression ')' |
	IDENTIFIER ;

%%

void yyerror(const char* message)
{
	// Bison's verbose message is "syntax error, unexpected X, expecting Y".
	// Re-capitalize it to match the required "Syntax Error, Unexpected X"
	// form before handing it to the listing generator.
	string msg(message);
	size_t pos = msg.find("syntax error");
	if (pos != string::npos)
		msg.replace(pos, 12, "Syntax Error");
	pos = msg.find("unexpected");
	if (pos != string::npos)
		msg.replace(pos, 10, "Unexpected");
	appendError(SYNTAX, msg);
}

int main(int argc, char *argv[])
{
	firstLine();
	yyparse();
	lastLine();
	return 0;
}
