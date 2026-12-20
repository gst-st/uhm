import ActicaCausalPool
set_option autoImplicit false

/-! A parent carries two ordered registers. An offered address can fail.
Each successful address has its own operation and signal for the next
pair. No test for faithful transmission occurs in the birth rule. -/
namespace UHM.Source.Feedback.Transmission
open Pool

abbrev Pair := Nat × Nat
def fresh (i : Nat) : Pair := (i,i+1)
def band (i : Nat) (x : Pair) := i ≤ x.1 ∧ x.1 ≤ x.2 ∧ x.2 ≤ i+1
def gain (x : Pair) := if x.1 = x.2 then 0 else 1

theorem initial_gain (i : Nat) : gain (fresh i) = 1 :=
  ite_eq_right (Nat.ne_of_lt (Nat.lt_succ_self i))

structure Linkage where
  rule : Rule
  high : Bool

def carry (l : Linkage) (i : Nat) (x : Pair) : Pair :=
  (l.rule.act x.1 (stage i l.high),l.rule.act x.2 (stage i l.high))

/-- The same signal is used on both registers. The operation may change
even between two children of one parent. -/
theorem forward (l : Linkage) {i : Nat} {x : Pair} (ok : band i x) :
    band (i+1) (carry l i x) := by
  have bounds : i ≤ stage i l.high ∧ stage i l.high ≤ i+1 := by
    unfold stage;split <;> constructor <;> omega
  have r := l.rule.law
  have a := r.command ok.1 i
  have b := r.signal x.1 bounds.1
  have c := r.command ok.2.2 (stage i l.high)
  have d := r.signal (i+1) bounds.2
  rw [r.sync] at a d
  exact ⟨Nat.le_trans a b,r.command ok.2.1 _,Nat.le_trans c d⟩

theorem either_pair {i : Nat} {x : Pair} (ok : band i x) :
    x = fresh i ∨ x = (i,i) ∨ x = (i+1,i+1) := by
  simp only [fresh,Prod.ext_iff]
  unfold band at ok
  by_cases a : x.1 = i
  · by_cases b : x.2 = i
    · exact .inr (.inl ⟨a,b⟩)
    exact .inl ⟨a,by omega⟩
  exact .inr (.inr ⟨by omega,by omega⟩)

/-- Which single off-diagonal entry is needed is dictated by the signal. -/
theorem transmits (l : Linkage) (i : Nat) :
    gain (carry l i (fresh i)) = 1 ↔
      l.rule.act (stage i (!l.high)) (stage i l.high) = stage i (!l.high)+1 := by
  have h := forward l (show band i (fresh i) from ⟨Nat.le_refl _,Nat.le_succ _,Nat.le_refl _⟩)
  cases l with
  | mk r b =>
    cases b
    · simp [band,gain,carry,fresh,stage,r.law.sync i] at h ⊢
      constructor <;> intro hit <;> omega
    · simp [band,gain,carry,fresh,stage,r.law.sync (i+1)] at h ⊢
      constructor <;> intro hit <;> omega

structure Visit where
  partner : Rule
  left : Linkage
  right : Linkage

def litter (i : Nat) (x : Pair) (v : Visit) :=
  List.replicate (slot v.partner x.1 i) (carry v.left i x) ++
  List.replicate (slot v.partner x.2 (i+1)) (carry v.right i x)

def distinct (ys : List Pair) := (ys.map gain).sum
def common (i : Nat) (v : Visit) := 1 + slot v.partner i (i+1)
def missed (i : Nat) (v : Visit) := 1 - slot v.partner i (i+1)
def sent (i : Nat) (v : Visit) :=
  gain (carry v.left i (fresh i)) + gain (carry v.right i (fresh i))

variable {i : Nat} {x : Pair}

def Valid (i : Nat) (ys : List Pair) := ∀ y ∈ ys, band i y

theorem litter_ok (ok : band i x) (v : Visit) : Valid (i+1) (litter i x v) := by
  intro y e
  simp only [litter,List.mem_append,List.mem_replicate] at e
  rcases e with ⟨_,rfl⟩ | ⟨_,rfl⟩ <;> exact forward _ ok

theorem litter_count (ok : band i x) (v : Visit) :
    (litter i x v).length = common i v + missed i v * gain x ∧
    distinct (litter i x v) = sent i v * gain x := by
  have bound := slot_le v.partner i (i+1)
  rcases either_pair ok with rfl|rfl|rfl
  · rw [initial_gain]
    simp [litter,common,missed,distinct,sent,fresh,diagonal]
    omega
  · simp [litter,common,distinct,diagonal,gain,carry,Nat.add_comm]
  · simp [litter,common,distinct,diagonal,gain,carry,swap v.partner (i+1) i,Nat.add_comm]

abbrev Schedule := Nat → List Visit
def children (i : Nat) (vs : List Visit) (xs : List Pair) :=
  xs.flatMap fun y => vs.flatMap (litter i y)

def population (v : Schedule) (s : Nat) (init : Pair) : Nat → List Pair
  | 0 => [init]
  | t+1 => children (s+t) (v t) (population v s init t)

theorem valid (v : Schedule) (s t : Nat) (init : Pair) (h : band s init) :
    Valid (s+t) (population v s init t) := by
  induction t with
  | zero => simpa [Valid,population] using h
  | succ t ih =>
    intro y hy
    simp only [population,children,List.mem_flatMap] at hy
    obtain ⟨x,hx,u,_,e⟩ := hy
    exact litter_ok (ih x hx) u y e

def rows (i : Nat) (vs : List Visit) (f : Nat → Visit → Nat) := (vs.map (f i)).sum

theorem counts {xs : List Pair} (ok : Valid i xs) (vs : List Visit) :
    (children i vs xs).length = rows i vs common * xs.length + rows i vs missed * distinct xs ∧
    distinct (children i vs xs) = rows i vs sent * distinct xs := by
  have one (y : Pair) (h : band i y) :
      (vs.flatMap (litter i y)).length = rows i vs common + rows i vs missed * gain y ∧
      distinct (vs.flatMap (litter i y)) = rows i vs sent * gain y := by
    induction vs with
    | nil => simp [rows,distinct]
    | cons z zs ih =>
      obtain ⟨a,b⟩ := litter_count h z
      simp only [rows,distinct] at *
      simp only [List.flatMap_cons,List.length_append,List.map_append,List.sum_append,
        List.map_cons,List.sum_cons,Nat.add_mul,ih.1,ih.2,a,b]
      exact ⟨by ac_rfl,True.intro⟩
  induction xs with
  | nil => simp [children,distinct]
  | cons z zs ih =>
    obtain ⟨a,b⟩ := one z (ok z (by simp))
    obtain ⟨c,d⟩ := ih (fun y hy => ok y (by simp [hy]))
    simp only [distinct,children] at *
    simp only [List.flatMap_cons,List.length_append,List.map_append,List.sum_append,
      List.map_cons,List.sum_cons,List.length_cons,Nat.mul_add,Nat.mul_succ,a,b,c,d]
    exact ⟨by ac_rfl,True.intro⟩

end UHM.Source.Feedback.Transmission
