import ActicaReturnTest
set_option autoImplicit false

/-! A necessary condition independent of the arity of a return.
Count all storage of an exact autonomous realization. For queue
realizations the accounting can be performed at each local event. -/
namespace UHM.ReturnStock
open ReachableMemory ReturnOrbit

variable {S V X : Type}

def Legal (F : List X → List X) (emit : X → List X) :=
  F [] = [] ∧ ∀ x w, F (x::w) = w ++ emit x

def load (c : X → Nat) (w : List X) := (w.map c).sum

def supply (c : X → Nat) (emit : X → List X) (w : List X) : Nat × Nat :=
  match w with
  | [] => (0,0)
  | x::_ => (load c (emit x),c x)

theorem balance {F : List X → List X} {emit : X → List X}
    (h : Legal F emit) (c : X → Nat) (w : List X) :
    load c (F w) + (supply c emit w).2 = load c w + (supply c emit w).1 := by
  cases w with
  | nil => rw [h.1]; rfl
  | cons x w =>
    simp only [h.2,load,supply,List.map_append,List.sum_append,List.map_cons,List.sum_cons]
    omega

def ledger (F : S → S) (w : S) (fee : S → Nat) : Nat → Nat
  | 0 => 0
  | n+1 => ledger F w fee n + fee (Nat.repeat F n w)

theorem account {F : List X → List X} {emit : X → List X}
    (h : Legal F emit) (c : X → Nat) (w : List X) (n : Nat) :
    load c (Nat.repeat F n w) + ledger F w (fun u => (supply c emit u).2) n =
    load c w + ledger F w (fun u => (supply c emit u).1) n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [ledger,ledger]
    have eq := balance h c (Nat.repeat F n w)
    change load c (F (Nat.repeat F n w)) + _ = _
    omega

/-- A finite cover of every state with a bounded number of symbols. -/
def inventory (xs : List X) : Nat → List (List X)
  | 0 => [[]]
  | n+1 => [] :: xs.flatMap (fun x => (inventory xs n).map (x :: ·))

theorem fits (xs : List X) (full : ∀ x, x ∈ xs) (c : X → Nat)
    (pos : ∀ x, 0 < c x) (n : Nat) (w : List X) (le : load c w ≤ n) :
    w ∈ inventory xs n := by
  induction n generalizing w with
  | zero =>
    cases w with
    | nil => exact List.mem_cons_self
    | cons x w =>
      change c x + load c w ≤ 0 at le
      exact False.elim (Nat.not_lt_of_ge le (Nat.lt_of_lt_of_le (pos x) (Nat.le_add_right _ _)))
  | succ n ih =>
    cases w with
    | nil => exact List.mem_cons_self
    | cons x w =>
      change c x + load c w ≤ n+1 at le
      have := pos x
      exact List.mem_cons_of_mem _ (List.mem_flatMap.mpr
        ⟨x,full _,List.mem_map.mpr ⟨w,ih w (by omega),rfl⟩⟩)

theorem escape (F : S → S) (o : S → V) (s : S)
    (fresh : ¬ Repeats Eq (fun i => o (Nat.repeat F i s)))
    (states : List S) (cost : S → Nat) (b : Nat)
    (complete : ∀ x, cost x ≤ b → x ∈ states) (t : Nat) :
    ∃ k ≤ states.length, b < cost (Nat.repeat F (t+k) s) := by
  let u (k : Nat) := Nat.repeat F (t+k) s
  cases h : (List.range (states.length+1)).find? (fun i => decide (b < cost (u i))) with
  | some i =>
    have yes := List.find?_some h
    exact ⟨i,Nat.le_of_lt_succ (List.mem_range.mp (List.mem_of_find?_eq_some h)),
      of_decide_eq_true yes⟩
  | none =>
    have covered (i : Nat) (hi : i ≤ states.length) : u i ∈ states :=
      complete _ (Nat.le_of_not_gt fun lt => List.find?_eq_none.mp h i
        (List.mem_range.mpr (Nat.lt_succ_of_le hi)) (decide_eq_true lt))
    have mem (i : Nat) : u (min i states.length) ∈ states :=
      covered _ (Nat.min_le_right i _)
    obtain ⟨i,p,pos,le,eq⟩ := PersistentCuts.collision states mem
    rw [Nat.min_eq_left (by omega : i ≤ states.length),Nat.min_eq_left le] at eq
    unfold u at eq
    rw [← Nat.add_assoc] at eq
    apply False.elim
    apply fresh
    refine ⟨t+i,p,pos,fun j hj => ?_⟩
    apply congrArg o
    induction hj with
    | refl => exact eq
    | step _ ih => rw [Nat.succ_add]; exact congrArg F ih

/-- No bounded net surplus can implement this output. The cost gap
is over an actual finite stretch starting at any requested time. -/
theorem surplus {F : List X → List X} {emit : X → List X} (h : Legal F emit)
    (xs : List X) (full : ∀ x, x ∈ xs) (c : X → Nat) (pos : ∀ x, 0 < c x)
    (o : List X → V) (s : List X)
    (fresh : ¬ Repeats Eq (fun i => o (Nat.repeat F i s))) (t b : Nat) :
    let w := Nat.repeat F t s
    ∃ k ≤ (inventory xs (load c w+b)).length,
      ledger F w (fun u => (supply c emit u).2) k + b <
      ledger F w (fun u => (supply c emit u).1) k := by
  intro w
  obtain ⟨k,le,lt⟩ := escape F o s fresh _ (load c) (load c w+b) (fits xs full c pos _) t
  refine ⟨k,le,?_⟩
  have same : Nat.repeat F (t+k) s = Nat.repeat F k w := by
    clear lt le
    induction k with
    | zero => rfl
    | succ k ih => exact congrArg F ih
  rw [same] at lt
  have := account h c w k
  omega

theorem queue (l r : X → X) : Legal (ReturnQueue.step l r) (fun x => [l x,r x]) :=
  ⟨rfl,fun _ _ => rfl⟩

end UHM.ReturnStock
