import GeneratedClosure

/-! Relative separation by action tests. To test a fresh input, saturate
the old stage while keeping that input out. The choice of saturation can
depend on the census order. The induced orbit partition does not. -/
set_option autoImplicit false
namespace UHM.DualNovelty
open UHM.EndogenousActions UHM.ActionAtoms UHM.GeneratedClosure

variable {X : Type} [DecidableEq X] {m : X → X → X}
    (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    {l : List X} {u x y : X} {f : X → Bool}

local infixl:70 " ⋆ " => act c m

/-- Refusals are excluded. Requiring the equation on the diagonal would
force every bit to be false. -/
def Additive (c : Census X) (m : X → X → X) (f : X → Bool) :=
  ∀ a b, a ≠ b → f (act c m a b) = (f a ^^ f b)

/-- Greedy enlargement by a list of inputs, rejecting exactly those
whose admission would bring the target into the closure. -/
def saturate (c : Census X) (m : X → X → X) (u : X) (l : List X) :=
  List.foldr (fun x k =>
    let r := advance c m k x
    if u ∈ r then k else r) l

def test (c : Census X) (m : X → X → X) (l : List X) (u x : X) :=
  decide (x ∉ saturate c m u l c.states)

include d h live
theorem maximal (s : Stage m l) (out : u ∉ l) (w : List X) :
    let k := saturate c m u l w
    Stage m k ∧ l ⊆ k ∧ u ∉ k ∧ ∀ x ∈ w, x ∈ k ∨ u ∈ advance c m k x := by
  induction w with
  | nil => exact ⟨s,fun {_} e => e,out,fun _ e => False.elim (List.not_mem_nil e)⟩
  | cons x w ih =>
    let k := saturate c m u l w
    let r := advance c m k x
    obtain ⟨st,sub,avoid,full⟩ := ih
    change let j := if u ∈ r then k else r
           Stage m j ∧ l ⊆ j ∧ u ∉ j ∧ ∀ a ∈ x :: w, a ∈ j ∨ u ∈ advance c m j a
    by_cases hit : u ∈ r
    · rw [ite_eq_left hit]
      refine ⟨st,sub,avoid,?_⟩
      intro a ha
      rcases List.mem_cons.mp ha with rfl | later
      · exact .inr hit
      exact full a later
    rw [ite_eq_right hit]
    have sr : Stage m r := next c d h live st x
    have inc : k ⊆ r := (grows c k x).1
    refine ⟨sr,fun {_} e => inc (sub e),hit,?_⟩
    intro a ha
    rcases List.mem_cons.mp ha with rfl | later
    · exact .inl (grows c k _).2
    rcases full a later with old | extra
    · exact .inl (inc old)
    exact .inr (least c d h (l := k) (next c d h live sr a).closed
      (fun _ e => (grows c r a).1 (inc e)) (grows c r a).2 u extra)

/-- Two points outside a saturated stage belong to one new layer;
their successful composition is therefore old. -/
private theorem sameLayer (s : Stage m l) (out : u ∉ l)
    (full : ∀ z, z ∉ l → u ∈ advance c m l z)
    (a : x ∉ l) (b : y ∉ l) (ne : x ≠ y) : x ⋆ y ∈ l := by
  have into := (exchangeLaw c d h live s out (full y b) y).mpr (grows c l y).2
  have hit := (exchangeLaw c d h live s out (full x a) y).mp into
  rcases (adjacent c x y a).mp hit with old | eq | ⟨z,hz,rfl⟩
  · exact False.elim (b old)
  · exact False.elim (ne eq.symm)
  rwa [cancel c d h]

theorem testSpec (s : Stage m l) (out : u ∉ l) :
    Additive c m (test c m l u) ∧ (∀ a ∈ l, test c m l u a = false) ∧
      test c m l u u = true := by
  let k := saturate c m u l c.states
  obtain ⟨st,sub,avoid,full⟩ := maximal c d h live s out c.states
  have sat (z : X) (hz : z ∉ k) := (full z (c.all z)).resolve_left hz
  have old (a : X) (ha : a ∈ l) : test c m l u a = false := by
    simp [test,sub ha]
  refine ⟨?_,old,decide_eq_true avoid⟩
  intro a b ne
  change decide (a ⋆ b ∉ k) = (decide (a ∉ k) ^^ decide (b ∉ k))
  by_cases ha : a ∈ k
  · by_cases hb : b ∈ k
    · have hab : a ⋆ b ∈ k := (closedIff c d h).mp st.closed _ _ ha hb
      simp [ha,hb,hab]
    have hba : b ⋆ a ∉ k := (fresh c d h live st.closed hb ha).1
    rw [sym c d h live a b]
    simp [ha,hb,hba]
  by_cases hb : b ∈ k
  · have hab : a ⋆ b ∉ k := (fresh c d h live st.closed ha hb).1
    simp [ha,hb,hab]
  have hab : a ⋆ b ∈ k := sameLayer c d h live st avoid sat ha hb ne
  simp [ha,hb,hab]

/-- The constructive converse to conservation under generated actions. -/
theorem separation (s : Stage m l) (u : X) :
    u ∉ l ↔ ∃ f : X → Bool, Additive c m f ∧ (∀ a ∈ l, f a = false) ∧ f u = true := by
  constructor
  · exact fun out => ⟨_,testSpec c d h live s out⟩
  rintro ⟨_,_,old,on⟩ hit
  exact Bool.false_ne_true ((old u hit).symm.trans on)

/-- Paths use the raw commands, not their refusal addresses. -/
def Orbit (m : X → X → X) (l : List X) (x y : X) :=
  ∃ w, Walk m x w y ∧ ∀ p ∈ w, Internal m (· ∈ l) p

/-- For additive observations, vanishing on a stage has an operational
meaning even at preparations outside it. No closure of the list is needed. -/
theorem orbitInvariant (add : Additive c m f) (l : List X) :
    (∀ a ∈ l, f a = false) ↔ ∀ x y, Orbit m l x y → f x = f y := by
  constructor
  · rintro zero x y ⟨w,path,inside⟩
    induction path with
    | done => rfl
    | @more p a b z w edge _ ih =>
      obtain ⟨t,ht,fix⟩ := inside p (by simp)
      have eq : t ⋆ a = b := by
        unfold act
        rw [onlyIdle c d h (rests c d h t) fix,edge.to]
      have diff : t ≠ a := by
        rintro rfl
        exact edge.moves ((diagonal c d h _).symm.trans eq)
      refine Eq.trans ?_ (ih (fun q hq => inside q (List.mem_cons_of_mem _ hq)))
      rw [← eq,add _ _ diff,zero _ ht,Bool.false_xor]
  intro inv a ha
  obtain ⟨b,moved⟩ := live (idle c m a)
  have diff : a ≠ b := by
    rintro rfl
    exact moved (rests c d h _)
  have path : Orbit m l b (a ⋆ b) := by
    refine ⟨_,.more (stepEdge c d h live diff) (.done _),?_⟩
    intro q hq
    rw [List.mem_singleton.mp hq]
    exact ⟨a,ha,rests c d h a⟩
  have eq := inv _ _ path
  rw [add a b diff] at eq
  have cancelBit (i j : Bool) (e : j = (i ^^ j)) : i = false := by
    cases i <;> cases j <;> first | rfl | contradiction
  exact cancelBit _ _ eq

theorem invariantSeparation (s : Stage m l) (u : X) :
    u ∉ l ↔ ∃ f : X → Bool, Additive c m f ∧
      (∀ x y, Orbit m l x y → f x = f y) ∧ f u = true := by
  rw [separation c d h live s]
  constructor
  · rintro ⟨g,add,old,on⟩
    exact ⟨g,add,(orbitInvariant c d h live add l).mp old,on⟩
  rintro ⟨g,add,inv,on⟩
  exact ⟨g,add,(orbitInvariant c d h live add l).mpr inv,on⟩

/-- The selected tests classify every pair, independently of census
order. If two distinct states cannot be separated, one old command
already connects them. -/
theorem classify (s : Stage m l) (x y : X) :
    (Orbit m l x y ↔ ∀ u, u ∉ l → test c m l u x = test c m l u y) ∧
    (Orbit m l x y ↔ x = y ∨ x ⋆ y ∈ l) := by
  have forward (path : Orbit m l x y) (u : X) (out : u ∉ l) :
      test c m l u x = test c m l u y := by
    obtain ⟨add,old,_⟩ := testSpec c d h live s out
    exact (orbitInvariant c d h live add l).mp old x y path
  have detect (same : ∀ u, u ∉ l → test c m l u x = test c m l u y) :
      x = y ∨ x ⋆ y ∈ l := by
    by_cases eq : x = y
    · exact .inl eq
    by_cases old : x ⋆ y ∈ l
    · exact .inr old
    obtain ⟨add,_,on⟩ := testSpec c d h live s old
    rw [add x y eq,same _ old,Bool.xor_self] at on
    exact False.elim (Bool.false_ne_true on)
  have back (hit : x = y ∨ x ⋆ y ∈ l) : Orbit m l x y := by
    by_cases eq : x = y
    · subst y
      exact ⟨_,.done _,fun _ e => False.elim (List.not_mem_nil e)⟩
    have edge : Edge m (idle c m (x ⋆ y)) x y :=
      ⟨(sym c d h live _ _).trans (cancel c d h _ _),eq⟩
    refine ⟨_,.more edge (.done _),?_⟩
    intro q hq
    rw [List.mem_singleton.mp hq]
    exact ⟨_,hit.resolve_left eq,rests c d h _⟩
  exact ⟨⟨forward,fun same => back (detect same)⟩,⟨fun p => detect (forward p),back⟩⟩

open Lean Elab Command in
run_cmd
  for decl in [``maximal, ``testSpec, ``separation, ``orbitInvariant, ``invariantSeparation, ``classify] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms separation
#print axioms invariantSeparation
#print axioms classify
end UHM.DualNovelty
