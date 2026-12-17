import ActicaAutonomy
import ActicaTail
set_option autoImplicit false

/-! An autonomous source can recover a changing signal from its own
recent readings. A window of n transitions has n+1 readings, including
the current one. No state or initial history of a recorder is given. -/
namespace OperationalNetwork.Actica.Recall
open Autonomy
variable {S B K : Type} (states : List S) (full : ∀ x, x ∈ states)
  (T : S → S) (f : S → B) (u : S → K)

def window : Nat → S → List B
  | 0,x => [f x]
  | n+1,x => f x :: window n (T x)

theorem windowIff {n : Nat} {x y : S} :
    window T f n x = window T f n y ↔
      ∀ i ≤ n, f (run T i x) = f (run T i y) := by
  induction n generalizing x y with
  | zero => simp [window,run]
  | succ n ih =>
    rw [window,window,List.cons.injEq,ih]
    constructor
    · rintro ⟨a,b⟩ (_|i) le
      · exact a
      exact b i (Nat.le_of_succ_le_succ le)
    exact fun h => ⟨h 0 (Nat.zero_le _),fun i le => h (i+1) (Nat.succ_le_succ le)⟩

theorem window_append (n : Nat) (x : S) :
    window T f (n+1) x = window T f n x ++ [f (run T (n+1) x)] := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih => exact congrArg (List.cons (f x)) (ih (T x))

theorem shift (n : Nat) (x : S) :
    window T f n (T x) = (window T f n x).tail ++ [f (run T (n+1) x)] := by
  have h := congrArg List.tail (window_append T f n x)
  cases n <;> exact h

def Determined (n : Nat) :=
  ∀ x y, window T f n x = window T f n y → u (run T n x) = u (run T n y)

def horizon := states.length - 1

theorem extend {n : Nat} (h : Determined T f u n) :
    Determined T f u (n+1) := by
  intro x y eq
  exact h (T x) (T y) (List.cons.inj eq).2

theorem suffix {n m : Nat} (h : Determined T f u n) (le : n ≤ m) :
    Determined T f u m := by
  induction le with
  | refl => exact h
  | step _ ih => exact extend T f u ih

private theorem distinct {g : S → K} {xs : List S}
    (sep : xs.Pairwise fun x y => g x ≠ g y) {x y : S}
    (hx : x ∈ xs) (hy : y ∈ xs) (eq : g x = g y) : x = y := by
  induction xs with
  | nil => exact False.elim (List.not_mem_nil hx)
  | cons a xs ih =>
    obtain ⟨head,tail⟩ := List.pairwise_cons.mp sep
    rcases List.mem_cons.mp hx with rfl|b <;> rcases List.mem_cons.mp hy with rfl|d
    · rfl
    · exact False.elim (head _ d eq)
    · exact False.elim (head _ b eq.symm)
    exact ih tail b d

private theorem prefixEq {n : Nat} {x y : S}
    (h : window T f (n+1) x = window T f (n+1) y) :
    window T f n x = window T f n y :=
  (windowIff T f).mpr fun i le => (windowIff T f).mp h i (Nat.le_succ_of_le le)

variable [DecidableEq B]

/-- Every new distinction through depth n+1 forces growth at every
preceding depth. Retain one state for each distinct observed row. -/
private theorem growth {n : Nat} {x y : S}
    (same : window T f n x = window T f n y)
    (split : window T f (n+1) x ≠ window T f (n+1) y) :
    ∃ xs : List S, xs.length = n+2 ∧
      xs.Pairwise (fun a b => window T f (n+1) a ≠ window T f (n+1) b) := by
  induction n generalizing x y with
  | zero => exact ⟨[x,y],rfl,by simp [split]⟩
  | succ n ih =>
    obtain ⟨bit,next⟩ := List.cons.inj same
    obtain ⟨xs,size,sep⟩ := ih (x := T x) (y := T y) next (fun e =>
      split (List.cons.injEq .. |>.mpr ⟨bit,e⟩))
    have keep : xs.Pairwise (fun a b => window T f (n+2) a ≠ window T f (n+2) b) :=
      sep.imp (fun h e => h (prefixEq T f e))
    by_cases hit : ∃ z ∈ xs, window T f (n+2) x = window T f (n+2) z
    · obtain ⟨z,mem,eq⟩ := hit
      refine ⟨y::xs,by rw [List.length_cons,size],List.pairwise_cons.mpr ⟨?_,keep⟩⟩
      intro v hv e
      have tie := (prefixEq T f eq).symm.trans (same.trans (prefixEq T f e))
      obtain rfl := distinct sep mem hv tie
      exact split (eq.trans e.symm)
    exact ⟨x::xs,by rw [List.length_cons,size],
      List.pairwise_cons.mpr ⟨fun z hz e => hit ⟨z,hz,e⟩,keep⟩⟩

