import ActicaFibreCost
set_option autoImplicit false

/-! One closed, reusable environment. The same permutation is executed
at each request. There is no renewal, reset or fresh tape between uses.
Both initial Boolean values must be supported on the same preparations. -/
namespace UHM.RepeatCost
open FibreCost
variable {n r m : Nat}
abbrev Cell (m : Nat) := Bool × Fin m
abbrev Index (n r : Nat) := Fin (n+1) × Fin r

def Writes (p : Shuffle (Cell m)) (s : Fin r → Fin m) (n : Nat) :=
  ∀ b j k, 0 < k → k ≤ n → (Nat.repeat p.run k (b,s j)).1 = true

private theorem cancel (p : Shuffle (Cell m)) {x y : Cell m} {a b : Nat}
    (le : a ≤ b) (eq : Nat.repeat p.run a x = Nat.repeat p.run b y) :
    x = Nat.repeat p.run (b-a) y := by
  induction a generalizing b with
  | zero => exact eq
  | succ a ih =>
    cases b with
    | zero => exact False.elim (Nat.not_succ_le_zero _ le)
    | succ b =>
      rw [Nat.succ_sub_succ_eq_sub]
      exact ih (Nat.le_of_succ_le_succ le) (p.injective eq)

variable (p : Shuffle (Cell m)) (s : Fin r → Fin m)

/-- In the true fibre count n waves arriving from false, plus
the last image of the initially true preparations. -/
def wave (x : Index n r) : Cell m :=
  if x.1.val = 0 then Nat.repeat p.run n (true,s x.2)
  else Nat.repeat p.run x.1.val (false,s x.2)

theorem needed (hs : Function.Injective s) (ok : Writes p s n) : (n+1)*r ≤ m := by
  have on (j : Fin r) (k : Nat) (le : k ≤ n) :
      (Nat.repeat p.run k (true,s j)).1 = true := by
    cases k with
    | zero => rfl
    | succ k => exact ok _ _ _ (Nat.zero_lt_succ _) le
  have reads (x : Index n r) : (wave p s x).1 = true := by
    rw [wave]
    split
    · exact on _ _ (Nat.le_refl _)
    exact ok _ _ _ (by omega) (Nat.le_of_lt_succ x.1.isLt)
  have order (x y : Index n r) (le : x.1.val ≤ y.1.val) (eq : wave p s x = wave p s y) :
      x = y := by
    unfold wave at eq
    by_cases a : x.1.val = 0
    · rw [ite_eq_left a] at eq
      by_cases b : y.1.val = 0
      · rw [ite_eq_left b] at eq
        have h := cancel p (Nat.le_refl n) eq
        rw [Nat.sub_self] at h
        exact Prod.ext (Fin.ext (a.trans b.symm)) (hs (congrArg Prod.snd h))
      rw [ite_eq_right b] at eq
      have h := cancel p (Nat.le_of_lt_succ y.1.isLt) eq.symm
      exact False.elim (Bool.false_ne_true ((congrArg Prod.fst h).trans
        (on _ _ (Nat.sub_le _ _))))
    rw [ite_eq_right a,ite_eq_right (show y.1.val ≠ 0 by omega)] at eq
    have h := cancel p le eq
    rcases Nat.lt_or_eq_of_le le with lt|same
    · exact False.elim (Bool.false_ne_true ((congrArg Prod.fst h).trans
        (ok _ _ _ (by omega) (by omega))))
    rw [same,Nat.sub_self] at h
    exact Prod.ext (Fin.ext same) (hs (congrArg Prod.snd h))
  have inj : Function.Injective (wave (n := n) p s) := by
    intro x y eq
    rcases Nat.le_total x.1.val y.1.val with le|le
    · exact order x y le eq
    exact (order y x le eq.symm).symm
  have h := lower _ (grid_nodup (List.nodup_finRange (n+1)) r)
    (fun x => (fun _ : Fin (n+1) => true) x.1) true (wave p s) inj reads
  rw [grid_fibre _ (fun _ : Fin (n+1) => true) r true] at h
  have full : fibre (List.finRange (n+1)) (fun _ => true) true = List.finRange (n+1) :=
    List.filter_eq_self.mpr (fun _ _ => rfl)
  rwa [full,List.length_finRange] at h

