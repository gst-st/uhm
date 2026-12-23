import ActicaContactSubstitution
set_option autoImplicit false

/-! One contact law. With the anchor fixed, a silent archive gains
a new preparation when a third event arrives. Moving the anchor to
the inert site blocks every such experiment. -/
namespace UHM.ContactTrace.Panel.Echo.Contrast
open ContactTransport ActicaReturnFamily

variable {X : Type} {L : X → X → X} {lamp : X → Bool} {a : X}

theorem staticBlind (h : Bench L lamp a) {x y : X} (agree : L x (L a a) = L y (L a a))
    (base : List (Device X)) (s t : X × X) (i j : Nat) :
    read L lamp a base [] (wait L (capture L a s x) i) =
    read L lamp a base [] (wait L (capture L a t y) j) := by
  unfold read
  rw [firstRead h,firstRead h,agree]
  rfl

/-- A trigger valid independently of carrier size or panel contents. -/
theorem fresh (h : Bench L lamp a) {x y u : X} {xs : List X}
    (mx : x ∈ xs) (my : y ∈ xs) (mu : u ∈ xs) (agree : L x (L a a) = L y (L a a))
    (diff : L x (L a (L u (L a a))) ≠ L y (L a (L u (L a a))))
    (base : List (Device X)) : (discover L lamp a base [] xs 1).isSome = true := by
  refine (complete h).mpr ⟨[capture L a (a,a) u],?_,Nat.le_refl _,x,mx,y,my,
    staticBlind h agree base (a,a) (a,a) 0 0,?_⟩
  · intro p mp
    obtain rfl := List.mem_singleton.mp mp
    exact List.mem_append.mpr (.inl (List.mem_map.mpr ⟨u,mu,rfl⟩))
  have e (v z : X) : effect L (capture L a (a,a) v) z = L v (L a z) := firstRead h _ _ _ 0
  change effect L _ (effect L _ a) ≠ effect L _ (effect L _ a)
  rw [e,e,e]
  exact diff

abbrev Site := Option (Fin 3)
def act : Site → Site → Site
  | none, z => z
  | some i, z => z.map (reflect i)
def lampAt (i z : Site) := decide (z = i)

theorem model (i : Site) : Bench act (lampAt i) i := by
  have rev (s : Site) : Mirror act s := by
    intro z
    cases s with
    | none => rfl
    | some s =>
      cases z with
      | none => rfl
      | some z => exact congrArg some (involution s z)
  refine ⟨⟨fun s z => ⟨_,rev s z⟩,fun s => Function.LeftInverse.injective (rev s),
    (overlap _).mpr ?_⟩,rev,fun _ _ l r => (of_decide_eq_true l).trans
      (of_decide_eq_true r).symm,decide_eq_true rfl⟩
  rintro (_|s) (_|t) (_|z) <;> try rfl
  exact congrArg some ((laws (n := 3) 2 rfl).1.moves s t z)

def fixture : List (Device Site) :=
  [⟨(some 0,some 0),(some 0,some 0),(some 0,some 0)⟩]

def stream : List Site := [some 0,none,some 1]

/-- With only the two old actions, agreement is final. A third trace
lets the controller discover a question. No change of detector. -/
theorem activation :
    let a : Site := some 0
    let lamp := lampAt a
    let state := learner act lamp a fixture stream
    Rest act lamp a fixture [some 0,none] initial ∧
    propose act lamp a fixture stream initial = none ∧
    (state 1).paths.length = 3 ∧
    (state 2).questions.length = 1 ∧
    read act lamp a fixture (state 2).questions (capture act a (a,a) (some 0)) ≠
      read act lamp a fixture (state 2).questions (capture act a (a,a) none) := by
  dsimp only
  refine ⟨⟨by decide,by decide⟩,by decide,by decide,by decide,by decide⟩

theorem inert (s : Site) : act s none = none := by cases s <;> rfl

theorem blind (xs : List Site) (w : Path Site) : point act none w = none ∧
    Rest act (lampAt none) none [] xs initial := by
  have stays (w : Path Site) : point act none w = none := by
    induction w with
    | nil => rfl
    | cons p ps ih =>
      change act p.2 (act p.1 (point act none ps)) = none
      rw [ih,inert,inert]
  refine ⟨stays w,?_,?_⟩
  · change discover act (lampAt none) none [] [] xs 0 = none
    cases e : discover act (lampAt none) none [] [] xs 0 with
    | none => rfl
    | some t =>
      obtain ⟨v,_,_,_,_,_,_,_,d⟩ := (complete (model none)).mp (by rw [e];rfl)
      exfalso
      apply d
      simp only [effect,Function.comp_apply,stays,inert]
  apply (fixed (n := 0) (model none)).mpr
  rintro z ⟨v,_,rfl⟩
  exact ⟨[],List.mem_cons_self,(stays v).symm⟩

end UHM.ContactTrace.Panel.Echo.Contrast
