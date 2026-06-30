// FLang Compiler
// Stage 3: Interpreter
// Author: Eyob Gebreselassie

// This file contains type definitions and the function prototypes for the
// evaluation functions used by the interpreter.

#include <vector>

using namespace std;

typedef char* CharPtr;

// All binary operators that the evaluation functions need to distinguish.
// Exponentiation, negation and the logical operators are handled directly in
// the parser actions, so they do not appear here.
enum Operators
{
	ADD, SUBTRACT, MULTIPLY, DIVIDE, REMAINDER,
	LESS, LESS_EQUAL, GREATER, GREATER_EQUAL, EQUAL, NOT_EQUAL
};

double evaluateArithmetic(double left, Operators operator_, double right);
double evaluateRelational(double left, Operators operator_, double right);
double evaluateFold(double direction, Operators operator_, vector<double>* list);

int hexToInteger(const char* text);
double evaluateCharLiteral(const char* text);
