import EndogenousCount
import EndogenousTour
import InferredLocality
set_option autoImplicit false

/-! A ticking coordinate on actual material states with k marks.
There is no appended oscillator. An initial phase convention need not
be shared across distinct orbits. -/
namespace UHM.EndogenousStock
open OperationalNetwork.Bell
open OperationalNetwork.InferredLocality (Sweep settings)
open EndogenousTour EndogenousCount EndogenousClock
variable {I : Type} {T : I → I} {n k : Nat} (t : Tour T n) (i : I)

def route (T : I → I) (i : I) (n : Nat) := (List.range n).map fun j => orbit T j i
def signal (T : I → I) (i : I) (x : I → Bool) := fun j => x (orbit T j i)
def count (T : I → I) (i : I) (n : Nat) (x : I → Bool) := tally (signal T i x) n

include t
theorem visits (a : I) : a ∈ route T i n := by
  obtain ⟨j,h,e⟩ := t.covers i a
  exact List.mem_map.mpr ⟨j,List.mem_range.mpr h,e⟩

theorem once : (route T i n).Nodup := by
  apply List.pairwise_iff_getElem.mpr
  intro j k hj hk lt
  simp only [route,List.length_map,List.length_range] at hj hk
  simp only [route,List.getElem_map,List.getElem_range]
  exact t.fresh i lt hk

omit t in
theorem readStock (T : I → I) (i : I) (n : Nat) (x : I → Bool) :
    count T i n x = ((route T i n).map fun a => (x a).toNat).sum := by
  induction n with
  | zero => rfl
  | succ n ih =>
    unfold count route at *
    rw [tally,ih,List.range_succ,List.map_append,List.map_append,List.sum_append]
    simp only [List.map_cons,List.map_nil,List.sum_cons,List.sum_nil,Nat.add_zero,signal]

theorem lap (x : I → Bool) : Repeats (signal T i x) n := by
  intro j
  unfold signal
  rw [Nat.add_comm,← EffectRetention.plus,t.back]

theorem conserved (x : I → Bool) : count T i n (advance T x) = count T i n x :=
  EndogenousCount.shift (lap t i x)

abbrev Sector (T : I → I) (i : I) (n k : Nat) := {x : I → Bool // count T i n x = k}

def move (t : Tour T n) (i : I) (k : Nat) (x : Sector T i n k) : Sector T i n k :=
  ⟨advance T x.val,(conserved t i x.val).trans x.property⟩

theorem run (p : Nat) (x : Sector T i n k) (j : Nat) :
    signal T i (orbit (move t i k) p x).val j = signal T i x.val (j+p) := by
  induction p generalizing j with
  | zero => rfl
  | succ p ih =>
    change signal T i (orbit (move t i k) p x).val (j+1) = _
    rw [ih,show j+1+p = j+(p+1) by omega]

theorem returns (p : Nat) (x : Sector T i n k) :
    orbit (move t i k) p x = x ↔ Repeats (signal T i x.val) p := by
  constructor
  · intro eq j
    rw [← run t i p x j,eq]
  · intro e
    apply Subtype.ext
    funext a
    obtain ⟨j,_,rfl⟩ := t.covers i a
    exact (run t i p x j).trans (e j)

theorem forced (x : Sector T i n k) (p : Nat) (e : orbit (move t i k) p x = x) :
    n / Nat.gcd n k ∣ p :=
  divides t.pos (lap t i x.val) x.property ((returns t i p x).mp e)

variable [DecidableEq I]

theorem realize (s : Nat → Bool) (period : Repeats s n) :
    ∃ x, signal T i x = s := by
  refine ⟨fun a => s (t.index i a).val,?_⟩
  funext j
  have h (b : Nat) : signal T i (fun a => s (t.index i a).val) (j%n+n*b) = s (j%n+n*b) := by
    induction b with
    | zero =>
      simp only [Nat.mul_zero,Nat.add_zero,signal,t.atTime i _ (Nat.mod_lt _ t.pos)]
    | succ b ih => rw [Nat.mul_succ,← Nat.add_assoc,lap t,period,ih]
  simpa only [Nat.mod_add_div] using h (j/n)

theorem attains (le : k ≤ n) :
    ∃ x : Sector T i n k, orbit (move t i k) (n / Nat.gcd n k) x = x := by
  obtain ⟨s,period,num,fast⟩ := sharp t.pos le
  obtain ⟨x,e⟩ := realize t i s period
  subst s
  exact ⟨⟨x,num⟩,(returns t i _ _).mpr fast⟩

def allFields (T : I → I) (i : I) (n : Nat) :=
  settings false [false,true] (route T i n)

theorem full (x : I → Bool) : x ∈ allFields T i n := by
  let data : Sweep I Unit Bool :=
    ⟨route T i n,[()],[false,true],false,visits t i,fun _ => .head _,by decide⟩
  exact data.complete x

def fields (T : I → I) (i : I) (n k : Nat) : List (Sector T i n k) :=
  (allFields T i n).filterMap fun x =>
    if e : count T i n x = k then some ⟨x,e⟩ else none

theorem exhaustive (x : Sector T i n k) : x ∈ fields T i n k := by
  apply List.mem_filterMap.mpr
  exact ⟨x.val,full t i _,by simp only [dite_true,x.property]⟩

/-- Decide equality by measured bits on the tour, including each
coordinate once. -/
def same (t : Tour T n) (i : I) (k : Nat) : DecidableEq (Sector T i n k) := by
  intro x y
  if e : ∀ a ∈ route T i n, x.val a = y.val a then
    exact isTrue (Subtype.ext (funext fun a => e a (visits t i a)))
  else exact isFalse (fun h => e (by rw [h]; exact fun _ _ => rfl))

theorem clock (le : k ≤ n) (m : Nat) :
    Internal (move t i k) m ↔ m+1 ∣ n / Nat.gcd n k := by
  letI := same t i k
  rw [available (fields T i n k) (exhaustive t i)]
  constructor
  · intro h
    obtain ⟨x,e⟩ := attains t i le
    exact h x _ e
  · intro d x p e
    exact Nat.dvd_trans d (forced t i x p e)

end UHM.EndogenousStock
