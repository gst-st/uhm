import ActicaRegister
set_option autoImplicit false

/-! No global origin of time is supplied to a closed update. A report
about its start is stronger than a report about its next full episode. -/
namespace OperationalNetwork.Actica.Autonomy
variable {S B M K : Type}

def run (T : S → S) : Nat → S → S
  | 0,s => s
  | n+1,s => run T n (T s)

theorem append (T : S → S) (n k : Nat) (s : S) :
    run T (n+k) s = run T k (run T n s) := by
  induction n generalizing s with
  | zero => rw [Nat.zero_add]; rfl
  | succ n ih => rw [Nat.succ_add]; exact ih _

def Stays (T : S → S) (adm : S → Prop) (target report : S → K) :=
  ∀ x, adm x → ∃ n, ∀ k, n ≤ k → report (run T k x) = target x

/-- Starting the same requirement one step later shares the entire tail. -/
theorem shift {T : S → S} {adm : S → Prop} {target report : S → K}
    (h : Stays T adm target report) {x : S} (a : adm x) (b : adm (T x)) :
    target (T x) = target x := by
  obtain ⟨m,p⟩ := h x a
  obtain ⟨n,q⟩ := h (T x) b
  exact (q (m+n) (Nat.le_add_left ..)).symm.trans
    (p (m+n+1) (Nat.le_succ_of_le (Nat.le_add_right ..)))

/-- The controller can update using its previous memory and current sensor.
The plant and even the underlying object type may be infinite. -/
def Local (T : S → S) (mem : S → M) (f : S → B) :=
  ∀ x y, mem x = mem y → f x = f y → mem (T x) = mem (T y)

def Visible (adm : S → Prop) (mem : S → M) (f : S → B) (target : S → K) :=
  ∀ x y, adm x → adm y → mem x = mem y → f x = f y → target x = target y

/-- A start set closed under the dynamics admits no new persistent
information refining the original display under sensor-only access. -/
theorem unmarked {T : S → S} {adm : S → Prop} {mem : S → M} {f : S → B}
    {target report : S → K} (closed : ∀ x, adm x → adm (T x))
    (wire : Local T mem f)
    (refines : ∀ x y, adm x → adm y → target x = target y → f x = f y)
    (readable : Visible adm mem f report) (h : Stays T adm target report) :
    Visible adm mem f target := by
  intro x y hx hy hm hf
  have prior : ∀ u, adm u → f (T u) = f u := fun u hu =>
    refines _ _ (closed _ hu) hu (shift h hu (closed _ hu))
  have same (k : Nat) (u v : S) (a : adm u) (b : adm v)
      (m : mem u = mem v) (t : f u = f v) :
      report (run T k u) = report (run T k v) := by
    induction k generalizing u v with
    | zero => exact readable _ _ a b m t
    | succ k ih =>
      exact ih _ _ (closed _ a) (closed _ b) (wire _ _ m t)
        ((prior _ a).trans (t.trans (prior _ b).symm))
  obtain ⟨i,u⟩ := h _ hx
  obtain ⟨j,v⟩ := h _ hy
  exact (u (i+j) (Nat.le_add_right ..)).symm.trans
    ((same (i+j) _ _ hx hy hm hf).trans (v _ (Nat.le_add_left ..)))

/-- Exactly two independent checks remain when the output interface may
be any function constant on the visible fibres. -/
theorem persistentIff {T : S → S} {adm : S → Prop} {mem : S → M} {f : S → B}
    {target : S → K} (closed : ∀ x, adm x → adm (T x))
    (wire : Local T mem f)
    (refines : ∀ x y, adm x → adm y → target x = target y → f x = f y) :
    (∃ report, Visible adm mem f report ∧ Stays T adm target report) ↔
      Visible adm mem f target ∧ ∀ x, adm x → target (T x) = target x := by
  constructor
  · rintro ⟨_,v,h⟩
    exact ⟨unmarked closed wire refines v h,fun _ a => shift h a (closed _ a)⟩
  rintro ⟨v,stable⟩
  refine ⟨target,v,fun x a => ⟨0,fun n _ => ?_⟩⟩
  induction n generalizing x with
  | zero => rfl
  | succ n ih => exact (ih _ (closed _ a) (Nat.zero_le _)).trans (stable x a)

#print axioms persistentIff
end OperationalNetwork.Actica.Autonomy
