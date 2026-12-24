import ActicaPredictDepth
import ActicaPredictSource
set_option autoImplicit false

/-! One feedback edge changes the prediction problem. An unbounded
delay and an unbounded number of one-step answers are different defects. -/
namespace UHM.PredictGate
open PredictWire PredictClosure
open OperationalNetwork.Inquiry.Waiting (Path)

/-- 0 → 1 ↔ 2 ↔ ... . Only 1 → 0 depends on the switch. -/
def line (b : Bool) (i j : Nat) :=
  decide (j = i+1) || (decide (i = j+1) && (b || decide (j ≠ 0)))

theorem single (i j : Nat) : line true i j ≠ line false i j ↔ i = 1 ∧ j = 0 := by
  by_cases t : j = 0
  · subst j
    have h : (0:Nat) ≠ i + 1 := Nat.zero_ne_add_one i
    simp only [line,decide_eq_false h,Bool.false_or,Bool.true_or,Bool.and_true,
      ne_eq,not_true_eq_false,decide_false,Bool.or_self,Bool.and_false,
      Bool.not_eq_false,decide_eq_true_eq,and_true]
  simp [line,t]

theorem entry (b : Bool) (n : Nat) : Path (Edge (line b)) 0 n := by
  induction n with
  | zero => exact .nil
  | succ n ih => exact ih.cat (.single (by simp [Edge,line]))

private theorem terminal {i j : Nat} (p : Path (Edge (line false)) i j)
    (z : j = 0) : i = 0 := by
  induction p with
  | nil => exact z
  | @cons a _ _ e _ ih =>
    have u := ih z
    have h : (0:Nat) ≠ a + 1 := Nat.zero_ne_add_one a
    simp only [Edge,line,u,decide_eq_false h,Bool.false_or,ne_eq,
      not_true_eq_false,decide_false,Bool.and_false] at e
    contradiction

theorem closed : Complete (line false) 0 0 [0] := by
  refine ⟨.add .nil (by simp) ⟨.nil,.nil⟩ (.inl rfl),fun i c => ?_⟩
  exact List.mem_singleton.mpr (terminal c.2 rfl)

theorem connected (i : Nat) : Core (line true) 0 0 i := by
  refine ⟨entry true _,?_⟩
  induction i with
  | zero => exact .nil
  | succ i ih => exact .cons (by simp [Edge,line]) ih

private theorem speed {n i j : Nat} (m : Near (line true) n i j) : i ≤ j+n := by
  induction m with
  | nil => exact Nat.le_refl _
  | wait _ ih => exact Nat.le_succ_of_le ih
  | hop e _ ih =>
    simp only [Edge,line,Bool.true_or,Bool.and_true,Bool.or_eq_true,decide_eq_true_eq] at e
    rcases e with rfl|rfl <;> omega

/-- Every finite panel has a finite cover. None suffices forever. -/
theorem delay (k : Nat) :
    (∃ sample, Width (lab (line true) 0 0) blank k sample) ∧
    ¬ Stops (lab (line true) 0 0) blank k := by
  obtain ⟨_,plan,m⟩ := organize (List.range (k+1)) (fun i _ => connected i)
  obtain ⟨ws,_,_,rep⟩ := patterns plan
  constructor
  · refine ⟨ws,fun p => ?_⟩
    obtain ⟨w,h,eq⟩ := rep p
    refine ⟨w,h,(light _ _ _ _ _ _).mpr ?_⟩
    intro i near
    exact eq i (m _ (List.mem_range.mpr (Nat.lt_succ_of_le (by simpa using speed near))))
  intro stop
  apply (depth _ _ _ _).mp stop
  exact ⟨k+1,connected _,fun m => Nat.not_succ_le_self k (by simpa using speed m)⟩

/-- Both actions have the organizational certificate and both restore
the entire store after every known history. -/
theorem gate (b : Bool) :
    PredictClosure.Finite (instrument (line b) 0 0) (start (line b) 0) ↔ b = false := by
  rw [selection,← finiteIff]
  cases b with
  | false => exact iff_of_true (by obtain ⟨xs,_,_,h⟩ := census closed; exact ⟨xs,h⟩) rfl
  | true =>
    refine ⟨fun fin => ?_,fun h => by contradiction⟩
    obtain ⟨k,_,_,stop⟩ := (criterion _ _).mp fin
    exact False.elim ((delay k).2 stop)

/-- In a hub every site can be read after one copy. -/
def hub (i j : Nat) := decide (i = 0 ∨ j = 0)

theorem breadth : Stops (lab hub 0 0) blank 1 ∧
    ¬ ∃ sample, Width (lab hub 0 0) blank 1 sample := by
  have stop : Stops (lab hub 0 0) blank 1 := by
    apply (depth _ _ _ _).mpr
    rintro ⟨_,_,late⟩
    exact late (.hop (by simp [Edge,hub]) .nil)
  refine ⟨stop,?_⟩
  rintro ⟨ps,h⟩
  obtain ⟨l,inc⟩ := necessary hub 0 0 ⟨_,fromTests _ _ h stop⟩
  have bound : ∃ n, ∀ i ∈ l, i < n := by
    clear inc
    induction l with
    | nil => exact ⟨0,fun _ m => by contradiction⟩
    | cons x l ih =>
      obtain ⟨n,a⟩ := ih
      refine ⟨max x n + 1,fun i m => ?_⟩
      rcases List.mem_cons.mp m with rfl|m
      · exact Nat.lt_succ_of_le (Nat.le_max_left _ _)
      exact Nat.lt_succ_of_le (Nat.le_trans (Nat.le_of_lt (a _ m)) (Nat.le_max_right _ _))
  obtain ⟨n,lt⟩ := bound
  exact Nat.lt_irrefl n (lt n (inc n ⟨.single (by simp [Edge,hub]),.single (by simp [Edge,hub])⟩))

end UHM.PredictGate