include full in
theorem stable {x y : S} (same : window T f (horizon states) x = window T f (horizon states) y) :
    ∀ n, window T f n x = window T f n y := by
  intro n
  rcases Nat.le_total n (horizon states) with le|le
  · exact (windowIff T f).mpr fun i lt => (windowIff T f).mp same _ (Nat.le_trans lt le)
  induction le with
  | refl => exact same
  | @step m hm ih =>
    by_cases ok : window T f (m+1) x = window T f (m+1) y
    · exact ok
    obtain ⟨xs,size,sep⟩ := growth T f ih ok
    obtain ⟨i,j,lt,hi,eq⟩ := Tail.repeatVisit states full (fun i => xs[i]?.getD x)
    have hj : j < xs.length := by
      change states.length - 1 ≤ m at hm
      omega
    have li := Nat.lt_trans lt hj
    simp only [List.getElem?_eq_getElem li,List.getElem?_eq_getElem hj,Option.getD_some] at eq
    exact False.elim (List.pairwise_iff_getElem.mp sep i j li hj lt
      (congrArg (window T f (m+1)) eq))


def Period (p : Nat) (x : S) :=
  ∀ n, horizon states ≤ n → run T (n+p) x = run T n x

include full in
private theorem periodic (x : S) : ∃ p, 0 < p ∧ Period states T p x := by
  obtain ⟨i,j,lt,le,same⟩ := Tail.repeatVisit states full (fun n => run T n x)
  refine ⟨j-i,by omega,fun n late => ?_⟩
  unfold horizon at late
  have eq := congrArg (run T (n-i)) same.symm
  rwa [← append,← append,show j+(n-i) = n+(j-i) by omega,show i+(n-i) = n by omega] at eq

private theorem multiple {p : Nat} {x : S} (h : Period states T p x) (m : Nat) :
    Period states T (p*m) x := by
  induction m with
  | zero => intro n _; rfl
  | succ m ih =>
    intro n late
    rw [Nat.mul_succ,← Nat.add_assoc,h _ (Nat.le_trans late (Nat.le_add_right _ _)),ih _ late]

include full in
/-- All trajectories are recurrent after the same N-1 steps. A common
return interval exists, but the algorithm need not compute it. -/
theorem commonPeriod : ∃ p, 0 < p ∧ ∀ x n, horizon states ≤ n → run T (n+p) x = run T n x := by
  have aux (xs : List S) : ∃ p, 0 < p ∧ ∀ x ∈ xs, Period states T p x := by
    induction xs with
    | nil => exact ⟨1,Nat.zero_lt_one,fun _ mem => False.elim (List.not_mem_nil mem)⟩
    | cons x xs ih =>
      obtain ⟨p,hp,first⟩ := periodic states full T x
      obtain ⟨q,hq,rest⟩ := ih
      refine ⟨p*q,Nat.mul_pos hp hq,fun y mem => ?_⟩
      rcases List.mem_cons.mp mem with rfl|tail
      · exact multiple states T first q
      rw [Nat.mul_comm]
      exact multiple states T (rest _ tail) p
  obtain ⟨p,pos,ok⟩ := aux states
  exact ⟨p,pos,fun x => ok x (full x)⟩

include full in
theorem aligned (m : Nat) : ∃ n ≥ m, ∀ x, run T n x = run T (horizon states) x := by
  obtain ⟨p,pos,again⟩ := commonPeriod states full T
  refine ⟨horizon states + p*m,?_,fun x => ?_⟩
  · exact Nat.le_trans (Nat.le_mul_of_pos_left m pos) (Nat.le_add_left _ _)
  exact multiple states T (x := x) (again x) m _ (Nat.le_refl _)


include full in
/-- At most N consecutive readings suffice if any finite window does. -/
theorem boundedIff :
    (∃ n, Determined T f u n) ↔ Determined T f u (horizon states) := by
  refine ⟨?_,fun h => ⟨_,h⟩⟩
  rintro ⟨m,h⟩ x y tied
  obtain ⟨n,late,ret⟩ := aligned states full T m
  have eq := suffix T f u h late x y (stable states full T f tied n)
  rwa [ret x,ret y] at eq

/-- Two phases return together with distinct signals but the same
readings forever. Their joint past may be extended by any number of
whole periods, and the desired suffix of that past stays invisible. -/
def Obstruction :=
  ∃ x y p, 0 < p ∧ run T p x = x ∧ run T p y = y ∧
    (∀ i, f (run T i x) = f (run T i y)) ∧ u x ≠ u y

