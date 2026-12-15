import SafeLearning
set_option autoImplicit false

/-! One observed bit, once, before the private experiment. No access
to this question in any continuation. A mathematical signal need not
be physically readable. -/
namespace UHM.SignalAccess
open UHM.EndogenousActions UHM.FreeLayer UHM.GeneratedClosure UHM.DualNovelty
open UHM.OrderOrganization UHM.InvariantLayer UHM.SafeLearning UHM.InformationLaws
open UHM.ActicaSelection
open OperationalNetwork.Refusal (Count)
open MathFoundations.Autogeny.ActionObservation MathFoundations.Metatheory.DualActica13

variable {X : Type} [DecidableEq X] {m : X → X → X} {l : List X} {f : X → Bool}
    {x y p q z : X} (c : Census X) (law : Laws m) (st : Stage m l)

def SufficientOnce (m : X → X → X) (l : List X) (f : X → Bool) :=
  ∃ plan : Bool → Plan X, ∀ x, x ∉ l → Wins m (indicator l) (plan (f x)) x

def Uniform (m : X → X → X) (l : List X) (f : X → Bool) (x : X) :=
  ∀ y, Orbit m l x y → f x = f y

def Splits (m : X → X → X) (l : List X) (f : X → Bool) :=
  ∀ x y, x ∉ l → y ∉ l → Uniform m l f x → Uniform m l f y → f x = f y → Orbit m l x y

include c law st

/-- Each colour may contain at most one whole outside orbit. -/
theorem onceIff (old : ∃ b, b ∈ l) :
    SufficientOnce m l f ↔ Splits m l f := by
  let B (b : Bool) := c.states.filter fun x => decide (x ∉ l ∧ f x = b)
  have mem (x) (b) : x ∈ B b ↔ x ∉ l ∧ f x = b := by simp [B,c.all]
  have full (x) (b) : Full m l (B b) x ↔ x ∉ l ∧ f x = b ∧ Uniform m l f x := by
    constructor
    · intro ok
      obtain ⟨ox,e⟩ := (mem x b).mp (ok x ((orbit c law st x x).mpr (.inl rfl)))
      exact ⟨ox,e,fun y hy => e.trans ((mem y b).mp (ok y hy)).2.symm⟩
    rintro ⟨ox,e,mono⟩ y hy
    exact (mem y b).mpr ⟨sameSide c law st hy ox,(mono y hy).symm.trans e⟩
  constructor
  · rintro ⟨plan,ok⟩ x y ox oy mx my eq
    have one (b) : AtMostOne m l (B b) := by
      apply necessary c law st (plan b) (fun i hi => ((mem i b).mp hi).1) _ old
      intro i hi
      obtain ⟨oi,rfl⟩ := (mem i b).mp hi
      exact ok i oi
    exact one (f y) x y ((full _ _).mpr ⟨ox,eq,mx⟩) ((full _ _).mpr ⟨oy,rfl,my⟩)
  intro split
  obtain ⟨r,_⟩ := old
  refine ⟨fun b => learn c m l (B b) r,fun x ox => ?_⟩
  apply sufficient c law st _ r ((mem x _).mpr ⟨ox,rfl⟩) ox
  intro i j hi hj
  obtain ⟨oi,ei,mi⟩ := (full _ _).mp hi
  obtain ⟨oj,ej,mj⟩ := (full _ _).mp hj
  exact split _ _ oi oj mi mj (ei.trans ej.symm)

/-- Three distinct outside orbits already preclude a question
constant on each orbit, whatever Boolean code is chosen. -/
theorem constantOnOrbits (split : Splits m l f)
    (mono : ∀ x, x ∉ l → Uniform m l f x) (ox : x ∉ l) :
    Count X (2 * l.length + 1) := by
  obtain ⟨d,h,a⟩ := derive c law
  have separate (i j : X) (oi : i ∉ l) (oj : j ∉ l) (ne : i ≠ j) (out : m i j ∉ l) :
      f i ≠ f j := by
    intro eq
    have hit := split i j oi oj (mono i oi) (mono j oj) eq
    exact out (((orbit c law st _ _).mp hit).resolve_left ne)
  apply (sizeIff c d h a st ox).mp
  rintro ⟨y,yx,oy,out⟩
  rw [raw c d h law.self] at out
  have i : x ≠ m x y := by
    intro e
    exact yx (by rw [← reflect c law x y,← e,law.self])
  have j : y ≠ m x y := by
    intro e
    exact (Ne.symm yx) (law.faithful x y y (e.symm.trans (law.self y).symm))
  have pair := separate x y ox oy (Ne.symm yx) out
  have left := separate x (m x y) ox out i (by rwa [reflect c law])
  have right := separate y (m x y) oy out j (by rwa [commute c law x y,reflect c law])
  exact (show ∀ a b c : Bool, a ≠ b → a ≠ c → b ≠ c → False by decide) _ _ _ pair left right

