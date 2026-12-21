import ActicaContactField
set_option autoImplicit false

/-! Actual replies determine whether a word can run. A closed set gives
an obstruction against every alternative word, including repeated flips.
There is no fairness, scheduling or shortest-path postulate. -/
namespace UHM.ContactOrder
open ContactRow ContactField
variable {V : Type} [DecidableEq V] (T : Table V)

def run (x : State V) (n : Nat) : List V → Option (State V × Nat)
  | [] => some (x,n)
  | i :: w => (reply (T x i) n).bind fun m => run (toggle x i) m w

def Travel (x : State V) (n : Nat) (y : State V) :=
  ∃ w m, run T x n w = some (y,m)

def rim (E : State V → Int) (x : State V) (i : V) := E x + (T x i).1

def ClosedAt (E : State V → Int) (b : Int) (S : State V → Prop) :=
  ∀ x i, S x → rim T E x i ≤ b → S (toggle x i)

def Block (E : State V → Int) (b : Int) (x y : State V) :=
  ∃ S, ClosedAt T E b S ∧ S x ∧ ¬ S y

variable {T} {E : State V → Int}

theorem step (h : Exact (fee T) E) (x : State V) (i : V) (n m : Nat) :
    reply (T x i) n = some m ↔
      rim T E x i ≤ E x + n ∧ E x + n = E (toggle x i) + m := by
  have a := h x i
  rw [balance]
  unfold fee at a
  unfold rim
  constructor <;> rintro ⟨a',b'⟩ <;> exact ⟨by omega,by omega⟩

theorem summit (h : Exact (fee T) E) (x : State V) (i : V) :
    rim T E x i = max (E x) (E (toggle x i)) + reserve (T x i) := by
  have a := h x i
  unfold fee cost at a
  unfold rim reserve
  omega

theorem complete (h : Exact (fee T) E) {b : Int} {S : State V → Prop}
    (closed : ClosedAt T E b S) {x y : State V} {n m : Nat} {w : List V}
    (start : S x) (budget : E x + n = b) (path : run T x n w = some (y,m)) :
    S y ∧ E y + m = b := by
  induction w generalizing x n with
  | nil =>
    simp only [run,Option.some.injEq,Prod.mk.injEq] at path
    obtain ⟨rfl,rfl⟩ := path
    exact ⟨start,budget⟩
  | cons i w ih =>
    rw [run] at path
    cases a : reply (T x i) n with
    | none => rw [a] at path; contradiction
    | some z =>
      rw [a,Option.bind_some] at path
      obtain ⟨edge,total⟩ := (step h x i n z).mp a
      exact ih (closed x i start (budget ▸ edge : rim T E x i ≤ b)) (total.symm.trans budget) path

theorem obstruction (h : Exact (fee T) E) (x y : State V) (n : Nat) :
    ¬Travel T x n y ↔ Block T E (E x + n) x y := by
  constructor
  · intro no
    let S := fun z => Travel T x n z
    refine ⟨S,?_,⟨[],n,rfl⟩,no⟩
    rintro z i ⟨w,m,path⟩ edge
    have total := (complete h (S:=fun _ => True) (fun _ _ _ _ => trivial) trivial rfl path).2
    have bound : (T z i).1 ≤ m := by unfold rim at edge; omega
    obtain ⟨u,replyOk⟩ := (runs _ _).mpr bound
    refine ⟨w ++ [i],u,?_⟩
    clear edge total no
    suffices ∀ t a, run T t a w = some (z,m) →
        run T t a (w ++ [i]) = some (toggle z i,u) from this x n path
    clear path
    induction w with
    | nil =>
      intro t a p
      simp only [run,Option.some.injEq,Prod.mk.injEq] at p
      obtain ⟨rfl,rfl⟩ := p
      simp [run,replyOk]
    | cons j w ih =>
      intro t a p
      rw [List.cons_append,run]
      rw [run] at p
      cases e : reply (T t j) a with
      | none => rw [e] at p; contradiction
      | some c =>
        rw [e,Option.bind_some] at p
        rw [Option.bind_some]
        exact ih _ _ p
  rintro ⟨_,closed,hx,hy⟩ ⟨_,_,path⟩
  exact hy (complete h closed hx rfl path).1

