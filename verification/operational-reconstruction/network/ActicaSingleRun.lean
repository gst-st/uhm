import ActicaTrials
import ActicaResolutionCases
set_option autoImplicit false

/-! Distinguishing a pair on fresh preparations differs from
identifying an unknown state along a single adaptive trajectory. -/
namespace OperationalNetwork.Actica.SingleRun
variable {A B C : Type}

/-- A decision tree can retain the whole transcript in its branch.
None feeds the current state to itself. A leaf may read once more. -/
inductive Plan (A B C : Type) where
  | done (answer : B → C)
  | query (choose : B → Option A) (next : B → Plan A B C)

def answer (G : Arena A) (r : A → B) : Plan A B C → A → C
  | .done f,x => f (r x)
  | .query choose next,x =>
    let b := r x
    let y := match choose b with
      | some a => G.mul a x
      | none => G.mul x x
    answer G r (next b) y

/-- If each readout class contains a pair that coalesces under
self-application, no single run can identify every state. -/
theorem collision [DecidableEq A] {G : Arena A} {r : A → B}
    (stable : Stable G r) (blocked : ∀ u, ∃ x y, r x = r u ∧ r y = r u ∧
        x ≠ y ∧ G.mul x x = G.mul y y) (p : Plan A B C) (u : A) :
    ∃ x y, r x = r u ∧ r y = r u ∧ x ≠ y ∧ answer G r p x = answer G r p y := by
  induction p generalizing u with
  | done f =>
    obtain ⟨x,y,h,k,ne,_⟩ := blocked u
    exact ⟨x,y,h,k,ne,congrArg f (h.trans k.symm)⟩
  | query choose next ih =>
    cases c : choose (r u) with
    | none =>
      obtain ⟨x,y,h,k,ne,same⟩ := blocked u
      exact ⟨x,y,h,k,ne,by simp only [answer,h,k,c,same]⟩
    | some a =>
      obtain ⟨x,y,h,k,ne,same⟩ := ih (r u) (G.mul a u)
      have back (z : A) (e : r z = r (G.mul a u)) : r (G.mul (G.rev a) z) = r u := by
        have t := stable (G.rev a) _ _ e
        rwa [G.cancel] at t
      refine ⟨_,_,back x h,back y k,fun j => ne (G.sameLeft j),?_⟩
      simp only [answer,back x h,back y k,c,G.restore,same]

/-- A single calibrated destination for all classes is enough.
The controller chooses its prefix from the current reading alone. -/
def sharp (G : Arena A) (r : A → B) (t : A) :=
  ∀ x y, r x = r t → r y = r t → r (G.mul x x) = r (G.mul y y) → x = y

def two (m : B → A) : Plan A B (B × B) :=
  .query (fun b => some (m b)) fun b => .query (fun _ => none) fun _ => .done fun c => (b,c)

theorem sharpIff [DecidableEq A] [DecidableEq B] {G : Arena A} {r : A → B}
    (stable : Stable G r) :
    (∃ t, sharp G r t) ↔ ∃ m, Function.Injective (answer G r (two m)) := by
  constructor
  · rintro ⟨t,ok⟩
    let rep := fun b => (G.names.find? fun x => decide (r x = b)).getD G.e
    have read (x : A) : r (rep (r x)) = r x := by
      have hit : (G.names.find? fun y => decide (r y = r x)).isSome :=
        List.find?_isSome.mpr ⟨x,G.full _,decide_eq_true rfl⟩
      have h := List.find?_some (Option.some_get hit).symm
      unfold rep
      rw [← Option.some_get hit]
      exact of_decide_eq_true h
    let m := fun b => G.mul t (G.rev (rep b))
    have atT (x : A) : r (G.mul (m (r x)) x) = r t := by
      have h := stable (m (r x)) _ _ (read x).symm
      unfold m at h
      rwa [G.assoc t _ (rep _),G.undo,G.right] at h
    refine ⟨m,?_⟩
    intro x y h
    have same : r x = r y := congrArg Prod.fst h
    have eq := ok _ _ (atT x) (atT y) (congrArg Prod.snd h)
    rw [same] at eq
    exact G.sameLeft eq
  rintro ⟨m,inj⟩
  let a := m (r G.e)
  refine ⟨a,?_⟩
  intro x y hx hy sq
  have back (z : A) (h : r z = r a) : r (G.mul (G.rev a) z) = r G.e := by
    have k := stable (G.rev a) _ _ h
    rwa [G.undo] at k
  apply G.sameLeft (a := G.rev a)
  apply inj
  simp only [two,answer,back x hx,back y hy]
  change (_, r (G.mul (G.mul a (G.mul (G.rev a) x)) (G.mul a (G.mul (G.rev a) x)))) =
    (_, r (G.mul (G.mul a (G.mul (G.rev a) y)) (G.mul a (G.mul (G.rev a) y))))
  rw [G.restore,G.restore,sq]

