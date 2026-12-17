import ActicaEpochTape
set_option autoImplicit false

/-! Two sets of contacts on the same doubling orbit. The source
is unchanged. Multiple contacts per line supply spatial asymmetry.
The local decision uses neither ring coordinates nor phase labels. -/
namespace OperationalNetwork.Actica.Temporal.Epoch
open Autonomy Wire

private theorem moving (x : Ring) (h : x ≠ 0) (n : Nat) : run advance n x ≠ 0 := by
  have step : ∀ z : Ring, z ≠ 0 → advance z ≠ 0 := by decide
  induction n generalizing x with
  | zero => exact h
  | succ n ih => exact ih _ (step _ h)

private theorem later (x : Ring) (h : x ≠ 0) (y : Ring) (hy : y ≠ 0) (k : Nat) :
    ∃ t ≥ k, run advance t x = y := by
  obtain ⟨n,hit⟩ := covers _ (moving x h k) _ hy
  exact ⟨k+n,Nat.le_add_right ..,by rw [append]; exact hit⟩

private theorem carry (x y : Ring) (reach : Hits advance x y) (n : Nat)
    (returns : run advance n x = x) : run advance n y = y := by
  obtain ⟨k,rfl⟩ := reach
  rw [← append,Nat.add_comm,append,returns]

/-- Even if the idle line and idle start are both excluded, each
phase has a corresponding line with the very same observations as
at any other phase. A common recovered output has to be constant. -/
theorem noPhase {M : Type} (D : Detector Bool M) (blind : D.Blind)
    (event : Ring → Bool) (b : Nat)
    (ok : ∀ x : Ring, x ≠ 0 → ∀ i : Ring, i ≠ 0 → ∀ m n, b ≤ n →
      D.pulse (D.read ((beacon advance id).trace x i) m (n+1)) = event (run advance n x))
    (x y : Ring) (a : x ≠ 0) (c : y ≠ 0) : event x = event y := by
  obtain ⟨m,_⟩ := blind
  have same : (beacon advance id).trace x x = (beacon advance id).trace y y := by
    funext n
    have eq : run advance n x = x ↔ run advance n y = y :=
      ⟨carry x y (covers x a y c) n,carry y x (covers y c x a) n⟩
    simp only [Opening.trace,beacon,id,eq]
  obtain ⟨n,lt,h⟩ := later x a x a b
  have e := ok x a x a m n lt
  rw [same,h,ok y c y c m n lt,carry x y (covers x a y c) n h] at e
  exact e.symm

/-- For binary observations the code 3 at width three is a pause
followed by a change, regardless of which level means contact. -/
def onset := window (R := Bool) 3 (fun c => decide (c = 3))

theorem change (a b c : Bool) (s : List Bool) :
    onset.pulse (onset.next (onset.next (onset.next s a) b) c) = true ↔
      a = b ∧ b ≠ c := by
  let f : Nat → Bool := fun j => match j with | 0 => a | 1 => b | _ => c
  have law := flushed 2 (fun z => decide (z = 3)) f s 0
  change onset.pulse (onset.next (onset.next (onset.next s a) b) c) =
    decide (code (fun j => f (0+j)) 3 = 3) at law
  rw [law]
  clear law
  unfold f
  revert a b c
  decide

/-- Contact sets are the first one, two and three positions of the
orbit of 1 under two successive doublings. On the ten-step circuit
the levels are 1000000000, 1010000000 and 1010100000 before recoding. -/
def contacts (x : Ring) (i : Site) :=
  decide (x = 1 ∨ (x = 4 ∧ i ≠ 0) ∨ (x = 5 ∧ i = 2))

def lamps (flip : Site → Bool) : Opening Site Ring Bool :=
  ⟨advance,fun x i => contacts x i != flip i⟩

def origin (x : Ring) := decide (x = 1)

variable (flip : Site → Bool)

private theorem unchanged (x : Ring) (i : Site) (n : Nat) :
    code ((lamps flip).trace x i) n = code ((lamps (fun _ => false)).trace x i) n := by
  have law : ∀ a b c : Bool, (a != c) = (b != c) ↔ a = b := by decide
  apply (codeEq ..).mpr
  intro j k _ _
  simp only [Opening.trace,lamps,law]

private theorem three : ∀ x : Ring, ∀ i : Site,
    decide (tag (lamps (fun _ => false)) 2 x i = 3) = origin (run advance 2 x) := by decide

theorem finds : onset.Settles (lamps flip) origin 2 := by
  apply implement (lamps flip) origin 2 (fun c => decide (c = 3))
  intro x i
  unfold tag
  rw [unchanged]
  exact three _ _

