import ActicaCarrierBank
set_option autoImplicit false

/-! The supply is a count of newly connected idle cells, not a bit
string fed to the readout. The reader sees only the chain. -/
namespace UHM.CarrierSupply
open CarrierBank CarrierContact PathAddress

theorem extend (w : List Bool) (k a : Nat) (h : w.length ≤ k) :
    pack w k ++ List.replicate a idle = pack w (k+a) := by
  have cat (n : Nat) : List.replicate n idle ++ List.replicate a idle =
      List.replicate (n+a) idle := by
    induction n with
    | zero => simp
    | succ n ih => rw [Nat.succ_add,List.replicate_succ,List.replicate_succ,
                         List.cons_append,ih]
  simp only [pack,List.append_assoc,cat]
  rw [Nat.add_comm k a,Nat.add_sub_assoc h,Nat.add_comm a]

def connect (cells : List Cell) (a : Nat) :=
  advance (cells ++ List.replicate a idle)

def demand (cells : List Cell) := if (advance cells).isSome then 0 else 1

theorem charge_account (x y : List Cell) (a : Nat) (h : connect x a = some y) :
    y.map charge = x.map charge ++ List.replicate a 1 := by
  rw [conserved h,List.map_append,List.map_replicate,charge_idle]

theorem minimum (w : List Bool) (k : Nat) (h : w.length ≤ k) :
    demand (pack w k) = (next w).length - k := by
  rw [demand,carry w k h]
  have := length_next_le w
  split
  · exact (Nat.sub_eq_zero_of_le (by assumption)).symm
  next no =>
    have eq : (next w).length = k+1 :=
      Nat.le_antisymm (Nat.le_trans this (Nat.succ_le_succ h)) (Nat.lt_of_not_ge no)
    rw [eq,Nat.add_sub_cancel_left]
    rfl

/-- A carry that reaches the open end of the chain recruits one idle
cell. No prior knowledge of an index or final duration is needed. -/
theorem responsive (w : List Bool) :
    connect (w.map digit) (demand (w.map digit)) = some ((next w).map digit) ∧
    w.length + demand (w.map digit) = (next w).length := by
  have purePack (x : List Bool) : pack x x.length = x.map digit := by simp [pack]
  have size : w.length + demand (w.map digit) = (next w).length := by
    rw [← purePack w,minimum _ _ (Nat.le_refl _),Nat.add_sub_of_le (length_next w).1]
  refine ⟨?_,size⟩
  unfold connect
  rw [← purePack w,extend _ _ _ (Nat.le_refl _),purePack,size,
    carry _ _ (length_next w).1,ite_eq_left (Nat.le_refl _),purePack]

variable (v : Nat → Nat)
def stock : Nat → Nat
  | 0 => v 0
  | n+1 => stock n + v (n+1)

def trace : Nat → Option (List Cell)
  | 0 => some (List.replicate (v 0) idle)
  | n+1 => (trace n).bind (fun cells => connect cells (v (n+1)))

theorem schedule (n : Nat) (cells : List Cell) :
    trace v n = some cells ↔
      (∀ i, i ≤ n → (word i).length ≤ stock v i) ∧ cells = pack (word n) (stock v n) := by
  induction n generalizing cells with
  | zero =>
    constructor
    · intro e
      cases e
      exact ⟨by intro i hi; rw [Nat.eq_zero_of_le_zero hi]; exact Nat.zero_le _,rfl⟩
    rintro ⟨_,rfl⟩
    rfl
  | succ n ih =>
    rw [trace]
    constructor
    · intro e
      obtain ⟨old,atOld,done⟩ := Option.bind_eq_some_iff.mp e
      obtain ⟨enough,rfl⟩ := (ih old).mp atOld
      rw [connect,extend _ _ _ (enough n (Nat.le_refl _)),← stock,
        carry _ (stock v (n+1)) (by rw [stock]; exact Nat.le_trans (enough n (Nat.le_refl _)) (Nat.le_add_right ..))] at done
      split at done
      · next ok =>
        cases done
        constructor
        · intro i le
          rcases Nat.eq_or_lt_of_le le with rfl|lt
          · exact ok
          exact enough i (Nat.le_of_lt_succ lt)
        rfl
      cases done
    rintro ⟨enough,rfl⟩
    have h := enough n (Nat.le_succ _)
    have prior := (ih _).mpr ⟨fun i le => enough i (Nat.le_succ_of_le le),rfl⟩
    rw [prior,Option.bind_some,connect,extend _ _ _ h,← stock,
      carry _ (stock v (n+1)) (by rw [stock]; exact Nat.le_trans h (Nat.le_add_right ..))]
    exact ite_eq_left (show (next (word n)).length ≤ stock v (n+1) from enough _ (Nat.le_refl _))

theorem live :
    (∀ i, ∃ cells, trace v i = some cells) ↔ ∀ i, i+1 < 2^(stock v i+1) := by
  constructor
  · intro h i
    obtain ⟨cells,e⟩ := h i
    exact (room _ _).mp (((schedule v i cells).mp e).1 i (Nat.le_refl _))
  exact fun h i => ⟨_,(schedule v i _).mpr ⟨fun j _ => (room _ _).mpr (h j),rfl⟩⟩

end UHM.CarrierSupply
