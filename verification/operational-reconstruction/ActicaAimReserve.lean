import ActicaAimSignal
set_option autoImplicit false

namespace UHM.Aim
open Recontact InternalValue LearningLoop

def credit (s : Pair) :=
  if s.peer ≤ s.main ∧ (s.awake = true ↔ s.peer = s.main) then 1 else 0

def stock : List Pair → Nat
  | [] => 0
  | s::ss => credit s + stock ss

def observe (l : List Pair) := l.map Pair.peer

/-- Each row has its own commands. Only duration is shared. -/
def batch (g : Nat → Nat) (n : Nat) : List Pair → List Pair → Prop
  | [], [] => True
  | s::ss, t::ts => ∃ u : List Bool, u.length = n ∧ t = applyWord g s u ∧ batch g n ss ts
  | _, _ => False

/-- The allowed durations may vary from node to node. -/
def answers (g : Nat → Nat) (allowed : Nat → Prop) (b : Nat) : Nat → List Pair → Prop
  | 0, ss => b ≤ stock ss
  | k+1, ss => ∃ n a c, allowed n ∧ batch g n ss a ∧ batch g n ss c ∧
      observe a ≠ observe c ∧ answers g allowed b k a ∧ answers g allowed b k c

variable {g : Nat → Nat}

theorem available (low : ∀ k, g k ≤ k) (s : Pair) :
    credit s = 1 ↔ CanSignal g s := by
  rw [signal_iff low,live_iff low,(exact_test low _).1]
  change (if s.peer ≤ s.main ∧ (s.awake = true ↔ s.peer = s.main) then 1 else 0) = 1 ↔ _
  unfold Normal
  split
  · exact ⟨fun _ => ‹_›,fun _ => rfl⟩
  exact ⟨fun e => False.elim (Nat.zero_ne_add_one _ e),fun h => False.elim (‹¬ _› h)⟩

private theorem binary (s : Pair) : credit s ≤ 1 := by
  unfold credit
  split <;> decide

private theorem alive (low : ∀ k, g k ≤ k) (s : Pair) :
    credit s = 1 ↔ live g s := (available low s).trans (signal_iff low s)

private theorem loss (low : ∀ k, g k ≤ k) (s : Pair) (u : List Bool) :
    credit (applyWord g s u) ≤ credit s := by
  have h := binary (applyWord g s u)
  by_cases one : credit (applyWord g s u) = 1
  · rw [(alive low s).mpr (survives low s u ((alive low _).mp one))]
    exact h
  omega

theorem depletion (low : ∀ k, g k ≤ k) {n : Nat} {s a c : List Pair}
    (l : batch g n s a) (r : batch g n s c) :
    stock a ≤ stock s ∧ stock c ≤ stock s ∧
    (stock a = stock s → stock c = stock s → observe a = observe c) := by
  induction s generalizing a c with
  | nil =>
    cases a <;> cases c
    · exact ⟨Nat.le_refl _,Nat.le_refl _,fun _ _ => rfl⟩
    · exact False.elim r
    all_goals exact False.elim l
  | cons s ss ih =>
    cases a with
    | nil => exact False.elim l
    | cons x xs =>
      cases c with
      | nil => exact False.elim r
      | cons y ys =>
        obtain ⟨u,le,rfl,ll⟩ := l
        obtain ⟨v,re,rfl,rr⟩ := r
        obtain ⟨i,j,eq⟩ := ih ll rr
        have left := loss low s u
        have right := loss low s v
        simp only [stock]
        refine ⟨Nat.add_le_add left i,Nat.add_le_add right j,?_⟩
        intro a c
        have tail := eq (by omega) (by omega)
        have same : (applyWord g s u).peer = (applyWord g s v).peer := by
          by_cases one : credit s = 1
          · exact congrArg Pair.peer (determined low s u v (le.trans re.symm)
              ((alive low _).mp (by omega)) ((alive low _).mp (by omega)))
          exact spent_equal low s u v (le.trans re.symm) (fun h => one ((alive low s).mpr h))
        change _ :: observe xs = _ :: observe ys
        rw [tail,same]

private theorem standby (low : ∀ k, g k ≤ k) (s : Pair) (n : Nat) :
    ∃ u : List Bool, u.length = n ∧ credit (applyWord g s u) = credit s := by
  induction n generalizing s with
  | zero => exact ⟨[],rfl,rfl⟩
  | succ n ih =>
    let b := reciprocal s.main (hit s.main s.peer)
    obtain ⟨u,h,eq⟩ := ih (drive g b s)
    refine ⟨b::u,congrArg Nat.succ h,eq.trans ?_⟩
    by_cases one : credit s = 1
    · change credit (wired g reciprocal s) = _
      rw [implements,one]
      have a := short ((live_iff low _).mp ((alive low _).mp one))
      exact (alive low _).mpr ((live_iff low _).mpr (horizon low (continues low a).2 2))
    have bound : credit (drive g b s) ≤ credit s := loss low s [b]
    have j := binary s
    omega

private theorem hold (low : ∀ k, g k ≤ k) (ss : List Pair) (n : Nat) :
    ∃ ts, batch g n ss ts ∧ stock ts = stock ss := by
  induction ss with
  | nil => exact ⟨[],trivial,rfl⟩
  | cons s ss ih =>
    obtain ⟨u,h,eq⟩ := standby low s n
    obtain ⟨ts,ok,keep⟩ := ih
    refine ⟨applyWord g s u::ts,⟨u,h,rfl,ok⟩,?_⟩
    rw [stock,stock,eq,keep]

