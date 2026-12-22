import EndogenousCarrier
set_option autoImplicit false

/-! Each update pulls values along the same tour of the ports. A fixed
sensor reads the whole initial configuration in one revolution. Starts
range over all assignments of values to ports. -/
namespace UHM.EndogenousTour
open OperationalNetwork.Bell (orbit)
open OperationalNetwork.Actica.Autonomy (run append)
open OperationalNetwork.Actica.Recall (window windowIff horizon)
open EndogenousFeedback (following Closes late depth shortest)
open EndogenousPhase (run_eq Least)
open EffectRetention (plus)

structure Tour {I : Type} (T : I → I) (n : Nat) : Prop where
  pos : 0 < n
  back : ∀ i, orbit T n i = i
  early : ∀ i k, 0 < k → k < n → orbit T k i ≠ i
  covers : ∀ i j, ∃ k < n, orbit T k i = j

def advance {I B : Type} (T : I → I) (x : I → B) (i : I) := x (T i)

variable {I B Z : Type} {T : I → I} {n : Nat}

def sensor (i : I) (x : I → B) := x i

theorem sample (T : I → I) (i : I) (x : I → B) (k : Nat) :
    sensor i (run (advance T) k x) = x (orbit T k i) := by
  induction k generalizing x with
  | zero => rfl
  | succ k ih => exact ih (advance T x)

theorem offset (states : List (I → B)) (T : I → I) (i : I) :
    late states (advance T) (sensor i) = sensor (orbit T (horizon states) i) :=
  funext fun x => sample T i x _

/-- Every constant configuration is fixed. This rules out a single
nontrivial clock advancing on every configuration, even along a tour. -/
theorem noClock (T : I → I) (b : B) {m : Nat} (pos : 0 < m) :
    ¬ EndogenousClock.Internal (advance (B := B) T) m := by
  intro clock
  have eq := Nat.dvd_one.mp (EndogenousClock.necessary clock (fun _ => b) 1 rfl)
  omega

private def visit [DecidableEq I] (T : I → I) (n : Nat) (i j : I) :=
  (List.finRange n).find? fun k => decide (orbit T k.val i = j)

/-- A missing visit or incomplete word yields none. -/
def decode [DecidableEq I] (T : I → I) (n : Nat) (i : I) (word : List B) (j : I) : Option B :=
  (visit T n i j).bind fun k => word[k.val]?

private theorem atIndex (T : I → I) (i : I) (x : I → B) {k d : Nat} (le : k ≤ d) :
    (window (advance T) (sensor i) d x)[k]? = some (x (orbit T k i)) := by
  induction k generalizing d x with
  | zero => cases d <;> rfl
  | succ k ih =>
    cases d with
    | zero => exact False.elim (Nat.not_succ_le_zero _ le)
    | succ d => exact ih (advance T x) (Nat.le_of_succ_le_succ le)

namespace Tour
variable (tour : Tour T n)
include tour

theorem cycle (x : I → B) : orbit (advance T) n x = x := by
  rw [← run_eq]
  funext i
  exact (sample T i x n).trans (congrArg x (tour.back i))

theorem recover (i : I) (x y : I → B) :
    window (advance T) (sensor i) (n-1) x = window (advance T) (sensor i) (n-1) y ↔ x = y := by
  refine ⟨fun eq => ?_,fun e => e ▸ rfl⟩
  funext j
  obtain ⟨k,lt,hit⟩ := tour.covers i j
  have same := (windowIff ..).mp eq k (by omega)
  rwa [sample,sample,hit] at same

theorem closes (i : I) : Closes (advance (B := B) T) (sensor i) (n-1) := by
  intro x y eq
  rw [(tour.recover i x y).mp eq]

theorem feedback (i : I) (x : I → B) :
    following (advance T) (sensor i) (n-1) x = x i := by
  rw [following,sample,Nat.sub_add_cancel tour.pos,tour.back]

