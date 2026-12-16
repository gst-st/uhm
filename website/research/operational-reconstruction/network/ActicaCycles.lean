import ActicaDiagonal
import SevenGap
set_option autoImplicit false

/-! A finite cycle argument for the loss of order. No classification
of finite groups or bound on the length of a return is assumed. -/
namespace OperationalNetwork.Actica.Cycles
variable {A : Type} {G : Arena A} {x y : A} {n : Nat}
local infixl:70 " ◇ " => G.mul

def rep (G : Arena A) (x : A) : Nat → A
  | 0 => G.e
  | i+1 => G.mul (rep G x i) x

theorem one (x : A) : rep G x 1 = x := G.left _
theorem two (x : A) : rep G x 2 = x ◇ x := by rw [rep,one]

theorem add (x : A) (i j : Nat) :
    rep G x (i+j) = rep G x i ◇ rep G x j := by
  induction j with
  | zero => exact (G.right _).symm
  | succ j ih => rw [← Nat.add_assoc,rep,ih,rep,G.assoc]

theorem times (x : A) (i j : Nat) :
    rep G x (i*j) = rep G (rep G x i) j := by
  induction j with
  | zero => rfl
  | succ j ih => rw [Nat.mul_succ,add,ih,rep]

theorem idle (n : Nat) : rep G G.e n = G.e := by
  induction n with
  | zero => rfl
  | succ n ih => rw [rep,ih,G.left]

theorem reduce (h : rep G x n = G.e) (k : Nat) :
    rep G x (k % n) = rep G x k := by
  calc
    _ = rep G x (k % n + n * (k/n)) := by rw [add,times,h,idle,G.right]
    _ = _ := by rw [Nat.mod_add_div]

theorem powers (h : x ◇ y = y ◇ x) (n : Nat) :
    rep G x n ◇ y = y ◇ rep G x n := by
  induction n with
  | zero => rw [rep,G.left,G.right]
  | succ n ih => rw [rep,G.assoc,h,← G.assoc,ih,G.assoc]

theorem quiet (h : Quiet G x) (n : Nat) : Quiet G (rep G x n) :=
  fun y => powers (h y) n

theorem joint (h : x ◇ y = y ◇ x) (n : Nat) :
    rep G (x ◇ y) n = rep G x n ◇ rep G y n := by
  induction n with
  | zero => exact (G.left _).symm
  | succ n ih =>
    rw [rep,ih,G.assoc,← G.assoc (rep G y _),powers h.symm,rep,rep,G.assoc,G.assoc]

variable [DecidableEq A]

theorem reverse (x : A) (n : Nat) : rep G (G.rev x) n = G.rev (rep G x n) := by
  apply G.unique
  rw [← joint ((G.redo x).trans (G.undo x).symm),G.redo,idle]

theorem back (h : Quiet G x) : Quiet G (G.rev x) := by
  intro y
  apply G.sameLeft (a := x)
  rw [G.restore,← G.assoc,h y,G.assoc,G.redo,G.right]

structure Period (G : Arena A) (x : A) (n : Nat) : Prop where
  pos : 0 < n
  endAt : rep G x n = G.e
  unique : ∀ i j, i < n → j < n → rep G x i = rep G x j → i = j

private theorem within (h : 0 < n) (endAt : rep G x n = G.e) :
    ∃ m, Period G x m := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    have aux (i : Nat) : (∃ m, Period G x m) ∨
        (∀ j, 0 < j → j ≤ i → j < n → rep G x j ≠ G.e) := by
      induction i with
      | zero => exact .inr fun j p t => False.elim (by omega)
      | succ i prev =>
        rcases prev with found|prev
        · exact .inl found
        by_cases ret : i+1 < n ∧ rep G x (i+1) = G.e
        · exact .inl (ih _ ret.1 (by omega) ret.2)
        right
        intro j p l u e
        by_cases old : j ≤ i
        · exact prev j p old u e
        exact ret (by rw [show i+1 = j by omega]; exact ⟨u,e⟩)
    rcases aux n with found|first
    · exact found
    have no (i j : Nat) (p : i < j) (q : j < n) (eq : rep G x i = rep G x j) : False := by
      apply first (j-i) (by omega) (by omega) (by omega)
      apply G.sameLeft (a := rep G x i)
      rw [← add,Nat.add_sub_of_le (Nat.le_of_lt p),G.right,eq]
    exact ⟨n,h,endAt,fun i j a b eq => by
      rcases Nat.lt_trichotomy i j with l|l|l
      · exact False.elim (no i j l b eq)
      · exact l
      exact False.elim (no j i l a eq.symm)⟩

