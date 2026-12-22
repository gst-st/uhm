import Std
set_option autoImplicit false

/-! A calibrated pulse is a repeatable transformation, with no initial
assumption of reversibility, a product of sites or even a binary alphabet.
Each access and return path is checked against the same action table. -/
namespace UHM.PulseOrigin
variable {X I : Type}

def run (P : I → X → X) (x : X) (w : List I) := w.foldl (fun y i => P i y) x

variable {P : I → X → X} {s : X}

theorem append (P : I → X → X) (x : X) (v w : List I) :
    run P x (v ++ w) = run P (run P x v) w := List.foldl_append

structure Routes (P : I → X → X) (s : X) where
  go : X → List I
  back : X → List I
  start : go s = []
  arrives : ∀ x, run P s (go x) = x
  returns : ∀ x, run P x (back x) = s

variable [DecidableEq I] (r : Routes P s) (a : I)

def PathsClose (P : I → X → X) (s : X) (a : I) (m : Nat) :=
  ∀ w, run P s w = s → m ∣ w.count a

/-- A residue which only the selected action advances. -/
structure Cell (P : I → X → X) (s : X) (a : I) (m : Nat) (c : X → Nat) : Prop where
  base : c s = 0
  range : ∀ x, c x < m
  step : ∀ i x, c (P i x) = (c x + (if i = a then 1 else 0)) % m

def read (m : Nat) (x : X) := (r.go x).count a % m

variable {a : I} {m : Nat} {c : X → Nat}
theorem Cell.word (h : Cell P s a m c) (x : X) (w : List I) :
    c (run P x w) = (c x + w.count a) % m := by
  induction w generalizing x with
  | nil => simp only [run,List.foldl_nil,List.count_nil,Nat.add_zero,Nat.mod_eq_of_lt (h.range x)]
  | cons i w ih =>
    change c (run P (P i x) w) = _
    rw [ih,h.step,Nat.mod_add_mod,Nat.add_assoc,Nat.add_comm _ (w.count a)]
    by_cases e : i = a
    · subst i; rw [List.count_cons_self,ite_eq_left rfl]
    · rw [List.count_cons_of_ne e,ite_eq_right e,Nat.add_zero]

theorem Cell.path (h : Cell P s a m c) (w : List I) :
    c (run P s w) = w.count a % m := by rw [h.word,h.base,Nat.zero_add]

include r in
theorem unique (h : Cell P s a m c) : c = read r a m :=
  funext fun x => (congrArg c (r.arrives x)).symm.trans (h.path _)

theorem Cell.onto (h : Cell P s a m c) (v : Nat) (lt : v < m) : ∃ x, c x = v :=
  ⟨run P s (List.replicate v a),by rw [h.path,List.count_replicate_self,Nat.mod_eq_of_lt lt]⟩

theorem Cell.closed (h : Cell P s a m c) : PathsClose P s a m := by
  intro w e
  apply Nat.dvd_of_mod_eq_zero
  rw [← h.path,e,h.base]

private theorem cancel {u v w : Nat} (l : m ∣ u+w) (h : m ∣ v+w) : u%m = v%m := by
  obtain ⟨k,j,e⟩ := Nat.mod_eq_mod_iff.mp
    ((Nat.mod_eq_zero_of_dvd l).trans (Nat.mod_eq_zero_of_dvd h).symm)
  rw [Nat.add_right_comm u,Nat.add_right_comm v] at e
  exact Nat.mod_eq_mod_iff.mpr ⟨k,j,Nat.add_right_cancel e⟩

/-- Compare two actual returns with the same suffix. -/
def localDivisor (r : Routes P s) (a : I) (x : X) (i : I) :=
  let y := P i x
  Nat.gcd ((r.go y ++ r.back y).count a) (((r.go x ++ [i]) ++ r.back y).count a)

def Tests (r : Routes P s) (a : I) (m : Nat) :=
  ∀ x i, m ∣ localDivisor r a x i

theorem tested (h : PathsClose P s a m) : Tests r a m := by
  intro x i
  unfold localDivisor
  apply Nat.dvd_gcd
  · apply h; rw [append,r.arrives,r.returns]
  · apply h
    rw [append,append,r.arrives]
    exact r.returns _

