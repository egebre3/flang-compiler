# Stage 2 — Syntax Analysis

The parser checks that a token stream forms a valid FLang program according to the language grammar, and reports **syntax errors** with recovery so that parsing can continue past a mistake.

## What it does

- Defines the full grammar of FLang as a bison (LALR) specification: function headers, parameter lists, variable declarations, lists, and the complete expression grammar.
- Establishes **operator precedence and associativity** so that expressions such as `7 + 2 * (5 + 4)` parse correctly without ambiguity.
- Uses bison `error` productions for **error recovery** — when a statement or declaration is malformed, the parser synchronises at the next `;` and keeps going, so a single mistake does not abort the whole compile.

## Grammar highlights

- Conditions are layered by precedence: `|` (lowest) → `&` → `!` → relational → arithmetic.
- Expressions descend through additive → multiplicative → exponentiation → unary → primary, which encodes precedence directly in the grammar.
- Control constructs (`if/elsif/else`, `switch/case/others`, `when`, `fold`) are full grammar productions.

## Build & run

```bash
make
./compile < examples/mytest1_precedence.txt
```

The `examples/` folder includes programs that test precedence parsing, the language's feature set, and error-recovery behaviour.

## Key files

- `parser.y` — the bison grammar (the implementation work for this stage)
- `scanner.l` — the stage-1 scanner, now returning tokens to the parser
- `listing.cc` / `listing.h` — course-provided listing/error-reporting infrastructure
