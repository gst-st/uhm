import ActicaArena
set_option autoImplicit false

/-! What if all incomplete future-stable descriptions together still
miss something? The quantifier ranges over *left* congruences. Testing
only normal subgroups or two-sided quotients would weaken the result. -/
namespace OperationalNetwork.Actica
variable {A I : Type} {G : Arena A} {V : View G I}
local infixl:70 " ◇ " => G.mul

/-- No bits, signs, cardinality, subgroup or prescribed return element. -/
def Square (G : Arena A) (V : View G I) :=
  ∀ a, ¬ Inside G V a → ∀ k, Inside G V k → k ≠ G.e → G.mul a a = k

theorem View.eqv (V : View G I) : Loss G (fun x y => V.atPort x = V.atPort y) where
  refl _ := rfl
  symm := Eq.symm
  trans := Eq.trans
  step := V.stable
  merges := by
    obtain ⟨x,d,h⟩ := V.hidden
    exact ⟨x,G.e,d,h⟩

theorem Inside.shift {k : A} (p : Inside G V k) (a : A) : V.atPort (a ◇ k) = V.atPort a :=
  (V.stable a k G.e p).trans (congrArg _ (G.right a))

theorem Inside.prod {k t : A} (h : Inside G V k) (p : Inside G V t) :
    Inside G V (k ◇ t) := (p.shift k).trans h

theorem View.square (V : View G I) (a : A) : Inside G V (a ◇ a) := by
  have h := V.twice a G.e
  rwa [G.right] at h

variable [DecidableEq A]

theorem Inside.back {k : A} (h : Inside G V k) : Inside G V (G.rev k) := by
  have b := h.shift (G.rev k)
  rw [G.undo] at b
  exact b.symm

theorem View.diff (V : View G I) (a b : A) :
    V.atPort a = V.atPort b ↔ Inside G V (G.rev a ◇ b) := by
  constructor
  · intro h
    have r := V.stable (G.rev a) b a h.symm
    rwa [G.undo] at r
  intro h
  have p := h.shift a
  rw [G.restore] at p
  exact p.symm

theorem Loss.atStart {R : A → A → Prop} (l : Loss G R) :
    ∃ a, a ≠ G.e ∧ R G.e a := by
  obtain ⟨x,y,d,h⟩ := l.merges
  have r := l.step (G.rev x) x y h
  rw [G.undo] at r
  exact ⟨_,fun e => d (G.sameLeft (a := G.rev x) ((G.undo x).trans e.symm)),r⟩

/-- Observing the conjugate of one command is a genuine incomplete
experiment whenever that command is active. -/
theorem Finest.central (all : Finest G V) {k : A} (h : Inside G V k) (a : A) :
    k ◇ a = a ◇ k := by
  by_cases trivial : a = G.e
  · rw [trivial,G.left,G.right]
  let f := fun t => (t ◇ a) ◇ G.rev t
  have identity : f G.e = a := by
    have ie : G.rev G.e = G.e := (G.unique (G.left G.e)).symm
    simp only [f,ie,G.left,G.right]
  have agrees : f a = a := by simp only [f,G.assoc,G.redo,G.right]
  have law (t x : A) : f (t ◇ x) = t ◇ (f x ◇ G.rev t) := by
    simp only [f,G.backward,G.assoc]
  have l : Loss G (fun x y => f x = f y) :=
    ⟨⟨fun _ => rfl,Eq.symm,Eq.trans⟩,
      fun b x y e => by change f _ = f _; rw [law,law,e],
      ⟨a,G.e,trivial,agrees.trans identity.symm⟩⟩
  have val : f k = a := (all _ l k G.e h).trans identity
  apply G.sameRight (a := G.rev k)
  rw [G.assoc a,G.redo,G.right]
  exact val

/-- Forget the order in every right pair under one involution. -/
def Blend (G : Arena A) (a x y : A) := x = y ∨ x = G.mul y a

