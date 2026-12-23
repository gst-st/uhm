import ActicaCommonLaw
set_option autoImplicit false

/-! A common witness. This is a space of partial records, with no
distribution, clocks, amplitudes or first-person labels. The action
proposes a record in each coordinate. Once written it is retained. -/
namespace UHM.RecordOrder
open SelfContext SelfContext.Extension FreeLaw

abbrev Entry := Bool × Bool
abbrev Slot := Option Entry
abbrev State := Slot × Slot

def write (a : Slot) : Slot → Slot
  | none => a
  | some e => some e

def join (a x : State) : State := (write a.1 x.1,write a.2 x.2)
def extendsSlot (x y : Slot) := x = none ∨ x = y
def before (x y : State) := extendsSlot x.1 y.1 ∧ extendsSlot x.2 y.2

theorem retains (a x : Slot) : extendsSlot x (write a x) := by
  cases x
  · exact .inl rfl
  · exact .inr rfl

theorem trans {x y z : Slot} (h : extendsSlot x y) (i : extendsSlot y z) :
    extendsSlot x z := h.elim Or.inl (fun e => e.symm ▸ i)

theorem path (x y : State) : reaches join x y ↔ before x y := by
  constructor
  · rintro ⟨w,rfl⟩
    induction w generalizing x with
    | nil => exact ⟨.inr rfl,.inr rfl⟩
    | cons a w ih =>
      have h := ih (join a x)
      exact ⟨trans (retains a.1 x.1) h.1,trans (retains a.2 x.2) h.2⟩
  · have extend (u v : Slot) (e : extendsSlot u v) : write v u = v := by
      rcases e with rfl|rfl
      · rfl
      · cases u <;> rfl
    exact fun e => ⟨[y],Prod.ext (extend _ _ e.1) (extend _ _ e.2)⟩

def left (i a : Bool) : State := (some (i,a),none)
def right (j b : Bool) : State := (none,some (j,b))
def done (i j a b : Bool) : State := (some (i,a),some (j,b))
def blank : State := (none,none)

theorem both (i j a b : Bool) :
    walk join [left i a,right j b] blank = done i j a b ∧
    walk join [right j b,left i a] blank = done i j a b := ⟨rfl,rfl⟩

theorem selfFixed (x : State) : fixed join x := by
  have stays (s : Slot) : write s s = s := by cases s <;> rfl
  exact Prod.ext (stays _) (stays _)

/-- With only the original 25 states as contexts the fixed-point
question has no information. The surrounding comparisons are essential. -/
theorem isolated (x y : State) : (indist join).r x y :=
  maximal join (blind State)
    ⟨fun _ _ _ _ _ _ => trivial,
     fun a b _ => ⟨fun _ => selfFixed b,fun _ => selfFixed a⟩⟩ x y trivial

/-- Complete records are themselves commands. No locality or random
mechanism for the choices is implied by the two orders above. -/
theorem single (x : State) : join x blank = x := rfl

abbrev W := world join (sharp State)
abbrev point := (part join (sharp State)).point

theorem actual :
    Joint W ∧
    (∀ x y, reaches W.act (point x) (point y) ↔ before x y) ∧
    (∀ x y, (indist W.act).r (point x) (point y) ↔ x = y) ∧
    (∀ i j a b, W.act (point (left i a)) (W.act (point (right j b)) (point blank))
      = W.act (point (right j b)) (W.act (point (left i a)) (point blank))) := by
  refine ⟨liftJoint _,fun x y => ⟨fun e => (path x y).mp (noShortcut _ _ x y e),?_⟩,
    exactView _ _ (precise join),fun _ _ _ _ => rfl⟩
  intro e
  obtain ⟨w,eq⟩ := (path x y).mpr e
  refine ⟨w.map point,?_⟩
  have ev := execute (part join (sharp State)) (ActicaCountermodels.articulation _) w x
  rw [eq] at ev
  have same (v : List W.C.Obj) (z : W.C.Obj) :
      walk W.act v z = v.foldl (fun u a => (W.eval (W.ρ a)).obj u) z := by
    induction v generalizing z with
    | nil => rfl
    | cons a v ih => exact ih _
  exact (same _ _).trans ev

/-- Simultaneous reversal of outcomes only. No setting or side moves. -/
def flipSlot (s : Slot) : Slot := s.map fun e => (e.1,!e.2)
def flip (s : State) : State := (flipSlot s.1,flipSlot s.2)

theorem reverseTwice (s : State) : flip (flip s) = s := by
  have h (v : Slot) : flipSlot (flipSlot v) = v := by cases v <;> simp [flipSlot]
  exact Prod.ext (h _) (h _)

theorem reverseWrite (a x : State) : flip (join a x) = join (flip a) (flip x) := by
  have h (u v : Slot) : flipSlot (write u v) = write (flipSlot u) (flipSlot v) := by
    cases v <;> rfl
  exact Prod.ext (h _ _) (h _ _)

def perm : Quotient (sharp State) → Quotient (sharp State) :=
  Quotient.lift (fun x => Quotient.mk _ (flip x))
    (fun a b (e : a = b) => congrArg (Quotient.mk _) (congrArg flip e))

open Cell
def rename : Node (sharp State) → Node (sharp State)
  | base x => base (flip x)
  | ref a => ref (perm a)
  | pair a b => pair (perm a) (perm b)

def reverseAll (x : W.C.Obj) : W.C.Obj := (x.1,x.2.map rename)

theorem involution (x : W.C.Obj) : reverseAll (reverseAll x) = x := by
  have twice (a : Quotient (sharp State)) : perm (perm a) = a := by
    refine Quotient.inductionOn a (fun s => ?_)
    exact congrArg (Quotient.mk _) (reverseTwice s)
  rcases x with ⟨n,_|v⟩
  · rfl
  cases v <;> simp [reverseAll,rename,twice,reverseTwice]

theorem automorphism (x y : W.C.Obj) :
    reverseAll (W.act x y) = W.act (reverseAll x) (reverseAll y) := by
  rcases x with ⟨n,_|u⟩ <;> rcases y with ⟨k,_|v⟩ <;> try rfl
  cases u <;> cases v <;> try rfl
  rename_i a b
  exact congrArg (fun z => (k+n,some (base z : Node (sharp State)))) (reverseWrite a b)

/-- Fixed points and all actions, including comparisons outside the
sector, survive the reversal. This is a statement about the operational
reduct. A coordinate tied to an additional reference need not obey it. -/
theorem preserves (x : W.C.Obj) : fixed W.act (reverseAll x) ↔ fixed W.act x := by
  unfold fixed
  rw [← automorphism]
  exact (Function.LeftInverse.injective (f := reverseAll) (g := reverseAll) involution).eq_iff

theorem limit {Y : Type} (label : W.C.Obj → Y)
    (invariant : ∀ x, label (reverseAll x) = label x) (i j a b : Bool) :
    let x := point (done i j a b)
    let y := point (done i j (!a) (!b))
    ¬ (indist W.act).r x y ∧ label x = label y := by
  refine ⟨fun h => ?_,(invariant _).symm⟩
  have eq := (actual.2.2.1 _ _).mp h
  have bad : a = !a := congrArg Prod.snd (Option.some.inj (congrArg Prod.fst eq))
  cases a <;> contradiction

end UHM.RecordOrder
