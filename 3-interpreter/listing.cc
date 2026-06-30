// FLang Compiler
// Stage 3: Interpreter
// Author: Eyob Gebreselassie

// This file contains the bodies of the functions that produce the
// compilation listing

#include <cstdio>
#include <string>
#include <queue>

using namespace std;

#include "listing.h"

static int lineNumber;

static queue<string> errorQueue;

static int lexicalErrors = 0;
static int syntaxErrors = 0;
static int semanticErrors = 0;

static void displayErrors();

void firstLine()
{
	lineNumber = 1;
	printf("\n%4d  ", lineNumber);
}

void nextLine()
{
	displayErrors();
	lineNumber++;
	printf("%4d  ", lineNumber);
}

int lastLine()
{
	printf("\r");
	displayErrors();
	printf("     \n");

	int totalErrors = lexicalErrors + syntaxErrors + semanticErrors;

	if (totalErrors == 0)
		printf("Compiled Successfully\n");
	else
	{
		printf("Lexical Errors %d\n", lexicalErrors);
		printf("Syntax Errors %d\n", syntaxErrors);
		printf("Semantic Errors %d\n", semanticErrors);
	}

	return totalErrors;
}

void appendError(ErrorCategories errorCategory, string message)
{
	string messages[] = { "Lexical Error, Invalid Character ", "",
		"Semantic Error, ", "Semantic Error, Duplicate ",
		"Semantic Error, Undeclared " };

	switch (errorCategory)
	{
	case LEXICAL:
		lexicalErrors++;
		break;
	case SYNTAX:
		syntaxErrors++;
		break;
	default:
		semanticErrors++;
		break;
	}

	errorQueue.push(messages[errorCategory] + message);
}

void displayErrors()
{
	while (!errorQueue.empty())
	{
		printf("%s\n", errorQueue.front().c_str());
		errorQueue.pop();
	}
}