theorem flips (lin : Signal m f) (on : ∃ u ∈ l, f u = true) :
    Splits m l f := by
  obtain ⟨u,old,hit⟩ := on
  intro x _ ox _ mono _ _
  have ne : x ≠ u := fun e => ox (e ▸ old)
  have rel : Orbit m l x (m x u) :=
    (orbit c law st _ _).mpr (.inr (by rwa [reflect c law]))
  have bad := mono _ rel
  rw [lin _ _ ne,hit] at bad
  cases h : f x <;> rw [h] at bad <;> contradiction

theorem signalIff (old : ∃ b, b ∈ l) (ox : x ∉ l) (lin : Signal m f) :
    SufficientOnce m l f ↔ Count X (2 * l.length + 1) ∨ ∃ u ∈ l, f u = true := by
  rw [onceIff c law st old]
  constructor
  · intro split
    by_cases on : ∃ u ∈ l, f u = true
    · exact .inr on
    apply Or.inl
    apply constantOnOrbits c law st split _ ox
    intro i _ j same
    rcases (orbit c law st i j).mp same with rfl|member
    · rfl
    by_cases e : i = j
    · exact congrArg f e
    have zero : f (m i j) = false := Bool.eq_false_iff.mpr (fun one => on ⟨_,member,one⟩)
    rw [lin _ _ e] at zero
    exact (show ∀ a b : Bool, (a ^^ b) = false → a = b by decide) _ _ zero
  rintro (size|on)
  · intro i j oi oj _ _ _
    obtain ⟨d,h,a⟩ := derive c law
    have all := (allIffSize c d h a st oi).mpr size j
    exact ((layer c d h a st oi j).mp all).resolve_left oj
  exact flips c law st lin on

/-- For an actual transportable question, usefulness is visible
entirely inside the reference stage, without probing any outsider. -/
theorem transportIff (ox : x ∉ l) (hp : p ∈ l) (hq : q ∈ l) (diff : p ≠ q)
    (stable : Transport m f) :
    SufficientOnce m l f ↔ Count X (2 * l.length + 1) ∨ ∃ i ∈ l, ∃ j ∈ l, f i ≠ f j := by
  have old {i j : X} (hi : i ∈ l) (hj : j ∈ l) : m i j ∈ l :=
    st.closed i ⟨i,hi,law.self i⟩ j hj
  have send (i j : X) (ne : i ≠ j) : Edge m (m i j) i j :=
    ⟨(commute c law _ _).trans (reflect c law _ _),ne⟩
  have change (i j k t : X) {u : X} (e : Edge m u i j) (g : Edge m u k t) :
      (f i = f j ↔ f k = f t) :=
    (show ∀ a b c d : Bool, (a = c ↔ b = d) → (a = b ↔ c = d) by decide)
      _ _ _ _ (stable e g)
  rw [onceIff c law st ⟨p,hp⟩]
  constructor
  · intro split
    by_cases varies : ∃ i ∈ l, ∃ j ∈ l, f i ≠ f j
    · exact .inr varies
    apply Or.inl
    apply constantOnOrbits c law st split _ ox
    intro i _ j same
    by_cases ne : i = j
    · exact congrArg f ne
    have hu := ((orbit c law st _ _).mp same).resolve_left ne
    have test (k : X) (hk : k ∈ l) (ok : m i j ≠ k) : f i = f j := by
      apply (change _ _ _ _ (send i j ne) (edge (selfSuccess law.faithful law.self ok))).mpr
      exact Decidable.byContradiction fun no => varies ⟨k,hk,_,old hu hk,no⟩
    by_cases hit : m i j = p
    · exact test q hq (hit ▸ diff)
    exact test p hp hit
  rintro (size|⟨i,hi,j,hj,ne⟩)
  · intro i j oi oj _ _ _
    obtain ⟨d,h,a⟩ := derive c law
    have all := (allIffSize c d h a st oi).mpr size j
    exact ((layer c d h a st oi j).mp all).resolve_left oj
  intro y _ oy _ mono _ _
  let u := m i j
  have hu : u ∈ l := old hi hj
  have uy : u ≠ y := fun e => oy (e ▸ hu)
  have rel : Orbit m l y (m u y) := (orbit c law st _ _).mpr
    (.inr (by rw [commute c law u y,reflect c law]; exact hu))
  exact False.elim (ne ((change _ _ _ _ (send i j (fun e => ne (congrArg f e)))
    (edge (selfSuccess law.faithful law.self uy))).mpr (mono _ rel)))

