# Atlas integration status

Updated November 25, 2026. Coordinator: root.

The common map, shared views, persistent mathematical situations, checked application, assumption changes and publication are now connected through HTTP, MCP, CLI and the browser at `/map/`. General operations do not require a chapter. The earlier book-based reader remains available for compatibility.

This completes the wiring requested after the status review. It does not establish that the full mathematical organization problem or the three North Stars are solved.

## Delivered operation sequence

1. Import trusted local Lean mathematics into the common registry, without a domain plugin.
2. Give exact mathematical objects shared readable views. Multiple perspectives can reference one object without copying it.
3. Search by intended outcome or a scoped mathematical goal. Ranking remains separate from checked applicability.
4. Open contracts, actual dependencies, bounded proof expressions and saved source at an exact revision.
5. Create persistent work with explicit objects, assumptions and a proposition or data-construction goal.
6. Preview a capability in that situation; commit against its current revision and inspect remaining obligations.
7. Change assumptions or goals. Replay uses typed goal identities, preserves the accepted prefix and retains blocked work. Repair or explicitly retire an obsolete plan while retaining history.
8. Publish closed checked work with a readable interface, then discover and reuse it through the same map.
9. Preview bounded tool/problem pairings through `atlas_match`, without changing contexts.

The [usage guide](USING_THE_MAP.md) describes the actual controls, command line and MCP operations. The [configuration template](../../atlas-mcp.example.json) does not change global settings. The server runs locally on the mini; it is not a hosted public service.

## Validation

- **119 atlas tests passed** in the integrated suite. This includes real Lean extraction, application and publication, plus registry, view, scope, history, stale-state and adapter checks. The run log is `.runtime/atlas/wiring-tests.log`.
- **26 focused checks passed after the final fixes**, covering source-version binding, publication, the service workflow, and browser interaction behavior. The log is `.runtime/atlas/wiring-final-checks.log`.
- **A separate real MCP workflow passed** through 31 JSON-RPC replies using an empty database and no chapter. It imported mathematics, searched, applied pinned interfaces, changed assumptions, repaired work, published both a proposition and a data construction, restarted both processes, and rediscovered the results and exact dependencies. Expected errors propagated without committing invalid work. See [MCP wiring check](MCP_WIRING_CHECK.md).
- **Browser verification:** created a domain-independent situation with types α and β, a supplied function f : α → β and input x : α. Previewing f left α as an obligation without changing the saved revision. Applying f and supplying x closed the construction. Removing x retained the function application and reopened the missing input, with the old step kept pending. Technical Lean diagnostics remain available under a collapsed disclosure. This is a UI/integration check, not a North Star substitute.
- After browser feedback, targeted frontend tests also passed for candidate-specific explanations, replay controls, and collapsed checking details. The frontend had no runtime errors observed in the checked workflow.

The previous small-algebra A/B evaluation remains stopped. No new controlled claim about agent performance is made.

## Correctness boundaries enforced during integration

- Global declarations cannot be silently replaced by same-named local variables.
- Registered selections bind to exact declaration revisions, compiled module artifacts, Lean version and dependency environments.
- Historical goals cannot be mistaken for current editable goals; publication and edits have revision guards. Public mutations share a cross-process lock for the same database.
- Closed contexts require source-hash-consistent independent kernel-replay evidence. Unfinished probes never enter the verified index.
- Publication preserves the exact typed statement and context import environment. Data publication additionally compares canonical values. Equal data types do not imply equal objects.
- Exact theorem reuse is checked in the actual environment. It avoids another theorem declaration; it is not broad semantic deduplication.
- Failed publication drafts do not reserve public source names. Identical publication retries retain the original view revision, even if the current view has since been edited.
- Authored prose, conceptual links, search relevance and formal evidence remain distinct.

Lean source elaboration is trusted local code execution. Imported compiled libraries are fingerprinted and trusted; the atlas does not rebuild and audit their entire source trees. Replay uses conservative structural correspondence, not arbitrary equivalence discovery.

## Existing material preserved

The live registry has 62 checked declarations and ten migrated shared views from the existing development. The corpus remains limited; the registry and operations are general. The original source claims, factoring of two arguments through a common principle, and fresh consumer result are retained. No full-archive or total mathematical source-compression result is claimed.

Historical source snapshots and compressed evidence are active. A local database backup was taken before migration. Reducing database duplication is engineering maintenance, not evidence of mathematical compression. Large compiled caches remain local and are excluded from portable source packages.

## Check against Sam's intuitions

| Intuition | What the connected system carries | What remains unresolved |
| --- | --- | --- |
| Operate above proof-by-proof implementation | Named interfaces can be found, previewed, used and published; proofs stay inspectable. | Which interfaces make unfamiliar research substantially easier for humans. |
| A common mathematical data structure across domains | Lean-native objects, exact references, shared views and persistent scoped situations; no field-specific branches in the service. | Corpus breadth and large-library retrieval performance. |
| An atlas with multiple levels of detail | Views share objects; contracts, dependencies, local proof detail and historical source connect through stable references. | Automatic discovery and maintenance of useful neighborhoods and reading routes. |
| Cheap proofs should not become inaccessible redundant output | Checked reuse, shared declarations, explicit interfaces and retained dependencies affect publication. | Broad redundancy detection and evidence of less mathslop at scale. |
| Understand what changes when assumptions change | Conservative replay, explicit obligations, blocked plans, repair, restoration and tool/problem previews. | Semantic correspondence across substantially changed formulations and automatic opportunity discovery. |
| Preserve the local aha | Scoped proof expansion and saved source are reachable from the high-level interface. | Recognizing and explaining the significant local insight automatically. |
| A web rather than one forced proof sequence | Typed dependency relationships and multiple scoped obligations are navigable; actions can target different obligations. | Edit history still has an order for replay; this is not a general parallel mathematical composition scheduler. |
| Compression and efficient movement to and from Lean | Existing sources become exact shared records; contexts produce checked reusable declarations; exact theorem reuse avoids duplicates. | General recovery of high-level ideas from arbitrary proofs and semantic compression beyond exact reuse. |
| Humans and agents share the structure | Browser, CLI and MCP call the same service; restart persistence is verified. | A learned agent policy and demonstrated human usability advantage. |
| Organize contributions by expressiveness as well as correctness | Publication requires a readable purpose, inputs, guarantees and key idea, anchored to exact mathematics. | A semantic test of explanation quality; required text fields do not provide one. |

Formal input still uses Lean, directly or supplied by an agent. No natural-language compiler, autonomous mathematical atlas discovery, post-training result, or global-scale performance claim is made. The origami North Star remains unintegrated. The selected group/representation-theory and AI-archive case supplies limited reuse evidence, not completion of either larger North Star.