theorem fork_bank (low : ∀ k, g k ≤ k) (ss : List Pair) (pos : 0 < stock ss) :
    ∃ n a c, n ≤ 3 ∧ batch g n ss a ∧ batch g n ss c ∧ observe a ≠ observe c ∧
      stock ss ≤ stock a + 1 ∧ stock ss ≤ stock c + 1 := by
  induction ss with
  | nil => exact False.elim (Nat.lt_irrefl _ pos)
  | cons s ss ih =>
    have h := binary s
    rw [stock] at pos
    by_cases one : credit s = 1
    · obtain ⟨u,v,e,b,d⟩ := signal low s ((alive low s).mp one)
      obtain ⟨ts,l,eq⟩ := hold low ss u.length
      refine ⟨_,applyWord g s u::ts,applyWord g s v::ts,b,⟨u,rfl,rfl,l⟩,⟨v,e.symm,rfl,l⟩,
        fun z => d (List.cons.inj z).1,?_⟩
      simp only [stock]
      constructor <;> omega
    obtain ⟨n,a,c,b,l,r,d,f,k⟩ := ih (by omega)
    obtain ⟨u,t,eq⟩ := standby low s n
    refine ⟨_,applyWord g s u::a,applyWord g s u::c,b,⟨u,t,rfl,l⟩,⟨u,t,rfl,r⟩,
      fun z => d (List.cons.inj z).2,?_⟩
    simp only [stock]
    constructor <;> omega

theorem necessary (low : ∀ k, g k ≤ k) (allowed : Nat → Prop)
    (b k : Nat) (ss : List Pair) (h : answers g allowed b k ss) : b+k ≤ stock ss := by
  induction k generalizing ss with
  | zero => exact h
  | succ k ih =>
    obtain ⟨_,a,c,_,l,r,d,x,y⟩ := h
    obtain ⟨i,j,eq⟩ := depletion low l r
    have u := ih a x
    have v := ih c y
    apply Nat.le_of_not_gt
    intro lt
    exact d (eq (by omega) (by omega))

theorem exact_reserve (low : ∀ k, g k ≤ k) (allowed : Nat → Prop)
    (shortEnough : ∀ n, n ≤ 3 → allowed n) (b k : Nat) (ss : List Pair) :
    answers g allowed b k ss ↔ b+k ≤ stock ss := by
  refine ⟨necessary low allowed b k ss,?_⟩
  induction k generalizing ss with
  | zero => exact fun h => h
  | succ k ih =>
    intro enough
    obtain ⟨n,a,c,t,l,r,d,x,y⟩ := fork_bank low ss (by omega)
    exact ⟨n,a,c,shortEnough n t,l,r,d,ih a (by omega),ih c (by omega)⟩

/-- A different protocol. Each alternative can choose when to end
the word. A separate delimiter supplies this extra channel. -/
def delimited (g : Nat → Nat) : Nat → Pair → Prop
  | 0, s => CanSignal g s
  | k+1, s => ∃ u v : List Bool, 0 < u.length ∧ u.length < v.length ∧
      (applyWord g s u).peer ≠ (applyWord g s v).peer ∧
      delimited g k (applyWord g s u) ∧ delimited g k (applyWord g s v)

private theorem cycle (low : ∀ k, g k ≤ k) (m : Nat) :
    ∃ u : List Bool, 0 < u.length ∧ applyWord g (ready m) u = ready (m+1) := by
  have implement (n : Nat) (s : Pair) :
      ∃ u : List Bool, u.length = n ∧ applyWord g s u = Nat.repeat (coupled g) n s := by
    induction n generalizing s with
    | zero => exact ⟨[],rfl,rfl⟩
    | succ n ih =>
      obtain ⟨u,l,eq⟩ := ih s
      let z := applyWord g s u
      let b := reciprocal z.main (hit z.main z.peer)
      refine ⟨u ++ [b],by rw [List.length_append,l]; rfl,?_⟩
      unfold applyWord
      rw [List.foldl_append]
      change wired g reciprocal (applyWord g s u) = coupled g _
      rw [implements,eq]
  obtain ⟨u,l,eq⟩ := implement (m-g m+1+1) (ready m)
  exact ⟨u,by omega,eq.trans (automatic _ _ (low m))⟩

theorem delimiter (low : ∀ k, g k ≤ k) (k m : Nat) :
    delimited g k (ready m) := by
  induction k generalizing m with
  | zero =>
    apply (signal_iff low _).mpr
    exact (live_iff low _).mpr (horizon low ⟨Nat.le_refl _,⟨fun _ => rfl,fun _ => rfl⟩⟩ 2)
  | succ k ih =>
    obtain ⟨u,t,a⟩ := cycle low m
    obtain ⟨v,l,b⟩ := cycle low (m+1)
    have e : applyWord g (ready m) (u ++ v) = ready (m+1+1) := by
      unfold applyWord
      rw [List.foldl_append]
      change applyWord g (applyWord g (ready m) u) v = _
      rw [a,b]
    refine ⟨u,u++v,t,by rw [List.length_append]; omega,?_⟩
    rw [a,e]
    exact ⟨Nat.ne_of_lt (Nat.lt_succ_self _),ih _,ih _⟩

end UHM.Aim
