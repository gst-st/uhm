import ActicaMoveFlow
set_option autoImplicit false

/-! Derive the elementary operation from an order test, a return test
and a bound on simultaneous departures. Conservation is a consequence.
The order test applies on the full cube, including preparations at other
occupancies. A single fixed-charge sector would not suffice. -/
namespace UHM.SingleContact
open BondTree MoveFlow

variable {V : Type}

def Below (x y : Field V) := ∀ i, x i = true → y i = true

def Monotone (F : Field V → Field V) := ∀ x y, Below x y → Below (F x) (F y)

def OneLoss (F : Field V → Field V) :=
  ∀ x i j, x i = true → x j = true → F x i = false → F x j = false → i = j

def Laws (F : Field V → Field V) :=
  Monotone F ∧ (∀ x, F (F x) = x) ∧ OneLoss F

private theorem scan (vs : List V) (p : V → Bool) :
    (∀ i ∈ vs, p i = true) ∨ ∃ i, p i = false := by
  induction vs with
  | nil => exact .inl (by simp)
  | cons a vs ih =>
    cases e : p a with
    | false => exact .inr ⟨a,e⟩
    | true =>
      rcases ih with ok|bad
      · left
        intro i mem
        rcases List.mem_cons.mp mem with rfl|tail
        · exact e
        exact ok i tail
      exact .inr bad

variable [DecidableEq V]

def atom (i : V) : Field V := fun j => decide (j = i)

private theorem under {i : V} {x : Field V} (e : x i = true) : Below (atom i) x := by
  intro j h
  have eq : j = i := of_decide_eq_true h
  rw [eq,e]

variable {F : Field V → Field V}

private theorem appears (vs : List V) (all : ∀ i, i ∈ vs) (h : Laws F) (a : V) :
    ∃ b, F (atom a) b = true := by
  rcases scan vs (fun i => !F (atom a) i) with no|⟨b,hit⟩
  · let z : Field V := fun _ => false
    have le : Below (F (atom a)) (F z) := by
      intro i e
      have bad := no i (all i)
      simp [e] at bad
    have low := h.1 _ _ le
    rw [h.2.1,h.2.1] at low
    have bad : false = true := low a (by simp [atom])
    contradiction
  exact ⟨b,by simpa using hit⟩

private theorem pull (h : Laws F) {x : Field V} {i : V} (e : F x i = true) :
    Below (F (atom i)) x := by
  have t := h.1 _ _ (under e)
  rw [h.2.1] at t
  exact t

private theorem transport (h : Laws F) {a b : V}
    (ab : F (atom a) b = true) (ba : F (atom b) a = true) (x : Field V) :
    F x b = x a := by
  cases e : x a with
  | true => exact h.1 _ _ (under e) b ab
  | false =>
    cases r : F x b with
    | false => rfl
    | true => exact False.elim (Bool.noConfusion (e.symm.trans (pull h r a ba)))

private theorem outside (vs : List V) (all : ∀ i, i ∈ vs) (h : Laws F)
    {a b : V} (ne : a ≠ b) (atA : ∀ x, F x a = x b)
    (i : V) (ia : i ≠ a) (ib : i ≠ b) : F (atom i) i = true := by
  let pair : Field V := fun j => atom a j || atom i j
  have lost : F pair a = false := by
    rw [atA]
    simp [pair,atom,Ne.symm ne,Ne.symm ib]
  have kept : F pair i = true := by
    cases e : F pair i with
    | true => rfl
    | false =>
      exact False.elim (ia (h.2.2 pair i a (by simp [pair,atom]) (by simp [pair,atom]) e lost))
  obtain ⟨j,hit⟩ := appears vs all h i
  have mem := pull h kept j hit
  simp [pair,atom] at mem
  rcases mem with rfl|rfl
  · rw [atA] at hit
    simp [atom,Ne.symm ib] at hit
  exact hit

private theorem exchange_laws (a b : V) : Laws (exchange (a,b)) := by
  refine ⟨?_,exchange_exchange _,?_⟩
  · intro x y le i
    unfold exchange
    split
    · exact le _
    split <;> exact le _
  intro x i j oi oj li lj
  have ends (k : V) (old : x k = true) (gone : exchange (a,b) x k = false) :
      k = a ∨ k = b := by
    by_cases e : k = a
    · exact .inl e
    by_cases f : k = b
    · exact .inr f
    simp [exchange,e,f,old] at gone
  rcases ends i oi li with rfl|rfl <;> rcases ends j oj lj with eq|eq <;>
    simp_all [exchange]

theorem criterion (vs : List V) (all : ∀ i, i ∈ vs) (F : Field V → Field V) :
    Laws F ↔ F = id ∨ ∃ a b, a ≠ b ∧ F = exchange (a,b) := by
  constructor
  · intro h
    rcases scan vs (fun i => F (atom i) i) with stable|⟨a,loss⟩
    · left
      funext x i
      exact transport h (stable i (all i)) (stable i (all i)) x
    obtain ⟨b,ab⟩ := appears vs all h a
    have ne : a ≠ b := by rintro rfl; exact Bool.noConfusion (loss.symm.trans ab)
    obtain ⟨c,hit⟩ := appears vs all h b
    have ca : c = a := of_decide_eq_true (pull h ab c hit)
    subst c
    have atA := transport h hit ab
    refine .inr ⟨a,b,ne,?_⟩
    funext x i
    unfold exchange
    by_cases ia : i = a
    · simpa [ia] using atA x
    by_cases ib : i = b
    · simpa [ia,ib,Ne.symm ne] using transport h ab hit x
    have still := outside vs all h ne atA i ia ib
    simpa [ia,ib] using transport h still still x
  rintro (rfl|⟨a,b,_,rfl⟩)
  · exact ⟨fun _ _ le => le,fun _ => rfl,fun _ _ _ e _ k _ =>
      False.elim (Bool.noConfusion (e.symm.trans k))⟩
  exact exchange_laws a b

theorem conserved (vs : List V) (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
    (F : Field V → Field V) (h : Laws F) (x : Field V) :
    mass vs (fun _ => true) (F x) = mass vs (fun _ => true) x := by
  rcases (criterion vs all F).mp h with rfl|⟨a,b,_,rfl⟩
  · rfl
  exact (mass_exchange_iff nd (a,b) ⟨all a,all b⟩ _ _).mpr (.inl rfl)

end UHM.SingleContact
