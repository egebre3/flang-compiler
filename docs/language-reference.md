# FLang Language Reference

FLang is a small, statically-typed, expression-oriented functional language. This document summarizes its syntax and semantics as implemented by the compiler in this repository.

## Program structure

A program is a single function. The function has a header (name, optional parameters, and return type), an optional list of local variable declarations, and a body that is a sequence of statements. The value of the last statement is the value of the function.

```flang
function main returns integer;
    x: integer is 10;
    y: integer is 20;
begin
    x + y;
end;
```

## Types

| Type | Description | Example literals |
|---|---|---|
| `integer` | signed integer | `42`, `#1A2F` (hexadecimal) |
| `real` | floating-point | `3.14`, `0.5e-3`, `.25` |
| `character` | a single character | `'A'`, `'\n'`, `'\t'` |
| `list of T` | homogeneous list of type `T` | `(1, 2, 3)` |

### Literals

- **Decimal integers:** one or more digits, e.g. `0`, `42`.
- **Hexadecimal integers:** `#` followed by hex digits, e.g. `#FF`, `#1a2f`.
- **Real literals:** optional digits, a decimal point, one or more digits, and an optional exponent (`e`/`E` with optional sign), e.g. `3.14`, `.5`, `6.022e23`.
- **Character literals:** a single character or an escape (`'\b'`, `'\t'`, `'\n'`, `'\r'`, `'\f'`) in single quotes.

## Operators

Listed from lowest to highest precedence:

| Category | Operators | Notes |
|---|---|---|
| Logical or | `\|` | |
| Logical and | `&` | |
| Logical not | `!` | unary |
| Relational | `=` `<>` `<` `<=` `>` `>=` | all share one token class |
| Additive | `+` `-` | |
| Multiplicative | `*` `/` `%` | `%` is remainder (integers only) |
| Exponentiation | `^` | right-associative |
| Unary minus | `~` | |

## Control constructs

### if / elsif / else

```flang
if x > 0 then
    1;
elsif x = 0 then
    0;
else
    ~1;
endif;
```

All branches must have the same type; the construct evaluates to the selected branch.

### switch / case / others

```flang
switch x is
    case 1 => 10;
    case 2 => 20;
    others => 0;
endswitch;
```

The switch expression must be an `integer`. All cases and the `others` clause must agree in type.

### when

```flang
when x > 0, 1 : ~1;     -- if condition then first else second
```

Both arms must have the same type.

### fold

`fold` reduces a list with an additive or multiplicative operator, from the `left` or the `right`:

```flang
fold left + (1, 2, 3, 4) endfold;     -- evaluates to 10
```

The folded list must be numeric.

## Type rules (semantic analysis)

The static type checker enforces:

- **Assignment / return compatibility.** Equal types are fine. An `integer` may widen into a `real`. A `real` forced into an `integer` is an **illegal narrowing** error; any other mix (e.g. a `character` with a number) is a **type mismatch**.
- **Arithmetic** requires numeric operands; mixing `integer` and `real` yields `real`.
- **Remainder (`%`)** requires two `integer` operands.
- **Relational** comparisons allow character-to-character or numeric-to-numeric only, and yield an integer (boolean) result.
- **Lists** must be homogeneous, and a list variable's declared element type must match its initializer.
- **List subscripts** must be `integer`.

## Comments

Two line-comment styles, both running to end of line and producing no token:

```flang
// C-style line comment
-- Ada-style line comment
```

## Error reporting

The compiler reports lexical, syntax, and semantic errors on the line where they occur, and can report several errors on the same line. A run with no errors prints `Compiled Successfully`; otherwise it prints a count of each error category.