/-- At two readings there are just two possible equality tables.
One edge on which two lines disagree about change identifies the
two required outputs. This obstruction needs no finite census. -/
theorem mixedEdge {X I R M : Type} [DecidableEq R] (O : Opening I X R)
    (u : X) (i j : I) (still : O.view u i = O.view (O.step u) i)
    (moves : O.view u j ≠ O.view (O.step u) j)
    (D : Detector R M) (blind : D.Blind) (event : X → Bool)
    (b : Nat) (ok : D.Settles O event b) (short : b ≤ 1) (x : X) :
    event (O.step x) = event (O.step u) := by
  have two (y : X) (k : I) : code (O.trace y k) 2 =
      if O.view y k = O.view (O.step y) k then 0 else 1 := by
    simp only [code,row,Nat.mul_zero,Nat.zero_add]
    rfl
  have need := necessary O event D blind b ok 1 short x u i
  by_cases same : O.view x i = O.view (O.step x) i
  · exact need i ((codeEq ..).mp (by rw [two,two,ite_eq_left same,ite_eq_left still]))
  exact need j ((codeEq ..).mp (by rw [two,two,ite_eq_right same,ite_eq_right moves]))

/-- Three readings are necessary even with freedom to choose a
different nonconstant event. Doubling is onto on the ring. -/
theorem optimal {M : Type} (D : Detector Bool M) (blind : D.Blind)
    (event : Ring → Bool) (varies : ∃ x y, event x ≠ event y)
    (b : Nat) (ok : D.Settles (lamps flip) event b) : 2 ≤ b := by
  apply Nat.le_of_not_gt
  intro short
  have still : (lamps flip).view 2 0 = (lamps flip).view (advance 2) 0 := by
    exact congrArg (fun c => c != flip 0) (by decide : contacts 2 0 = contacts (advance 2) 0)
  have moves : (lamps flip).view 2 1 ≠ (lamps flip).view (advance 2) 1 := by
    exact (by decide : ∀ a : Bool,
      (contacts 2 1 != a) ≠ (contacts (advance 2) 1 != a)) (flip 1)
  have flat (x : Ring) : event x = event (advance 2) := by
    obtain ⟨u,rfl⟩ := (by decide : ∀ a : Ring, ∃ z, advance z = a) x
    exact mixedEdge (lamps flip) 2 0 1 still moves D blind event b ok (Nat.le_of_lt_succ short) u
  obtain ⟨x,y,e⟩ := varies
  exact e ((flat x).trans (flat y).symm)

private theorem values : ∀ i : Site, code ((lamps (fun _ => false)).trace 1 i) 5 =
    if i = 0 then 840 else if i = 1 then 730 else 725 := by decide

private theorem clearAt : Distinct (Opening.key ((lamps flip).sample 1 5).2) := by
  intro i j eq
  rw [Opening.faithful,Opening.faithful,unchanged flip,unchanged flip,values,values] at eq
  revert i j
  decide

private theorem orderedAt : sorted slots (Opening.key ((lamps flip).sample 1 5).2) = [2,1,0] := by
  have eq : Opening.key ((lamps flip).sample 1 5).2 = fun i : Site =>
      if i = 0 then 840 else if i = 1 then 730 else 725 := by
    funext i
    rw [Opening.faithful,unchanged,values]
  let h := Opening.key ((lamps flip).sample 1 5).2
  apply List.Perm.eq_of_pairwise (le := fun i j => h i ≤ h j)
    (fun a b _ _ r s => clearAt flip b a (Nat.le_antisymm r s)) (ordered slots h)
  · unfold h
    rw [eq]
    decide
  exact (reorder slots h).trans (by
    rw [← (by decide : slots.reverse = [2,1,0])]
    exact (List.reverse_perm slots).symm)

/-- An explicit physical ordering, repeatedly recovered after
arbitrary resets and start delays. No channel carries a reset bit. -/
theorem recoveredOrder (x : Ring) (live : x ≠ 0) (start : Site → Nat) (wait : Nat) :
    ∃ t ≥ wait, ∀ old, publish slots (profile onset (lamps flip) x start old (t+5)) =
      some [2,1,0] := by
  have reach (k : Nat) : ∃ t ≥ k, origin (run (lamps flip).step t x) = true := by
    obtain ⟨t,lt,e⟩ := later x live 1 (by decide) k
    exact ⟨t,lt,decide_eq_true e⟩
  have gap : Quiet (lamps flip) origin 1 4 := fun j h =>
    (by decide : ∀ k : Fin 4, origin (run advance (k.val+1) 1) = false) ⟨j,h⟩
  have again := republish onset (lamps flip) origin x (finds flip) start slots List.mem_finRange
    reach 1 (fun _ h => of_decide_eq_true h) 4 gap (clearAt flip) wait
  rw [orderedAt] at again
  exact again

#print axioms noPhase
#print axioms change
#print axioms finds
#print axioms optimal
#print axioms recoveredOrder
end OperationalNetwork.Actica.Temporal.Epoch