omit [DecidableEq A] in
theorem blendLoss {b : A} (ne : b ≠ G.e) (u : b ◇ b = G.e) : Loss G (Blend G b) := by
  have cancel (y : A) : y ◇ b ◇ b = y := by rw [G.assoc,u,G.right]
  refine ⟨⟨fun _ => .inl rfl, ?_, ?_⟩,?_,⟨b,G.e,ne,.inr (G.left b).symm⟩⟩
  · rintro x y (e|e)
    · exact .inl e.symm
    exact .inr (by rw [e,cancel])
  · rintro x y z (e|e) h'
    · rwa [e]
    rcases h' with f|f
    · exact .inr (by rw [e,f])
    exact .inl (by rw [e,f,cancel])
  · rintro a x y (e|e)
    · exact .inl (by rw [e])
    exact .inr (by rw [e,G.assoc])

omit [DecidableEq A] in
theorem Finest.involution (all : Finest G V) {b : A} (ne : b ≠ G.e) (u : b ◇ b = G.e)
    {k : A} (h : Inside G V k) : k = G.e ∨ k = b := by
  have loss := blendLoss ne u
  have eq : k = G.e ∨ k = G.e ◇ b := all _ loss k G.e h
  rwa [G.left] at eq

omit [DecidableEq A] in
theorem Finest.long (all : Finest G V) {a : A} (out : ¬ Inside G V a) : a ◇ a ≠ G.e := by
  intro short
  obtain ⟨k,ne,h⟩ := V.hidden
  have eq := (all.involution (fun e => out (by rw [e]; rfl)) short h).resolve_left ne
  exact out (eq ▸ h : Inside G V a)

/-- A split by squares of hidden commands would also be a legal
incomplete observation. Its existence produces a visible involution. -/
theorem Finest.short (all : Finest G V) {k : A} (hk : Inside G V k) : k ◇ k = G.e := by
  by_cases done : k ◇ k = G.e
  · exact done
  let r := fun x y => ∃ t, Inside G V t ∧ x = y ◇ (t ◇ t)
  have loss : Loss G r := by
    refine ⟨⟨?_,?_,?_⟩,?_,⟨_,G.e,done,k,hk,(G.left _).symm⟩⟩
    · exact fun x => ⟨G.e,rfl,by rw [G.left,G.right]⟩
    · rintro x y ⟨t,h,rfl⟩
      exact ⟨G.rev t,h.back,by rw [← G.backward,G.assoc,G.redo,G.right]⟩
    · rintro x y z ⟨t,h,rfl⟩ ⟨s,p,rfl⟩
      refine ⟨s ◇ t,p.prod h,?_⟩
      rw [G.assoc z,G.assoc s t,← G.assoc t,all.central h s]
      simp only [G.assoc]
    · rintro a x y ⟨t,h,rfl⟩
      exact ⟨t,h,G.assoc _ _ _ |>.symm⟩
  obtain ⟨a,out⟩ := V.visible
  obtain ⟨t,h,eq⟩ := all _ loss _ _ (V.square a)
  rw [G.left] at eq
  apply False.elim
  apply all.long (a := a ◇ G.rev t) (fun p => out ((h.back.shift a).symm.trans p))
  rw [G.assoc,← G.assoc (G.rev t),all.central h.back a,G.assoc a (G.rev t),
    ← G.assoc a a,eq,← G.backward,G.redo]

theorem Finest.squareLaw (all : Finest G V) : Square G V := by
  intro a out k h ne
  exact (all.involution ne (all.short h) (V.square a)).resolve_left (all.long out)

variable [DecidableEq I]

theorem Square.finest (s : Square G V) : Finest G V := by
  intro R l x y eq
  have merge (k : A) (h : Inside G V k) : R G.e k := by
    by_cases trivial : k = G.e
    · rw [trivial]; exact l.refl _
    obtain ⟨b,live,e⟩ := l.atStart
    by_cases vis : V.atPort b = V.atPort G.e
    · obtain ⟨a,out⟩ := V.visible
      rwa [← s a out k h trivial,s a out b vis live]
    have q := l.step b G.e b e
    rw [G.right,s b vis k h trivial] at q
    exact l.trans e q
  have lift := l.step x _ _ (merge _ ((V.diff _ _).mp eq))
  rwa [G.right,G.restore] at lift

theorem lossIff (V : View G I) : Finest G V ↔ Square G V := ⟨Finest.squareLaw,Square.finest⟩

#print axioms Finest.central
#print axioms Finest.short
#print axioms lossIff
end OperationalNetwork.Actica
