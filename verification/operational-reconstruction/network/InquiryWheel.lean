import InquiryCarrierLoop
import InquiryBranching
set_option autoImplicit false

/-! A fixed contact law, including the two sites recording phase.
No clock, external reset, observation of a successful trial or branching
on a decoded input occurs in the step. -/
namespace OperationalNetwork.Inquiry.Wheel
open CarrierLoop

abbrev Body := Row × Bool × Bool
def load (z : Body) := mass z.1 + z.2.1.toNat + z.2.2.toNat

def first : Body → Body
  | ((a,b,c,d,e),f,g) =>
    let (i,j,k,l) := Product.step (a,c,d,e)
    ((i,b,j,k,l),f,g)
def second : Body → Body
  | ((a,b,c,d,e),f,g) =>
    let (i,j,k,l) := Product.step (b,d,f,g)
    ((a,i,c,j,e),k,l)
def third : Body → Body
  | ((a,b,c,d,e),f,g) =>
    let (i,j,k,l) := Product.step (a,c,d,f)
    ((i,b,j,k,e),l,g)
def fourth : Body → Body
  | ((a,b,c,d,e),f,g) =>
    let (i,j,k,l) := Product.step (b,e,f,g)
    ((a,i,c,d,j),k,l)
def route : Body → Body
  | ((a,b,c,d,e),f,g) => ((c,e,b,d,a),f,g)
def unroute : Body → Body
  | ((a,b,c,d,e),f,g) => ((e,c,a,d,b),f,g)

def tick (z : Body) := route (fourth (third (second (first z))))
def back (z : Body) := first (second (third (fourth (unroute z))))

theorem inverse (z : Body) : back (tick z) = z ∧ tick (back z) = z := by
  have p (w : Body) : first (first w) = w := by
    rcases w with ⟨⟨a,b,c,d,e⟩,f,g⟩
    exact congrArg (fun u : Product.Four => ((u.1,b,u.2.1,u.2.2.1,u.2.2.2),f,g))
      (Product.involutive (a,c,d,e))
  have q (w : Body) : second (second w) = w := by
    rcases w with ⟨⟨a,b,c,d,e⟩,f,g⟩
    exact congrArg (fun u : Product.Four => ((a,u.1,c,u.2.1,e),u.2.2.1,u.2.2.2))
      (Product.involutive (b,d,f,g))
  have s (w : Body) : third (third w) = w := by
    rcases w with ⟨⟨a,b,c,d,e⟩,f,g⟩
    exact congrArg (fun u : Product.Four => ((u.1,b,u.2.1,u.2.2.1,e),u.2.2.2,g))
      (Product.involutive (a,c,d,f))
  have t (w : Body) : fourth (fourth w) = w := by
    rcases w with ⟨⟨a,b,c,d,e⟩,f,g⟩
    exact congrArg (fun u : Product.Four => ((a,u.1,c,d,u.2.1),u.2.2.1,u.2.2.2))
      (Product.involutive (b,e,f,g))
  have uv (w : Body) : route (unroute w) = w := rfl
  have vu (w : Body) : unroute (route w) = w := rfl
  simp only [back,tick,vu,uv,t,s,q,p,and_self]

theorem conserve (z : Body) : load (tick z) = load z := by
  have p (w : Body) : load (first w) = load w := by
    rcases w with ⟨⟨a,b,c,d,e⟩,f,g⟩
    have h := Product.preserves (a,c,d,e)
    simp only [load,first,mass,split,Product.weight] at *
    generalize Product.step (a,c,d,e) = m at *
    rcases m with ⟨i,j,k,l⟩
    dsimp only at h ⊢
    omega
  have q (w : Body) : load (second w) = load w := by
    rcases w with ⟨⟨a,b,c,d,e⟩,f,g⟩
    have h := Product.preserves (b,d,f,g)
    simp only [load,second,mass,split,Product.weight] at *
    generalize Product.step (b,d,f,g) = m at *
    rcases m with ⟨i,j,k,l⟩
    dsimp only at h ⊢
    omega
  have s (w : Body) : load (third w) = load w := by
    rcases w with ⟨⟨a,b,c,d,e⟩,f,g⟩
    have h := Product.preserves (a,c,d,f)
    simp only [load,third,mass,split,Product.weight] at *
    generalize Product.step (a,c,d,f) = m at *
    rcases m with ⟨i,j,k,l⟩
    dsimp only at h ⊢
    omega
  have t (w : Body) : load (fourth w) = load w := by
    rcases w with ⟨⟨a,b,c,d,e⟩,f,g⟩
    have h := Product.preserves (b,e,f,g)
    simp only [load,fourth,mass,split,Product.weight] at *
    generalize Product.step (b,e,f,g) = m at *
    rcases m with ⟨i,j,k,l⟩
    dsimp only at h ⊢
    omega
  have v (w : Body) : load (route w) = load w := by
    rcases w with ⟨⟨a,b,c,d,e⟩,f,g⟩
    simp only [load,route,mass,split,Product.weight]
    omega
  rw [tick,v,t,s,q,p]

