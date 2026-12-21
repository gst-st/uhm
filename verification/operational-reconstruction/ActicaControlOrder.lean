import ActicaControlBit
set_option autoImplicit false

/-! The refusal convention leaves the input unchanged. All observable
predictions below concern admissible initial states. Freezing invalid
inputs merely completes the partial involution to a total map. -/
namespace UHM.ControlOrder
open BondTree ContactField SingleContact ControlBit
variable {V : Type} {K : Field V → Bool} {F G : Field V → Field V}

def attempt (K : Field V → Bool) (G : Field V → Field V) (x : Field V) :=
  if K x && K (G x) then G x else x

theorem admitted {x : Field V} (ok : K x = true) (next : K (G x) = true) :
    attempt K G x = G x := by simp [attempt,ok,next]

theorem refused {x : Field V} (bad : K (G x) = false) :
    attempt K G x = x := by simp [attempt,bad]

theorem safe (K : Field V → Bool) (G : Field V → Field V) :
    Safe K (attempt K G) := by
  intro x ok
  cases t : K (G x) <;> simp [attempt,ok,t]

theorem undo (K : Field V → Bool) (rev : ∀ x, G (G x) = x) (x : Field V) :
    attempt K G (attempt K G x) = x := by
  cases a : K x <;> cases b : K (G x) <;> simp [attempt,a,b,rev]

theorem unique (loc : ∀ x, F x = x ∨ F x = G x) (pres : Safe K F)
    (move : ∀ x, K x = true → K (G x) = true → F x = G x)
    (x : Field V) (ok : K x = true) : F x = attempt K G x := by
  cases t : K (G x) with
  | true => exact (move x ok t).trans (admitted ok t).symm
  | false =>
    rw [refused t]
    rcases loc x with wait|go
    · exact wait
    exact False.elim (Bool.noConfusion (t.symm.trans (go ▸ pres x ok : K (G x) = true)))

variable [DecidableEq V] {e : Edge V}

abbrev act (K : Field V → Bool) (e : Edge V) := attempt K (exchange e)
abbrev fill (K : Field V → Bool) (k : V) := attempt K (fun x => toggle x k)

theorem local_act (K : Field V → Bool) (e : Edge V) : Local e (act K e) := by
  intro x
  unfold act attempt
  split
  · exact .inr rfl
  exact .inl rfl

theorem starts (single : ∀ i, K (atom i) = true) (e : Edge V) : Starts e (act K e) := by
  have l : exchange e (atom e.1) = atom e.2 := by
    funext i
    by_cases a : i = e.1
    · subst i; simp [atom,eq_comm]
    by_cases b : i = e.2
    · subst i; simp [atom]
    simp [atom,exchange,a,b]
  have r : exchange e (atom e.2) = atom e.1 := by rw [← l,exchange_exchange]
  exact ⟨admitted (single _) (l.symm ▸ single e.2),admitted (single _) (r.symm ▸ single e.1)⟩

def Fork (K : Field V → Bool) (e : Edge V) (x : Field V) (k : V) :=
  Outside e k ∧ x k = false ∧ K x = true ∧ K (exchange e x) = true ∧
    K (toggle x k) = true ∧ K (exchange e (toggle x k)) = false

theorem fork_iff {x : Field V} {k : V} :
    Fork K e x k ↔ Switch K e (act K e) x k := by
  constructor
  · rintro ⟨u,off,ok,go,add,bad⟩
    have ne : x e.1 ≠ x e.2 := by
      intro eq
      rw [apart x k u,exchange_fixed eq,add] at bad
      contradiction
    exact ⟨u,off,ne,ok,add,admitted ok go,refused bad⟩
  rintro ⟨u,off,ne,ok,add,go,wait⟩
  have p := safe K (exchange e) x ok
  change K (act K e x) = true at p
  rw [go] at p
  refine ⟨u,off,ok,p,add,?_⟩
  cases t : K (exchange e (toggle x k)) with
  | false => rfl
  | true =>
    have d : (toggle x k) e.1 ≠ (toggle x k) e.2 := by
      simp [toggle,Ne.symm u.1,Ne.symm u.2,ne]
    exact False.elim (different d ((admitted add t).symm.trans wait))

theorem barrier_iff (vs : List V) (all : ∀ i, i ∈ vs) (down : Down K)
    (single : ∀ i, K (atom i) = true) :
    Barrier K e ↔ ∃ x k, Fork K e x k := by
  constructor
  · intro b
    obtain ⟨x,k,w⟩ := forced vs all down (local_act K e) (safe K _) (starts single e) b
    exact ⟨x,k,fork_iff.mpr w⟩
  rintro ⟨x,k,_,_,_,_,p,q⟩
  exact ⟨_,p,q⟩

/-- The two unguarded changes commute. On the three allowed corners,
the first act leaves a stable distinction under repeated attempts of
the rival act. Applying the winner again undoes the record. -/
theorem write {x : Field V} {k : V} (h : Fork K e x k) :
    let A := act K e
    let B := fill K k
    A x = exchange e x ∧ B x = toggle x k ∧
    B (A x) = A x ∧ A (B x) = B x ∧
    B (A x) k = false ∧ A (B x) k = true ∧
    (∀ n, Nat.repeat B n (A x) = A x ∧ Nat.repeat A n (B x) = B x) ∧
    A (A x) = x ∧ B (B x) = x := by
  intro A B
  obtain ⟨u,off,ok,go,add,bad⟩ := h
  have a : A x = exchange e x := admitted ok go
  have b : B x = toggle x k := admitted ok add
  have ab : A (B x) = B x := by rw [b]; exact refused bad
  have ba : B (A x) = A x := by
    rw [a]
    rw [apart x k u] at bad
    exact refused (G:=fun z => toggle z k) bad
  refine ⟨a,b,ba,ab,by rw [ba,a,outside u,off],by rw [ab,b]; simp [toggle,off],?_,
    undo K (exchange_exchange e) x,undo K (fun z => twice z k) x⟩
  intro n
  induction n with
  | zero => exact ⟨rfl,rfl⟩
  | succ n ih => rw [Nat.repeat,Nat.repeat,ih.1,ih.2,ba,ab]; exact ⟨rfl,rfl⟩

end UHM.ControlOrder
