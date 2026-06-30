# Stage 1 — Lexical Analysis

The scanner turns raw FLang source text into a stream of **tokens**, and produces a numbered compilation listing with line-accurate lexical error messages.

## What it does

- Defines a regular expression for every token in the language: reserved words, identifiers, the three literal kinds, and every operator and punctuation symbol.
- Recognises two comment styles (`//` and `--`), each running to end of line and producing no token.
- Reports **lexical errors** (invalid characters) on the line where they occur, and correctly handles more than one error on the same line.

## Notable lexical rules

- **Identifiers** begin with a letter and may contain letters, digits, and underscores — but no leading or trailing underscore and no more than two consecutive underscores:
  ```
  {letter}({letter}|{digit})*(_{1,2}({letter}|{digit})+)*
  ```
- **Hexadecimal integers** start with `#` followed by hex digits: `#1A2F`.
- **Real literals** allow an optional integer part, a decimal point, a fractional part, and an optional signed exponent: `3.14`, `.5`, `6.022e23`.
- **Character literals** accept a single character or one of five escape sequences (`\b \t \n \r \f`).

## Build & run

```bash
make
./compile < examples/mytest1_literals.txt
```

The `examples/` folder contains small programs that exercise the literal rules, identifier rules, the operator set, and lexical error handling.

## Key files

- `scanner.l` — the flex specification (the implementation work for this stage)
- `tokens.h` — token code definitions
- `listing.cc` / `listing.h` — course-provided listing/error-reporting infrastructure