/-- Any separating family of transportable questions contains a
working single initial reading for the given pair. -/
theorem panel {O : Type} (questions : O → X → Bool)
    (stable : ∀ o, Transport m (questions o))
    (separates : ∀ i j, i ≠ j → ∃ o, questions o i ≠ questions o j)
    (ox : x ∉ l) (hp : p ∈ l) (hq : q ∈ l) (diff : p ≠ q) :
    ∃ o, questions o p ≠ questions o q ∧ SufficientOnce m l (questions o) := by
  obtain ⟨o,ne⟩ := separates p q diff
  exact ⟨o,ne,(transportIff c law st ox hp hq diff (stable o)).mpr (.inr ⟨p,hp,q,hq,ne⟩)⟩

section Source
variable {S : Actica13Sig} {O : Type} {r : O → S.C.Obj → Bool} (B : Sector S r X)

omit law st in
theorem source (sat : SatAll13Act S) (reflects : Reflects B)
    (cal : ∀ u, Equivalent (contexts S r) (S.act (B.rep u) (B.rep u)) (B.rep u))
    (enough : Sufficient B.op) (diff : p ≠ q) (same : ¬ Disagree B p q z) :
    let L := history c B.op [p,q]
    ((∃ plan, ∀ x, ¬ Disagree B p q x → Wins B.op (agree B.op p q) plan x) ↔ Count X 7) ∧
    (∀ f, Signal B.op f → (SufficientOnce B.op L f ↔ Count X 7 ∨ ∃ u ∈ L, f u = true)) ∧
    (∃ f, Signal B.op f ∧ f p = true ∧ SufficientOnce B.op L f) ∧
    (∀ f, Transport B.op f → (SufficientOnce B.op L f ↔
      Count X 7 ∨ ∃ i ∈ L, ∃ j ∈ L, f i ≠ f j)) ∧
    ∃ f, Transport B.op f ∧ f p ≠ f q ∧ SufficientOnce B.op L f := by
  have frame := FreeLayer.extract B sat reflects cal enough diff same
  have read (x) : ¬ Disagree B p q x ↔ agree B.op p q x = true := by
    rw [orderTest,agree,decide_eq_true_iff]
    exact Decidable.not_not
  obtain ⟨d,h,a⟩ := derive c frame
  have g := generated c d h a [p,q]
  have hp : p ∈ history c B.op [p,q] := g.2.1 (by simp)
  have out := (outsideIff c frame diff _).mp ((read z).mp same)
  have use (f) (lin : Signal B.op f) := signalIff c frame g.1 ⟨p,hp⟩ out lin
  have sz : 2 * (history c B.op [p,q]).length + 1 = 7 := by rw [line c frame diff]; rfl
  rw [sz] at use
  obtain ⟨f,lin,on⟩ := (spectrum c frame).nonzero p
  have hq : q ∈ history c B.op [p,q] := g.2.1 (by simp)
  have test (t) (stable : Transport B.op t) := transportIff c frame g.1 out hp hq diff stable
  rw [sz] at test
  obtain ⟨t,stable,sep⟩ := enough p q diff
  refine ⟨?_,use,⟨f,lin,on,(use f lin).mpr (.inr ⟨p,hp,on⟩)⟩,test,t,stable,sep,
    (test t stable).mpr (.inr ⟨p,hp,q,hq,sep⟩)⟩
  simp only [read]
  exact cold c frame diff ((read z).mp same)
end Source

open Lean Elab Command in
run_cmd
  for decl in [``onceIff, ``constantOnOrbits, ``flips, ``signalIff, ``transportIff, ``panel, ``source] do
    for ax in ← collectAxioms decl do
      unless [`propext, `Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"
#print axioms onceIff
#print axioms constantOnOrbits
#print axioms flips
#print axioms signalIff
#print axioms transportIff
#print axioms panel
#print axioms source
end UHM.SignalAccess
