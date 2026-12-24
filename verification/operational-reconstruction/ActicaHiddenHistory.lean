import ActicaControlBoundary
import ActicaTail
set_option autoImplicit false

/-! What can the observer infer about the unobserved state? Only the
visible actions and probes are fixed. The simulator's extra state is
included in its size. All commands are total and may be repeated. -/
namespace UHM.HiddenHistory
open MathFoundations.Autogeny.ActionObservation PersistentFrame ControlBoundary
variable {X Y A O : Type} (S : System X A O Bool)

def Simulates (T : System Y A O Bool) (init : X → Y) :=
  ∀ x w o, T.read o (run T w (init x)) = S.read o (run S w x)

/-- An unbounded, initially empty record makes every raw step
injective, even for the overwrite. No extra tests are added. -/
def tape : System (X × List X) A O Bool where
  step a z := (S.step a z.1,z.1 :: z.2)
  read o z := S.read o z.1

theorem unlimited : Faithful (tape S) ∧ Simulates S (tape S) (fun x => (x,[])) := by
  constructor
  · intro a x y eq
    have e : x.1 :: x.2 = y.1 :: y.2 := congrArg Prod.snd eq
    exact Prod.ext (List.cons.inj e).1 (List.cons.inj e).2
  · have agree (w : List A) (x : X) (l : List X) :
        (run (tape S) w (x,l)).1 = run S w x := by
      induction w generalizing x l with
      | nil => rfl
      | cons a _ ih => exact ih (S.step a x) (x::l)
    exact fun x w o => congrArg (S.read o) (agree w x [])

