import ObservationDepth
import SevenClassification
import ScaleOfActions

/-! A stable state description and a stable law on differences have
different quantifiers. Test actual questions pulled back by actions of
the same system. Keep excluded inputs visible in the obstruction. -/
set_option autoImplicit false
namespace UHM.ContextLaw

open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.ChangeSpectrum
open UHM.ActicaLimits UHM.ObservationDepth

universe u v w
variable {S : Type u} {A : Type v} {O : Type w} {n : Nat}
    {m : System S A O Bool} {p : S → BitVec n} {B : Support n}
    {a b d e : BitVec n} {f g : A}

/-- Two histories may start at different records. They run the same permitted
command on both sides and encounter its exclusion on neither side. -/
inductive Legal (m : System S A O Bool) (p : S → BitVec n) :
    S → S → List A → Prop where
  | nil (x y) : Legal m p x y []
  | cons {x y a f t} : Trial m p a f → p x ≠ a → p y ≠ a →
      Legal m p (m.step f x) (m.step f y) t → Legal m p x y (f::t)

private theorem remove (r s z : BitVec n) : (r ^^^ z) ^^^ (s ^^^ z) = r ^^^ s := by
  rw [BitVec.xor_comm s z, ← BitVec.xor_assoc, BitVec.xor_assoc r z,
    BitVec.xor_self,BitVec.xor_zero]

theorem legalDifference (h : Panel m p B) {x y : S} {t : List A} (ok : Legal m p x y t) :
    p (run m t x) ^^^ p (run m t y) = p x ^^^ p y := by
  induction ok with
  | nil => rfl
  | @cons x y a f t q hx hy _ ih =>
    obtain ⟨_,_,step⟩ := translation (observed h q)
    exact ih.trans (by rw [step (x:=p x) (y:=p (m.step f x)) ⟨x,hx,rfl,rfl⟩,
      step (x:=p y) (y:=p (m.step f y)) ⟨y,hy,rfl,rfl⟩,remove])

private theorem outside (h : Panel m p B) (many : 3 < size B) (r s t : BitVec n) :
    ∃ y, p y ≠ r ∧ p y ≠ s ∧ p y ≠ t := by
  by_cases ok : (roster B).any (fun z => decide (z ≠ r ∧ z ≠ s ∧ z ≠ t)) = true
  · obtain ⟨z,hz,hit⟩ := List.any_eq_true.mp ok
    have ne := of_decide_eq_true hit
    obtain ⟨y,eq⟩ := (h.image z).mp ((listed_iff B _).mp hz)
    exact ⟨y,by rwa [eq]⟩
  exfalso
  have sub : roster B ⊆ [r,s,t] := by
    intro z hz
    by_cases e : z ∈ [r,s,t]
    · exact e
    simp only [List.mem_cons,List.not_mem_nil,or_false,not_or] at e
    exact False.elim (ok (List.any_eq_true.mpr ⟨z,hz,decide_eq_true e⟩))
  have small := Gap.subsetLength (listedOnce B) sub
  rw [census] at small
  exact Nat.not_le.mpr many small

/-- A total implementation cannot make the difference for g independent
of the starting state after the additional question "apply f, then read".
The two g transitions are both legal. Exactly one f input is excluded. -/
theorem exposed (h : Panel m p B) (many : 3 < size B)
    (tf : Trial m p a f) (tg : Trial m p b g) (ab : a ≠ b) {x} (hx : p x = a) :
    ∃ y, p x ≠ b ∧ p y ≠ b ∧ p (m.step g x) ≠ a ∧ p y ≠ a ∧ p (m.step g y) ≠ a ∧
      p (m.step f x) ^^^ p (m.step f (m.step g x)) ≠
      p (m.step f y) ^^^ p (m.step f (m.step g y)) := by
  obtain ⟨u,nu,hu⟩ := translation (observed h tf)
  obtain ⟨v,nv,hv⟩ := translation (observed h tg)
  have atF (s) (d : p s ≠ a) : p (m.step f s) = p s ^^^ u := hu ⟨s,d,rfl,rfl⟩
  have atG (s) (d : p s ≠ b) : p (m.step g s) = p s ^^^ v := hv ⟨s,d,rfl,rfl⟩
  obtain ⟨y,ya,yb,yn⟩ := outside h many a b (a ^^^ v)
  have xb : p x ≠ b := fun e => ab (hx.symm.trans e)
  have gx : p (m.step g x) ≠ a := by
    rw [atG x xb,hx]
    exact fun e => nv ((BitVec.xor_right_inj a).mp (e.trans BitVec.xor_zero.symm))
  have gy : p (m.step g y) ≠ a := by
    rw [atG y yb]
    intro e
    exact yn (by rw [← e,BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero])
  refine ⟨y,xb,yb,gx,ya,gy,fun wrong => ?_⟩
  rw [atF _ gx,atF _ ya,atF _ gy,atG _ xb,atG _ yb,hx,remove] at wrong
  have force : p (m.step f x) = a ^^^ u := by
    apply (BitVec.xor_left_inj (a ^^^ v ^^^ u)).mp
    rw [wrong,remove,← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor,
      ← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]
  exact absent (observed h tf) hu nu ((h.image _).mpr ⟨_,force⟩)

