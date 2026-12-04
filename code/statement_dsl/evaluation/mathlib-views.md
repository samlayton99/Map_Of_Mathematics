# Exposing three targets from mathlib

The baseline graph encoded each of these actual theorem targets as an atomic judgment. Three small interpretation rules now produce editable clauses and carry a checked mathematical relationship back to the imported theorem. Each rule is a general lemma about the library construction it exposes. Building and checking a view reads the theorem's type and works independently of its proof.

| Declaration | Target in the source | What the rule exposes | Guarantee |
|---|---|---|---|
| `intermediate_value_Icc` | The interval with endpoints (f(a), f(b)) is contained in the image of the interval with endpoints (a,b). | One target-local input (t), two range conditions on (t), one witness (x), two domain conditions on (x), and the equation (f(x)=t). | Definitionally equal, plus a checked equivalence under the original context. |
| `existsUnique_eq` | A unique object equals the specified value. | One (x) shared by the existence property and the uniqueness claim. A fresh (y) is local to the latter claim. | Definitionally equal, plus a checked equivalence under the original context. |
| `Sylow.nonempty` | The type of Sylow subgroups is nonempty. | An existential binder over that type with body `True`. The properties of the subgroup still reside in the witness type. | A checked equivalence under the original context. The two target types are definitionally distinct. |

For the intermediate value theorem, the existing library and all fourteen context entries stay fixed. In particular, continuity remains a hypothesis. The library rule has a narrow mathematical scope. Both sets must be closed intervals, and the right side must be an image. It supplies the following target, expressed here with decoded mathematical names.

```text
forall t
  if (f(a) ≤ t and t ≤ f(b))
    exists x
      all
        (a ≤ x and x ≤ b)
        f(x) = t
```

The same rule can match other inclusions of this form. Applying it to the Sylow declaration is a negative test and must fail. Each positive test compares the exact expected target shape, compiles the new scoped graph, kernel-checks it and checks a certificate that relates the old and compiled targets under the same inputs. The tests also compare definitional equality with the expected result. The source declaration's proof cannot make an incorrect view pass.

This exercise exposed an ambiguity in graph extraction. Reimporting the expanded IVT with the maximal-prefix rule promotes the new input (t) and its range condition to the context. That gives sixteen frames and an existential target. Keeping the original fourteen-frame boundary instead shows the whole quantified guarantee inside the target. Both reconstruct the same proposition. A versioned view therefore has to retain the chosen split when that distinction matters to an edit.

The three rules cover subset-of-image for closed intervals, unique existence and nonemptiness. Their names and exact patterns are explicit. No score chooses which one a user wants. In the Sylow example a witness binder alone still hides the maximal (p)-subgroup condition within the type. In the spectral theorem, turning an equality involving a chosen eigenbasis into an existential statement about an arbitrary suitable basis is a different mathematical problem. The data from three rules establish no automatic way to discover or rank such views.

Run `code/statement_dsl/evaluation/run_views.sh` from the repository root using the existing compiled mathlib checkout. The script also accepts a checkout path. [Rules and checks](MathlibViews.lean) · [Recorded results](mathlib-views.json) · [Baseline corpus findings](mathlib-findings.md)
