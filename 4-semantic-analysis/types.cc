// FLang Compiler
// Stage 4: Semantic Analysis
// Author: Eyob Gebreselassie

// This file contains the bodies of the type checking functions

#include <string>
#include <vector>

using namespace std;

#include "types.h"
#include "listing.h"

// A variable initialization or function return.  Equal types are fine, and an
// integer widening into a real is fine; a real forced into an integer is a
// narrowing error, and anything else (e.g. mixing a character with a number)
// is a plain type mismatch.
void checkAssignment(Types lValue, Types rValue, string message)
{
	if (lValue == MISMATCH || rValue == MISMATCH)
		return;
	if (lValue == rValue)
		return;
	if (lValue == REAL_TYPE && rValue == INT_TYPE)
		return;								// widening is permitted
	if (lValue == INT_TYPE && rValue == REAL_TYPE)
		appendError(GENERAL_SEMANTIC, "Illegal Narrowing " + message);
	else
		appendError(GENERAL_SEMANTIC, "Type Mismatch on " + message);
}

// Both arms of a when statement must have the same type.
Types checkWhen(Types true_, Types false_)
{
	if (true_ == MISMATCH || false_ == MISMATCH)
		return MISMATCH;
	if (true_ != false_)
		appendError(GENERAL_SEMANTIC, "When Types Mismatch");
	return true_;
}

// The switch expression must be an integer, and the cases must agree with the
// others clause.
Types checkSwitch(Types expression, Types cases, Types other)
{
	if (expression != INT_TYPE && expression != MISMATCH)
		appendError(GENERAL_SEMANTIC, "Switch Expression Not Integer");
	return checkCases(cases, other);
}

// Combines two case (or others) types.  NONE is the neutral element.
Types checkCases(Types left, Types right)
{
	if (left == MISMATCH || right == MISMATCH)
		return MISMATCH;
	if (left == NONE || left == right)
		return right;
	appendError(GENERAL_SEMANTIC, "Case Types Mismatch");
	return MISMATCH;
}

// Arithmetic operators require numeric operands.  Mixing an integer with a real
// coerces the result to real; two integers stay integer.
Types checkArithmetic(Types left, Types right)
{
	if (left == MISMATCH || right == MISMATCH)
		return MISMATCH;
	if ((left == INT_TYPE || left == REAL_TYPE) &&
		(right == INT_TYPE || right == REAL_TYPE))
	{
		if (left == REAL_TYPE || right == REAL_TYPE)
			return REAL_TYPE;			// integer coerced to real
		return INT_TYPE;
	}
	appendError(GENERAL_SEMANTIC, "Arithmetic Operator Requires Numeric Types");
	return MISMATCH;
}

// The remainder operator requires two integer operands.
Types checkRemainder(Types left, Types right)
{
	if (left == MISMATCH || right == MISMATCH)
		return MISMATCH;
	if (left == INT_TYPE && right == INT_TYPE)
		return INT_TYPE;
	appendError(GENERAL_SEMANTIC, "Remainder Operator Requires Integer Operands");
	return MISMATCH;
}

// Characters may be compared only to characters and numbers only to numbers.
// The result of a comparison is an integer (boolean) value.
Types checkRelational(Types left, Types right)
{
	if (left == MISMATCH || right == MISMATCH)
		return MISMATCH;
	if ((left == CHAR_TYPE) != (right == CHAR_TYPE))
	{
		appendError(GENERAL_SEMANTIC,
			"Character Literals Cannot be Compared to Numeric Expressions");
		return MISMATCH;
	}
	return INT_TYPE;
}

// Every element of a list must have the same type.
Types checkList(Types list, Types element)
{
	if (list == MISMATCH || element == MISMATCH)
		return MISMATCH;
	if (list == element)
		return list;
	appendError(GENERAL_SEMANTIC, "List Element Types Do Not Match");
	return MISMATCH;
}

// The declared type of a list variable must match the type of its elements.
void checkListType(Types declared, Types elements)
{
	if (declared == MISMATCH || elements == MISMATCH)
		return;
	if (declared != elements)
		appendError(GENERAL_SEMANTIC, "List Type Does Not Match Element Types");
}

// A list subscript must be an integer expression.  The value of the reference
// is the element type of the list.
Types checkSubscript(Types listType, Types subscript)
{
	if (subscript != INT_TYPE && subscript != MISMATCH)
		appendError(GENERAL_SEMANTIC, "List Subscript Must Be Integer");
	return listType;
}

// Combines two of the branch types of an if statement.  Like checkCases, NONE
// is the neutral element; mismatched branches are an error.
Types checkIf(Types left, Types right)
{
	if (left == MISMATCH || right == MISMATCH)
		return MISMATCH;
	if (left == NONE)
		return right;
	if (right == NONE)
		return left;
	if (left == right)
		return left;
	appendError(GENERAL_SEMANTIC, "If-Elsif-Else Type Mismatch");
	return MISMATCH;
}

// The list folded over must be numeric.
Types checkFold(Types listType)
{
	if (listType == MISMATCH)
		return MISMATCH;
	if (listType == INT_TYPE || listType == REAL_TYPE)
		return listType;
	appendError(GENERAL_SEMANTIC, "Fold Requires A Numeric List");
	return MISMATCH;
}