def dock (r x y : Bool) : Body := (encode r x y,r,!r)
def entry (r : Bool) := dock r true false

theorem transfer (r x y : Bool) :
    tick (dock r x y) = (encode r (x ^^ y) x,!r,r) := by
  cases r <;> cases x <;> cases y <;> rfl

theorem episode (r : Bool) :
    tick (entry r) = (twin r,!r,r) ∧
    tick (twin r,!r,r) = (emptyLeft r,r,!r) ∧
    tick (emptyLeft r,r,!r) = (emptyRight r,!r,r) := by
  cases r <;> exact ⟨rfl,rfl,rfl⟩

def run := Nat.repeat tick

def tour (r : Bool) := (List.range 35).map (fun n => run n (entry r))

def bodies := rows.flatMap fun z => [(z,false,false),(z,false,true),(z,true,false),(z,true,true)]

def sector (r : Bool) := 3 + r.toNat

set_option maxRecDepth 8000 in
theorem loop (r : Bool) : run 35 (entry r) = entry r := by
  cases r <;> decide +kernel

set_option maxRecDepth 8000 in
theorem census (r : Bool) :
    (bodies.filter fun z => load z == sector r).all (fun z => (tour r).contains z) = true ∧
    (List.range 34).all (fun i => run (i+1) (entry r) != entry r) = true := by
  cases r <;> decide +kernel

theorem add (a b : Nat) (z : Body) : run (a+b) z = run b (run a z) := by
  induction b with
  | zero => rfl
  | succ b h => exact congrArg tick h

theorem balance (n : Nat) (z : Body) : load (run n z) = load z := by
  induction n with
  | zero => rfl
  | succ n h => exact (conserve (run n z)).trans h

theorem calibrated (r : Bool) : load (entry r) = sector r := by cases r <;> rfl

theorem cover (z : Body) : z ∈ bodies := by
  rcases z with ⟨w,f,g⟩
  apply List.mem_flatMap.mpr
  refine ⟨w,covers w,?_⟩
  cases f <;> cases g <;> simp

theorem orbit (r : Bool) (z : Body) :
    load z = sector r ↔ ∃ i, i < 35 ∧ run i (entry r) = z := by
  constructor
  · intro h
    have hz := List.all_eq_true.mp (census r).1 z
      (List.mem_filter.mpr ⟨cover z,beq_iff_eq.mpr h⟩)
    have mem : z ∈ tour r := by simpa using hz
    simpa [tour] using mem
  · rintro ⟨i,_,rfl⟩
    exact (balance i _).trans (calibrated r)

theorem returns (r : Bool) (n : Nat) :
    run n (entry r) = entry r ↔ n % 35 = 0 := by
  have cycles (m : Nat) : run (35*m) (entry r) = entry r := by
    induction m with
    | zero => rfl
    | succ m h => rw [Nat.mul_succ,add,h,loop]
  have hh := add (35*(n/35)) (n%35) (entry r)
  rw [Nat.div_add_mod,cycles] at hh
  rw [hh]
  constructor
  · intro eq
    by_cases h : n%35 = 0
    · exact h
    have hn := List.all_eq_true.mp (census r).2 (n%35-1) (List.mem_range.mpr (by omega))
    rw [show n%35-1+1 = n%35 by omega,eq] at hn
    simp at hn
  · intro h
    rw [h]
    rfl

theorem start (r : Bool) (z : Body) :
    load z = sector r ↔ ∃ i, i < 35 ∧ ∀ k, run (i+35*k) z = entry r := by
  constructor
  · intro h
    obtain ⟨j,hj,rfl⟩ := (orbit r z).mp h
    refine ⟨(35-j)%35,by omega,fun k => ?_⟩
    rw [← add,returns]
    omega
  · rintro ⟨i,_,hits⟩
    exact (balance _ z).symm.trans ((congrArg load (hits 0)).trans (calibrated r))

theorem latest (r : Bool) (n : Nat) (le : n < 35) :
    run n (tick (entry r)) = entry r ↔ n = 34 := by
  change run n (run 1 (entry r)) = _ ↔ _
  rw [← add,returns]
  by_cases e : n = 34
  · subst n
    decide
  rw [Nat.mod_eq_of_lt (show 1+n < 35 by omega)]
  exact iff_of_false (by omega) e

theorem long (r : Bool) (z : Body) (h : load z = sector r) : tick (tick z) ≠ z := by
  obtain ⟨j,_,rfl⟩ := (orbit r z).mp h
  intro bad
  obtain ⟨i,_,hit⟩ := (start r _).mp ((balance j _).trans (calibrated r))
  have eq := congrArg (run (i+35*0)) bad
  change run _ (run 2 (run j (entry r))) = _ at eq
  rw [← add,Nat.add_comm 2,add,hit,returns] at eq
  contradiction

end OperationalNetwork.Inquiry.Wheel
