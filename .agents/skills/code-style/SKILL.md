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
A long function should be reworked to read like a short list of named steps,
with the details in smaller functions below it. A function called only once
is fine — a clear name is reason enough to split it out.

But don't overdo it. The whole thing should come out **shorter and flatter**,
not longer. If your refactor has more lines than you started with, you split
too much. A one-line helper is usually clearer left inline.

Give a function only the data it needs — pass the one field, not the whole
struct it came from — so it can't poke at things it shouldn't.

### Don't write comments — report where you wanted one
Don't add comments without explicit approval. Where you wanted one, leave the
code bare and say so in your reply: name the spot and what you want to explain.
Those spots are exactly what the code can't tell you, and they often deserve a
decision rather than a guess.
Write the comment only when asked.

Existing comments stay. Shorten them by **deleting sentences, not rewording them**:
keep the one or two carrying the reason, drop the background and the
restatements. Never carry a long comment over word-for-word when refactoring.

A comment that narrates *what* the next lines do means the code wants to be a
named function instead. Comments should only ever explain the *why*.

Doc comments on public API are exempt from this rule and you can write
them directly, but only if the API is truly public to the library, not just
internally public.

## Don't repeat yourself

Finding similar code that shows up in several places is the **most important
part of refactoring** — give it real attention. When you find it:

1. Find a spot that every copy already passes through in the control flow.
2. Move the shared code there, so it runs once instead of being repeated.

Example: three separate bits of code each checked "is this property already
set, and does it really exist?" Moving that check to the one place they all
flow into replaced three copies with one.

One merge is rarely the end — after removing the big duplicated blocks, search
for more duplicated code. Small repeated checks are duplicates too: if several
functions each guard against the same thing ("is this already set?", "is this
valid?"), that check is copied code, even though everything around it looks
different. Try to determine a shared point where the check can be moved.
Continue checking the code for duplicates until you are confident that every
piece of code is the only place where its concern is handled.

In Rust this often means turning several near-identical loops into one iterator
chain: let each source just produce items, then do the shared filtering and the
work once at the end. If a step only feeds the chain, return `impl Iterator`
instead of collecting into a `Vec` first.

## Writing Tests

Test code is code!
It follows the same rules and style.

Especially make sure avoid repeated code in tests.
Do not repeat the same expression in many asserts with only changed data.
If only the data changes, iterate over the data points and call asserts in the loop body.

This makes it far easier to change tests later without having to apply the same modifications multiple times.
Again, this is the normal "Don't repeat yourself" principle.
It applies to tests just the same as to other code.
