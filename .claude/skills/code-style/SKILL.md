---
name: code-style
description: Personal code-style conventions to follow when writing, editing, generating, or reviewing code in ANY language. Read before producing or changing code so the output matches Leon's preferences rather than just the surrounding codebase's style.
---

# Code Style

Leon's personal code-style conventions. These are preferences that hold across
projects and languages, and they take precedence over the surrounding
codebase's style when the two disagree — matching the local style is the
default, but these rules override it.

Apply them to any code you write, edit, generate, or review, regardless of
language.

## Naming

### Use full, descriptive variable names

Never use single-character names (e.g. `e`, `b`, `c`, `f`) or unexplained
abbreviations as variable names. Spell names out.

- **Why:** Full names read better and are easier to maintain. Existing
  codebases are often inconsistent here; do not copy the terse style — use full
  names regardless of surrounding context.
- **How to apply:** Expand every variable name. Examples: `elem` → `element`,
  `b` → `binding`, `c` → `child` or `component` (whichever it is), `expr` →
  `expression`. Applies to Rust and every other language.
- **Exception:** A short temporary aliasing the same thing as an existing
  full-named variable is fine (e.g. `let elem = element.borrow()`) — but only
  if you still need the full-named one later; otherwise just shadow it
  (`let element = element.borrow()`).

## Keep it simple (KISS)

Prefer the plain, direct version. Don't add a helper, wrapper, or struct you
don't need — if inlining reads fine, inline it. Say things as they are; don't
dress simple code up in extra layers.

## Breaking up functions

### Read as a list of named steps
A long function should read like a short list of named steps, with the details
in smaller functions below it. A function called only once is fine — a clear
name is reason enough to split it out.

But don't overdo it. The whole thing should come out **shorter and flatter**,
not longer. If your refactor has more lines than you started with, you split
too much. A one-line helper is usually clearer left inline.

Give a function only the data it needs — pass the one field, not the whole
struct it came from — so it can't poke at things it shouldn't.

### Comments say why, and stay short
Comments should say *why* something non-obvious is done, not narrate *what* the
next lines do. A comment that just describes what the code does is a sign that
code should become a named function instead.

Keep comments short. When you refactor, don't copy long old comments over
word-for-word — say the why in as few words as you can.

## Don't repeat yourself

Finding similar code that shows up in several places is the **most important
part of refactoring** — give it real attention. When you find it:

1. Find a spot that every copy already passes through in the control flow.
2. Move the shared code there, so it runs once instead of being repeated.

Example: three separate bits of code each checked "is this property already
set, and does it really exist?" Moving that check to the one place they all
flow into replaced three copies with one.

In Rust this often means turning several near-identical loops into one iterator
chain: let each source just produce items, then do the shared filtering and the
work once at the end. If a step only feeds the chain, return `impl Iterator`
instead of collecting into a `Vec` first.
