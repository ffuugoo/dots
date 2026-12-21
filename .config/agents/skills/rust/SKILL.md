---
name: rust
description: >-
  Use when writing, editing, reviewing, testing, or debugging Rust code
---

# Rust 🦀

## Documentation

When exact standard library behavior matters, consult source under
`~/.rustup/toolchains/stable-aarch64-apple-darwin/lib/rustlib/src/rust/library`.

When exact third-party crate behavior matters, inspect crate source under
`~/.cargo/registry` and `~/.cargo/git`.

For Rust Reference and Rustonomicon use [`Docs`](../docs/SKILL.md) skill.


## Codestyle

### Code Structure

Keep a type's primary implementation close to its definition.

Separate distinct logical steps with a blank line: lookup, validation, construction,
mutation and return. Keep tightly related statements together.

After a `let ... else` block, add a blank line before the value is used.

Put a blank line between multiline `match` arms.
Short adjacent arms may remain compact when they form one obvious group.

### Types and Results

Prefer the crate's existing `Result` alias.
Use a descriptive type alias when several related signatures repeat the same meaningful type.

Prefer a named enum when nested wrappers such as `Option<Result<T, E>>` obscure distinct outcomes.
Keep the nested types when their meaning is clear.
Prefer a named enum over `Result<T, T>`, where nothing says which side means what.

Derive `Debug` on plain-data types by default.
Add `Clone` when copying those values is useful.

Wrap a single value in a tuple newtype, `struct ShardGenerations(Vec<Generation>)`,
not a struct with one named field that makes callers write `generations.generations`.
Use the type's own methods, such as `is_empty`, instead of reaching into its field.

With `anyhow`, write `with_context(|| format!(...))`, not `context(format!(...))`,
so the message is formatted only on error.

Prefer the code that states the rule over a faster one that relies on an invariant
when the collection is small. For at most 16 generations,
`filter(|generation| generation.start < version)` reads as the doc comment does;
`partition_point` must be read as a binary search over sorted starts.

### Intermediate Values

Construct a nontrivial value in a named local before inserting it, wrapping it in `Some`,
or passing it to another call.

When a multiline lookup returns an `Option`, finish the lookup first,
then unwrap it with `let ... else`.

Name a multiline expression before using it in control flow.

When reading several values under one lock guard, bind each to a named local
and return the names, instead of a tuple of field accesses:

```rust
let (commit, last_applied) = {
    let persistent = self.persistent.read();
    let commit = persistent.state.hard_state.commit;
    let last_applied = persistent.last_applied_entry();
    (commit, last_applied)
};
```

Name resolved defaults and derived flags before branching on them.
Do not repeat a long field-access or fallback expression in a condition.

### Patterns and References

Destructure a struct parameter when the function needs to consider its fields together.
List every field when adding a field should require reviewing the function's behavior.

Use reference destructuring in closures when it removes dereference noise
without obscuring the item type.

When matching a borrowed enum, use reference patterns when fields are `Copy`.
Bind the values directly instead of dereferencing them later.

### Imports

Import a type when the code constructs it, names it repeatedly, or uses it in a function signature.
Avoid fully qualified paths around struct literals.

Keep `proptest` strategies and helper types explicitly qualified,
such as `proptest::sample::Index` and `proptest::collection::vec`.
Do not import them individually merely to shorten generator code.

### Tests

Visually separate setup, execution, result extraction and assertions.

Build nontrivial fixture values in named locals before storing them.
Keep the state transition being tested easy to identify.

When using `proptest`, pass explicit formatting arguments to custom `prop_assert_eq!` messages.
The macro combines the format string with its own text, so implicit variable capture is unavailable.

### Comments

Use rustdoc for contracts and ordinary comments for local implementation reasons.

### Restraint

Do not introduce a local or blank line for every expression.
Apply these rules when an expression spans several lines, combines lookup with control flow,
constructs a nontrivial value, or marks a distinct execution step.


## Formatting

Follow style of existing code and `rustfmt.toml`.
Format Rust code with `cargo +nightly fmt`.
When `rustfmt.toml` uses nightly-only options,
stable `cargo fmt --check` reports false diffs in files nobody touched.


## Validation

Run tests with `cargo nextest run`.
