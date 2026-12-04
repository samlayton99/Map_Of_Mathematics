# A higher-level language for mathematics

The project asks how people can formulate, change, and use mathematics while formal machinery checks the arguments underneath. Its current starting point is a language for theorem statements and definitions: explicit mathematical clauses, a context and a target, and a compiler to Lean.

**Start with [The best idea so far](code/design/best-so-far.md).** This is the consolidated project direction as of December 4, 2026. It distinguishes decisions from the prototype's results and the research still ahead. Common compilation of equivalent formulations is a design requirement, not an implemented feature.

| Location | What belongs here |
|---|---|
| [Current direction](code/design/best-so-far.md) | The single starting document for scope, intuitions, settled choices, evidence, and open questions. |
| [Supporting design notes](code/design/README.md) | Worked examples and the reasoning behind the current direction. |
| [Statement DSL prototype](code/statement_dsl/README.md) | A tested Lean implementation of scoped clauses, authoring, edits, selected checked views, and graph rendering. |
| [Source archive](code/archive/README.md) | Original proposals, supplied documents, and prior discussion records, including superseded ideas. |
| [Map research](map/README.md) | Existing Lean extraction, proof replay/search, graph studies, and historical evidence. |
| [Cleanup record](docs/cleanup-2026-12-04.md) | What was selected for this checkpoint, what remains local, and validation. |

## Run the statement prototype

With the pinned Lean toolchain installed:

```sh
code/statement_dsl/test.sh
```

The core tests do not need mathlib. The optional corpus and library-view checks use a separately prepared, compiled mathlib checkout at `map/corpusenv/mathlib`; see the [prototype instructions](code/statement_dsl/README.md#reproduce). Run map commands from `map/` as described in its README. Large data and compiled caches are excluded from Git.
