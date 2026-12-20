import ActicaOccasion
set_option autoImplicit false

/-! A counterfactual transformation of *reports*, not a scheduler.
An incompatible list of alternatives need not itself be a history. -/
namespace UHM.Occasion
variable {E : Type} (S : Site E)

def polar (A : E → Prop) (e : E) :=
  Possible S e ∧ ∀ f, Possible S f → A f → ¬ Conflict S e f

variable {S} {A B : E → Prop} {e f : E}

theorem reverse_conflict (bad : Conflict S e f) : Conflict S f e := by
  obtain ⟨p,q,pe,qf,c⟩ := bad
  exact ⟨q,p,qf,pe,S.symm c⟩

theorem antitone (inc : Included A B) : Included (polar S B) (polar S A) :=
  fun _ h => ⟨h.1,fun y ok a => h.2 y ok (inc y a)⟩

theorem twice (p : Possible S e) (h : A e) : polar S (polar S A) e :=
  ⟨p,fun _ _ q c => q.2 _ p h (reverse_conflict c)⟩

theorem triple (S : Site E) (A : E → Prop) :
    polar S (polar S (polar S A)) = polar S A := by
  funext x
  apply propext
  exact ⟨fun h => ⟨h.1,fun y p a => h.2 y p (twice p a)⟩,fun h => twice h.1 h⟩

theorem fixed_iff : polar S A = A ↔ Maximal S A := by
  constructor
  · intro eq
    have write : ∀ x, polar S A x → A x := by rw [eq]; exact fun _ => id
    have read : ∀ x, A x → polar S A x := by rw [eq]; exact fun _ => id
    refine ⟨⟨?_,?_⟩,?_⟩
    · intro p q pq a
      have h := read q a
      apply write
      constructor
      · rintro ⟨_,_,u,v,c⟩
        exact h.1 ⟨_,_,S.trans u pq,S.trans v pq,c⟩
      rintro f possible af ⟨_,_,u,v,c⟩
      exact h.2 f possible af ⟨_,_,S.trans u pq,v,c⟩
    · intro x y hx hy bad
      exact (read x hx).2 y (read y hy).1 hy ⟨x,y,S.refl _,S.refl _,bad⟩
    intro B good inc e he
    exact write e ⟨compatible good he he,fun f _ hf => compatible good he (inc f hf)⟩
  intro m
  funext x
  apply propext
  constructor
  · intro h
    have allow : Allowed S A x :=
      ⟨h.1,fun y a => h.2 y (compatible m.1 a a) a⟩
    obtain ⟨B,b,inc,hx⟩ := (allowed_iff m.1).mp allow
    exact m.2 _ b inc _ hx
  exact fun a => ⟨compatible m.1 a a,fun _ _ f => compatible m.1 a f⟩

theorem upper (S : Site E) : polar S (fun _ => False) = Possible S := by
  funext x
  exact propext ⟨And.left,fun h => ⟨h,fun _ _ f => False.elim f⟩⟩

/-- Conditioning on an existing consistent partial history: the
second pass is the intersection of all its maximal extensions. -/
theorem conditional [DecidableRel S.before] [DecidableRel S.clash]
    (xs : List E) (full : ∀ x, x ∈ xs) [DecidablePred A] (h : Configuration S A) (e : E) :
    polar S (polar S A) e ↔ ∀ K, Maximal S K → Included A K → K e := by
  have ok (y : E) : polar S A y ↔ Allowed S A y :=
    ⟨fun p => ⟨p.1,fun _ a => p.2 _ (compatible h a a) a⟩,
     fun a => ⟨a.1,fun _ _ => a.2 _⟩⟩
  rw [forced_after xs full h]
  constructor
  · intro p
    exact ⟨(ok _).mp ⟨p.1,fun _ v a => p.2 _ v ⟨v,fun _ _ b => compatible h a b⟩⟩,
      fun _ a => p.2 _ a.1 ((ok _).mpr a)⟩
  exact fun p => ⟨p.1.1,fun _ _ y => p.2 _ ((ok _).mp y)⟩

theorem lower [DecidableRel S.before] [DecidableRel S.clash]
    (xs : List E) (full : ∀ x, x ∈ xs) (e : E) :
    polar S (polar S (fun _ => False)) e ↔ ∀ H, Maximal S H → H e := by
  rw [upper,forced_iff xs full]
  exact ⟨fun h => ⟨h.1,fun f p => h.2 f p p⟩,fun h => ⟨h.1,fun f p _ => h.2 f p⟩⟩

/-- With a conflict, no number of repetitions starting from the
empty report will select a history. This is an exact obstruction. -/
theorem oscillation (S : Site E) (n : Nat) :
    Nat.repeat (polar S) (2*n+1) (fun _ => False) = Possible S ∧
    Nat.repeat (polar S) (2*n+2) (fun _ => False) = polar S (Possible S) := by
  have r : Nat.repeat (polar S) (2*n+1) (fun _ => False) = Possible S := by
    induction n with
    | zero => exact upper S
    | succ n ih =>
      rw [Nat.mul_succ, Nat.add_right_comm]
      change polar S (polar S (Nat.repeat (polar S) (2*n+1) (fun _ => False))) = _
      rw [ih,← upper S,triple]
  exact ⟨r,congrArg (polar S) r⟩

theorem collapse : polar S (Possible S) = Possible S ↔
    ∀ x y, Possible S x → Possible S y → ¬ Conflict S x y := by
  refine ⟨fun eq x y px py => ?_,fun ok => ?_⟩
  · have h : polar S (Possible S) x := by rw [eq]; exact px
    exact h.2 y py py
  funext x
  exact propext ⟨And.left,fun px => ⟨px,fun y py _ => ok x y px py⟩⟩

end UHM.Occasion
