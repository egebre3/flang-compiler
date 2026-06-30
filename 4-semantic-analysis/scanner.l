/* FLang Compiler
   Stage 4: Semantic Analysis
   Author: Eyob Gebreselassie */

/* This file contains the flex input file.  It is the Project 1/2 scanner with
   a type attribute attached to each literal so the parser can type-check the
   program. */

%{
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

using namespace std;

#include "types.h"
#include "listing.h"
#include "tokens.h"

%}

%option noyywrap

ws		[ \t\r]+
comment		"//".*\n
comment2	"--".*\n
line		[\n]

digit		[0-9]
letter		[A-Za-z]

id		{letter}({letter}|{digit})*(_{1,2}({letter}|{digit})+)*

dec		{digit}+
hex		#[0-9A-Fa-f]+
real		{digit}*\.{digit}+([eE][+-]?{digit}+)?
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

	/* Relational operators all share RELOP */
"="		{ ECHO; return(RELOP); }
"<>"		{ ECHO; return(RELOP); }
">"		{ ECHO; return(RELOP); }
">="		{ ECHO; return(RELOP); }
"<"		{ ECHO; return(RELOP); }
"<="		{ ECHO; return(RELOP); }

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

	/* Identifiers and literals -- each literal carries its type */
{id}		{ ECHO; yylval.iden = (CharPtr) malloc(yyleng + 1);
			strcpy(yylval.iden, yytext); return(IDENTIFIER); }
{real}		{ ECHO; yylval.type = REAL_TYPE; return(REAL_LITERAL); }
{hex}		{ ECHO; yylval.type = INT_TYPE; return(INT_LITERAL); }
{dec}		{ ECHO; yylval.type = INT_TYPE; return(INT_LITERAL); }
{char}		{ ECHO; yylval.type = CHAR_TYPE; return(CHAR_LITERAL); }
{punc}		{ ECHO; return(yytext[0]); }
.		{ ECHO; appendError(LEXICAL, yytext); }
%%
