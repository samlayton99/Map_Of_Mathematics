import Mathlib
import Surface

/- Closed-interval, real specialization of mathlib's intermediate_value_Icc. -/
set_option linter.unusedVariables false in
math_statement ivtReal
  requires {
    bind a : ℝ;
    bind b : ℝ;
    bind f : ℝ → ℝ;
    assume hab : a ≤ b;
    assume hf : ContinuousOn f (Set.Icc a b);
  }
  results {
    forall t : ℝ,
      if ht : f a ≤ t ∧ t ≤ f b then
        exists x : ℝ,
          all { assert x ∈ Set.Icc a b; assert f x = t }
  }

theorem ivtReal_checked : ivtReal := by
  intro a b f hab hf t ht
  exact intermediate_value_Icc hab hf ht
