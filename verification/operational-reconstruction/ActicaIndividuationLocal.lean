import Init
set_option autoImplicit false

/-! An addressed transition must preserve the other memory. Even then,
its own next value might depend on that memory. Test the latter by
varying the other memory at fixed local input and local state. -/
namespace UHM.IndividuationLocal

abbrev Channel (I X : Type) := I → X × X → X × X
variable {I X : Type}

def left (f : I → X → X) (u : I) (p : X × X) := (f u p.1,p.2)
def right (g : I → X → X) (u : I) (p : X × X) := (p.1,g u p.2)

def Frames (L R : Channel I X) :=
  (∀ u p, (L u p).2 = p.2) ∧ (∀ u p, (R u p).1 = p.1)

def Own (L R : Channel I X) :=
  (∀ u p q, p.1 = q.1 → (L u p).1 = (L u q).1) ∧
  (∀ u p q, p.2 = q.2 → (R u p).2 = (R u q).2)

def Autonomous (L R : Channel I X) := Frames L R ∧ Own L R

def Commutes (L R : Channel I X) :=
  ∀ u v p, L u (R v p) = R v (L u p)

theorem localPair (f g : I → X → X) : Autonomous (left f) (right g) :=
  ⟨⟨fun _ _ => rfl,fun _ _ => rfl⟩,
   ⟨fun u _ _ h => congrArg (f u) h,fun u _ _ h => congrArg (g u) h⟩⟩

variable {L R : Channel I X}

/-- Reading the transition on the diagonal determines the only possible
local rule. This construction does not require a default memory. -/
theorem factor (h : Autonomous L R) :
    L = left (fun u x => (L u (x,x)).1) ∧ R = right (fun u x => (R u (x,x)).2) := by
  constructor
  · funext u p
    exact Prod.ext (h.2.1 u p (p.1,p.1) rfl) (h.1.1 u p)
  funext u p
  exact Prod.ext (h.1.2 u p) (h.2.2 u p (p.2,p.2) rfl)

theorem criterion (L R : Channel I X) :
    Autonomous L R ↔ ∃ f g : I → X → X, L = left f ∧ R = right g := by
  refine ⟨fun h => ⟨_,_,factor h⟩,?_⟩
  rintro ⟨f,g,rfl,rfl⟩
  exact localPair f g

theorem commute (f g : I → X → X) (u v : I) (p : X × X) :
    left f u (right g v p) = right g v (left f u p) := rfl

theorem Autonomous.commutes (h : Autonomous L R) : Commutes L R := by
  obtain ⟨f,g,rfl,rfl⟩ := (criterion _ _).mp h
  exact commute f g

def drive (f : I → X → X) : List I → X → X
  | [], x => x
  | a::w, x => drive f w (f a x)

/-- The tag only schedules the recipient. Each recipient sees its
own subsequence in the original order. -/
def project (i : Bool) : List (Bool × I) → List I
  | [] => []
  | (j,u)::w => if i == j then u :: project i w else project i w

def run (L R : Channel I X) : List (Bool × I) → X × X → X × X
  | [], p => p
  | (false,u)::w, p => run L R w (L u p)
  | (true,u)::w, p => run L R w (R u p)

theorem projection (f g : I → X → X) (w : List (Bool × I)) (p : X × X) :
    run (left f) (right g) w p =
      (drive f (project false w) p.1,drive g (project true w) p.2) := by
  induction w generalizing p with
  | nil => rfl
  | cons a w ih =>
    rcases a with ⟨_|_,u⟩
    · exact ih (left f u p)
    exact ih (right g u p)

theorem interleave (h : Autonomous L R) (w z : List (Bool × I))
    (l : project false w = project false z) (r : project true w = project true z) (p : X × X) :
    run L R w p = run L R z p := by
  obtain ⟨f,g,rfl,rfl⟩ := (criterion _ _).mp h
  rw [projection,projection,l,r]

/-- Equal input histories suffice for equality at the endpoint, even
if the two actors were scheduled at different times. -/
theorem diagonal (f : I → X → X) (w : List (Bool × I))
    (same : project false w = project true w) (x : X) :
    (run (left f) (right f) w (x,x)).1 = (run (left f) (right f) w (x,x)).2 := by
  rw [projection,same]