private theorem back (Z : Type) (zs : List Z) (f : Z → Z) (inj : Function.Injective f) (z : Z)
    (all : ∀ i, i ≤ zs.length → Nat.repeat f i z ∈ zs) :
    ∃ k, k+1 ≤ zs.length ∧ Nat.repeat f (k+1) z = z := by
  let seq := fun n : Nat => (⟨Nat.repeat f (min n zs.length) z,
    all _ (Nat.min_le_right _ _)⟩ : {u // u ∈ zs})
  obtain ⟨i,j,lt,bound,eq⟩ := OperationalNetwork.Actica.Tail.repeatVisit
    zs.attach (fun x => List.mem_attach _ x) seq
  rw [List.length_attach] at bound
  have h : Nat.repeat f (min i zs.length) z = Nat.repeat f (min j zs.length) z :=
    congrArg Subtype.val eq
  rw [Nat.min_eq_left (Nat.le_trans (Nat.le_of_lt lt) bound),Nat.min_eq_left bound] at h
  have cancel (n m : Nat) (l : n < m) (e : Nat.repeat f n z = Nat.repeat f m z) :
      ∃ k, k+1 ≤ m ∧ Nat.repeat f (k+1) z = z := by
    induction n generalizing m with
    | zero =>
      cases m with
      | zero => exact False.elim (Nat.not_lt_zero _ l)
      | succ m => exact ⟨m,Nat.le_refl _,e.symm⟩
    | succ n ih =>
      cases m with
      | zero => exact False.elim (Nat.not_lt_zero _ l)
      | succ m =>
        obtain ⟨k,b,r⟩ := ih m (Nat.lt_of_succ_lt_succ l) (inj e)
        exact ⟨k,Nat.le_succ_of_le b,r⟩
  obtain ⟨k,b,r⟩ := cancel i j lt h
  exact ⟨k,Nat.le_trans b bound,r⟩

private theorem multiple (f : X → X) (x : X) (n : Nat) (h : Nat.repeat f n x = x)
    (k : Nat) : Nat.repeat f (k*n) x = x := by
  have add (i j : Nat) : Nat.repeat f (i+j) x = Nat.repeat f j (Nat.repeat f i x) := by
    induction j with
    | zero => rfl
    | succ _ ih => exact congrArg f ih
  induction k with
  | zero => rw [Nat.zero_mul]; rfl
  | succ k ih => rw [Nat.succ_mul,add,ih,h]

/-- B+1 consecutive visits to a list of size B suffice separately
on the two trajectories. Their periods need not coincide. -/
theorem recover (rev : Faithful S) (w : List A) (x y : X) (states : List X)
    (visits : ∀ z, z = x ∨ z = y → ∀ i, i ≤ states.length →
      Nat.repeat (run S w) i z ∈ states)
    (e : Equivalent S (run S w x) (run S w y)) : Equivalent S x y := by
  have inj (p : List A) : Function.Injective (run S p) := by
    induction p with
    | nil => exact fun _ _ eq => eq
    | cons a _ ih => exact ih.comp (rev a)
  obtain ⟨a,_,ha⟩ := back _ states _ (inj w) x (visits x (.inl rfl))
  obtain ⟨b,_,hb⟩ := back _ states _ (inj w) y (visits y (.inr rfl))
  have later (n : Nat) : Equivalent S (Nat.repeat (run S w) (n+1) x)
      (Nat.repeat (run S w) (n+1) y) := by
    induction n with
    | zero => exact e
    | succ n ih => exact carry S w ih
  have old := later ((a+1)*b+a)
  rw [Nat.add_assoc,← Nat.mul_succ] at old
  have l := multiple _ _ _ ha (b+1)
  rw [Nat.mul_comm] at l
  rw [l,multiple _ _ _ hb (a+1)] at old
  exact old

theorem finite (states : List X) (all : ∀ x, x ∈ states)
    (rev : Faithful S) : Stable S [] :=
  fun x y w => recover S rev w x y states (fun _ _ _ _ => all _)

private theorem inspect (P : Nat → Prop) [DecidablePred P] (n : Nat) :
    (∀ i, i ≤ n → P i) ∨ ∃ i, i ≤ n ∧ ¬P i := by
  induction n with
  | zero =>
    by_cases h : P 0
    · exact .inl (fun i l => Nat.eq_zero_of_le_zero l ▸ h)
    · exact .inr ⟨0,Nat.le_refl _,h⟩
  | succ n ih =>
    rcases ih with prev|⟨i,l,h⟩
    · by_cases h : P (n+1)
      · exact .inl (fun i l => (Nat.eq_or_lt_of_le l).elim
          (fun e => e.symm ▸ h) (fun t => prev i (Nat.le_of_lt_succ t)))
      · exact .inr ⟨_,Nat.le_refl _,h⟩
    · exact .inr ⟨_,Nat.le_succ_of_le l,h⟩

/-- A persistent observational merger in an injective realization
must leave every finite sublevel. The bound includes tick zero.
The energy ceiling and its complete state count are independent data. -/
theorem escape (rev : Faithful S) (w : List A) (x y : X)
    (old : ¬Equivalent S x y) (lost : Equivalent S (run S w x) (run S w y))
    (energy : X → Int) (limit : Int) (states : List X)
    (cover : ∀ z, energy z ≤ limit → z ∈ states) :
    ∃ i, i ≤ states.length ∧ (limit < energy (Nat.repeat (run S w) i x) ∨
      limit < energy (Nat.repeat (run S w) i y)) := by
  let ok := fun z i => energy (Nat.repeat (run S w) i z) ≤ limit
  rcases inspect (ok x) states.length with a|⟨i,l,h⟩
  · rcases inspect (ok y) states.length with b|⟨i,l,h⟩
    · apply False.elim
      apply old
      apply recover S rev w x y states _ lost
      rintro z (rfl|rfl) i l
      · exact cover _ (a i l)
      · exact cover _ (b i l)
    · exact ⟨i,l,.inr (Int.lt_of_not_ge h)⟩
  · exact ⟨i,l,.inl (Int.lt_of_not_ge h)⟩

theorem necessary (T : System Y A O Bool) (init : X → Y) (sim : Simulates S T init)
    (ys : List Y) (all : ∀ y, y ∈ ys) (rev : Faithful T) : Stable S [] := by
  intro x y w e
  have h : Equivalent T (run T w (init x)) (run T w (init y)) := by
    apply (equivalent_iff_all_words _ _ _).mpr
    intro o q
    rw [← append,← append,sim,sim,append,append]
    exact (equivalent_iff_all_words _ _ _).mp e o q
  have old := finite T ys all rev (init x) (init y) w h
  apply (equivalent_iff_all_words _ _ _).mpr
  intro o q
  rw [← sim,← sim]
  exact (equivalent_iff_all_words _ _ _).mp old o q

def reduced : System (Frame S []) A O Bool where
  step a := localStep S [] [a]
  read o := Quotient.lift (S.read o) (fun _ _ h => h _ (.seed o))

theorem reduction : Simulates S (reduced S) (label S []) := by
  intro x w o
  induction w generalizing x with
  | nil => rfl
  | cons a _ ih => exact ih (S.step a x)

/-- A finite list of representatives of observable classes suffices,
even when the raw state is infinite. The criterion is necessary for
every simulator, not only a quotient or a state-by-state lift. -/
theorem criterion (xs : List X) (covers : ∀ x, ∃ y ∈ xs, Equivalent S x y) :
    Stable S [] ↔ ∃ (Z : Type) (T : System Z A O Bool) (init : X → Z) (zs : List Z),
      (∀ z, z ∈ zs) ∧ Faithful T ∧ Simulates S T init := by
  constructor
  · intro h
    refine ⟨_,reduced S,label S [],xs.map (label S []),?_,
      fun a => (PersistentFrame.criterion S []).mp h [a],reduction S⟩
    intro z
    refine Quotient.inductionOn z ?_
    intro x
    obtain ⟨y,mem,e⟩ := covers x
    exact List.mem_map.mpr ⟨y,mem,Quotient.sound (equivalent_symm S e)⟩
  · rintro ⟨_,T,init,zs,all,rev,sim⟩
    exact necessary S T init sim zs all rev

end UHM.HiddenHistory
