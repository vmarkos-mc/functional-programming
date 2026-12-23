# Lab Module Design: *The Syntax Sorcerer*
**Bridging Haskell & Pure Functional Python via Monadic Parser Combinators**

---

## 1. Module Overview & Pedagogical Goal
Students transition from **Haskell** (where they have covered Algebraic Data Types, recursion, currying, Monoids, Functors, Applicatives, and Monads) into **Python**. Rather than writing imperative Python with incidental `map()` calls, students build a Zork-style text adventure engine using strictly pure functional Python (`@dataclass(frozen=True)`, closures, higher-order functions, `functools`, pattern matching, and generators).

### The Self-Referential Hook
* **The Narrative:** The player wakes up in *The Lexicon*—a corrupted digital world where doors, chests, spells, and NPCs exist only as raw, malformed strings (e.g., `"[CHEST: lock=3, payload='3:key,map,gem']"`). To interact with the world, the player must craft and "cast" parsers that extract typed meaning and produce a new immutable world state.
* **The Meta-Mechanic:** The game's own command-line parser (which interprets player commands like `> cast unlock_rune on north_door`) is built using the exact same parser combinator library the students implement for the puzzles. Every lab literally upgrades the player's ability to communicate with the engine.

---

## 2. Haskell-to-Python Concept Mapping

| Haskell Concept | Pure Python Equivalent | Game Engine Role |
| :--- | :--- | :--- |
| **Algebraic Data Types (ADTs)** | `@dataclass(frozen=True)` + `Union` / `match` | Immutable `World`, `Room`, `Item`, `Success[T]`, `Failure`, and Command ASTs. |
| **Parser Type (`String -> [(a, String)]`)** | `Parser(Generic[T])` wrapping `Callable[[str], Result[T]]` | Core unit of composition; pure state transition over remaining input text. |
| **Functor (`fmap` / `<$>`)** | `parser.map(fn)` | Lifting raw parsed strings into typed domain objects (`"50"` -> `Gold(50)`). |
| **Applicative (`pure`, `<*>`, `*>`, `<*`)** | `Parser.pure(val)`, `seq`, `keep_left`, `keep_right` | Sequencing multi-token grammars (e.g., `"TAKE"` `*>` `whitespace` `*>` `identifier`). |
| **Alternative (`<|>` / `empty`)** | `__or__` (`p1 | p2`) and `fail()` | Branching command grammars (`look | take | cast`) and backtracking. |
| **Monad (`>>=`)** | `parser.bind(fn)` | Context-sensitive puzzles where earlier tokens dictate the grammar of later tokens. |
| **Lazy Evaluation** | `lazy(lambda: parser)` | Preventing `RecursionError` at definition time in mutually recursive grammars. |
| **Tail Call Optimization (TCO)** | Encapsulated iteration / Generator trampolines | Ensuring combinators like `many()` do not hit Python's recursion limit (`1000`). |

---

## 3. Core Architecture Blueprint (`parser_core.py` Starter Code)

```python
from __future__ import annotations
from dataclasses import dataclass
from typing import Callable, Generic, TypeVar, Union

T = TypeVar("T")
U = TypeVar("U")

# --- 1. Algebraic Data Types for Parse Results ---

@dataclass(frozen=True)
class Success(Generic[T]):
    value: T
    remaining: str

@dataclass(frozen=True)
class Failure:
    expected: str
    position: str

Result = Union[Success[T], Failure]


# --- 2. The Parser Wrapper (Functor, Applicative, Monad) ---

@dataclass(frozen=True)
class Parser(Generic[T]):
    run: Callable[[str], Result[T]]

    def map(self, fn: Callable[[T], U]) -> Parser[U]:
        def _run(text: str) -> Result[U]:
            match self.run(text):
                case Success(val, rest):
                    return Success(fn(val), rest)
                case Failure() as err:
                    return err
        return Parser(_run)

    def bind(self, fn: Callable[[T], Parser[U]]) -> Parser[U]:
        def _run(text: str) -> Result[U]:
            match self.run(text):
                case Success(val, rest):
                    return fn(val).run(rest)
                case Failure() as err:
                    return err
        return Parser(_run)

    def __or__(self, other: Parser[T]) -> Parser[T]:
        def _run(text: str) -> Result[T]:
            match self.run(text):
                case Success() as ok:
                    return ok
                case Failure():
                    return other.run(text)
        return Parser(_run)

    @staticmethod
    def pure(value: T) -> Parser[T]:
        return Parser(lambda text: Success(value, text))


# --- 3. Lazy Combinator for Strict Evaluation Safety ---

def lazy(thunk: Callable[[], Parser[T]]) -> Parser[T]:
    return Parser(lambda text: thunk().run(text))
```

