import EchoOrigin
set_option autoImplicit false

/-!
Run a device and then its reverse. The composite is fixed by reversal,
so the address test forces a single integer gain. Its pulse columns
measure that gain as a sum of squares. Closure of a finite device menu
under composition rules out amplification.
-/
namespace OperationalNetwork.EchoSource.Menu
variable {A I : Type} [DecidableEq I] {M : Menu A I}

/-- The gain is measured on a single fixed signal and port. -/
def Source.gain (s : M.Source) (a : A) :=
  M.run (M.link (M.back a) a) (ones I) s.port

theorem Source.roundTrip (s : M.Source) (a : A) (v : I → Int) (i : I) :
    M.run (M.back a) (M.run a v) i = s.gain a * v i := by
  let d := M.link (M.back a) a
  have self : M.back d = d := by rw [show d = M.link (M.back a) a by rfl,M.reverse,M.twice]
  have e := s.unaddressed d v i
  rw [self] at e
  have scalar : M.run d v i = M.run d (fun _ => v i) s.port := by omega
  have linear := integerScale (fun n => M.run d (fun _ => n) s.port)
    (fun b c => M.add d (fun _ => b) (fun _ => c) s.port) (v i)
  rw [← M.wire,Int.mul_comm]
  exact scalar.trans linear

theorem Source.column (s : M.Source) (a : A) (i : I) :
    ((addresses s.ports).map (fun j => (M.run a (pulse i) j)^2)).sum = s.gain a := by
  have e := linearTable s.ports s.full (fun v => M.run (M.back a) v i)
    (fun u v => M.add (M.back a) u v i) (M.run a (pulse i))
  simp only [s.roundTrip,s.reciprocal a,show pulse i i = 1 by simp [pulse],Int.mul_one] at e
  simpa only [Int.pow_succ,Int.pow_zero,Int.one_mul] using e.symm

theorem Source.unitColumn (s : M.Source) (a : A)
    (unit : ∀ v, M.run (M.back a) (M.run a v) = v) (i : I) :
    ((addresses s.ports).map (fun j => (M.run a (pulse i) j)^2)).sum = 1 := by
  rw [s.column]
  have e := s.roundTrip a (ones I) s.port
  rw [unit,ones,Int.mul_one] at e
  exact e.symm

theorem covered (l : List I) (j : I) (mem : j ∈ l) : j ∈ addresses l := by
  induction l with
  | nil => cases mem
  | cons i l ih =>
    rw [addresses]
    split
    · rename_i old
      apply ih
      rcases List.mem_cons.mp mem with rfl|tail
      · exact old
      exact tail
    rcases List.mem_cons.mp mem with rfl|tail
    · exact .head _
    exact .tail _ (ih tail)

omit [DecidableEq I] in
theorem sumBound (f : I → Int) (l : List I) :
    let total := (l.map (fun j => (f j)^2)).sum
    0 ≤ total ∧ ∀ j ∈ l, (f j)^2 ≤ total := by
  induction l with
  | nil => exact ⟨Int.le_refl 0,fun _ h => by cases h⟩
  | cons i l ih =>
    obtain ⟨nonneg,bound⟩ := ih
    simp only [List.map_cons,List.sum_cons]
    have sq := Int.sq_nonneg (f i)
    refine ⟨Int.add_nonneg sq nonneg,fun j h => ?_⟩
    rcases List.mem_cons.mp h with rfl|tail
    · omega
    have := bound j tail
    omega

theorem Source.nonnegative (s : M.Source) (a : A) : 0 ≤ s.gain a := by
  rw [← s.column a s.port]
  exact (sumBound _ _).1

theorem Source.zeroGain (s : M.Source) (a : A) (zero : s.gain a = 0) :
    ∀ v i, M.run a v i = 0 := by
  intro v i
  apply pulseExt s.ports s.full (fun u => M.run a u i) (fun _ => 0)
    (fun u w => M.add a u w i) (fun _ _ => rfl) _ v
  intro j
  have le := (sumBound (M.run a (pulse j)) (addresses s.ports)).2 i (covered _ i (s.full i))
  rw [s.column,zero] at le
  have sq := Int.sq_nonneg (M.run a (pulse j) i)
  have e := Int.le_antisymm le sq
  simp only [Int.pow_succ,Int.pow_zero,Int.one_mul] at e
  exact (Int.mul_eq_zero.mp e).elim id id

/-- A finite list and an initial candidate suffice, without a choice
of maximizer from a set or decidable equality on device names. -/
private theorem upper (f : A → Int) (seed : A) (labels : List A) :
    ∃ b, ∀ c ∈ labels, f c ≤ f b := by
  induction labels with
  | nil => exact ⟨seed,fun _ h => by cases h⟩
  | cons a labels ih =>
    obtain ⟨b,maximal⟩ := ih
    rcases Int.le_total (f a) (f b) with le|le
    · refine ⟨b,fun c h => ?_⟩
      rcases List.mem_cons.mp h with rfl|tail
      · exact le
      exact maximal c tail
    refine ⟨a,fun c h => ?_⟩
    rcases List.mem_cons.mp h with rfl|tail
    · exact Int.le_refl _
    exact Int.le_trans (maximal _ tail) le

theorem Source.gainCases (s : M.Source) (labels : List A) (full : ∀ a, a ∈ labels) (a : A) :
    s.gain a = 0 ∨ s.gain a = 1 := by
  have nn := s.nonnegative a
  by_cases zero : s.gain a = 0
  · exact .inl zero
  let f (b : A) := M.run b (ones I) s.port
  obtain ⟨b,maximal⟩ := upper f a labels
  have lower : s.gain a ≤ f b := maximal _ (full (M.link (M.back a) a))
  have pos : 0 < f b := by omega
  have le := maximal _ (full (M.link (M.link (M.back a) a) b))
  unfold f at le
  rw [M.wire,M.wire,s.roundTrip] at le
  have one : s.gain a ≤ 1 :=
    Int.le_of_mul_le_mul_right (Int.le_trans le (Int.le_of_eq (Int.one_mul (f b)).symm)) pos
  exact .inr (by omega)

theorem Source.norm (s : M.Source) (labels : List A) (full : ∀ a, a ∈ labels) (a : A) :
    (∀ v i, M.run a v i = 0) ∨ (∀ v, M.run (M.back a) (M.run a v) = v) := by
  rcases s.gainCases labels full a with zero|one
  · exact .inl (s.zeroGain a zero)
  right
  intro v
  funext i
  rw [s.roundTrip,one,Int.one_mul]

#print axioms Source.roundTrip
#print axioms Source.unitColumn
#print axioms Source.zeroGain
#print axioms Source.gainCases
#print axioms Source.norm
end OperationalNetwork.EchoSource.Menu