theorem synchronized (f : I → X → X) (us : List I) (x : X) :
    drive (fun u => right f u ∘ left f u) us (x,x) = (drive f us x,drive f us x) := by
  induction us generalizing x with
  | nil => rfl
  | cons u us ih => exact ih (f u x)

private theorem slide (c : Commutes L R) (u : I) (vs : List I) (p : X × X) :
    L u (drive R vs p) = drive R vs (L u p) := by
  induction vs generalizing p with
  | nil => rfl
  | cons v vs ih => rw [drive,drive,ih,c u v]

private theorem flip (c : Commutes L R) : Commutes R L :=
  fun u v p => (c v u p).symm

/-- Commutation alone permits regrouping, before any inference about
which inputs each side actually depends on. -/
theorem regroup (c : Commutes L R) (w : List (Bool × I)) (p : X × X) :
    run L R w p = drive R (project true w) (drive L (project false w) p) ∧
    run L R w p = drive L (project false w) (drive R (project true w) p) := by
  induction w generalizing p with
  | nil => exact ⟨rfl,rfl⟩
  | cons a w ih =>
    rcases a with ⟨_|_,u⟩
    · obtain ⟨l,r⟩ := ih (L u p)
      exact ⟨l,r.trans (congrArg (drive L (project false w)) (slide c u _ p).symm)⟩
    obtain ⟨l,r⟩ := ih (R u p)
    exact ⟨l.trans (congrArg (drive R (project true w)) (slide (flip c) u _ p).symm),r⟩

private theorem keep (h : Frames L R) (w : List I) (p : X × X) :
    (drive L w p).2 = p.2 ∧ (drive R w p).1 = p.1 := by
  induction w generalizing p with
  | nil => exact ⟨rfl,rfl⟩
  | cons u w ih =>
    exact ⟨(ih (L u p)).1.trans (h.1 u p),(ih (R u p)).2.trans (h.2 u p)⟩

/-- On the orbit of one preparation, commutation and preservation
make the peer's current memory dispensable. Its *initial* value can
still matter across preparations. -/
theorem fixedPeer (h : Frames L R) (c : Commutes L R) (o : X × X)
    (w : List (Bool × I)) (u : I) :
    let p := run L R w o
    (L u p).1 = (L u (p.1,o.2)).1 ∧ (R u p).2 = (R u (o.1,p.2)).2 := by
  obtain ⟨l,r⟩ := regroup c w o
  constructor
  · rw [l,slide c,(keep h _ _).2,(keep h _ _).2,← (keep h (project false w) o).1]
  rw [r,slide (flip c),(keep h _ _).1,(keep h _ _).1,← (keep h (project true w) o).2]

def Complete (L R : Channel I X) (o : X × X) := ∀ p, ∃ w, run L R w o = p

theorem reachableCriterion (h : Frames L R) {o : X × X} (all : Complete L R o) :
    Autonomous L R ↔ Commutes L R := by
  refine ⟨Autonomous.commutes,fun c => ⟨h,?_,?_⟩⟩
  · intro u p q same
    obtain ⟨w,rfl⟩ := all p
    obtain ⟨z,rfl⟩ := all q
    rw [(fixedPeer h c o w u).1,(fixedPeer h c o z u).1,same]
  intro u p q same
  obtain ⟨w,rfl⟩ := all p
  obtain ⟨z,rfl⟩ := all q
  rw [(fixedPeer h c o w u).2,(fixedPeer h c o z u).2,same]

/-! Three controls for the three hypotheses. -/

namespace Hidden

/-- Each side can write either visible bit, or request the fixed bit
of its peer. No program changes either fixed bit. -/
abbrev Cell := Bool × Bool

def first : Channel (Option Bool) Cell :=
  fun u p => ((p.1.1,u.getD p.2.1),p.2)

def second : Channel (Option Bool) Cell :=
  fun v p => (p.1,(p.2.1,v.getD p.1.1))

theorem obstruction :
    Frames first second ∧ Commutes first second ∧
    (∀ (a b : Bool) (p : Cell × Cell),
      run first second [(false,some a),(true,some b)] p = ((p.1.1,a),(p.2.1,b))) ∧
    ¬ Autonomous first second ∧ ∀ o, ¬ Complete first second o := by
  have frame : Frames first second := ⟨fun _ _ => rfl,fun _ _ => rfl⟩
  have comm : Commutes first second := fun _ _ _ => rfl
  have no : ¬ Autonomous first second := by
    intro h
    have e := h.2.1 none ((false,false),(false,false)) ((false,false),(true,false)) rfl
    exact Bool.false_ne_true (congrArg Prod.snd e)
  exact ⟨frame,comm,fun _ _ _ => rfl,no,
    fun _ all => no ((reachableCriterion frame all).mpr comm)⟩

