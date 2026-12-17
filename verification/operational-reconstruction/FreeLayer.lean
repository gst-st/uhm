import JointDemand

/-! Construction over an arbitrary finite calibrated sector. Adjoining
one new input uses the old multiplication table only. No coordinates,
ambient extension, choice of basis or numerical dimension is supplied. -/
set_option autoImplicit false
namespace UHM.FreeLayer
open UHM.EndogenousActions UHM.ActionAtoms UHM.GeneratedClosure
open UHM.InformationLaws UHM.DualNovelty

variable {X Y : Type} {m : X → X → X} {q : Y → Y → Y}

structure Laws (m : X → X → X) : Prop where
  self : ∀ x, m x x = x
  faithful : Faithful m
  together : Joint m
  bits : Sufficient m
  many : ∃ x y : X, x ≠ y

def Signal (m : X → X → X) (f : X → Bool) :=
  ∀ a b, a ≠ b → f (m a b) = (f a ^^ f b)

structure Spectrum (m : X → X → X) : Prop where
  nonzero : ∀ x, ∃ f, Signal m f ∧ f x = true
  separates : ∀ x y, x ≠ y → ∃ f, Signal m f ∧ f x ≠ f y

theorem visible [DecidableEq X] (cal : ∀ x, m x x = x) (s : Spectrum m) :
    Faithful m ∧ Sufficient m := by
  have moves' {x y : X} (ne : x ≠ y) : m x y ≠ y := by
    obtain ⟨f,lin,on⟩ := s.nonzero x
    intro e
    have t := lin _ _ ne
    rw [e,on] at t
    cases k : f y <;> rw [k] at t <;> contradiction
  constructor
  · intro p q x eq
    by_cases a : p = x
    · rw [a,cal] at eq
      by_cases b : q = x
      · exact a.trans b.symm
      exact False.elim (moves' b eq.symm)
    by_cases b : q = x
    · rw [b,cal] at eq
      exact False.elim (moves' a eq)
    by_cases same : p = q
    · exact same
    obtain ⟨f,lin,ne⟩ := s.separates p q same
    have e := congrArg f eq
    rw [lin _ _ a,lin _ _ b] at e
    exact False.elim (ne ((show ∀ i j k : Bool, (i ^^ k) = (j ^^ k) → i = j by decide) _ _ _ e))
  intro x y ne
  obtain ⟨f,lin,diff⟩ := s.separates x y ne
  refine ⟨f,partition (b := f) ?_,diff⟩
  intro p a b e
  have pa : p ≠ a := by
    intro h
    exact e.moves ((cal a).symm.trans (h ▸ e.to : m a a = b))
  rw [← e.to,lin p a pa,Bool.xor_comm]

inductive Layer (X : Type)
  | old (a : X)
  | tip
  | shift (a : X)
  deriving DecidableEq
open Layer

def census (c : Census X) : Census (Layer X) where
  states := c.states.map old ++ tip :: c.states.map shift
  once := by
    have a : (c.states.map old).Nodup :=
      List.pairwise_map.mpr (c.once.imp (fun ne eq => ne (old.inj eq)))
    have b : (c.states.map shift).Nodup :=
      List.pairwise_map.mpr (c.once.imp (fun ne eq => ne (shift.inj eq)))
    refine List.nodup_append.mpr ⟨a,List.nodup_cons.mpr ⟨by simp,b⟩,?_⟩
    rintro i hi j hj rfl
    obtain ⟨x,_,rfl⟩ := List.mem_map.mp hi
    simp at hj
  all := by
    intro x
    cases x <;> simp [c.all]

theorem size (c : Census X) : (census c).states.length = 2 * c.states.length + 1 := by
  simp only [census,List.length_append,List.length_map,List.length_cons]
  omega

variable [DecidableEq X]

def mul (m : X → X → X) : Layer X → Layer X → Layer X
  | old a, old b => old (m a b)
  | tip, tip => tip
  | old a, tip | tip, old a => shift a
  | shift a, tip | tip, shift a => old a
  | old a, shift b | shift b, old a => if a = b then tip else shift (m a b)
  | shift a, shift b => if a = b then shift a else old (m a b)

def extendBit (f : X → Bool) (b : Bool) : Layer X → Bool
  | old a => f a
  | tip => b
  | shift a => b ^^ f a

theorem liftBit (f : X → Bool) (lin : Signal m f) (b : Bool) :
    Signal (mul m) (extendBit f b) := by
  have shuffle : ∀ i j k : Bool, (i ^^ (j ^^ k)) = (j ^^ (i ^^ k)) ∧
    ((j ^^ i) ^^ (j ^^ k)) = (i ^^ k) := by decide
  intro x y ne
  cases x <;> cases y
  case old.old a b' => exact lin a b' (fun e => ne (congrArg old e))
  case old.tip => exact Bool.xor_comm _ _
  case old.shift a t =>
    by_cases e : a = t
    · subst t
      simp only [mul,ite_true,extendBit]
      exact (show ∀ i j : Bool, i = (j ^^ (i ^^ j)) by decide) _ _
    rw [mul,ite_eq_right e,extendBit,extendBit,extendBit,lin _ _ e]
    exact (shuffle _ _ _).1
  case tip.old => rfl
  case tip.tip => exact False.elim (ne rfl)
  case tip.shift => exact (show ∀ i j : Bool, j = (i ^^ (i ^^ j)) by decide) _ _
  case shift.old t a =>
    by_cases e : a = t
    · subst t
      simp only [mul,ite_true,extendBit]
      exact (show ∀ i j : Bool, i = (i ^^ j ^^ j) by decide) _ _
    rw [mul,ite_eq_right e,extendBit,extendBit,extendBit,lin _ _ e]
    exact (show ∀ i j k : Bool, (i ^^ (j ^^ k)) = (i ^^ k ^^ j) by decide) _ _ _
  case shift.tip => exact (show ∀ i j : Bool, j = (i ^^ j ^^ i) by decide) _ _
  case shift.shift a t =>
    have diff : a ≠ t := fun e => ne (congrArg shift e)
    rw [mul,ite_eq_right diff,extendBit,extendBit,extendBit,lin _ _ diff]
    exact (shuffle _ _ _).2.symm

theorem spectrumUp (s : Spectrum m) : Spectrum (mul m) := by
  have high := liftBit (m := m) (fun _ => false) (fun _ _ _ => rfl) true
  constructor
  · intro x
    cases x with
    | old a =>
      obtain ⟨f,lin,on⟩ := s.nonzero a
      exact ⟨_,liftBit f lin false,on⟩
    | tip | shift => exact ⟨_,high,rfl⟩
  intro x y ne
  cases x <;> cases y
  · obtain ⟨f,lin,diff⟩ := s.separates _ _ (fun eq => ne (congrArg old eq))
    exact ⟨_,liftBit f lin false,diff⟩
  · exact ⟨_,high,Bool.false_ne_true⟩
  · exact ⟨_,high,Bool.false_ne_true⟩
  · exact ⟨_,high,Ne.symm Bool.false_ne_true⟩
  · exact False.elim (ne rfl)
  · rename_i a
    obtain ⟨f,lin,on⟩ := s.nonzero a
    exact ⟨_,liftBit f lin false,by simp [extendBit,on]⟩
  · exact ⟨_,high,Ne.symm Bool.false_ne_true⟩
  · rename_i a
    obtain ⟨f,lin,on⟩ := s.nonzero a
    exact ⟨_,liftBit f lin false,by simp [extendBit,on]⟩
  obtain ⟨f,lin,diff⟩ := s.separates _ _ (fun eq => ne (congrArg shift eq))
  exact ⟨_,liftBit f lin false,by simpa [extendBit] using diff⟩

variable (c : Census X) (law : Laws m)
include c law

theorem derive : Direct m ∧ Checks m ∧ Active m := by
  exact recovered c law.faithful law.together law.bits law.many

theorem spectrum : Spectrum m := by
  obtain ⟨d,h,live⟩ := derive c law
  have empty : Stage m [] := (generated c d h live []).1
  have sig {f} (a : Additive c m f) : Signal m f := by
    unfold Additive at a
    rwa [raw c d h law.self] at a
  constructor
  · intro x
    obtain ⟨f,a,_,on⟩ := (separation c d h live empty x).mp (by simp)
    exact ⟨f,sig a,on⟩
  intro x y ne
  have singleton : Stage m [x] := next c d h live empty x
  obtain ⟨f,a,off,on⟩ := (separation c d h live singleton y).mp (by simpa using Ne.symm ne)
  exact ⟨f,sig a,by rw [off x (by simp),on]; exact Bool.false_ne_true⟩

theorem commute (x y : X) : m x y = m y x := by
  obtain ⟨d,h,live⟩ := derive c law
  have k := GeneratedClosure.sym c d h live x y
  rwa [raw c d h law.self] at k

theorem reflect (a b : X) : m a (m a b) = b := by
  obtain ⟨d,h,_⟩ := derive c law
  exact undo d h _ _

theorem larger : Laws (mul m) := by
  have cal : ∀ z, mul m z z = z := by
    intro z
    cases z <;> simp [mul,law.self]
  obtain ⟨input,bits⟩ := visible cal (spectrumUp (spectrum c law))
  obtain ⟨x,_,_⟩ := law.many
  refine ⟨cal,input,?_,bits,old x,tip,by simp⟩
  intro a b ne
  let third := mul m a b
  have move {p q : Layer X} := @selfSuccess _ (mul m) input cal p q
  have other : b ≠ third := Ne.symm (move ne)
  have first : a ≠ third := by
    intro eq
    have id : mul m b a = mul m a b := by
      cases a <;> cases b <;> simp only [mul]
      · exact congrArg old (commute c law _ _)
      · simp only [eq_comm]
        split
        · subst_vars; rfl
        rw [commute c law]
    exact move (Ne.symm ne) (id.trans eq.symm)
  exact ⟨third,move first,move other⟩
end UHM.FreeLayer

namespace UHM.FreeLayer
open UHM.ActicaSelection UHM.InformationLaws
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.ActionObservation
variable {X O : Type} [DecidableEq X] {S : Actica13Sig} {r : O → S.C.Obj → Bool}

theorem extract (B : Sector S r X) (sat : SatAll13Act S) (reflects : Reflects B)
    (cal : ∀ z, Equivalent (contexts S r) (S.act (B.rep z) (B.rep z)) (B.rep z))
    (enough : Sufficient B.op) {p q y : X} (diff : p ≠ q) (same : ¬ Disagree B p q y) :
    Laws B.op := by
  have input := (faithfulIff B sat).mp reflects
  have self (x : X) := (identityTest B x x).mpr (cal x)
  exact ⟨self,input,jointly input self diff
    (fun f => same ((orderTest B p q y).mpr f)),enough,⟨p,q,diff⟩⟩

variable {m : X → X → X}

omit [DecidableEq X] in
theorem detects (law : Laws m) (x y : X) (ne : x ≠ y) :
    ∃ p, ¬ (m p x = x ↔ m p y = y) :=
  ⟨x,fun e => selfSuccess law.faithful law.self ne (e.mp (law.self x))⟩

/-- An actual sector in a model of the thirteen conditions. This
realizes the observable algebra, without identifying it with the raw source. -/
def model (law : Laws m) := embed m (detects law)

theorem realizes (law : Laws m) :
    SatAll13Act (UHM.ActicaCountermodels.source (UHM.ActicaRealization.table m)) ∧
    Reflects (model law) ∧ (model law).op = m := by
  have sat := (UHM.ActicaRealization.realized m).1
  exact ⟨sat,(faithfulIff (model law) sat).mpr law.faithful,rfl⟩

open Lean Elab Command in
run_cmd
  for decl in [``size, ``visible, ``liftBit, ``spectrumUp, ``derive, ``spectrum, ``commute, ``reflect, ``larger, ``extract, ``detects, ``realizes] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms size
#print axioms visible
#print axioms liftBit
#print axioms spectrumUp
#print axioms derive
#print axioms spectrum
#print axioms commute
#print axioms reflect
#print axioms larger
#print axioms extract
#print axioms detects
#print axioms realizes
end UHM.FreeLayer