/-- At fixed initial reading, an exact forecast must separate all
assignments on the remaining ports. The next n-1 readings suffice. -/
theorem profiles (i : I) (record : (I → B) → Z) :
    (∀ x y, x i = y i → record x = record y →
      ∀ k, 0 < k → k < n → sensor i (run (advance T) k x) = sensor i (run (advance T) k y)) ↔
    ∀ x y, x i = y i → record x = record y → x = y := by
  constructor
  · intro good x y same tie
    apply (tour.recover i x y).mp
    apply (windowIff ..).mpr
    rintro (_|k) le
    · exact same
    · exact good x y same tie _ (Nat.succ_pos k) (by omega)
  intro sep x y same tie
  rw [sep x y same tie]
  exact fun _ _ _ => rfl

/-- With any comparison time and any late offset, the carrier criterion
is exactly injectivity within the fibre of the current reading. -/
theorem capacity (states : List (I → B)) (i : I) (d : Nat) (record : (I → B) → Z) :
    EndogenousCarrier.Adequate states (advance T) (sensor i) d record ↔
      ∀ x y, EndogenousCarrier.now states (advance T) (sensor i) d x =
        EndogenousCarrier.now states (advance T) (sensor i) d y → record x = record y → x = y := by
  constructor
  · intro good x y same tie
    let j := orbit T (horizon states) i
    apply (tour.recover (orbit T d j) x y).mp
    apply (windowIff ..).mpr
    intro k _
    have eq := good x y same tie k
    rw [offset,← append,← append,sample,sample] at eq
    rw [sample,sample,plus]
    exact eq
  intro sep x y same tie
  rw [sep x y same tie]
  exact fun _ => rfl

theorem fresh (i : I) {a b : Nat} (lt : a < b) (small : b < n) :
    orbit T a i ≠ orbit T b i := by
  intro eq
  apply tour.early (orbit T a i) (b-a) (by omega) (by omega)
  rw [plus,Nat.add_sub_of_le (Nat.le_of_lt lt),eq]

variable [DecidableEq I]

private theorem visited (i j : I) : (visit T n i j).isSome := by
  obtain ⟨k,lt,hit⟩ := tour.covers i j
  exact List.find?_isSome.mpr ⟨⟨k,lt⟩,List.mem_finRange _,decide_eq_true hit⟩

def index (i j : I) : Fin n := (visit T n i j).get (tour.visited i j)

theorem atPort (i j : I) : orbit T (tour.index i j).val i = j := by
  have found := (Option.some_get (tour.visited i j)).symm
  unfold visit at found
  have yes := List.find?_some found
  exact of_decide_eq_true yes

theorem atTime (i : I) (k : Nat) (lt : k < n) :
    (tour.index i (orbit T k i)).val = k := by
  have hit := tour.atPort i (orbit T k i)
  rcases Nat.lt_trichotomy (tour.index i (orbit T k i)).val k with less|eq|more
  · exact False.elim (tour.fresh i less lt hit)
  · exact eq
  exact False.elim (tour.fresh i more (Fin.isLt _) hit.symm)

theorem decodePort (i : I) (x : I → B) (j : I) :
    decode T n i (window (advance T) (sensor i) (n-1) x) j = some (x j) := by
  rw [decode,← Option.some_get (tour.visited i j)]
  have le : (tour.index i j).val ≤ n-1 := by omega
  exact (atIndex T i x le).trans (congrArg (fun j => some (x j)) (tour.atPort i j))

