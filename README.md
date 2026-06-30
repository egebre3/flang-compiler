# FLang Compiler

A compiler front-end for **FLang**, a small statically-typed functional language, built from the ground up in **C++ with flex and bison**. The project implements the four classic phases of a compiler front-end as four progressively richer programs:

1. **Lexical analysis** – a scanner that turns source text into tokens
2. **Syntax analysis** – a parser that checks the program against a grammar
3. **Interpretation** – a tree-walking evaluator that actually *runs* the program
4. **Semantic analysis** – a static type checker that reports type errors before execution

Each stage produces a clean compilation listing with line numbers and precise error messages, in the style of a production compiler.

> **Built with:** C++ · [flex](https://github.com/westes/flex) (lexical analyzer generator) · [GNU bison](https://www.gnu.org/software/bison/) (LALR parser generator) · GNU make

---

## The FLang language

FLang is an expression-oriented functional language. A program is a single function whose body is an expression to evaluate. It supports three scalar types (`integer`, `real`, `character`), homogeneous `list` values, and a handful of functional control constructs.

```flang
-- A function with a typed variable and an arithmetic expression
function main returns integer;
    a: integer is 7;
begin
    a + 2 * (5 + 4);
end;
```

Running this through the **interpreter** (stage 3) produces:

```
   3  function main returns integer;
   4      a: integer is 7;
   5  begin
   6      a + 2 * (5 + 4);
   7  end;
Compiled Successfully
Result = 25
```

Feed a program with a type error to the **semantic analyzer** (stage 4) and it is caught and reported on the offending line:

```flang
function main returns integer;
    value: integer is 'A';     -- assigning a character to an integer
begin
    1;
end;
```
```
   3  function main returns integer;
   4      value: integer is 'A';
Semantic Error, Type Mismatch on Variable Initialization
   ...
Lexical Errors 0
Syntax Errors 0
Semantic Errors 1
```

A fuller tour of the syntax, type system, operators, and control constructs is in **[docs/language-reference.md](docs/language-reference.md)**.

---

## Language features implemented

| Area | What FLang supports |
|---|---|
| **Types** | `integer`, `real`, `character`, and homogeneous `list of <type>` |
| **Literals** | decimal & hexadecimal (`#1A2F`) integers, real literals with exponents (`3.14e-2`), character literals with escapes (`'\n' '\t' '\b' '\r' '\f'`) |
| **Arithmetic** | `+ - * /` `%` (remainder) `^` (exponent) `~` (unary minus) |
| **Logic / relational** | `&` `|` `!` and the relational operators `= <> < <= > >=` |
| **Control constructs** | `if / elsif / else / endif`, `switch / case / others`, `when`, and `fold left|right` over a list |
| **Declarations** | function parameters, scalar variables, and list variables with initializers |
| **Comments** | both `// line comments` and `-- line comments` |
| **Errors** | line-accurate lexical, syntax, and semantic error reporting with multiple errors per line |

---

## Architecture: the four stages

The phases build on one another. Each directory is an independently buildable program.

| Stage | Directory | Adds | Key files |
|---|---|---|---|
| 1 | [`1-lexical-analysis/`](1-lexical-analysis/) | Tokenizer: regular expressions for every token; listing + lexical error reporting | `scanner.l`, `tokens.h` |
| 2 | [`2-syntax-analysis/`](2-syntax-analysis/) | Grammar: full LALR grammar with operator precedence and error recovery | `parser.y` |
| 3 | [`3-interpreter/`](3-interpreter/) | Evaluation: tree-walking interpreter that computes the program's result | `parser.y`, `values.cc` |
| 4 | [`4-semantic-analysis/`](4-semantic-analysis/) | Type checking: a static type system with widening/narrowing rules and symbol tables | `parser.y`, `types.cc` |

Each stage's own `README.md` explains what that phase does and how it works.

---

## Build & run

You need `flex`, `bison`, `g++`, and `make`. On Debian/Ubuntu:

```bash
sudo apt-get install flex bison g++ make
```

Then build any stage and run it on a source file (the compiler reads from standard input):

```bash
cd 4-semantic-analysis
make
./compile < examples/sample_valid.txt
```

### Reproducible build with Docker

If you would rather not install the toolchain, the same environment the project was tested in is one command away:

```bash
docker run --rm -v "$PWD:/work" -w /work ubuntu:22.04 bash -c \
  "apt-get update && apt-get install -y flex bison g++ make && \
   cd 4-semantic-analysis && make && ./compile < examples/sample_valid.txt"
```

All four stages compile cleanly with no warnings and have been verified to run on the example programs in each `examples/` folder.

---

## Repository layout

```
flang-compiler/
├── 1-lexical-analysis/     # Stage 1: the scanner (flex)
├── 2-syntax-analysis/      # Stage 2: the parser (bison)
├── 3-interpreter/          # Stage 3: tree-walking interpreter
├── 4-semantic-analysis/    # Stage 4: static type checker
│   └── examples/           # each stage ships sample FLang programs
├── docs/
│   └── language-reference.md
├── LICENSE
└── README.md
```

---

## What I implemented

This was my project for a university compiler-theory course. The course supplied a small amount of fixed scaffolding — the compilation-listing I/O routines (`listing.cc` / `listing.h`) and a generic symbol-table template (`symbols.h`). Everything that defines the FLang language and its compiler is my own work:

- the complete **lexical specification** (`scanner.l`) — every token, the identifier and numeric-literal rules, comments, and escape handling;
- the complete **grammar** (`parser.y`) — productions, operator precedence, and error-recovery rules;
- the **interpreter** (`values.cc` plus the evaluating parser actions) — arithmetic, relational, and fold evaluation; and
- the **type system** (`types.cc` plus the checking parser actions) — assignment/return compatibility, integer-to-real widening, narrowing detection, and per-construct type rules.

## Author

**Eyob Gebreselassie**
Licensed under the [MIT License](LICENSE).
