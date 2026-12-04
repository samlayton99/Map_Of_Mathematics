import Surface

math_statement divisionWithQuotient
  requires {
    bind a : Nat;
    bind b : Nat;
    assume _hb : 0 < b;
    define q : Nat := a / b;
  }
  results {
    exists r : Nat,
      all { assert a = b * q + r; assert r < b }
  }

example : divisionWithQuotient := by
  intro a b hb
  exact ⟨a % b, by rw [Nat.add_comm]; exact (Nat.mod_add_div a b).symm, Nat.mod_lt a hb⟩
