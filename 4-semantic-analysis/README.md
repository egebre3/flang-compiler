# Stage 4 — Semantic Analysis

This stage adds a **static type system**. Instead of computing values, the semantic actions compute and check *types*, reporting semantic errors before the program would ever run — exactly what a real compiler's front-end does after parsing.

## What it does

- Carries a `Types` value (`INT_TYPE`, `REAL_TYPE`, `CHAR_TYPE`, plus `NONE` and `MISMATCH`) up through every expression.
- Uses two symbol tables (for scalars and for lists) to record declared identifiers and catch duplicate and undeclared identifiers.
- Enforces the language's type rules and reports a precise message for each violation:

| Rule | Error reported |
|---|---|
| Assignment / return must be compatible | `Type Mismatch` or `Illegal Narrowing` (real → integer) |
| `integer` widens into `real` | *(allowed, no error)* |
| Arithmetic needs numeric operands | `Arithmetic Operator Requires Numeric Types` |
| Remainder `%` needs two integers | `Remainder Operator Requires Integer Operands` |
| Relational compares like-with-like | `Character Literals Cannot be Compared to Numeric Expressions` |
| Lists must be homogeneous | `List Element Types Do Not Match` |
| Switch expression must be integer | `Switch Expression Not Integer` |
| `if` / `when` / `case` branches must agree | `... Type Mismatch` |

## Example

```bash
make
./compile < examples/sample_valid.txt        # Compiled Successfully
./compile < examples/sample_type_error.txt    # reports a Type Mismatch
```
```
   4      value: integer is 'A';
Semantic Error, Type Mismatch on Variable Initialization
Lexical Errors 0
Syntax Errors 0
Semantic Errors 1
```

The `examples/` folder includes valid programs, programs with assorted semantic errors, and narrowing-specific cases.

## Key files

- `types.cc` / `types.h` — the type-checking functions (the implementation work for this stage)
- `parser.y` — the grammar, now carrying type-checking actions
- `symbols.h` — generic symbol-table template (course-provided)
- `listing.cc` / `listing.h` — course-provided listing/error-reporting infrastructure
