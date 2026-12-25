import Init
set_option autoImplicit false

/-! Conditional identification of two poles. Vertices are cases already
assumed to have a binary sign. Neutral or undetermined cases are outside
this graph. An edge reports opposition (true) or agreement (false). A pin
reports an absolute sign. These are assumptions about available evidence.
The existence of an experience is not a conclusion of this construction. -/
namespace UHM.MotiveAnchor

structure Graph (X : Type) where
  edge : X → X → Bool → Prop
  pin : X → Bool → Prop

variable {X : Type}

/-- Recording a comparison in one direction suffices for travel in either
direction. A path accumulates the parity of its opposite-sign edges. -/
inductive Path (G : Graph X) : X → X → Bool → Prop
  | refl (x) : Path G x x false
  | edge {x y b} : G.edge x y b → Path G x y b
  | reverse {x y b} : Path G x y b → Path G y x b
  | append {x y z a b} : Path G x y a → Path G y z b → Path G x z (a ^^ b)

def Linked (G : Graph X) (x y : X) := ∃ b, Path G x y b
def Predict (G : Graph X) (x : X) (b : Bool) :=
  ∃ r a d, G.pin r a ∧ Path G r x d ∧ (a ^^ d) = b
def Reached (G : Graph X) (x : X) := ∃ b, Predict G x b

def relative (p : X → Bool) (x y : X) := p x ^^ p y

def Fits (G : Graph X) (p : X → Bool) :=
  (∀ x y b, G.edge x y b → relative p x y = b) ∧
  (∀ x b, G.pin x b → p x = b)

def Known (G : Graph X) (x : X) :=
  ∀ p q, Fits G p → Fits G q → p x = q x

variable {G : Graph X} {x y z : X} {a b : Bool} {p q : X → Bool}

theorem Linked.refl (G : Graph X) (x : X) : Linked G x x := ⟨_,.refl x⟩

theorem Linked.symm (h : Linked G x y) : Linked G y x := by
  obtain ⟨_,t⟩ := h
  exact ⟨_,t.reverse⟩

theorem Linked.trans (h : Linked G x y) (k : Linked G y z) : Linked G x z := by
  obtain ⟨_,l⟩ := h
  obtain ⟨_,r⟩ := k
  exact ⟨_,l.append r⟩

theorem Reached.transfer (h : Reached G x) (k : Linked G x y) : Reached G y := by
  obtain ⟨_,r,a,d,pin,path,_⟩ := h
  obtain ⟨_,t⟩ := k
  exact ⟨_,r,a,_,pin,path.append t,rfl⟩

theorem anchored (h : G.pin x a) : Reached G x := ⟨_,x,a,_,h,.refl x,rfl⟩

private theorem cancel (a b c : Bool) : ((a ^^ b) ^^ (b ^^ c)) = (a ^^ c) := by
  rw [Bool.xor_assoc,← Bool.xor_assoc b,Bool.xor_self,Bool.false_xor]

theorem Path.read (h : Path G x y b) (hp : Fits G p) : relative p x y = b := by
  induction h with
  | refl x => exact Bool.xor_self _
  | edge e => exact hp.1 _ _ _ e
  | reverse _ ih => exact (Bool.xor_comm _ _).trans ih
  | append _ _ l r =>
    rw [← l,← r]
    exact (cancel _ _ _).symm

theorem Predict.read (h : Predict G x b) (hp : Fits G p) : p x = b := by
  obtain ⟨r,a,d,pin,t,rfl⟩ := h
  rw [← hp.2 _ _ pin,← t.read hp,relative,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]

theorem forced (h : Reached G x) : Known G x := by
  obtain ⟨_,k⟩ := h
  exact fun _ _ hp hq => (k.read hp).trans (k.read hq).symm

/-- The freedom is exactly one common orientation per component,
fixed to the identity throughout every component with an anchor. -/
def Mask (G : Graph X) (m : X → Bool) :=
  (∀ x y, Linked G x y → m x = m y) ∧ (∀ x, Reached G x → m x = false)

