// FLang Compiler
// Stage 1: Lexical Analysis
// Author: Eyob Gebreselassie

// This file contains the enumerated type definition for tokens

// The tokens are ordered so that their numeric values match the reference
// lexemes.txt provided with the project (RELOP = 256, ADDOP = 257, ...).
// The order of an enum is otherwise unimportant; this ordering simply makes
// the generated lexemes.txt directly comparable to the reference output.

enum Tokens
{
	// Operators
	RELOP = 256,	// =  <>  >  >=  <  <=
	ADDOP,			// +  -
	MULOP,			// *  /
	REMOP,			// %
	EXPOP,			// ^
	NEGOP,			// ~
	ANDOP,			// &
	OROP,			// |
	NOTOP,			// !
	ARROW,			// =>

	// Reserved words
	BEGIN_,
	CASE,
	CHARACTER,
	ELSE,
	ELSIF,
	END,
	ENDIF,
	ENDFOLD,
	ENDSWITCH,
	FOLD,
	FUNCTION,
	IF,
	INTEGER,
	IS,
	LEFT,
	LIST,
	OF,
	OTHERS,
	REAL,
	RETURNS,
	RIGHT,
	SWITCH,
	THEN,
	WHEN,

	// Literals and identifiers
	IDENTIFIER,
	INT_LITERAL,
	CHAR_LITERAL,
	REAL_LITERAL
};
