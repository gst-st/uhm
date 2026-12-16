import InquiryProduct
set_option autoImplicit false

/-! Operators carried by material states. Equality of operators means
agreement on every operand. No distinguished blank in the signature. -/
namespace OperationalNetwork.Inquiry.Loom

section Operators
variable {A : Type} {act : A → A → A}

def Composes (f : A → A → A) := ∀ x y z, f (f x y) z = f x (f y z)
def Cancels (f : A → A → A) := ∀ x y z, f x y = f x z → y = z
def Passive (f : A → A → A) (e : A) := ∀ z, f e z = z
def Replica (f : A → A → A) (x e : A) := ∀ z, f (f x e) z = f x z

/-- Even one source can certify a universal substrate. Multiple physical
representatives of the same response are allowed. -/
theorem substrate (mul : Composes act) (cancel : Cancels act) (x e : A) :
    Replica act x e ↔ Passive act e := by
  constructor
  · intro h z
    exact cancel x _ _ ((mul x e z).symm.trans (h z))
  intro h z
  rw [mul,h]

theorem calibrate (mul : Composes act) (cancel : Cancels act) {x e : A}
    (fixed : act x e = x) : Passive act e ∧ ∀ y, Replica act y e := by
  have h := (substrate mul cancel x e).mp (fun z => congrArg (fun a => act a z) fixed)
  exact ⟨h,fun y => (substrate mul cancel y e).mpr h⟩

theorem exists_stock (mul : Composes act) (cancel : Cancels act) (x : A)
    (onto : ∀ t, ∃ u, act x u = t) : ∃ e, Passive act e ∧ ∀ y, Replica act y e := by
  obtain ⟨e,h⟩ := onto x
  exact ⟨e,calibrate mul cancel h⟩

/-- With fresh substrates the previous actor has no role in the next step. -/
def descend (f : A → A → A) : A → List A → A
  | x, [] => x
  | x, e :: es => descend f (f x e) es

theorem detached (mul : Composes act) (cancel : Cancels act)
    (x : A) (es : List A) (stock : ∀ e ∈ es, Passive act e) :
    ∀ z, act (descend act x es) z = act x z := by
  induction es generalizing x with
  | nil => intro z; rfl
  | cons e es ih =>
    intro z
    exact (ih _ (fun t ht => stock t (List.mem_cons_of_mem _ ht)) z).trans
      ((substrate mul cancel x e).mpr (stock e List.mem_cons_self) z)
end Operators

/-- Two rails and a local reference. The microstep also acts on malformed
rails. The representation is used for theorems, never by the update. -/
abbrev Raw := Bool × Bool × Bool
def pack (r x : Bool) : Raw := (x ^^ r,!(x ^^ r),r)
def valid (s : Raw) := s.1 ≠ s.2.1

theorem representation (s : Raw) : valid s ↔ ∃ r x, s = pack r x := by
  rcases s with ⟨a,b,c⟩
  constructor
  · intro h
    refine ⟨c,a ^^ c,?_⟩
    cases a <;> cases b <;> cases c <;> first | rfl | exact False.elim (h rfl)
  rintro ⟨r,x,h⟩
  rw [h]
  cases r <;> cases x <;> unfold valid <;> decide

def join (s t : Raw) : Raw × Raw :=
  let (a,b,c,d) := Product.step (s.1,t.1,t.2.1,s.2.2)
  ((d,s.2.1,a),(b,c,t.2.2))

theorem reverse (s t : Raw) : join (join s t).1 (join s t).2 = (s,t) := by
  rcases s with ⟨a,b,c⟩
  rcases t with ⟨d,e,f⟩
  cases a <;> cases c <;> cases d <;> cases e <;> rfl

theorem transfer (r x s y : Bool) :
    join (pack r x) (pack s y) = (pack r x,pack s (x ^^ y)) := by
  cases r <;> cases x <;> cases s <;> cases y <;> rfl

/-- Both material states and operands carry a reference. The output is
read directly from the raw contact, not computed by logical addition. -/
abbrev Cell := Bool × Bool
def rails (p : Cell) : Raw := (p.1,!p.1,p.2)
def bit (p : Cell) := p.1 ^^ p.2
def pulse (p q : Cell) : Cell :=
  let t := (join (rails p) (rails q)).2
  (t.1,t.2.2)

theorem closed (p q : Cell) :
    join (rails p) (rails q) = (rails p,rails (pulse p q)) ∧
    bit (pulse p q) = (bit p ^^ bit q) ∧ (pulse p q).2 = q.2 := by
  rcases p with ⟨a,b⟩
  rcases q with ⟨c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> exact ⟨rfl,rfl,rfl⟩

theorem output (p q : Cell) : pulse p q = (bit p ^^ q.1,q.2) := by
  rcases p with ⟨a,b⟩
  rcases q with ⟨c,d⟩
  cases a <;> cases b <;> cases c <;> cases d <;> rfl

theorem composition : Composes pulse := by
  intro p q z
  rw [output,(closed p q).2.1,output p,output q,Bool.xor_assoc]

theorem twice (p q : Cell) : pulse p (pulse p q) = q := by
  rw [output,output]
  cases bit p <;> cases q <;> simp

theorem cancellation : Cancels pulse :=
  fun x y z h => (twice x y).symm.trans ((congrArg (pulse x) h).trans (twice x z))

theorem passive (q : Cell) : Passive pulse q ↔ bit q = false := by
  constructor
  · intro h
    have e := congrArg Prod.fst (h (false,false))
    rw [output] at e
    simpa using e
  intro h z
  rw [output,h]
  simp

theorem inheritance (x e : Cell) : Replica pulse x e ↔ bit e = false :=
  (substrate composition cancellation x e).trans (passive e)

#print axioms substrate
#print axioms exists_stock
#print axioms detached
#print axioms reverse
#print axioms inheritance
end OperationalNetwork.Inquiry.Loom