---

## 4. Suggested 4-Lab Progression

### Lab 1: Primitives & Functors (*The Awakening*)
* **Concepts:** Closures, currying, `Success`/`Failure` ADTs, `Parser.map`.
* **Tasks:**
  1. Implement `satisfy(predicate: Callable[[str], bool], label: str) -> Parser[str]`.
  2. Derive `char(c)`, `digit()`, `letter()`, and `string(s)` using `satisfy` and `functools.reduce`.
  3. Use `.map()` to parse raw room inscriptions into typed `Rune` dataclasses.
* **Game Milestone:** The player can parse basic single-word commands (`look`, `north`, `inventory`) to escape the starting cell.

### Lab 2: Applicatives & Alternatives (*The Grammar of Doors*)
* **Concepts:** Sequencing (`keep_left`, `keep_right`), choice (`|`), `many()`, `many1()`, `sep_by()`.
* **Tasks:**
  1. Implement `keep_right` (`*>`) and `keep_left` (`<*`) to discard delimiters (brackets, colons, whitespace).
  2. Implement `many(p)` safely (using an internal loop or generator accumulator to avoid stack overflow).
  3. Build a parser for comma-separated inventory scrolls: `"[ITEMS: sword, potion, key]"`.
* **Game Milestone:** The player upgrades their command parser to accept two-part commands (`take <item>`, `inspect <object>`) and unlocks the Archive Wing.

### Lab 3: Monadic Bind (*Context-Sensitive Magic*)
* **Concepts:** `Parser.bind` (`>>=`), dependent grammars, `lazy()` recursion.
* **Tasks:**
  1. Implement `count(n: int, p: Parser[T]) -> Parser[list[T]]` using `functools.reduce` and `bind`.
  2. Solve the **Length-Prefixed Scroll** puzzle: parse an integer header `N`, then dynamically return a parser that reads *exact* `N` runes (impossible with pure Applicatives!).
  3. Parse nested containers (`Bag(items=[Item(...), Bag(...)])`) using `lazy()`.
* **Game Milestone:** The player unlocks the `cast <spell> on <target>` command and defeats the *Syntax Golem* by parsing its shifting, length-prefixed shield protocol.

### Lab 4: The Functional Game Loop (*The Edge of Purity*)
* **Concepts:** Immutable state transitions, structural pattern matching (`match/case`), functional core / imperative shell.
* **Tasks:**
  1. Define immutable `World` state using `@dataclass(frozen=True)` and `dataclasses.replace()`.
  2. Write a pure `step(world: World, raw_input: str) -> tuple[World, str]` function that parses `raw_input` into a `Command` ADT and returns the updated `World` plus narrative output.
  3. Drive the game using an infinite generator pipeline (`itertools` / `yield`) isolated at `main()`.

---

## 5. Python-Specific Pitfalls & Rules for Students

1. **Strictness Trap (`RecursionError`):** Explain why `expr = parens(expr) | number` crashes immediately in Python due to eager argument evaluation, whereas Haskell's thunks defer it—motivating `lazy(lambda: expr)`.
2. **No TCO (`many`):** Warn students that naive recursive `many(p)` will hit Python's ~1,000 frame limit on large save files or long scrolls. Require `many()` to encapsulate iteration internally while presenting a pure interface externally.
3. **Strict Purity Rules for Grading:**
   * No `global` or `nonlocal` state mutation.
   * All `@dataclass` definitions must pass `frozen=True`.
   * Use `tuple` instead of `list` inside game state dataclasses to enforce deep immutability.
   * Side effects (`input()`, `print()`) are permitted **only** inside the top-level driver loop.