variable (e : Index n r → Fin m)
def source (x : Index n r) : Cell m :=
  if x.1.val = 0 then (false,e (0,x.2))
  else (true,e (⟨x.1.val-1,by omega⟩,x.2))
def target (x : Index n r) : Cell m := (true,e x)

/-- Extend the specified lines
(false,0) -> (true,0) -> ... -> (true,n) to a permutation. -/
theorem chain (he : Function.Injective e) :
    ∃ q : Shuffle (Cell m), Writes q (fun j => e (0,j)) n := by
  have hs : Function.Injective (source e) := by
    intro x y eq
    unfold source at eq
    split at eq <;> split at eq
    · have d := he (congrArg Prod.snd eq)
      exact Prod.ext (Fin.ext (by omega)) (Prod.mk.inj d).2
    · exact False.elim (Bool.false_ne_true (Prod.mk.inj eq).1)
    · exact False.elim (Bool.false_ne_true (Prod.mk.inj eq).1.symm)
    have d := he (congrArg Prod.snd eq)
    have a : x.1.val-1 = y.1.val-1 := congrArg (fun t => t.1.val) d
    exact Prod.ext (Fin.ext (by omega)) (Prod.mk.inj d).2
  let cells := grid (List.finRange (n+1)) r
  let q := complete (source e) (target e) cells
  have edge (x : Index n r) : q.run (source e x) = target e x :=
    completed _ _ hs (fun _ _ eq => he (congrArg Prod.snd eq))
      (grid_nodup (List.nodup_finRange (n+1)) r) x ((grid_mem _).mpr (List.mem_finRange _))
  have advance (j : Fin r) (k : Nat) (le : k ≤ n) :
      Nat.repeat q.run k (true,e (0,j)) = target e (⟨k,Nat.lt_succ_of_le le⟩,j) := by
    induction k with
    | zero => rfl
    | succ k ih =>
      have step := edge (⟨k+1,Nat.lt_succ_of_le le⟩,j)
      rw [source,ite_eq_right (Nat.succ_ne_zero k)] at step
      exact (congrArg q.run (ih (Nat.le_of_succ_le le))).trans step
  refine ⟨q,?_⟩
  intro b j k pos le
  cases b with
  | true => exact congrArg Prod.fst (advance j k le)
  | false =>
    cases k with
    | zero => exact False.elim (Nat.lt_irrefl _ pos)
    | succ k =>
      have earlier (a) : Nat.repeat q.run (a+1) (false,e (0,j)) =
          Nat.repeat q.run a (true,e (0,j)) := by
        induction a with
        | zero => exact edge (0,j)
        | succ a ih => exact congrArg q.run ih
      rw [earlier,advance j k (Nat.le_of_succ_le le)]
      rfl

theorem exactCost (n r m : Nat) :
    (∃ slot : Fin r → Fin m, Function.Injective slot ∧
      ∃ q : Shuffle (Cell m), Writes q slot n) ↔ (n+1)*r ≤ m := by
  constructor
  · rintro ⟨slot,inj,q,ok⟩
    exact needed q slot inj ok
  intro room
  let xs := grid (List.finRange (n+1)) r
  have full (x : Index n r) : x ∈ xs := (grid_mem _).mpr (List.mem_finRange _)
  let bit := fun _ : Fin (n+1) => true
  have size (b : Bool) : (fibre xs (fun x => bit x.1) b).length ≤ m := by
    unfold xs
    rw [grid_fibre _ bit r b]
    apply Nat.le_trans _ room
    apply Nat.mul_le_mul_right
    have h : (fibre (List.finRange (n+1)) bit b).length ≤ (List.finRange (n+1)).length :=
      List.length_filter_le _ _
    rwa [List.length_finRange] at h
  let f := code _ full _ size
  let slots : Index n r → Fin m := fun x => (f x).2
  have inj : Function.Injective slots := fun _ _ eq => separated _ full _ size (Prod.ext rfl eq)
  exact ⟨fun j => slots (0,j),fun _ _ eq => congrArg Prod.snd (inj eq),chain slots inj⟩

end UHM.RepeatCost
