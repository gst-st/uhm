import ActicaWorkHorizon
import ActicaReturnCases
set_option autoImplicit false

/-! Register physical marks retained outside the medium, not outlet
changes. Both operations return the six-site state to the controller. -/
namespace UHM.Work.Port
open ReturnPort Powered

def take (s : Body) := (contact s).2.toNat
def table (s : Body) : List (Offer Body) := [⟨cycle s,0,0⟩,⟨drain s,take s,0⟩]

theorem next (n : Nat) (s : Body) :
    value table (n+1) s = max (value table n (cycle s)) (take s + value table n (drain s)) := by
  simp [value,table,best]

def capacity := value table 6

private def test (s : Body) : Bool := value table 7 s == capacity s

private theorem bound : ∀ a b c d e q : Bool, test ((a,b,c,d,e),q) = true := by
  decide +kernel

theorem storage : store table capacity := by
  apply stable.mpr
  rintro ⟨⟨a,b,c,d,e⟩,q⟩
  exact Nat.le_of_eq (eq_of_beq (bound a b c d e q))

theorem optimum (s : Body) :
    (∃ y w n, Route table s y w 0 n ∧ n ≤ 6 ∧ w = capacity s) ∧
    ∀ y w c n, Route table s y w c n → w ≤ c + capacity s := by
  have free {x y w c n} (p : Route table x y w c n) : c = 0 := by
    induction p with
    | stop => rfl
    | @take a _ _ _ _ e he _ ih =>
      have h : e.supplied = 0 := by
        simp [table] at he
        rcases he with rfl|rfl <;> rfl
      rw [h,ih]
  constructor
  · obtain ⟨y,w,c,n,p,le,gain⟩ := attained table 6 s
    have hc := free p
    rw [hc] at p gain
    rw [Nat.add_zero] at gain
    exact ⟨y,w,n,p,le,gain.symm⟩
  exact fun _ _ _ _ p => Nat.le_trans (Nat.le_add_right _ _) (budget storage p)

theorem sharp :
    let s : Body := ((true,false,true,true,true),false)
    value table 5 s = 2 ∧ capacity s = 3 := by decide +kernel

theorem idle_load :
    let s : Body := ((true,false,false,false,false),true)
    pulse s = true ∧ cycle s = s ∧ drain s = s ∧ capacity s = 0 := by decide +kernel

theorem vacant (z : OperationalNetwork.Inquiry.CarrierLoop.Row) :
    let m := OperationalNetwork.Inquiry.CarrierLoop.mass z
    capacity (z,false) = if m = 5 then 0 else m-1 := by
  have all : ∀ a b c d e : Bool,
      let r := (a,b,c,d,e)
      let w := OperationalNetwork.Inquiry.CarrierLoop.mass r
      capacity (r,false) = if w = 5 then 0 else w-1 := by decide +kernel
  exact all z.1 z.2.1 z.2.2.1 z.2.2.2.1 z.2.2.2.2

end UHM.Work.Port
