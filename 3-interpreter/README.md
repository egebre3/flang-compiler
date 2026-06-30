# Stage 3 — Interpreter

This stage turns the parser into a **tree-walking interpreter**: as the grammar reduces, semantic actions compute values, so a successful compile actually *runs* the program and prints its result.

## What it does

- Attaches a value to every expression non-terminal and evaluates as it parses (a syntax-directed interpreter).
- Implements arithmetic, relational, and logical evaluation, plus the functional control constructs:
  - `if / elsif / else` selects the branch whose condition is true;
  - `switch / case / others` matches an integer expression against case labels;
  - `when` chooses between two values;
  - `fold left|right` reduces a list with `+`, `-`, `*`, or `/`.
- Evaluates the literal forms, including converting hexadecimal integers and character literals to numeric values.

## Example

```bash
make
./compile < examples/sample_arithmetic.txt
```
```
   5      7 + 2 * (5  + 4);
Compiled Successfully
Result = 25
```

The `examples/` folder also exercises the operator set, hexadecimal/character literals with folding, and parameterised functions.

## Key files

- `values.cc` / `values.h` — the evaluation functions (arithmetic, relational, fold)
- `parser.y` — the grammar, now carrying evaluation actions
- `symbols.h` — generic symbol-table template (course-provided)
- `listing.cc` / `listing.h` — course-provided listing/error-reporting infrastructure
