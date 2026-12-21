import ActicaAimFork
set_option autoImplicit false

namespace UHM.Aim
open Recontact InternalValue LearningLoop

/-- The bits supply only the mode accepted by drive. In particular a
refused contact cannot change a mode, and a mutual action ignores it. -/
def applyWord (g : Nat → Nat) (s : Pair) (bs : List Bool) : Pair :=
  bs.foldl (fun z b => drive g b z) s

def CanSignal (g : Nat → Nat) (s : Pair) :=
  ∃ u v : List Bool, u.length = v.length ∧
    (applyWord g s u).peer ≠ (applyWord g s v).peer

variable {g : Nat → Nat}

theorem survives (low : ∀ k, g k ≤ k) (s : Pair) (bs : List Bool) :
    live g (applyWord g s bs) → live g s := by
  induction bs generalizing s with
  | nil => exact fun h => h
  | cons b bs ih =>
    intro h
    have later := ih (drive g b s) h
    by_cases eq : drive g b s = s
    · exact eq ▸ later
    apply (live_iff low s).mpr
    exact .step b eq (horizon low (short ((live_iff low _).mp later)) 1)

private theorem levels (g : Nat → Nat) (s : Pair) (b c : Bool) :
    (drive g b s).main = (drive g c s).main ∧
    (drive g b s).peer = (drive g c s).peer := by
  unfold drive
  split
  · exact ⟨rfl,rfl⟩
  split <;> exact ⟨rfl,rfl⟩

private theorem same_mode {x y : Pair}
    (eq : x.main = y.main ∧ x.peer = y.peer) (a : Normal x) (b : Normal y) :
    x = y := by
  rcases x with ⟨m,p,i⟩
  rcases y with ⟨n,q,j⟩
  change m = n ∧ p = q at eq
  obtain ⟨rfl,rfl⟩ := eq
  have link : i = true ↔ j = true := a.2.trans b.2.symm
  cases i <;> cases j
  · rfl
  · exact False.elim (Bool.false_ne_true (link.mpr rfl))
  · exact False.elim (Bool.false_ne_true (link.mp rfl))
  rfl

/-- No two surviving continuations of the same length leave
distinguishable pair states, even if the inputs themselves differ. -/
theorem determined (low : ∀ k, g k ≤ k) (s : Pair) (u v : List Bool)
    (eq : u.length = v.length) (l : live g (applyWord g s u))
    (r : live g (applyWord g s v)) :
    applyWord g s u = applyWord g s v := by
  induction u generalizing s v with
  | nil =>
    cases v
    · rfl
    exact False.elim (Nat.zero_ne_add_one _ eq)
  | cons b u ih =>
    cases v with
    | nil => exact False.elim (Nat.zero_ne_add_one _ eq.symm)
    | cons c v =>
      have left := survives low (drive g b s) u l
      have right := survives low (drive g c s) v r
      have same := same_mode (levels g s b c)
        (short ((live_iff low _).mp left)) (short ((live_iff low _).mp right))
      change live g (applyWord g (drive g b s) u) at l
      change applyWord g (drive g b s) u = applyWord g (drive g c s) v
      rw [same] at l ⊢
      exact ih _ _ (Nat.succ.inj eq) l r

/-- A non-live pair may still move once. On a dormant tie this can
even write a different mode, but there is no second physical move. -/
private theorem final_move (low : ∀ k, g k ≤ k) (s : Pair) (gone : ¬ live g s)
    (b c : Bool) : drive g c (drive g b s) = drive g b s := by
  by_cases eq : drive g b s = s
  · rw [eq]
    rcases s with ⟨m,p,i⟩
    cases i
    · by_cases off : refused m p = true
      · simp only [drive,Bool.false_eq_true,ite_false,off,ite_true]
      have le := Nat.le_of_not_gt (fun h => off ((LearningLoop.bit _ _).mpr h))
      rw [push g b le] at eq
      exact False.elim (Nat.succ_ne_self _ (congrArg Pair.peer eq))
    exact eq
  apply Decidable.byContradiction
  intro ne
  exact gone ((live_iff low s).mpr (.step b eq (.step c ne (.stop _))))

private theorem resting (low : ∀ k, g k ≤ k) (s : Pair) (gone : ¬ live g s)
    (b : Bool) (bs : List Bool) :
    applyWord g s (b::bs) = drive g b s := by
  induction bs with
  | nil => rfl
  | cons c bs ih =>
    change applyWord g (drive g c (drive g b s)) bs = _
    rw [final_move low s gone b c]
    exact ih

