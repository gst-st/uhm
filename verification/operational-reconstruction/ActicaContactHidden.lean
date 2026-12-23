import ActicaContactBench
set_option autoImplicit false

/-! A proper orbit can imitate a complete one for *every* comparison
budget, even with distinct rows and reversible contacts. Three colours allow a
fresh input to send the reference outside the original slice. -/
namespace UHM.ContactTrace.Panel.Hidden
open ContactTransport ActicaReturnFamily
variable {X : Type} (L : X → X → X) (lamp : X → Bool)

def act (s z : X × Fin 3) := (L s.1 z.1,reflect s.2 z.2)
def source (x : X) : X × Fin 3 := (x,0)
def detector (z : X × Fin 3) := lamp z.1 && decide (z.2 = 0)
def liftPair (p : X × X) := (source p.1,source p.2)
def liftRoute (s : Device X) : Device (X × Fin 3) :=
  ⟨liftPair s.drive,liftPair s.head,liftPair s.trace⟩

theorem inside (x y : X) : act L (source x) (source y) = source (L x y) := rfl

theorem through (p : X × X) (x : X) (i : Fin 3) :
    effect (act L) (liftPair p) (x,i) = (effect L p x,i) :=
  Prod.ext rfl (involution _ _)

variable {L lamp}

theorem lawOf (h : Law L) : Law (act L) := by
  have k := (laws (n := 3) 2 rfl).1
  constructor
  · rintro ⟨x,i⟩ ⟨y,j⟩
    obtain ⟨u,hu⟩ := h.onto x y
    obtain ⟨v,hv⟩ := k.onto i j
    exact ⟨(u,v),Prod.ext hu hv⟩
  · intro s z w eq
    exact Prod.ext (h.cancel _ (congrArg Prod.fst eq)) (k.cancel _ (congrArg Prod.snd eq))
  · exact (overlap _).mpr fun a b z => Prod.ext (h.moves _ _ _) (k.moves _ _ _)

theorem faithfulRows (h : Function.Injective L) : Function.Injective (act L) := by
  intro x y eq
  apply Prod.ext
  · exact h (funext fun z => congrArg Prod.fst (congrFun eq (source z)))
  · exact (laws (n := 3) 2 rfl).2.cancel 0 (congrArg Prod.snd (congrFun eq (source x.1)))

theorem mirrorOf {x : X} (h : ∀ z, L x (L x z) = z) :
    ∀ z, act L (source x) (act L (source x) z) = z :=
  fun z => Prod.ext (h z.1) (involution 0 z.2)

theorem oneOf (h : Single lamp) : Single (detector lamp) := by
  intro x y a b
  obtain ⟨u,v⟩ := (Bool.and_eq_true _ _).mp a
  obtain ⟨f,g⟩ := (Bool.and_eq_true _ _).mp b
  exact Prod.ext (h _ _ u f) ((of_decide_eq_true v).trans (of_decide_eq_true g).symm)

variable (L lamp)

theorem same (p : List (Device X)) (x : X) :
    report (act L) (detector lamp) (p.map liftRoute) (source x) = report L lamp p x := by
  induction p with
  | nil => rfl
  | cons s p ih =>
    have portsEq : ports (act L) (detector lamp) (liftRoute s) (source x) =
        ports L lamp s x := by
      simp only [ports,liftRoute,source,through,detector,decide_true,Bool.and_true]
    exact List.cons.injEq _ _ _ _ |>.mpr ⟨portsEq,ih⟩

theorem hidden (p : List (Device X)) (x : X) (i : Fin 3) (ne : i ≠ 0) :
    visible (act L) (detector lamp) (p.map liftRoute) (x,i) = false := by
  induction p with
  | nil => rfl
  | cons s p ih =>
    have off : ports (act L) (detector lamp) (liftRoute s) (x,i) = (false,false) := by
      simp only [ports,liftRoute,through,detector,decide_eq_false ne,Bool.and_false]
    change ((ports _ _ _ _).1 || (ports _ _ _ _).2 ||
      visible (act L) (detector lamp) (p.map liftRoute) (x,i)) = false
    rw [off,ih]
    rfl

def extend (s : Cursor X) : Cursor (X × Fin 3) := ⟨source s.probe,s.flags,s.done⟩

