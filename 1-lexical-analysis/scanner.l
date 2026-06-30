/* FLang Compiler
   Stage 1: Lexical Analysis
   Author: Eyob Gebreselassie */

/* This file contains the flex input file */

%{
#include <cstdio>
#include <string>

using namespace std;

#include "listing.h"
#include "tokens.h"

%}

%option noyywrap

/* ------------------------------------------------------------------ */
/* Named pattern definitions                                          */
/* ------------------------------------------------------------------ */
ws		[ \t\r]+
comment		"//".*\n
comment2	"--".*\n
line		[\n]

digit		[0-9]
letter		[A-Za-z]

/* Identifier: begins with a letter, may contain letters/digits and
   single or double (but not triple) underscores, with no leading or
   trailing underscore. */
id		{letter}({letter}|{digit})*(_{1,2}({letter}|{digit})+)*

/* Integer literals: ordinary decimal and hexadecimal (#hexdigits). */
dec		{digit}+
hex		#[0-9A-Fa-f]+

/* Real literal: optional digits, a decimal point, one or more digits,
   and an optional exponent. */
real		{digit}*\.{digit}+([eE][+-]?{digit}+)?

/* Character literal: a single character or one of the allowed escape
   sequences (\b \t \n \r \f) enclosed in single quotes. */
char		'(\\[btnrf]|.)'

punc		[\(\),:;]
%%

{ws}		{ ECHO; }
{comment}	{ ECHO; nextLine(); }
{comment2}	{ ECHO; nextLine(); }
{line}		{ ECHO; nextLine(); }

	/* Arithmetic operators */
"+"		{ ECHO; return(ADDOP); }
"-"		{ ECHO; return(ADDOP); }
"*"		{ ECHO; return(MULOP); }
"/"		{ ECHO; return(MULOP); }
"%"		{ ECHO; return(REMOP); }
"^"		{ ECHO; return(EXPOP); }
"~"		{ ECHO; return(NEGOP); }

	/* Logical operators */
"&"		{ ECHO; return(ANDOP); }
"|"		{ ECHO; return(OROP); }
"!"		{ ECHO; return(NOTOP); }

	/* Relational operators (all share the single token RELOP) */
"="		{ ECHO; return(RELOP); }
"<>"		{ ECHO; return(RELOP); }
">"		{ ECHO; return(RELOP); }
">="		{ ECHO; return(RELOP); }
"<"		{ ECHO; return(RELOP); }
"<="		{ ECHO; return(RELOP); }

	/* Other punctuation that forms a token */
"=>"		{ ECHO; return(ARROW); }

	/* Reserved words */
begin		{ ECHO; return(BEGIN_); }
case		{ ECHO; return(CASE); }
character	{ ECHO; return(CHARACTER); }
else		{ ECHO; return(ELSE); }
elsif		{ ECHO; return(ELSIF); }
end		{ ECHO; return(END); }
endif		{ ECHO; return(ENDIF); }
endfold		{ ECHO; return(ENDFOLD); }
endswitch	{ ECHO; return(ENDSWITCH); }
fold		{ ECHO; return(FOLD); }
function	{ ECHO; return(FUNCTION); }
if		{ ECHO; return(IF); }
integer		{ ECHO; return(INTEGER); }
is		{ ECHO; return(IS); }
left		{ ECHO; return(LEFT); }
list		{ ECHO; return(LIST); }
of		{ ECHO; return(OF); }
others		{ ECHO; return(OTHERS); }
real		{ ECHO; return(REAL); }
returns		{ ECHO; return(RETURNS); }
right		{ ECHO; return(RIGHT); }
switch		{ ECHO; return(SWITCH); }
then		{ ECHO; return(THEN); }
when		{ ECHO; return(WHEN); }

	/* Identifiers and literals */
{id}		{ ECHO; return(IDENTIFIER); }
{real}		{ ECHO; return(REAL_LITERAL); }
{hex}		{ ECHO; return(INT_LITERAL); }
{dec}		{ ECHO; return(INT_LITERAL); }
{char}		{ ECHO; return(CHAR_LITERAL); }
{punc}		{ ECHO; return(yytext[0]); }
.		{ ECHO; appendError(LEXICAL, yytext); }
%%

int main()
{
	firstLine();

	FILE *file = fopen("lexemes.txt", "w");
	int token = yylex();
	while (token)
	{
		fprintf(file, "%d %s\n", token, yytext);
		token = yylex();
	}
	lastLine();
	fclose(file);
	return 0;
}