/-- A bound on each branch. The number of ordinary actions and the
shape of the tree are unrestricted. -/
def budget : Plan A B C → Nat → Prop
  | .done _,_ => True
  | .query choose next,n => ∀ b, match choose b with
    | none => 0 < n ∧ budget (next b) (n - 1)
    | some _ => budget (next b) n

theorem noSelf {G : Arena A} {r : A → B} (stable : Stable G r)
    (p : Plan A B C) (h : budget p 0) {x y : A} (same : r x = r y) :
    answer G r p x = answer G r p y := by
  induction p generalizing x y with
  | done f => exact congrArg f same
  | query choose next ih =>
    have ok := h (r y)
    cases k : choose (r y) with
    | none =>
      rw [k] at ok
      exact False.elim (Nat.lt_irrefl _ ok.1)
    | some a =>
      rw [k] at ok
      simp only [answer,same,k]
      exact ih _ ok (stable a _ _ same)

theorem necessary [DecidableEq A] {G : Arena A} {r : A → B} (stable : Stable G r)
    (p : Plan A B C) (h : budget p 1) (u : A)
    (ok : ∀ x y, r x = r u → r y = r u → answer G r p x = answer G r p y → x = y) :
    ∃ t, sharp G r t := by
  induction p generalizing u with
  | done f =>
    exact ⟨u,fun x y hx hy _ => ok x y hx hy (congrArg f (hx.trans hy.symm))⟩
  | query choose next ih =>
    have allowed := h (r u)
    cases k : choose (r u) with
    | none =>
      rw [k] at allowed
      refine ⟨u,?_⟩
      intro x y hx hy same
      apply ok x y hx hy
      simp only [answer,hx,hy,k]
      exact noSelf stable _ allowed.2 same
    | some a =>
      rw [k] at allowed
      apply ih (r u) allowed (G.mul a u)
      intro x y hx hy same
      have back (z : A) (e : r z = r (G.mul a u)) : r (G.mul (G.rev a) z) = r u := by
        have t := stable (G.rev a) _ _ e
        rwa [G.cancel] at t
      apply G.sameLeft (a := G.rev a)
      apply ok _ _ (back x hx) (back y hy)
      simp only [answer,back x hx,back y hy,k,G.restore,same]

theorem optimal [DecidableEq A] [DecidableEq B] {G : Arena A} {r : A → B}
    (stable : Stable G r) :
    (∃ t, sharp G r t) ↔ ∃ (D : Type) (p : Plan A B D),
      budget p 1 ∧ Function.Injective (answer G r p) := by
  constructor
  · intro h
    obtain ⟨m,inj⟩ := (sharpIff stable).mp h
    exact ⟨B × B,two m,fun _ _ => ⟨Nat.zero_lt_one,True.intro⟩,inj⟩
  rintro ⟨D,p,b,inj⟩
  exact necessary stable p b G.e fun _ _ _ _ eq => inj eq

#print axioms optimal

theorem squarePlan :
    Function.Injective (answer SquareMotion.G Prod.snd (two fun j => (false,1-j))) := by
  rintro ⟨a,i⟩ ⟨b,j⟩
  revert a i b j
  decide

#print axioms sharpIff
#print axioms squarePlan

namespace Four
abbrev P := Fin 4

def row (a b c d : P) (i : P) : P :=
  if i = 0 then a else if i = 1 then b else if i = 2 then c else d

def tables : List (P → P) :=
  let l := List.finRange 4
  l.flatMap fun a => l.flatMap fun b => l.flatMap fun c => l.map fun d => row a b c d

theorem listed (f : P → P) : f ∈ tables := by
  refine List.mem_flatMap.mpr ⟨f 0,List.mem_finRange _,List.mem_flatMap.mpr
    ⟨f 1,List.mem_finRange _,List.mem_flatMap.mpr
    ⟨f 2,List.mem_finRange _,List.mem_map.mpr ⟨f 3,List.mem_finRange _,?_⟩⟩⟩⟩
  funext i
  simp only [row]
  split
  · subst i; rfl
  split
  · subst i; rfl
  split
  · subst i; rfl
  rename_i a b c
  have h := (by decide : ∀ j : P, j ≠ 0 → j ≠ 1 → j ≠ 2 → j = 3) i a b c
  rw [h]

