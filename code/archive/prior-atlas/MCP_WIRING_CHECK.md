# Public MCP wiring check

Run on November 25, 2026. The single regression in `tests/test_atlas_mcp_workflow.py` passed in 32.478 seconds. This checks public integration, not mathematical usefulness, any North Star, or advantage over an ordinary assistant. The stopped agent comparison was not resumed.

The test started a real local HTTP server and a separate stdio MCP process against an empty temporary database. It used no book, transport mocks, direct service calls, model requests, or external network services. All mathematical operations went through JSON-RPC `tools/call` messages. The protocol initialization negotiated version `2025-11-25`; tool discovery returned the shared-map schemas.

The fixture contained two ordinary Lean interfaces: deriving `Q` from `P` and `P → Q`, and composing two functions. Their names were unique to the test.

The checked sequence was:

1. Import the local module through `atlas_import`; define a shared authored view; find it with `atlas_search`; open the pinned declaration contract.
2. Create a context with a direct premise and an alternate route. Preview the exact selected declaration without committing, then apply it and close the context.
3. Remove the direct premise through `atlas_change`. The old step becomes pending and the missing conclusion becomes an open obligation.
4. Try an inapplicable declaration. The response reports failure and leaves the context revision unchanged. A separate request carrying an obsolete revision returns a tool error.
5. Repair the conclusion using the alternate route. Publication remains blocked while the superseded step is pending. Explicitly retire that step with a recorded reason, then publish the checked result.
6. Construct and publish a composed data value. Its receipt reports exact canonical value preservation; it is not merged with another object merely because their types match.
7. Stop and restart both server and MCP processes against the same temporary database. Rediscover both publications, follow their exact proof/implementation dependency references back to the imported providers, read the retained edit history, and repeat the first publication request idempotently.

There were **31 JSON-RPC replies**, no JSON-RPC protocol errors, and two expected tool errors: obsolete context revision and publication with unresolved pending work. The reopened map contained **four checked objects, three shared views, and two contexts**. Text and structured MCP responses matched throughout.

Cleanup removed the temporary database and only this test's uniquely named source modules, compiled artifacts, and runtime drafts. The live map database was not modified. No new integration defect was found during this run; earlier publication and context corrections were present in the code tested.