theorem indistinguishable (a b : X) (p q : List (Device X)) (fuel : Nat) :
    judge (act L (source b) ∘ act L (source a)) (source a) (detector lamp)
      (visible (act L) (detector lamp) (p.map liftRoute))
      (visible (act L) (detector lamp) (q.map liftRoute)) fuel =
    judge (L b ∘ L a) a lamp (visible L lamp p) (visible L lamp q) fuel := by
  let f := tick (L b ∘ L a) lamp (visible L lamp p) (visible L lamp q)
  let g := tick (act L (source b) ∘ act L (source a)) (detector lamp)
      (visible (act L) (detector lamp) (p.map liftRoute))
      (visible (act L) (detector lamp) (q.map liftRoute))
  have step (s : Cursor X) : g (extend s) = extend (f s) := by
    have check (x : X) : detector lamp (source x) = lamp x := Bool.and_true _
    cases s with
    | mk z k done =>
      cases done <;> simp only [g,f,tick,extend,Bool.false_eq_true,ite_false,ite_true,
        Function.comp_apply,inside,check,visible,same]
  have all : Nat.repeat g fuel (initial (source a)) = extend (Nat.repeat f fuel (initial a)) := by
    induction fuel with
    | zero => rfl
    | succ n ih => rw [Nat.repeat,ih,step]; rfl
  unfold judge
  rw [all]
  rfl

/-- In the extension the extra input (x,1) has second probe coordinate
2. It is a genuine fresh raw stimulus, not an arbitrary injected probe. -/
theorem lostInput (a x : X) (p q : List (Device X))
    (old : visible L lamp p (L x (L a a)) = true)
    (fresh : visible L lamp q (L x (L a a)) = false) :
    let z := fun y => act L y (act L (source a) (source a))
    let read := fun (r : List (Device X)) y => report (act L) (detector lamp) (r.map liftRoute) (z y)
    read q (source x) = read q (x,1) ∧ read p (source x) ≠ read p (x,1) := by
  dsimp only
  have off (r : List (Device X)) : visible (act L) (detector lamp) (r.map liftRoute)
      (act L (x,1) (act L (source a) (source a))) = false :=
    hidden L lamp r (L x (L a a)) 2 (by decide)
  constructor
  · apply dark
    · rw [inside,inside,same]; exact fresh
    · exact off q
  · intro eq
    rw [inside,inside,same] at eq
    unfold visible at old
    rw [eq] at old
    exact Bool.noConfusion (old.symm.trans (off p))

variable {L lamp}

/-- Exactly the positive-preserving edits survive adding the silent
sector. This is a robustness result for this family of extensions. -/
theorem robust (law : Law L) (single : Single lamp) (p q : List (Device X)) :
    Keeps (act L) (detector lamp) (p.map liftRoute) (q.map liftRoute) ↔
      ∀ x, visible L lamp p x = true → visible L lamp q x = true := by
  constructor
  · intro keep x yes
    cases e : visible L lamp q x with
    | true => rfl
    | false =>
      have h := keep (source x) (x,1) (dark _ _ (by rw [same]; exact e)
        (hidden L lamp q x 1 (by decide)))
      rw [same] at h
      unfold visible at yes
      rw [h] at yes
      exact Bool.noConfusion (yes.symm.trans (hidden L lamp p x 1 (by decide)))
  · intro noLoss
    have transfer (z : X × Fin 3) :
        visible (act L) (detector lamp) (q.map liftRoute) z = false →
        visible (act L) (detector lamp) (p.map liftRoute) z = false := by
      obtain ⟨x,i⟩ := z
      by_cases e : i = 0
      · subst i
        change lit (report _ _ _ (source x)) = false → lit (report _ _ _ (source x)) = false
        rw [same,same]
        intro off
        cases u : visible L lamp p x with
        | false => exact u
        | true => exact Bool.noConfusion ((noLoss _ u).symm.trans off)
      · exact fun _ => hidden L lamp p x i e
    exact (keepsIff (lawOf law) (oneOf single) _ _).mpr fun x y h g =>
      .inr ⟨transfer x h,transfer y g⟩

end UHM.ContactTrace.Panel.Hidden
