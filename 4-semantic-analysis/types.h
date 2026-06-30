// FLang Compiler
// Stage 4: Semantic Analysis
// Author: Eyob Gebreselassie

// This file contains type definitions and the function prototypes for the
// type checking functions.

#include <string>

using namespace std;

typedef char* CharPtr;

// REAL_TYPE is added to the skeleton's enumeration.  MISMATCH is the sentinel
// for an already-reported error and NONE is the neutral element used when
// combining the branches of a switch or if statement.
enum Types {MISMATCH, INT_TYPE, REAL_TYPE, CHAR_TYPE, NONE};

void checkAssignment(Types lValue, Types rValue, string message);
Types checkWhen(Types true_, Types false_);
Types checkSwitch(Types expression, Types cases, Types other);
Types checkCases(Types left, Types right);
Types checkArithmetic(Types left, Types right);
Types checkRemainder(Types left, Types right);
Types checkRelational(Types left, Types right);
Types checkList(Types list, Types element);
void  checkListType(Types declared, Types elements);
Types checkSubscript(Types listType, Types subscript);
Types checkIf(Types left, Types right);
Types checkFold(Types listType);