/-- The witness really is in the closure of the declared questions. -/
theorem newQuestion (h : Panel m p B) (many : 3 < size B)
    (tf : Trial m p a f) (tg : Trial m p b g) (ab : a ≠ b) :
    ∃ i : Fin n, Closure m (fun z => (p (m.step f z)).getLsbD i) ∧
      ¬ Uniform (fun s => p s ≠ b) (m.step g) (fun z => (p (m.step f z)).getLsbD i) := by
  obtain ⟨x,hx⟩ := tf.omitted
  obtain ⟨y,xb,yb,_,_,_,ne⟩ := exposed h many tf tg ab hx
  let r := p (m.step f x) ^^^ p (m.step f (m.step g x))
  let s := p (m.step f y) ^^^ p (m.step f (m.step g y))
  have diff : (List.finRange n).any (fun i => decide (r.getLsbD i.val ≠ s.getLsbD i.val)) = true := by
    apply Decidable.byContradiction
    intro no
    apply ne
    apply BitVec.eq_of_getLsbD_eq
    intro j hj
    by_cases same : r.getLsbD j = s.getLsbD j
    · exact same
    exact False.elim (no (List.any_eq_true.mpr ⟨⟨j,hj⟩,List.mem_finRange _,decide_eq_true same⟩))
  obtain ⟨i,_,hit⟩ := List.any_eq_true.mp diff
  have hi := of_decide_eq_true hit
  refine ⟨i, .pullback f _ (h.question i), fun uni => hi ?_⟩
  unfold r s
  rw [BitVec.getLsbD_xor,BitVec.getLsbD_xor]
  exact uni x y xb yb