def change (p m : X → Bool) (x : X) := p x ^^ m x

private theorem exchange (a b c d : Bool) :
    ((a ^^ b) ^^ (c ^^ d)) = ((a ^^ c) ^^ (b ^^ d)) := by
  rw [← Bool.xor_assoc, Bool.xor_right_comm a b c, Bool.xor_assoc]

theorem difference (hp : Fits G p) (hq : Fits G q) : Mask G (change p q) := by
  constructor
  · rintro i j ⟨b,t⟩
    apply Bool.xor_left_inj (z := change p q j) |>.mp
    rw [Bool.xor_self,change,change,exchange]
    change (relative p i j ^^ relative q i j) = false
    rw [t.read hp,t.read hq,Bool.xor_self]
  intro i r
  rw [change,forced r p q hp hq,Bool.xor_self]

theorem reorient (hp : Fits G p) (hm : Mask G q) : Fits G (change p q) := by
  constructor
  · intro i j d e
    rw [relative,change,change,exchange,hm.1 i j ⟨d,.edge e⟩,Bool.xor_self,Bool.xor_false]
    exact hp.1 _ _ _ e
  intro i b h
  rw [change,hm.2 _ (anchored h),Bool.xor_false,hp.2 _ _ h]

theorem classify (hp : Fits G p) (q : X → Bool) :
    Fits G q ↔ ∃ m, Mask G m ∧ q = change p m ∧ ∀ n, q = change p n → n = m := by
  constructor
  · intro hq
    refine ⟨change p q,difference hp hq,?_,?_⟩
    · funext i
      rw [change,change,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
    intro n h
    funext i
    rw [h,change,change,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
  rintro ⟨m,h,rfl,_⟩
  exact reorient hp h

/-- Flip only the specified component. This operation needs a test
for membership of that component, even on an infinite graph. -/
theorem isolate (hp : Fits G p) (x : X) [DecidablePred (Linked G x)]
    (free : ¬ Reached G x) :
    ∃ q, Fits G q ∧ ∀ y, q y = if Linked G x y then !(p y) else p y := by
  let m := fun y => decide (Linked G x y)
  have hm : Mask G m := by
    constructor
    · intro i j link
      exact decide_eq_decide.mpr ⟨fun h => h.trans link,fun h => h.trans link.symm⟩
    intro i r
    exact decide_eq_false (fun h => free (r.transfer h.symm))
  refine ⟨_,reorient hp hm,fun y => ?_⟩
  by_cases k : Linked G x y <;> simp only [change,m,k,decide_true,decide_false,
    ite_true,ite_false,Bool.xor_true,Bool.xor_false]

/-- Invert every unanchored component at once. No representative
selection and no test of pairwise connectivity are required here. -/
theorem identified (hp : Fits G p) (x : X) [DecidablePred (Reached G)] :
    Known G x ↔ Reached G x := by
  refine ⟨fun known => ?_,forced⟩
  let m := fun i => !(decide (Reached G i))
  have hm : Mask G m := by
    constructor
    · intro i j h
      exact congrArg Bool.not (decide_eq_decide.mpr
        ⟨fun r => r.transfer h,fun r => r.transfer h.symm⟩)
    intro i r
    simp only [m,decide_eq_true r,Bool.not_true]
  by_cases r : Reached G x
  · exact r
  have e := (known _ _ hp (reorient hp hm)).symm
  simp only [change,m,decide_eq_false r,Bool.not_false,Bool.xor_true,Bool.not_eq_self] at e

theorem component (hp : Fits G p) (x : X) [DecidablePred (Reached G)] :
    (∀ y, Linked G x y → Known G y) ↔ ∃ r a, G.pin r a ∧ Linked G r x := by
  constructor
  · intro all
    obtain ⟨_,r,a,b,pin,t,_⟩ := (identified hp x).mp (all x (.refl G x))
    exact ⟨r,a,pin,b,t⟩
  rintro ⟨r,a,pin,t⟩ y k
  exact forced ((anchored pin).transfer (t.trans k))

/-- The decoder receives *all* pairwise comparisons, including pairs
outside the graph, and an arbitrary further record. Invariance of that
record under the inversion is an explicit hypothesis. -/
theorem noDecoder {D : Type} (hp : Fits G p) (free : ∀ i b, ¬ G.pin i b) (x : X)
    (data : (X → Bool) → D) (stable : data (fun i => !(p i)) = data p) :
    ¬ ∃ read : D → (X → X → Bool) → Bool,
      ∀ q, Fits G q → read (data q) (relative q) = q x := by
  let q := fun i => !(p i)
  have same : relative q = relative p := by
    funext i j
    exact Bool.not_xor_not _ _
  have hq : Fits G q := by
    unfold Fits
    rw [same]
    exact ⟨hp.1,fun i b h => False.elim (free i b h)⟩
  rintro ⟨read,correct⟩
  have e := correct q hq
  rw [same,show data q = data p from stable,correct p hp] at e
  exact (Bool.not_eq_self _).mp e.symm

/-- Either a closed walk changes its starting sign, or two routes
from absolute observations assign opposite signs to a single vertex. -/
def Conflict (G : Graph X) :=
  (∃ i, Path G i i true) ∨ ∃ i, Predict G i false ∧ Predict G i true

theorem sound (hp : Fits G p) : ¬ Conflict G := by
  rintro (⟨i,h⟩|⟨i,l,r⟩)
  · exact Bool.false_ne_true ((Bool.xor_self (p i)).symm.trans (h.read hp))
  exact Bool.false_ne_true ((l.read hp).symm.trans (r.read hp))

theorem routes (ok : ¬ Conflict G) (l : Path G x y a) (r : Path G x y b) : a = b := by
  cases a <;> cases b
  · rfl
  · exact False.elim (ok (.inl ⟨x,l.append r.reverse⟩))
  · exact False.elim (ok (.inl ⟨x,l.append r.reverse⟩))
  rfl

private theorem pathBit (ok : ¬ Conflict G) (t : Path G x y a)
    [Decidable (Path G x y true)] : decide (Path G x y true) = a := by
  cases a with
  | true => exact decide_eq_true t
  | false => exact decide_eq_false (fun h => Bool.false_ne_true (routes ok t h))

private theorem pinBit (ok : ¬ Conflict G) (t : Predict G x a)
    [Decidable (Predict G x true)] : decide (Predict G x true) = a := by
  cases a with
  | true => exact decide_eq_true t
  | false => exact decide_eq_false (fun h => ok (.inr ⟨x,t,h⟩))

/-- A root shared by its component is supplied explicitly. A root
receives the negative bit unless forced to true. This convention
produces a witness without making a free orientation identifiable. -/
def label (G : Graph X) (root : X → X)
    [DecidableRel (fun i j => Path G i j true)]
    [DecidablePred (fun i => Predict G i true)] (i : X) :=
  decide (Predict G (root i) true) ^^ decide (Path G (root i) i true)

theorem consistency (G : Graph X) (root : X → X)
    (span : ∀ i, Linked G (root i) i)
    (common : ∀ i j, Linked G i j → root i = root j)
    [DecidableRel (fun i j => Path G i j true)]
    [DecidablePred (fun i => Predict G i true)] :
    (∃ p, Fits G p) ↔ ¬ Conflict G := by
  refine ⟨fun ⟨_,h⟩ => sound h,fun ok => ⟨label G root,?_,?_⟩⟩
  · intro i j b h
    obtain ⟨a,t⟩ := span i
    have u := t.append (.edge h)
    rw [relative,label,label,← common i j ⟨_,.edge h⟩,pathBit ok t,pathBit ok u,
      exchange,Bool.xor_self,Bool.false_xor,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
  intro i b h
  obtain ⟨a,t⟩ := span i
  have u : Predict G (root i) (b ^^ a) := ⟨i,b,a,h,t.reverse,rfl⟩
  rw [label,pinBit ok u,pathBit ok t,Bool.xor_assoc,Bool.xor_self,Bool.xor_false]

/-! On a finite graph the raw comparisons and pins suffice. Track path
parity by doubling the vertices, then admit intermediate vertices one
at a time. This works also when opposite paths coexist. -/

private def via (G : Graph X) : List (X × Bool) → X × Bool → X × Bool → Prop
  | [], i, j => i = j ∨ G.edge i.1 j.1 (i.2 ^^ j.2) ∨ G.edge j.1 i.1 (j.2 ^^ i.2)
  | v::vs, i, j => via G vs i j ∨ (via G vs i v ∧ via G vs v j)

private theorem join {vs : List (X × Bool)} {i j k : X × Bool} (mem : j ∈ vs)
    (l : via G vs i j) (r : via G vs j k) : via G vs i k := by
  induction vs generalizing i k with
  | nil => contradiction
  | cons v vs ih =>
    rw [via] at l r ⊢
    rcases List.mem_cons.mp mem with eq|inTail
    · subst v
      exact .inr ⟨l.elim id And.left,r.elim id And.right⟩
    rcases l with a|⟨a,b⟩ <;> rcases r with c|⟨c,d⟩
    · exact .inl (ih inTail a c)
    · exact .inr ⟨ih inTail a c,d⟩
    · exact .inr ⟨a,ih inTail b c⟩
    exact .inr ⟨a,d⟩

private theorem back {vs : List (X × Bool)} {i j : X × Bool}
    (h : via G vs i j) : via G vs j i := by
  induction vs generalizing i j with
  | nil =>
    rw [via] at h ⊢
    exact h.imp Eq.symm Or.symm
  | cons v vs ih =>
    rw [via] at h ⊢
    exact h.imp ih (fun e => ⟨ih e.2,ih e.1⟩)

private theorem direct {i j : X × Bool} (vs : List (X × Bool))
    (h : via G [] i j) : via G vs i j := by
  induction vs with
  | nil => exact h
  | cons _ _ ih => exact .inl ih

private theorem liftPath {vs : List (X × Bool)} (all : ∀ i, i ∈ vs)
    (h : Path G x y b) (a : Bool) : via G vs (x,a) (y,a ^^ b) := by
  induction h generalizing a with
  | refl x =>
    rw [Bool.xor_false]
    exact direct vs (.inl rfl)
  | @edge x y b e =>
    apply direct vs
    right
    left
    change G.edge x y (a ^^ (a ^^ b))
    rwa [← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
  | @reverse x y b _ ih =>
    have t := back (ih (a ^^ b))
    rwa [Bool.xor_assoc,Bool.xor_self,Bool.xor_false] at t
  | append _ _ l r =>
    rw [← Bool.xor_assoc]
    exact join (all _) (l a) (r _)

private theorem lowerPath {vs : List (X × Bool)} {i j : X × Bool} (h : via G vs i j) :
    Path G i.1 j.1 (i.2 ^^ j.2) := by
  induction vs generalizing i j with
  | nil =>
    rw [via] at h
    rcases h with rfl|e|e
    · rw [Bool.xor_self]; exact .refl _
    · exact .edge e
    rw [Bool.xor_comm]
    exact .reverse (.edge e)
  | cons v vs ih =>
    rw [via] at h
    rcases h with h|⟨l,r⟩
    · exact ih h
    exact cancel _ _ _ ▸ (ih l).append (ih r)

private def finiteAny (xs : List X) (covers : ∀ i, i ∈ xs) (P : X → Prop)
    [DecidablePred P] : Decidable (∃ i, P i) :=
  decidable_of_iff (∃ i ∈ xs, P i)
    ⟨fun ⟨i,_,h⟩ => ⟨i,h⟩,fun ⟨i,h⟩ => ⟨i,covers i,h⟩⟩

private theorem representatives (G : Graph X) (xs : List X) (covers : ∀ i, i ∈ xs)
    [DecidableRel (Linked G)] :
    ∃ root : X → X, (∀ i, Linked G (root i) i) ∧ ∀ i j, Linked G i j → root i = root j := by
  let key := fun i j => decide (Linked G j i)
  have found (i : X) : ∃ r, xs.find? (key i) = some r ∧ Linked G r i := by
    cases h : xs.find? (key i) with
    | none =>
      exact False.elim ((List.find?_eq_none.mp h i (covers i)) (decide_eq_true (.refl G i)))
    | some r =>
      have yes := List.find?_some h
      exact ⟨r,rfl,of_decide_eq_true yes⟩
  refine ⟨fun i => (xs.find? (key i)).getD i,?_,?_⟩
  · intro i
    obtain ⟨r,e,h⟩ := found i
    dsimp only
    rw [e]
    exact h
  intro i j h
  have eq : key i = key j := by
    funext r
    exact decide_eq_decide.mpr ⟨fun k => k.trans h,fun k => k.trans h.symm⟩
  obtain ⟨r,e,_⟩ := found j
  dsimp only
  rw [eq,e]
  rfl

section Finite
variable (G : Graph X) [DecidableEq X] [∀ i j b, Decidable (G.edge i j b)]

private def viaDec : (vs : List (X × Bool)) → ∀ i j, Decidable (via G vs i j)
  | [], i, j => by unfold via; infer_instance
  | v::vs, i, j => by
    letI := viaDec vs i j
    letI := viaDec vs i v
    letI := viaDec vs v j
    rw [via]
    infer_instance

variable (xs : List X) (covers : ∀ i, i ∈ xs)
include covers

def finitePath (x y : X) (b : Bool) : Decidable (Path G x y b) := by
  let vs := xs.flatMap fun i => [(i,false),(i,true)]
  have all : ∀ v, v ∈ vs := by
    rintro ⟨i,c⟩
    exact List.mem_flatMap.mpr ⟨i,covers i,by cases c <;> simp⟩
  letI := viaDec G vs (x,false) (y,b)
  apply decidable_of_iff (via G vs (x,false) (y,b))
  constructor
  · intro h
    have k : Path G x y (false ^^ b) := lowerPath h
    rwa [Bool.false_xor] at k
  intro k
  have h := liftPath all k false
  rwa [Bool.false_xor] at h

variable [∀ i b, Decidable (G.pin i b)]

def finitePredict (i : X) (b : Bool) : Decidable (Predict G i b) := by
  letI := finitePath G xs covers
  exact finiteAny xs covers (fun r => ∃ a d, G.pin r a ∧ Path G r i d ∧ (a ^^ d) = b)

def finiteConflict : Decidable (Conflict G) := by
  letI := finitePath G xs covers
  letI := finitePredict G xs covers
  letI := finiteAny xs covers (fun i => Path G i i true)
  letI := finiteAny xs covers (fun i => Predict G i false ∧ Predict G i true)
  unfold Conflict
  infer_instance

/-- On a finite list covering the vertices no path oracle, orientation
choice or anchor reachability decision needs to be supplied. -/
theorem finite :
    (Conflict G ∨ ∃ p, Fits G p) ∧
    (∀ p, Fits G p → ∀ i, Known G i ↔ Reached G i) := by
  letI := finitePath G xs covers
  letI : DecidableRel (Linked G) := fun i j => by unfold Linked; infer_instance
  letI := finitePredict G xs covers
  letI : DecidablePred (Reached G) := fun i => by unfold Reached; infer_instance
  letI := finiteConflict G xs covers
  refine ⟨?_,fun _ hp i => identified hp i⟩
  by_cases c : Conflict G
  · exact .inl c
  obtain ⟨root,span,common⟩ := representatives G xs covers
  exact .inr ((consistency G root span common).mpr c)

end Finite
end UHM.MotiveAnchor
