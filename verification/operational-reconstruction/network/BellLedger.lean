import BellPorts
set_option autoImplicit false

/-! Three additive registers. A cost can exhaust the two stocks of
ordered pairs. Uncovered cost is never a negative ticket. The sensor
sees only the registers. There is no access to the settings. -/
namespace OperationalNetwork.Bell.Ledger
open WordResponse

abbrev State := Int × Int × Int
def move (x y : State) : State := (x.1+y.1,x.2.1+y.2.1,x.2.2+y.2.2)
def travel : List State → State
  | [] => (0,0,0)
  | x :: xs => move x (travel xs)
def stock (v : State) := v.1*v.1 + v.2.1*v.2.1 - v.2.2*v.2.2
def read (w : List State) := max 0 (stock (travel w))
def inverse (v : State) : State := (-v.1,-v.2.1,-v.2.2)

theorem sum (w z : List State) : travel (w ++ z) = move (travel w) (travel z) := by
  induction w with
  | nil => simp [travel,move]
  | cons a w ih => simp only [List.cons_append,travel,ih,move,Int.add_assoc]

theorem undo (w : List State) : Undo read w [inverse (travel w)] := by
  intro l r
  simp only [read,sum,travel,move,inverse,Int.add_zero,Int.add_right_neg]

theorem inventory : Inventory read := ⟨rfl,fun _ => by unfold read; omega⟩

theorem diagonal (w : List State) : sq read w = 2*read w := by
  have twice (v : State) : stock (move v v) = 4*stock v := by
    simp only [stock,move,Int.add_mul,Int.mul_add,Int.mul_sub]
    omega
  simp only [sq,effect,read,sum,twice]
  omega

def pin (v : State) : Port read := ⟨[v],[inverse (travel [v])],undo [v]⟩
def a (i : Bool) := pin (if i then (0,1,0) else (1,0,0))
def b (j : Bool) := pin (1,if j then -1 else 1,1)
def record : Box := fun i j => Port.events inventory (a i) (b j)
def row := Port.row a b

theorem identical : record = Counter.pr := by
  funext i j
  cases i <;> cases j <;> rfl

def tally : List Bool → Plane.V
  | [] => (0,0)
  | false :: w => ((tally w).1 + 1,(tally w).2)
  | true :: w => ((tally w).1,(tally w).2 + 1)

private theorem pair (i j : Bool) (w : List Bool) :
    let m := (tally w).1
    let n := (tally w).2
    travel (w.flatMap ((row i).menu j)) =
      (2*((if i then 0 else m)+n),2*((if i then m else 0)+(if j then -n else n)),2*n) ∧
    Plane.position (w.flatMap ((Counter.station i).menu j)) =
      (m+(if i && j then -n else n),0) := by
  induction w with
  | nil => cases i <;> cases j <;> exact ⟨rfl,rfl⟩
  | cons x w ih =>
    simp only [List.flatMap_cons,sum,Plane.sum,ih.1,ih.2]
    cases i <;> cases j <;> cases x <;>
      simp [row,Port.row,Row.menu,Port.contrast,Counter.station,Plane.probe,Counter.plus,
        Counter.other,Plane.position,Plane.add,pin,a,b,travel,move,tally] <;>
      repeat' first | constructor | omega

theorem trace (i j : Bool) (w : List Bool) :
    read (w.flatMap ((row i).menu j)) =
      Plane.reading (w.flatMap ((Counter.station i).menu j)) := by
  obtain ⟨p,t⟩ := pair i j w
  have h := Plane.positive (Plane.position (w.flatMap ((Counter.station i).menu j)))
  rw [t] at h
  rw [read,Plane.reading,p,t]
  have same : stock (2*((if i then 0 else (tally w).1)+(tally w).2),
      2*((if i then (tally w).1 else 0)+(if j then -(tally w).2 else (tally w).2)),
      2*(tally w).2) =
      Plane.cost ((tally w).1+(if i && j then -(tally w).2 else (tally w).2),0) := by
    cases i <;> cases j <;>
      simp [stock,Plane.cost,Plane.energy,Int.mul_add,Int.mul_neg,
        Int.mul_left_comm,Int.mul_comm] <;>
      simp only [← Int.mul_assoc,show (2:Int)*2 = 4 from rfl] <;> omega
  rw [same,Plane.cost,Int.max_eq_right (Int.mul_nonneg (by decide : (0:Int) ≤ 4) h)]

theorem replay {B : Type} (s : Cell B) (i : Bool) : Replay s (row i) (record i) := by
  rw [identical]
  have ok := (readback (r := Counter.station i) (C := Counter.pr i) s Plane.experiment).mpr
    (Plane.fit Counter.plus (Counter.other i) (by revert i; decide))
  intro j w
  have t := trace i j (w ++ w)
  rw [List.flatMap_append,List.flatMap_append] at t
  rw [← ok j w]
  change sq read _ * s.gain = sq Plane.reading _ * s.gain
  rw [sq,sq,effect,effect,t,trace]

def prep := (b false).up ++ (b true).up

theorem fails : ¬ Routing read := by
  intro h
  have k := h.twiceAt (prep ++ (a false).down) (a false).up []
  revert k
  decide

theorem control {B : Type} (s : Cell B) :
    (∀ w, 0 ≤ sq read w) ∧ (∀ w, ∃ u, Undo read w u) ∧
    Fair record 8 ∧ NoSignal record ∧ score record = 4*8 ∧
    (∀ i, Replay s (row i) (record i)) ∧ (row false).overlap = (row true).overlap ∧
    ¬ Routing read := by
  refine ⟨fun w => ?_,fun w => ⟨_,undo w⟩,by unfold Fair; decide,by unfold NoSignal; decide,
    by decide,replay s,rfl,fails⟩
  rw [diagonal]
  exact Int.mul_nonneg (by decide) (inventory.count w)

#print axioms inventory
#print axioms diagonal
#print axioms pair
#print axioms trace
#print axioms replay
#print axioms control
end OperationalNetwork.Bell.Ledger