/-- Every assignment of the other n-1 symbols occurs at the same fixed
reading. Any exact record therefore contains an injective copy of this
whole product, regardless of the encoding used by the record. -/
theorem memory (i : I) (record : (I → B) → Z) (b : B)
    (good : ∀ x y, x i = y i → record x = record y →
      ∀ k, 0 < k → k < n → sensor i (run (advance T) k x) = sensor i (run (advance T) k y)) :
    ∃ fill : (Fin (n-1) → B) → I → B, (∀ u, fill u i = b) ∧ Function.Injective (record ∘ fill) := by
  let symbol (u : Fin (n-1) → B) (t : Nat) :=
    if h : 0 < t ∧ t < n then u ⟨t-1,by omega⟩ else b
  let fill (u : Fin (n-1) → B) (j : I) := symbol u (tour.index i j).val
  have start (u) : fill u i = b := by
    have zero : (tour.index i i).val = 0 := tour.atTime i 0 tour.pos
    unfold fill
    rw [zero]
    exact dite_eq_right (by omega)
  have read (u) (k : Fin (n-1)) : fill u (orbit T (k.val+1) i) = u k := by
    have lt : k.val+1 < n := by omega
    unfold fill
    rw [tour.atTime i _ lt]
    unfold symbol
    rw [dite_eq_left ⟨Nat.succ_pos _,lt⟩]
    exact congrArg u (Fin.ext (by simp))
  refine ⟨fill,start,fun {u v} tie => ?_⟩
  have eq := (tour.profiles i record).mp good _ _ ((start u).trans (start v).symm) tie
  funext k
  rw [← read u k,eq,read]

/-- Change only the first unseen port. The two starts have the same
entire shorter window and disagree on the very next symbol. -/
theorem short {a b : B} (apart : a ≠ b) (i : I) {d : Nat} (lt : d < n-1) :
    ∃ x y : I → B, window (advance T) (sensor i) d x = window (advance T) (sensor i) d y ∧
      following (advance T) (sensor i) d x ≠ following (advance T) (sensor i) d y := by
  let y (j : I) := if j = orbit T (d+1) i then b else a
  refine ⟨fun _ => a,y,(windowIff ..).mpr ?_,?_⟩
  · intro k le
    rw [sample,sample]
    exact (ite_eq_right (tour.fresh i (show k < d+1 by omega) (by omega))).symm
  · rw [following,following,sample,sample]
    simpa only [y,ite_eq_left rfl] using apart

theorem depthEq [DecidableEq B] {a b : B} (apart : a ≠ b) (states : List (I → B))
    (cover : ∀ x, x ∈ states) (i : I) :
    depth states (advance T) (late states (advance T) (sensor i)) = n-1 := by
  rw [offset]
  let j := orbit T (horizon states) i
  obtain ⟨ok,best⟩ := shortest states (advance T) (sensor j) cover
  refine Nat.le_antisymm (best _ (tour.closes j)) (Nat.le_of_not_gt ?_)
  intro lt
  obtain ⟨x,y,same,diff⟩ := tour.short apart j lt
  exact diff (ok x y same)

theorem bitDepth (states : List (I → Bool)) (cover : ∀ x, x ∈ states) (i : I) :
    depth states (advance T) (late states (advance T) (sensor i)) = n-1 :=
  tour.depthEq Bool.false_ne_true states cover i

/-- A single marked port distinguishes every premature return. -/
theorem least {a b : B} (apart : a ≠ b) (i : I) :
    Least (advance (B := B) T) (sensor i) n := by
  refine ⟨⟨tour.pos,0,?_⟩,?_⟩
  · intro x k _
    rw [← plus,tour.cycle]
    rfl
  intro p per
  apply Nat.le_of_not_gt
  intro lt
  let x (j : I) := if j = i then a else b
  have back : EffectRetention.Returns (advance T) Eq x :=
    ⟨n-1,by rw [Nat.sub_add_cancel tour.pos,tour.cycle]⟩
  have same := per.2.onCycle back
  rw [← run_eq,sample,orbit,sensor] at same
  simp only [x,ite_eq_right (tour.early i p per.1 lt),ite_eq_left rfl] at same
  exact apart same.symm

end Tour

#print axioms sample
#print axioms offset
#print axioms noClock
#print axioms Tour.cycle
#print axioms Tour.recover
#print axioms Tour.closes
#print axioms Tour.feedback
#print axioms Tour.profiles
#print axioms Tour.capacity
#print axioms Tour.fresh
#print axioms Tour.atPort
#print axioms Tour.atTime
#print axioms Tour.decodePort
#print axioms Tour.memory
#print axioms Tour.short
#print axioms Tour.depthEq
#print axioms Tour.bitDepth
#print axioms Tour.least
end UHM.EndogenousTour