end Hidden

namespace Exposed

/-- Here even the queried memory is writable. Absolute writes provide
independent control from every start. A copy request still reads the
peer, now with a detectable dependence on the order of actions. -/
def first : Channel (Option Bool) Bool := fun u p => (u.getD p.2,p.2)
def second : Channel (Option Bool) Bool := fun v p => (p.1,v.getD p.1)

theorem obstruction :
    Frames first second ∧
    (∀ a p, first (some a) p = (a,p.2) ∧ second (some a) p = (p.1,a)) ∧
    (∀ o, Complete first second o) ∧ ¬ Commutes first second ∧
    ¬ Autonomous first second := by
  have no : ¬ Commutes first second := by
    intro h
    exact Bool.false_ne_true (congrArg Prod.fst (h none (some false) (false,true)))
  exact ⟨⟨fun _ _ => rfl,fun _ _ => rfl⟩,fun _ _ => ⟨rfl,rfl⟩,
    fun _ p => ⟨[(false,some p.1),(true,some p.2)],rfl⟩,no,fun h => no h.commutes⟩

end Exposed

namespace Coupled

/-- Each pulse flips the addressed place and can also flip its peer.
All changes commute. The two endpoint effects of arbitrary programs
can be combined by one uniform program, despite the immediate spill. -/
def change (a b : Bool) (p : Bool × Bool) := (p.1 ^^ a,p.2 ^^ b)
def first : Channel Bool Bool := fun u => change true u
def second : Channel Bool Bool := fun v => change v true

private theorem shape (w : List (Bool × Bool)) :
    ∃ a b, ∀ p, run first second w p = change a b p := by
  induction w with
  | nil => exact ⟨false,false,fun p => by simp [run,change]⟩
  | cons e w ih =>
    obtain ⟨a,b,h⟩ := ih
    rcases e with ⟨_|_,u⟩
    · refine ⟨true ^^ a,u ^^ b,fun p => ?_⟩
      rw [run,h]
      simp only [first,change,Bool.xor_assoc]
    refine ⟨u ^^ a,true ^^ b,fun p => ?_⟩
    rw [run,h]
    simp only [second,change,Bool.xor_assoc]

private theorem make (a b : Bool) :
    ∃ w, ∀ p, run first second w p = change a b p := by
  cases a <;> cases b
  · exact ⟨[],fun p => by simp [run,change]⟩
  · exact ⟨[(true,false)],fun _ => rfl⟩
  · exact ⟨[(false,false)],fun _ => rfl⟩
  exact ⟨[(false,true)],fun _ => rfl⟩

theorem obstruction :
    Own first second ∧ Commutes first second ∧ (∀ o, Complete first second o) ∧
    (∀ u v, ∃ w, ∀ p, run first second w p =
      ((run first second u p).1,(run first second v p).2)) ∧
    ¬ Autonomous first second := by
  refine ⟨⟨fun _ _ _ h => congrArg (· ^^ true) h,fun _ _ _ h => congrArg (· ^^ true) h⟩,
    ?_,?_,?_,?_⟩
  · intro u v p
    exact Prod.ext (Bool.xor_right_comm p.1 v true) (Bool.xor_right_comm p.2 true u)
  · intro o p
    obtain ⟨w,h⟩ := make (o.1 ^^ p.1) (o.2 ^^ p.2)
    refine ⟨w,?_⟩
    rw [h]
    simp only [change,← Bool.xor_assoc,Bool.xor_self,Bool.false_xor]
  · intro u v
    obtain ⟨a,_,l⟩ := shape u
    obtain ⟨_,b,r⟩ := shape v
    obtain ⟨w,h⟩ := make a b
    exact ⟨w,fun p => by rw [l,r,h]; rfl⟩
  intro h
  exact Bool.false_ne_true (h.1.1 true (false,false)).symm

end Coupled
end UHM.IndividuationLocal