/-- At most one nonzero defect prevents cancellation. -/
private theorem compareDefects (a b c d : BitVec n)
    (ab : a = 0#n ∨ b = 0#n) (ac : a = 0#n ∨ c = 0#n) (ad : a = 0#n ∨ d = 0#n)
    (bc : b = 0#n ∨ c = 0#n) (bd : b = 0#n ∨ d = 0#n) (cd : c = 0#n ∨ d = 0#n) :
    a ^^^ b = c ^^^ d ↔ a = 0#n ∧ b = 0#n ∧ c = 0#n ∧ d = 0#n := by
  constructor
  · intro e
    by_cases ha : a = 0#n
    · by_cases hb : b = 0#n
      · rw [ha,hb,BitVec.xor_self] at e
        have hcd := BitVec.xor_eq_zero_iff.mp e.symm
        exact ⟨ha,hb,cd.elim id (hcd.trans ·),cd.elim (hcd.symm.trans ·) id⟩
      · rw [ha,BitVec.zero_xor,bc.resolve_left hb,bd.resolve_left hb,BitVec.xor_self] at e
        exact False.elim (hb e)
    · rw [ab.resolve_left ha,BitVec.xor_zero,ac.resolve_left ha,ad.resolve_left ha,
        BitVec.xor_self] at e
      exact False.elim (ha e)
  · rintro ⟨rfl,rfl,rfl,rfl⟩
    rfl

/-- A collision of disjoint pairs survives exactly when the four
sites avoid the exclusion. -/
theorem collisionAfter (h : Panel m p B) (tf : Trial m p a f) {x y z w : S}
    (xy : p x ≠ p y) (xz : p x ≠ p z) (xw : p x ≠ p w)
    (yz : p y ≠ p z) (yw : p y ≠ p w) (zw : p z ≠ p w)
    (eq : p x ^^^ p y = p z ^^^ p w) :
    p (m.step f x) ^^^ p (m.step f y) = p (m.step f z) ^^^ p (m.step f w) ↔
      p x ≠ a ∧ p y ≠ a ∧ p z ≠ a ∧ p w ≠ a := by
  obtain ⟨u,nu,hu⟩ := translation (observed h tf)
  let err (r : S) := p (m.step f r) ^^^ (p r ^^^ u)
  have exactAt (r) : err r = 0#n ↔ p r ≠ a := by
    unfold err
    rw [BitVec.xor_eq_zero_iff]
    refine ⟨fun hit he => ?_,fun ok => hu ⟨r,ok,rfl,rfl⟩⟩
    rw [he] at hit
    exact absent (observed h tf) hu nu ((h.image _).mpr ⟨_,hit⟩)
  have single {r s} (rs : p r ≠ p s) : err r = 0#n ∨ err s = 0#n := by
    rw [exactAt,exactAt]
    by_cases e : p r = a
    · exact .inr (fun bad => rs (e.trans bad.symm))
    · exact .inl e
  have sub (r s) : err r ^^^ err s =
      (p (m.step f r) ^^^ p (m.step f s)) ^^^ (p r ^^^ p s) := by
    have hswap (i j k l : BitVec n) : (i ^^^ j) ^^^ (k ^^^ l) =
        (i ^^^ k) ^^^ (j ^^^ l) := by ac_rfl
    unfold err
    rw [hswap,remove]
  rw [← exactAt,← exactAt,← exactAt,← exactAt,
    ← compareDefects _ _ _ _ (single xy) (single xz) (single xw) (single yz)
      (single yw) (single zw),sub,sub,eq,BitVec.xor_left_inj]

/-- A family of extra readings. A collision survives precisely if the
entire four-set is disjoint from the tested omissions. No values at
those omissions have to be chosen for this prediction. -/
theorem collisionCriterion (h : Panel m p B) (tested : BitVec n → A → Prop)
    (valid : ∀ a f, tested a f → Trial m p a f) {x y z w : S}
    (xy : p x ≠ p y) (xz : p x ≠ p z) (xw : p x ≠ p w)
    (yz : p y ≠ p z) (yw : p y ≠ p w) (zw : p z ≠ p w)
    (eq : p x ^^^ p y = p z ^^^ p w) :
    (∀ a f, tested a f → p (m.step f x) ^^^ p (m.step f y) =
      p (m.step f z) ^^^ p (m.step f w)) ↔
    (∀ a f, tested a f → p x ≠ a ∧ p y ≠ a ∧ p z ≠ a ∧ p w ≠ a) :=
  ⟨fun keep a f t => (collisionAfter h (valid a f t) xy xz xw yz yw zw eq).mp (keep a f t),
   fun away a f t => (collisionAfter h (valid a f t) xy xz xw yz yw zw eq).mpr (away a f t)⟩

/-- A complete local panel at size seven supports both the finite
distinction horizon and the two-row change-of-scale test. -/
theorem joint (h : Panel m p B) (seven : size B = 7)
    (localTest : ∀ x y, p x = p y →
      (∀ o, m.read o x = m.read o y) ∧ (∀ c, p (m.step c x) = p (m.step c y)))
    (tf : Trial m p a f) (tg : Trial m p b g) (ab : a ≠ b)
    {k : Nat} (obs : BitVec n → BitVec k) :
    (∀ x y, Same m 5 x y ↔ p x = p y) ∧
    ∃ r, Chart B (Seven.reports B) r ∧
      (Scale.OnRow obs (records m p a f) ∧ Scale.OnRow obs (records m p b g) ↔
        ∃ L z, Scale.Extends (Seven.reports B) (fun x => obs (x ^^^ r)) L z) := by
  have sep := (panelCriterion h).mpr localTest
  have cap := (panelExact h).mpr sep
  rw [seven] at cap
  obtain ⟨r,hr,_,_,test⟩ := Scale.twoRowCriterion (Seven.complete B) seven
    ((h.image _).mpr tf.omitted) ((h.image _).mpr tg.omitted) ab
    (observed h tf) (observed h tg) obs
  exact ⟨fun x y => (saturated cap).trans ⟨panelDescends h,sep x y⟩,r,hr,test⟩

open Lean Elab Command in
run_cmd
  for decl in [``legalDifference, ``exposed, ``newQuestion, ``collisionCriterion, ``joint] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms newQuestion
#print axioms joint
end UHM.ContextLaw