theorem periodBound (G : Arena A) (x : A) : ∃ n, 0 < n ∧ n ≤ G.names.length ∧ rep G x n = G.e := by
  -- Try the first |names|+1 powers. If there is no return, all
  -- these powers must be different, including the empty word.
  suffices aux : ∀ n, (∃ m, 0 < m ∧ m < n ∧ rep G x m = G.e) ∨ ((List.range n).map (rep G x)).Nodup by
    rcases aux (G.names.length+1) with p|many
    · obtain ⟨i,l,v,t⟩ := p
      exact ⟨_,l,by omega,t⟩
    have h := ChangeSpectrum.Gap.subsetLength many (t := G.names) (fun {z} _ => G.full z)
    rw [List.length_map,List.length_range] at h
    exact False.elim (Nat.not_succ_le_self _ h)
  intro n
  induction n with
  | zero => exact .inr .nil
  | succ n ih =>
    rcases ih with p|prev
    · obtain ⟨i,l,v,t⟩ := p
      exact .inl ⟨_,l,by omega,t⟩
    by_cases m : rep G x n ∈ (List.range n).map (rep G x)
    · obtain ⟨i,mem,eq⟩ := List.mem_map.mp m
      have lt := List.mem_range.mp mem
      left
      refine ⟨n-i,by omega,by omega,?_⟩
      apply G.sameLeft (a := rep G x i)
      rw [← add,Nat.add_sub_of_le (Nat.le_of_lt lt),G.right,eq]
    right
    rw [List.range_succ,List.map_append,List.nodup_append]
    refine ⟨prev,by simp,?_⟩
    intro a mem b last eq
    have t := List.mem_singleton.mp last
    exact m ((eq.trans t) ▸ mem)

theorem period (G : Arena A) (x : A) : ∃ n, Period G x n := by
  obtain ⟨_,pos,_,e⟩ := periodBound G x
  exact within pos e

/-- A full cycle contained in a list of at most its own length
exhausts that list. In particular no primality lemma is needed. -/
theorem exhaust (p : Period G x n) (h : rep G y n = G.e)
    (gen : ∃ k, rep G y k = x) : ∃ i, i < n ∧ rep G x i = y := by
  obtain ⟨k,rfl⟩ := gen
  let l := (List.range n).map (rep G (rep G y k))
  have nr : ∀ k, (List.range k).Nodup := by
    intro t
    induction t with
    | zero => exact .nil
    | succ t ih =>
      rw [List.range_succ,List.nodup_append]
      exact ⟨ih,by simp,by simp; omega⟩
  have nd : l.Nodup := List.pairwise_map.mpr
    ((nr n).imp_of_mem (fun {i j} hi hj lt eq =>
      lt (p.unique i j (List.mem_range.mp hi) (List.mem_range.mp hj) eq)))
  have sub : l ⊆ (List.range n).map (rep G y) := by
    intro v mem
    obtain ⟨i,_,rfl⟩ := List.mem_map.mp mem
    exact List.mem_map.mpr ⟨_,List.mem_range.mpr (Nat.mod_lt (k*i) p.pos),
      (reduce h _).trans (times _ _ _)⟩
  by_cases there : y ∈ l
  · obtain ⟨i,mem,hi⟩ := List.mem_map.mp there
    exact ⟨i,List.mem_range.mp mem,hi⟩
  have le := ChangeSpectrum.Gap.subsetLength (List.nodup_cons.mpr ⟨there,nd⟩)
    (List.cons_subset.mpr ⟨List.mem_map.mpr ⟨_,List.mem_range.mpr (Nat.mod_lt 1 p.pos),
      (reduce h _).trans (one _)⟩,sub⟩)
  simp only [l,List.length_cons,List.length_map,List.length_range] at le
  omega

#print axioms periodBound
#print axioms period
#print axioms exhaust
end OperationalNetwork.Actica.Cycles
