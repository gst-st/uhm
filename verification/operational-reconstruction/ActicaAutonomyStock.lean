import ActicaReceiverCarrier
set_option autoImplicit false

/-! Two one-way plans deliver the same material in consecutive
numbers of transfers. Each command specifies the payer's remainder,
which the actual lifted operator checks before applying the transfer. -/
namespace UHM.AutonomyStock
open DivisionAccess FreeLaw ReceiverCarrier
open MathFoundations.Autogeny.Autopoiema

def G (d : Nat) := d = 1 ∨ d = 2

/-- Keep r at the source and move n units one at a time. -/
def units (r : Nat) : Nat → List (Bool × Nat × Nat)
  | 0 => []
  | n+1 => (false,1,r+n) :: units r n

private theorem permitted (r n : Nat) : Allowed G false (units r n) := by
  induction n with
  | zero => exact fun _ h => nomatch h
  | succ n ih =>
    intro a m
    rcases List.mem_cons.mp m with rfl|inTail
    · exact ⟨.inl rfl,fun h => h⟩
    exact ih a inTail

def fast (k : Nat) : Plan G :=
  ⟨(false,2,k+2+k) :: units (k+2) k,by
    intro a m
    rcases List.mem_cons.mp m with rfl|inTail
    · exact ⟨.inr rfl,fun h => h⟩
    exact permitted (k+2) k a inTail⟩

def slow (k : Nat) : Plan G := ⟨units (k+2) (k+2),permitted _ _⟩

private theorem length (r n : Nat) : (units r n).length = n := by
  induction n with
  | zero => rfl
  | succ _ ih => exact congrArg Nat.succ ih

theorem fastLag (k : Nat) : (fast k).val.length = k+1 :=
  congrArg Nat.succ (length (k+2) k)

theorem slowLag (k : Nat) : (slow k).val.length = k+2 :=
  length _ _

private theorem transfer (d r y : Nat) (w : List (Bool × Nat × Nat)) :
    execute ((false,d,r)::w) (false,d+r,y) = execute w (false,r,d+y) := by
  change execute w (act (false,d,r) (false,d+r,y)) = _
  simp [act]

theorem unitsPaid (r n y : Nat) :
    execute (units r n) (false,r+n,y) = embed (false,r,n+y) := by
  induction n generalizing y with
  | zero => rw [Nat.zero_add]; rfl
  | succ n ih =>
    rw [units,show r+(n+1) = 1+(r+n) by omega,transfer,ih]
    rw [show n+(1+y) = n+1+y by omega]

theorem fastPaid (k : Nat) :
    execute (fast k).val (false,k+2+(k+2),0) = embed (false,k+2,k+2) := by
  change execute ((false,2,k+2+k)::units (k+2) k) _ = _
  rw [show k+2+(k+2) = 2+(k+2+k) by omega,transfer,unitsPaid]

theorem slowPaid (k : Nat) :
    execute (slow k).val (false,k+2+(k+2),0) = embed (false,k+2,k+2) :=
  unitsPaid (k+2) (k+2) 0

/-- The carrier, payload and external supply are the same. The
carrier's additional unit of production cost is charged in both cases. -/
theorem births (k n : Nat) :
    AutopoiemaBirthCriterion (carrier G) srcRegion copyRegion
      (NecessityBirth.initial n,k+2) (k+2,fast k) ∧
    AutopoiemaBirthCriterion (carrier G) srcRegion copyRegion
      (NecessityBirth.initial n,k+2) (k+2,slow k) :=
  ⟨(birthAt _ _ _ _ _).mpr ⟨Nat.succ_ne_zero _,rfl,fastPaid k⟩,
    (birthAt _ _ _ _ _).mpr ⟨Nat.succ_ne_zero _,rfl,slowPaid k⟩⟩

end UHM.AutonomyStock