def Starts (T : Table V) (x : State V) (n : Nat) (y : State V) (i : V) :=
  ∃ w m, run T x n (i :: w) = some (y,m)

/-- Exclude a first move even if it is locally available. -/
theorem excluded (h : Exact (fee T) E) (x y : State V) (n : Nat) (i : V) :
    ¬Starts T x n y i ↔
      (n < (T x i).1 ∨ Block T E (E x + n) (toggle x i) y) := by
  by_cases a : (T x i).1 ≤ n
  · obtain ⟨m,e⟩ := (runs _ _).mpr a
    have c := (step h x i n m).mp e
    rw [or_iff_right (by omega : ¬ n < (T x i).1),c.2,← obstruction h]
    simp only [Starts,run,e,Option.bind_some,Travel]
  have no : reply (T x i) n = none := by simp [reply,a]
  simp [Starts,run,no,show n < (T x i).1 by omega]

def Reversible (T : Table V) := ∀ x i, T (toggle x i) i = (T x i).swap

/-- If an operation can always be undone, every enabled detour can
start a successful history. Looking ahead cannot exclude such a move. -/
theorem detour (rev : Reversible T) (x y : State V) (n : Nat)
    (possible : Travel T x n y) (i : V) : Starts T x n y i ↔ (T x i).1 ≤ n := by
  constructor
  · rintro ⟨w,m,p⟩
    rw [run] at p
    cases a : reply (T x i) n with
    | none => rw [a] at p; contradiction
    | some z => exact (balance.mp a).1
  intro a
  obtain ⟨m,p⟩ := (runs _ _).mpr a
  obtain ⟨w,u,ok⟩ := possible
  refine ⟨i :: w,u,?_⟩
  rw [run,p,Option.bind_some,run,rev,(backward _ _ _).mp p,Option.bind_some,twice,ok]

def pair (T : Table V) (x : State V) (i j : V) := chain (T x i) (T (toggle x i) j)

theorem two (T : Table V) (x : State V) (i j : V) (n : Nat) :
    run T x n [i,j] = (reply (pair T x i j) n).map (fun m => (toggle (toggle x i) j,m)) := by
  rw [pair,← serial,run]
  cases reply (T x i) n with
  | none => rfl
  | some m =>
    rw [Option.bind_some,Option.bind_some,run]
    cases reply (T (toggle x i) j) m <;> rfl

theorem two_costs (h : Closed (fee T)) (x : State V) (i j : V) :
    cost (pair T x i j) = cost (pair T x j i) := by
  rw [pair,pair,total,total]
  exact h.2 x i j

theorem ordered (T : Table V) (x : State V) (n : Nat) (i j : V) :
    ((∃ z, run T x n [i,j] = some z) ∧ run T x n [j,i] = none) ↔
      (pair T x i j).1 ≤ n ∧ n < (pair T x j i).1 := by
  rw [two,two]
  apply and_congr
  · rw [← runs]
    cases reply (pair T x i j) n with
    | none => exact ⟨fun ⟨_,h⟩ => (nomatch h),fun ⟨_,h⟩ => (nomatch h)⟩
    | some u => exact ⟨fun _ => ⟨u,rfl⟩,fun _ => ⟨_,rfl⟩⟩
  rw [← Nat.not_le,← runs]
  cases reply (pair T x j i) n with
  | none => exact ⟨fun _ ⟨_,h⟩ => (nomatch h),fun _ => rfl⟩
  | some u => exact ⟨fun h => (nomatch h),fun h => False.elim (h ⟨u,rfl⟩)⟩

end UHM.ContactOrder