theorem spent_levels (low : ∀ k, g k ≤ k) (s : Pair) (u v : List Bool)
    (eq : u.length = v.length) (gone : ¬ live g s) :
    (applyWord g s u).main = (applyWord g s v).main ∧
    (applyWord g s u).peer = (applyWord g s v).peer := by
  cases u <;> cases v
  · exact ⟨rfl,rfl⟩
  · exact False.elim (Nat.zero_ne_add_one _ eq)
  · exact False.elim (Nat.zero_ne_add_one _ eq.symm)
  rw [resting low s gone,resting low s gone]
  exact levels _ _ _ _

theorem spent_equal (low : ∀ k, g k ≤ k) (s : Pair) (u v : List Bool)
    (eq : u.length = v.length) (gone : ¬ live g s) :
    (applyWord g s u).peer = (applyWord g s v).peer :=
  (spent_levels low s u v eq gone).2

private theorem fork (low : ∀ k, g k ≤ k) (m p : Nat) (lt : p < m) :
    (applyWord g ⟨m,p,false⟩ [true,false]).peer < p+2 ∧
    (applyWord g ⟨m,p,false⟩ [false,false]).peer = p+2 := by
  change (drive g false (drive g true ⟨m,p,false⟩)).peer < p+2 ∧
    (drive g false (drive g false ⟨m,p,false⟩)).peer = p+2
  rw [push _ _ (Nat.le_of_lt lt),push _ _ (Nat.le_of_lt lt),push _ _ lt]
  refine ⟨?_,rfl⟩
  change (Recontact.tick g ⟨m,p+1,true⟩).peer < p+2
  rcases Nat.eq_or_lt_of_le lt with eq|less
  · change p+1 = m at eq
    subst m
    change (Recontact.tick g (ready (p+1))).peer < p+2
    rw [engage]
    exact Nat.lt_succ_of_le (low _)
  rw [stalled _ _ _ (Nat.ne_of_gt less)]
  exact Nat.lt_succ_self _

/-- An independent receiver at the exhibited threshold reads the
distinction after a common delay. The two words have equal length. -/
theorem after_wait (low : ∀ k, g k ≤ k) (s : Pair) (can : live g s) (d : Nat) :
    let z := Nat.repeat (coupled g) d s
    ∃ (u v : List Bool) (t : Nat), u.length = v.length ∧ u.length ≤ 3 ∧
      hit (applyWord g z u).peer t = t ∧ hit (applyWord g z v).peer t ≠ t := by
  intro z
  have normal : Normal z := by
    unfold z
    induction d with
    | zero => exact short ((live_iff low s).mp can)
    | succ d ih => exact (continues low ih).2
  have pick (x : Pair) (a b : List Bool) (t : Nat)
      (h : (applyWord g x a).peer < t ∧ (applyWord g x b).peer = t) :
      hit (applyWord g x a).peer t = t ∧ hit (applyWord g x b).peer t ≠ t :=
    ⟨ite_eq_right (Nat.not_le_of_gt h.1),(response _ _).mpr (Nat.le_of_eq h.2.symm)⟩
  clear_value z
  rcases z with ⟨m,p,i⟩
  cases i
  · have lt : p < m := Nat.lt_of_le_of_ne normal.1
      (fun e => Bool.false_ne_true (normal.2.mpr e))
    exact ⟨[true,false],[false,false],p+2,rfl,by decide,pick _ _ _ _ (fork low m p lt)⟩
  have eq : p = m := normal.2.mp rfl
  subst p
  refine ⟨[false,true,false],[false,false,false],g m+2,rfl,by decide,?_⟩
  change hit (applyWord g (Recontact.tick g (ready m)) [true,false]).peer _ = _ ∧
    hit (applyWord g (Recontact.tick g (ready m)) [false,false]).peer _ ≠ _
  rw [engage]
  exact pick _ _ _ _ (fork low (m+1) (g m) (Nat.lt_succ_of_le (low _)))

theorem signal (low : ∀ k, g k ≤ k) (s : Pair) (can : live g s) :
    ∃ u v : List Bool, u.length = v.length ∧ u.length ≤ 3 ∧
      (applyWord g s u).peer ≠ (applyWord g s v).peer := by
  obtain ⟨u,v,t,e,b,left,right⟩ := after_wait low s can 0
  refine ⟨u,v,e,b,fun same => right ?_⟩
  change hit (applyWord g s v).peer t = t
  rw [← same]
  exact left

theorem signal_iff (low : ∀ k, g k ≤ k) (s : Pair) : CanSignal g s ↔ live g s := by
  constructor
  · rintro ⟨u,v,eq,apart⟩
    letI : Decidable (Normal s) := by unfold Normal; infer_instance
    by_cases ok : Normal s
    · exact (live_iff low s).mpr (horizon low ok 2)
    exact False.elim (apart (spent_equal low s u v eq
      (fun h => ok (short ((live_iff low s).mp h)))))
  intro h
  obtain ⟨u,v,e,_,distinct⟩ := signal low s h
  exact ⟨u,v,e,distinct⟩

end UHM.Aim
