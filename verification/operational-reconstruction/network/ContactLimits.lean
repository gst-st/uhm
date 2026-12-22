import ContactRealization
set_option autoImplicit false

/-! Controls separating observer predictions, action identity and
identity of physical carriers. -/
namespace UHM.ContactTransport.Limits
open Recipe

variable {X : Type}

/-- Even transport allows a preprogrammed permutation of the material
state. It produces no new response because there is just one row. -/
def uniform (f : X → X) (_ : X) := f

theorem hidden (f : X → X) (inj : Function.Injective f) (onto : Function.Surjective f) :
    Law (uniform f) ∧ D (uniform f) = f ∧ ∀ x y, uniform f x = uniform f y :=
  ⟨⟨fun _ => onto,fun _ => inj,(overlap _).mpr (fun _ _ _ => rfl)⟩,rfl,fun _ _ => rfl⟩

def labelled (L : X → X → X) (a b : X × Bool) := (L a.1 b.1,b.2)

theorem inherited {L : X → X → X} (h : Law L) : Law (labelled L) := by
  refine ⟨?_,?_,(overlap _).mpr ?_⟩
  · rintro a ⟨y,b⟩
    obtain ⟨x,rfl⟩ := h.onto a.1 y
    exact ⟨(x,b),rfl⟩
  · intro a x y e
    have first := congrArg Prod.fst e
    have second := congrArg Prod.snd e
    exact Prod.ext (h.cancel a.1 first) second
  · intro a b x
    exact Prod.ext (h.moves a.1 b.1 x.1) rfl

theorem names (L : X → X → X) (a b : X × Bool) (diff : a.2 ≠ b.2) (t : Recipe Bool) :
    (t.make (labelled L) (pair a b)).2 ≠ (t.make (labelled L) (pair b a)).2 := by
  induction t with
  | leaf i =>
    cases i
    · exact diff
    · exact fun e => diff e.symm
  | join t u _ hu => exact hu

inductive Three where
  | red | blue | amber
  deriving DecidableEq

open Three

/-- For each point, fix it and exchange the other two. -/
def reflect : Three → Three → Three
  | red,blue | blue,red => amber
  | red,amber | amber,red => blue
  | blue,amber | amber,blue => red
  | a,_ => a

theorem twice (a x : Three) : reflect a (reflect a x) = x := by cases a <;> cases x <;> rfl

theorem positive : Law reflect := by
  refine ⟨fun a x => ⟨_,twice a x⟩,?_,(overlap _).mpr ?_⟩
  · intro a x y eq
    exact (twice a x).symm.trans ((congrArg (reflect a) eq).trans (twice a y))
  · intro a b x
    cases a <;> cases b <;> cases x <;> rfl

theorem twoNames :
    let L := labelled reflect
    let a := (red,false)
    let b := (blue,true)
    Encounter L a b ∧ L a ≠ L b ∧ Neutral L a b (L (amber,false)) ∧
      ∀ t : Recipe Bool, t.make L (pair a b) ≠ t.make L (pair b a) := by
  refine ⟨⟨inherited positive,fun x => Prod.ext (twice red _) rfl,
    fun x => Prod.ext (twice blue _) rfl⟩,?_,⟨.join (.leaf false) (.leaf true),rfl,rfl⟩,?_⟩
  · intro h
    have bad := congrArg Prod.fst (congrFun h (red,true))
    cases bad
  · exact fun t eq => names reflect (red,false) (blue,true) (by decide) t (congrArg Prod.snd eq)

/-- Both contacts pass the full transport test, have identical
self-application and differ on the formation of new actions. -/
theorem sameDiagonal :
    Law reflect ∧ Law (uniform (id : Three → Three)) ∧
    D reflect = D (uniform id) ∧ Clash reflect red blue ∧
    ¬Clash (uniform id) red blue := by
  refine ⟨positive,(hidden id (fun _ _ e => e) (fun x => ⟨x,rfl⟩)).1,
    funext (fun x => ?_),?_,fun c => c rfl⟩
  · cases x <;> rfl
  · intro h
    have bad := congrFun h red
    cases bad

/-- A negative example with two genuinely clashing involutions and
no finite return. It does not rely on a finite enumeration cutoff. -/
def mirror (a x : Int) := 2*a-x

theorem noReturn : Encounter mirror 0 1 ∧ Clash mirror 0 1 ∧
    ¬∃ W, Neutral mirror 0 1 W := by
  have inv (a x : Int) : mirror a (mirror a x) = x := by unfold mirror; omega
  have h : Encounter mirror 0 1 := by
    refine ⟨⟨fun a x => ⟨_,inv a x⟩,?_,(overlap _).mpr ?_⟩,inv _,inv _⟩
    · intro a x y e
      exact (inv a x).symm.trans ((congrArg (mirror a) e).trans (inv a y))
    · intro a b x
      unfold mirror
      omega
  refine ⟨h,?_,?_⟩
  · intro e
    have bad : mirror 0 (mirror 1 0) = mirror 1 (mirror 0 0) := congrFun e 0
    unfold mirror at bad
    omega
  · rw [h.exactChoice]
    rintro ⟨n,e⟩
    have travel (k : Nat) : Nat.repeat h.frame.step k 0 = 2*(k:Int) := by
      induction k with
      | zero => rfl
      | succ k ih =>
        change mirror 1 (mirror 0 (Nat.repeat h.frame.step k 0)) = _
        rw [ih]
        unfold mirror
        omega
    have bad := e 0
    rw [travel] at bad
    omega

end UHM.ContactTransport.Limits