omit [DecidableEq B] in
theorem impossible (h : Obstruction T f u) : ¬ ∃ n, Determined T f u n := by
  obtain ⟨x,y,p,pos,hx,hy,tied,apart⟩ := h
  rintro ⟨n,ok⟩
  have periodic (z : S) (eq : run T p z = z) : run T (p*n) z = z := by
    clear ok
    induction n with
    | zero => rfl
    | succ n ih => rw [Nat.mul_succ,append,ih,eq]
  have equal := suffix T f u ok (Nat.le_mul_of_pos_left n pos) x y
    ((windowIff T f).mpr fun i _ => tied i)
  rw [periodic x hx,periodic y hy] at equal
  exact apart equal

include full in
theorem obstructionIff [DecidableEq K] :
    (¬ ∃ n, Determined T f u n) ↔ Obstruction T f u := by
  refine ⟨fun no => ?_,impossible T f u⟩
  let n := horizon states
  by_cases hit : ∃ x ∈ states, ∃ y ∈ states, window T f n x = window T f n y ∧
      u (run T n x) ≠ u (run T n y)
  · obtain ⟨x,_,y,_,tie,apart⟩ := hit
    obtain ⟨p,pos,returns⟩ := commonPeriod states full T
    have cyc (z : S) : run T p (run T n z) = run T n z := by
      rw [← append,returns _ _ (Nat.le_refl _)]
    refine ⟨_,_,p,pos,cyc x,cyc y,fun i => ?_,apart⟩
    rw [← append,← append]
    exact (windowIff T f).mp (stable states full T f tie (n+i)) _ (Nat.le_refl _)
  exfalso
  apply no
  refine ⟨n,fun x y h => ?_⟩
  by_cases eq : u (run T n x) = u (run T n y)
  · exact eq
  exact False.elim (hit ⟨x,full x,y,full y,h,eq⟩)

/-- Offline construction for a specified width. -/
def codebook (n : Nat) :=
  states.map fun x => (window T f n x,u (run T n x))

def decode (n : Nat) : List B → Option K := Tail.lookup (codebook states T f u n)

include full in
theorem decodeIff (n : Nat) :
    (∀ x, decode states T f u n (window T f n x) = some (u (run T n x))) ↔
      Determined T f u n := by
  constructor
  · intro ok x y eq
    exact Option.some.inj (((ok x).symm.trans (congrArg _ eq)).trans (ok y))
  intro known x
  have hit : ((codebook states T f u n).find? (fun p => decide (p.1 = window T f n x))).isSome :=
    List.find?_isSome.mpr ⟨(window T f n x,u (run T n x)),
      List.mem_map.mpr ⟨x,full x,rfl⟩,decide_eq_true rfl⟩
  obtain ⟨row,eq⟩ := Option.isSome_iff_exists.mp hit
  obtain ⟨y,_,rfl⟩ := List.mem_map.mp (List.mem_of_find?_eq_some eq)
  have tie := List.find?_some eq
  unfold decode Tail.lookup
  rw [eq]
  exact congrArg some (known y x (of_decide_eq_true tie))

def check [DecidableEq K] : Bool :=
  let n := horizon states
  let d := decode states T f u n
  states.all fun x => decide (d (window T f n x) = some (u (run T n x)))

include full in
theorem checkIff [DecidableEq K] :
    check states T f u = true ↔ ∃ n, Determined T f u n := by
  rw [boundedIff states full,← decodeIff states full]
  simp only [check,List.all_eq_true,decide_eq_true_eq]
  exact ⟨fun h x => h x (full x),fun h x _ => h x⟩

/-- The bound cannot be reduced. A chain of n+1 states runs down to
zero, the display is constant, and the target is the current state. -/
def down {n : Nat} (x : Fin (n+1)) : Fin (n+1) := ⟨x.val - 1,by omega⟩

theorem sharp (n m : Nat) :
    Determined (@down n) (fun _ => ()) id m ↔ n ≤ m := by
  have val (k : Nat) (x : Fin (n+1)) : (run down k x).val = x.val - k := by
    induction k generalizing x with
    | zero => rfl
    | succ k ih =>
      rw [run,ih]
      simp only [down,Nat.sub_sub,Nat.add_comm 1]
  constructor
  · intro ok
    have same := ok ⟨n,Nat.lt_succ_self _⟩ ⟨0,Nat.succ_pos _⟩
      ((windowIff down (fun _ => ())).mpr fun _ _ => rfl)
    have eq := congrArg Fin.val same
    simp only [id_eq,val] at eq
    omega
  intro le x y _
  apply Fin.ext
  simp only [id_eq,val]
  omega

#print axioms stable
#print axioms aligned
#print axioms boundedIff
#print axioms obstructionIff
#print axioms checkIff
#print axioms sharp
end OperationalNetwork.Actica.Recall
