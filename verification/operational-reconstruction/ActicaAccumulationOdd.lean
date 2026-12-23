import ActicaAccumulationGrowth
set_option autoImplicit false

namespace UHM.Accumulation
open ContactTransport ContactTrace.Panel.Echo
variable {X : Type} {L : X → X → X} {ps w : Path X} {p : X × X} {x y : X}

def Odd (L : X → X → X) := ∀ w : Path X, ∃ k : Nat,
  ∀ x, Nat.repeat (play L w) (2*k+1) x = x

theorem odd [DecidableEq X] {a b : X} (e : Encounter L a b)
    (faith : Function.Injective L) (span : e.frame.Spans a) : Odd L := by
  obtain ⟨m,_,parity,per⟩ := OrbitSupport.lengthLaw e span
  have linear (w : Path X) : ∃ i, play L w = e.frame.shift i := by
    induction w with
    | nil => exact ⟨0,rfl⟩
    | cons p w ih =>
      have all := OrbitSupport.covers e (e.honest faith a) span
      obtain ⟨i,hi⟩ := all p.1
      obtain ⟨j,hj⟩ := all p.2
      obtain ⟨k,hk⟩ := ih
      refine ⟨2*j-2*i+k,funext fun t => ?_⟩
      rw [play,hk,e.frame.add,effect,Function.comp_apply,← hi,← hj,
        OrbitSupport.rowPoint e (e.honest faith a) span,
        OrbitSupport.rowPoint e (e.honest faith a) span,e.frame.product]
  intro w
  obtain ⟨i,hi⟩ := linear w
  have rep (n : Nat) (x : X) : Nat.repeat (play L w) n x = e.frame.shift (n*i) x := by
    induction n with
    | zero => simp [Nat.repeat,e.frame.zero]
    | succ n ih =>
      rw [Nat.repeat,ih,hi,Int.natCast_add,Int.natCast_one,Int.add_mul,Int.one_mul,
        Int.add_comm (_ * i),e.frame.add]
  refine ⟨m/2,fun x => ?_⟩
  rw [show 2*(m/2)+1=m by omega,rep]
  exact (per _).mpr ⟨i,rfl⟩ x

theorem power (legal : Legal ps w) (u : Accessible L x ps y) (n : Nat) :
    Accessible L x ps (Nat.repeat (play L w) n y) := by
  induction n with
  | zero => exact u
  | succ n ih =>
    obtain ⟨v,m,eq⟩ := ih
    refine ⟨w ++ v,fun q h => (List.mem_append.mp h).elim (legal q) (m q),?_⟩
    unfold point at eq ⊢
    rw [concatenate,eq]
    rfl

/-- Even for a bank of positive words, a collision with the new
coset at any old target supplies a route to the new step itself. -/
theorem returnToRoot (h : Flat L) (o : Odd L) (u : Accessible L x ps y)
    (hit : Accessible L x ps (effect L p y)) : Accessible L x ps (effect L p x) := by
  obtain ⟨w,legal,rfl⟩ := u
  obtain ⟨k,period⟩ := o w
  have eq (n : Nat) (t : X) : Nat.repeat (play L w) n (effect L p t) =
      effect L p (Nat.repeat (play L w) n t) := by
    induction n with
    | zero => rfl
    | succ n ih => rw [Nat.repeat,Nat.repeat,ih,route h]
  have first (n : Nat) : Nat.repeat (play L w) n (point L x w) =
      Nat.repeat (play L w) (n+1) x := by
    induction n with
    | zero => rfl
    | succ n ih => exact congrArg (play L w) ih
  have back := power legal hit (2*k)
  rwa [eq,first,period] at back

theorem halve (h : Flat L) (o : Odd L)
    (hit : Accessible L x ps (effect L p (effect L p x))) :
    Accessible L x ps (effect L p x) := by
  obtain ⟨w,legal,eq⟩ := hit
  obtain ⟨k,per⟩ := o [p]
  let step := effect L p
  have twice (n : Nat) : Nat.repeat (play L w) n x = Nat.repeat step (2*n) x := by
    induction n with
    | zero => rfl
    | succ n ih =>
      rw [Nat.repeat,Nat.mul_succ,Nat.repeat,Nat.repeat,← ih]
      have push (j : Nat) : Nat.repeat (play L w) j (step (step x)) =
          step (step (Nat.repeat (play L w) j x)) := by
        induction j with
        | zero => rfl
        | succ j hj =>
          rw [Nat.repeat,Nat.repeat,hj]
          unfold step
          rw [route h,route h]
      have start (j : Nat) : play L w (Nat.repeat (play L w) j x) =
          Nat.repeat (play L w) j (step (step x)) := by
        induction j with
        | zero => exact eq
        | succ j hj => exact congrArg (play L w) hj
      exact (start n).trans (push n)
  have found := power (L := L) legal (root _ x) (k+1)
  change ∀ t, Nat.repeat step (2*k+1) t = t at per
  rwa [twice,Nat.mul_succ,Nat.repeat,per] at found

end UHM.Accumulation