theorem build (pos : 0 < m) (h : Tests r a m) : Cell P s a m (read r a m) := by
  refine ⟨by rw [read,r.start,List.count_nil,Nat.zero_mod],fun _ => Nat.mod_lt _ pos,?_⟩
  intro i x
  have d := Nat.dvd_gcd_iff.mp (h x i)
  simp only [List.count_append] at d
  rw [read,read,Nat.mod_add_mod]
  have eq := cancel d.1 d.2
  by_cases e : i = a
  · subst i; simpa only [List.count_singleton,beq_self_eq_true,ite_true] using eq
  · simpa only [List.count_singleton,beq_iff_eq,ite_eq_right e] using eq

def combine (l : List Nat) : Nat := l.foldr Nat.gcd 0

theorem combines (l : List Nat) : m ∣ combine l ↔ ∀ d ∈ l, m ∣ d := by
  induction l with
  | nil => simp [combine]
  | cons d l ih =>
    change m ∣ Nat.gcd d (combine l) ↔ _
    rw [Nat.dvd_gcd_iff,ih,List.forall_mem_cons]

theorem Cell.allLoops (h : Cell P s a m c) (x : X) : PathsClose P x a m := by
  intro w e
  have t := h.word x w
  rw [e] at t
  have same : (c x + w.count a) % m = (c x + 0) % m := by
    rw [← t,Nat.add_zero,Nat.mod_eq_of_lt (h.range x)]
  obtain ⟨j,k,u⟩ := Nat.mod_eq_mod_iff.mp same
  rw [Nat.add_assoc,Nat.add_assoc] at u
  have r : w.count a % m = 0 % m := Nat.mod_eq_mod_iff.mpr ⟨j,k,Nat.add_left_cancel u⟩
  exact Nat.dvd_of_mod_eq_zero (r.trans (Nat.zero_mod _))

variable (xs : List X) (labels : List I) (allX : ∀ x, x ∈ xs) (allI : ∀ i, i ∈ labels)

def modulus (r : Routes P s) (a : I) (xs : List X) (labels : List I) :=
  combine (xs.flatMap fun x => labels.map (localDivisor r a x))

include allX allI

theorem localIff : m ∣ modulus r a xs labels ↔ Tests r a m := by
  rw [modulus,combines]
  constructor
  · intro h x i
    exact h _ (List.mem_flatMap.mpr ⟨x,allX x,List.mem_map.mpr ⟨i,allI i,rfl⟩⟩)
  · intro h d hd
    obtain ⟨x,_,e⟩ := List.mem_flatMap.mp hd
    obtain ⟨i,_,rfl⟩ := List.mem_map.mp e
    exact h x i

variable (a : I)
theorem positive : 0 < modulus r a xs labels := by
  have checks := (localIff r xs labels allX allI).mp (Nat.dvd_refl (modulus r a xs labels))
  have d := (Nat.dvd_gcd_iff.mp (checks s a)).2
  simp only [r.start,List.nil_append,List.cons_append,List.count_cons_self] at d
  exact Nat.pos_of_dvd_of_pos d (Nat.succ_pos _)

theorem spectrum (pos : 0 < m) :
    (∃ c, Cell P s a m c) ↔ m ∣ modulus r a xs labels := by
  rw [localIff r xs labels allX allI]
  exact ⟨fun ⟨_,c⟩ => tested r c.closed,fun h => ⟨_,build r pos h⟩⟩

theorem loops (pos : 0 < m) :
    PathsClose P s a m ↔ m ∣ modulus r a xs labels := by
  rw [localIff r xs labels allX allI]
  exact ⟨tested r,fun h => (build r pos h).closed⟩

theorem independent {s' : X} (r' : Routes P s') :
    modulus r a xs labels = modulus r' a xs labels := by
  have dvd {y z : X} (u : Routes P y) (v : Routes P z) : modulus u a xs labels ∣ modulus v a xs labels := by
    have pos := positive u xs labels allX allI a
    obtain ⟨_,cell⟩ := (spectrum u xs labels allX allI a pos).mpr (Nat.dvd_refl _)
    exact (loops v xs labels allX allI a pos).mp (cell.allLoops z)
  exact Nat.dvd_antisymm (dvd r r') (dvd r' r)

end UHM.PulseOrigin
