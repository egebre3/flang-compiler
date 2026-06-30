// FLang Compiler
// Stage 3: Interpreter
// Author: Eyob Gebreselassie

// This file contains the bodies of the evaluation functions

#include <string>
#include <cmath>
#include <cstdlib>
#include <vector>

using namespace std;

#include "values.h"
#include "listing.h"

double evaluateArithmetic(double left, Operators operator_, double right)
{
	double result = 0;
	switch (operator_)
	{
	case ADD:
		result = left + right;
		break;
	case SUBTRACT:
		result = left - right;
		break;
	case MULTIPLY:
		result = left * right;
		break;
	case DIVIDE:
		result = left / right;
		break;
	case REMAINDER:
		result = fmod(left, right);
		break;
	}
	return result;
}

double evaluateRelational(double left, Operators operator_, double right)
{
	double result = 0;
	switch (operator_)
	{
	case LESS:
		result = left < right;
		break;
	case LESS_EQUAL:
		result = left <= right;
		break;
	case GREATER:
		result = left > right;
		break;
	case GREATER_EQUAL:
		result = left >= right;
		break;
	case EQUAL:
		result = left == right;
		break;
	case NOT_EQUAL:
		result = left != right;
		break;
	}
	return result;
}

// Repeatedly applies operator_ across the list, producing a single value.
// direction 0 is a left fold ( ((a op b) op c) ); direction 1 is a right fold
// ( (a op (b op c)) ).
double evaluateFold(double direction, Operators operator_, vector<double>* list)
{
	int n = list->size();
	if (n == 0)
		return 0;

	double result;
	if (direction == 0)			// left fold
	{
		result = (*list)[0];
		for (int i = 1; i < n; i++)
			result = evaluateArithmetic(result, operator_, (*list)[i]);
	}
	else						// right fold
	{
		result = (*list)[n - 1];
		for (int i = n - 2; i >= 0; i--)
			result = evaluateArithmetic((*list)[i], operator_, result);
	}
	return result;
}

// Converts a hexadecimal integer literal such as "#aF2" to its int value.
int hexToInteger(const char* text)
{
	return (int) strtol(text + 1, NULL, 16);		// skip the leading '#'
}

// Converts a character literal such as 'A' or '\n' to its numeric value.
double evaluateCharLiteral(const char* text)
{
	if (text[1] == '\\')
	{
		switch (text[2])
		{
		case 'b': return 8;
		case 't': return 9;
		case 'n': return 10;
		case 'f': return 12;
		case 'r': return 13;
		default:  return text[2];
		}
	}
	return text[1];
}
