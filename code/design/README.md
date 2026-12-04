# Design notes

**Read [The best idea so far](best-so-far.md) first.** It is the single current synthesis, incorporating the final decisions in **Organize repo into map and code folders**. The notes below supply examples and provenance; the source specification is an earlier technical draft.

| Note | Purpose |
|---|---|
| [Field terminology](field-terminology.md) | Expert-facing description, standard vocabulary, primary references, and boundaries between familiar techniques and proposed contributions. |
| [The theorem language](theorem-language.md) | The four clause families, scoped context and target, definitions, and the spectral-theorem example. |
| [What changes when a theorem is edited?](10-recent-ideas.md) | Three anchored query modes, mathematical edits, structural diffs, and candidate storage. |
| [How the design got here](design-history.md) | Earlier syntax and assumptions, with reasons to keep or retire them. |
| [What the map work contributes](map-and-conversations.md) | Reusable formal evidence and limits of earlier atlas and proof-search results. |
| [Source index](sources.md) | Supplied documents, the nine principal *Consider New Ideas* notes, and their continuation. |

The latest decisions supersede any earlier suggestion that every named clause must unfold or that recovering the original context–target split is a compiler-correctness requirement. The author-facing statement retains that split. Compilation must preserve the mathematics and ultimately select a common representative for every admitted member of an equivalence class. The latter guarantee remains unimplemented.

The immediate work is the statement and definition structure. Proof terms and the larger interaction workflow follow it. The [tested prototype](../statement_dsl/README.md) is evidence about that structure, with a Lean-dependent implementation and limited certified views. It is not yet the full language described by the research direction.