def Good (f : P → P) := ∃ g ∈ tables, ∀ i, g (f i) = i ∧ f (g i) = i
instance (f : P → P) : Decidable (Good f) := by unfold Good; infer_instance
abbrev Perm := { f : P → P // Good f }

instance : DecidableEq Perm := fun x y =>
  decidable_of_iff (∀ i, x.val i = y.val i)
    ⟨fun h => Subtype.ext (funext h),fun h _ => by rw [h]⟩

def mul (a b : Perm) : Perm :=
  ⟨fun i => a.val (b.val i),by
    obtain ⟨f,_,h⟩ := a.property
    obtain ⟨g,_,k⟩ := b.property
    refine ⟨fun i => g (f i),listed _,fun i => ?_⟩
    dsimp only
    exact ⟨by rw [(h _).1,(k _).1],by rw [(k _).2,(h _).2]⟩⟩

def G : Arena Perm where
  names := (tables.filter fun f => decide (Good f)).attachWith Good
    (fun _ h => of_decide_eq_true (List.mem_filter.mp h).2)
  full p := (List.mem_attachWith _ p).mpr
    (List.mem_filter.mpr ⟨listed _,decide_eq_true p.property⟩)
  e := ⟨id,id,listed _,fun _ => ⟨rfl,rfl⟩⟩
  mul := mul
  left _ := Subtype.ext rfl
  right _ := Subtype.ext rfl
  assoc _ _ _ := Subtype.ext rfl
  access p := by
    obtain ⟨g,_,h⟩ := p.property
    exact ⟨⟨g,p.val,listed _,fun i => (h i).symm⟩,Subtype.ext (funext fun i => (h i).1)⟩

def read (p : Perm) := p.val 0

theorem stable : Stable G read := fun a _ _ e => congrArg a.val e

def swap (a b i : P) := if i = a then b else if i = b then a else i

theorem twice : ∀ a b i, swap a b (swap a b i) = i := by decide

def inv (f : P → P) (h : ∀ i, f (f i) = i) : Perm :=
  ⟨f,f,listed _,fun i => ⟨h i,h i⟩⟩

def flip (a b : P) := inv (swap a b) (twice a b)

theorem order : Trial.Detects G read := ⟨flip 0 1,flip 0 2,G.e,by decide⟩

/-- With a fresh preparation, choose the prefix sending the known
image of zero to the desired argument and undo it on the answer. -/
theorem fresh (x y : Perm) : Trial.separate G read x y = none ↔ x = y := by
  rw [Trial.noneIff,← Trial.stableBound stable]
  refine ⟨?_,fun e => by subst y; exact ⟨rfl,fun _ => rfl⟩⟩
  rintro ⟨tie,all⟩
  apply Subtype.ext
  funext i
  let s := swap (read x) i
  have h : s (x.val 0) = i := by simp [s,read,swap]
  have k : s (y.val 0) = i := (congrArg s tie.symm).trans h
  have p : s (x.val (s (x.val 0))) = s (y.val (s (y.val 0))) := all (flip (read x) i)
  rw [h,k] at p
  have q := congrArg s p
  unfold s at q
  rwa [twice,twice] at q

def other (j : P) : P → P :=
  if j = 0 then row 0 2 1 3 else if j = 1 then row 1 0 3 2
  else if j = 2 then row 2 3 0 1 else row 3 2 1 0

theorem square : ∀ j i, other j (other j i) = i := by decide

theorem blocked (u : Perm) : ∃ x y, read x = read u ∧ read y = read u ∧
    x ≠ y ∧ G.mul x x = G.mul y y := by
  let j := read u
  refine ⟨flip 0 j,inv (other j) (square j),(by decide : ∀ i, swap 0 i 0 = i) j,
    (by decide : ∀ i, other i 0 = i) j,?_,?_⟩
  · intro h
    exact (by decide : ∀ i, ∃ k, swap 0 i k ≠ other i k) j |>.elim
      fun k diff => diff (congrFun (congrArg Subtype.val h) k)
  exact Subtype.ext (funext fun i => (twice 0 j i).trans (square j i).symm)

theorem oneRun (p : Plan Perm P C) : ¬ Function.Injective (answer G read p) := by
  obtain ⟨_,_,_,_,ne,same⟩ := collision stable blocked p G.e
  exact fun inj => ne (inj same)

#print axioms fresh
#print axioms oneRun
end Four
end OperationalNetwork.Actica.SingleRun
