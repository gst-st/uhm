import ActionCharge
set_option autoImplicit false

/-! Blank sites have been deleted from the output list. Its length
is the occupied capacity. No sign or fixed alphabet size is assumed. -/
namespace UHM.Multiplet
open OperationalNetwork.ActionCharge

variable {X : Type} [DecidableEq X]

theorem front {u : List X} {x : X} (h : 0 < u.count x) :
    ∃ t, u.Perm (x :: t) := by
  obtain ⟨l,r,rfl⟩ := List.append_of_mem (List.count_pos_iff.mp h)
  exact ⟨l ++ r,List.perm_middle⟩

/-- Construct the permutation by extracting one matching mark per step. -/
theorem matching {u w : List X} (h : ∀ x, u.count x = w.count x) : u.Perm w := by
  induction u generalizing w with
  | nil =>
    cases w with
    | nil => exact .nil
    | cons x t =>
      have := h x
      rw [List.count_nil,List.count_cons_self] at this
      exact False.elim (Nat.succ_ne_zero _ this.symm)
  | cons x u ih =>
    obtain ⟨t,p⟩ := front (x := x) (u := w) (by rw [← h]; simp)
    refine (List.Perm.cons x (ih ?_)).trans p.symm
    intro y
    have eq := (h y).trans (p.count_eq y)
    rw [List.count_cons,List.count_cons] at eq
    exact Nat.add_right_cancel eq

/-- On the possible kinds of marks consider any transitive family of
injective relabellings. No group law is needed. -/
structure Labels (X : Type) where
  permits : (X → X) → Prop
  inj : ∀ f, permits f → Function.Injective f
  moves : ∀ i j, ∃ f, permits f ∧ f i = j

def Anonymous (L : Labels X) (w : List X) :=
  ∀ f, L.permits f → (w.map f).Perm w

def copies (inventory : List X) : Nat → List X
  | 0 => []
  | n+1 => inventory ++ copies inventory n

variable (L : Labels X) (w inventory : List X)
    (distinct : inventory.Nodup) (full : ∀ x, x ∈ inventory)

private theorem recount (f : X → X) (inj : Function.Injective f) (x : X) :
    (w.map f).count (f x) = w.count x := by
  induction w with
  | nil => rfl
  | cons y t ih =>
    rw [List.map_cons]
    by_cases same : y = x
    · subst y; simp [ih]
    rw [List.count_cons_of_ne (mt (@inj y x) same),List.count_cons_of_ne same,ih]

theorem uniform (anon : Anonymous L w) (x y : X) : w.count x = w.count y := by
  obtain ⟨f,legal,atX⟩ := L.moves x y
  exact (recount w f (L.inj f legal) x).symm.trans
    (((anon f legal).count_eq _).trans (congrArg (fun z => w.count z) atX))

include distinct full in
theorem packet (anon : Anonymous L w) (x : X) :
    w.Perm (copies inventory (w.count x)) := by
  apply matching
  intro y
  have unit := List.nodup_iff_count_of_mem.mp distinct y (full y)
  have row (n : Nat) : (copies inventory n).count y = n := by
    induction n with
    | zero => rfl
    | succ n ih => rw [copies,List.count_append,unit,ih,Nat.add_comm]
  rw [row]
  exact uniform L w anon y x

omit [DecidableEq X] in
theorem size (n : Nat) : (copies inventory n).length = n * inventory.length := by
  induction n with
  | zero => simp [copies]
  | succ n ih => rw [copies,List.length_append,ih,Nat.succ_mul,Nat.add_comm]

omit [DecidableEq X] in
private theorem weight (q : X → Int) {s t : List X} (p : s.Perm t) :
    total q s = total q t := by
  induction p with
  | nil => rfl
  | cons _ _ ih => simp only [total,ih]
  | swap => simp only [total]; omega
  | trans _ _ i j => exact i.trans j

include distinct full in
/-- The charge of a packet equals the multiplicity times the sum
over *all* kinds. Zero total is a separate measurement condition. -/
theorem accounting (anon : Anonymous L w) (x : X) (q : X → Int) :
    w.length = w.count x * inventory.length ∧
    total q w = (w.count x : Int) * total q inventory := by
  have p := packet L w inventory distinct full anon x
  refine ⟨p.length_eq.trans (size _ _),(weight q p).trans ?_⟩
  generalize w.count x = n
  induction n with
  | zero => simp [copies,total]
  | succ n ih =>
    rw [copies,total_append,ih,Int.natCast_succ,Int.add_mul,Int.one_mul,Int.add_comm]

include distinct full in
theorem neutral (anon : Anonymous L w) (x : X) (nonempty : 0 < w.length)
    (q : X → Int) : total q w = 0 ↔ total q inventory = 0 := by
  obtain ⟨len,amount⟩ := accounting L w inventory distinct full anon x q
  have pos : w.count x ≠ 0 := fun zero => by simp [len,zero] at nonempty
  rw [amount,Int.mul_eq_zero]
  exact ⟨fun h => h.resolve_left (by omega),Or.inr⟩

include distinct full in
/-- Two occupied kinds and one copy are consequences here. The hypotheses
are a nontrivial transitive alphabet and a two-slot capacity. -/
theorem small (anon : Anonymous L w) (x : X) (many : 2 ≤ inventory.length)
    (nonempty : 0 < w.length) (cap : w.length ≤ 2) :
    inventory.length = 2 ∧ w.count x = 1 ∧ w.Perm inventory := by
  have p := packet L w inventory distinct full anon x
  have len := p.length_eq.trans (size _ _)
  have pos : 1 ≤ w.count x := Nat.pos_of_ne_zero fun z => by simp [len,z] at nonempty
  have bound := Nat.mul_le_mul_right inventory.length pos
  rw [Nat.one_mul,← len] at bound
  have two : inventory.length = 2 := by omega
  rw [two] at len
  have one : w.count x = 1 := by omega
  rw [one,copies,copies,List.append_nil] at p
  exact ⟨two,one,p⟩

include distinct full in
/-- An unordered response injective at the tested preimage of
vacancy, covariant under relabelling at vacancy. The blank output
is not part of the calibration. -/
theorem blind (x : X) (F : List X → List X) (sample : List X)
    (apart : sample ≠ []) (hit : F sample = [])
    (reflect : ∀ u, (F u).Perm (F sample) → u.Perm sample)
    (covary : ∀ f, L.permits f → ((F []).map f).Perm (F ([].map f)))
    (q : X → Int) :
    0 < (F []).length ∧
    (F []).Perm (copies inventory ((F []).count x)) ∧
    (total q (F []) = 0 ↔ total q inventory = 0) := by
  have anon : Anonymous L (F []) := fun f h => covary f h
  have pos : 0 < (F []).length := by
    apply List.length_pos_iff.mpr
    intro vac
    have p := reflect [] (by rw [vac,hit])
    exact apart (List.length_eq_zero_iff.mp p.length_eq.symm)
  exact ⟨pos,packet L _ inventory distinct full anon x,neutral L _ inventory distinct full anon x pos q⟩

end UHM.Multiplet
