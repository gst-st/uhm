import RawDevices
set_option autoImplicit false

/-!
Test reversal on the raw pulse table. The signed drive is then skew
on pulses. A second pass at the emitting port reads the negative sum
of the squares of the first-pass outputs. Count each port only once.
-/
namespace OperationalNetwork.EchoSource
variable {A I : Type} [DecidableEq I]

def pulse (i j : I) : Int := if j = i then 1 else 0

def addresses : List I → List I
  | [] => []
  | i::is => if i ∈ is then addresses is else i :: addresses is

private def mask (ports : List I) (v : I → Int) (j : I) :=
  if j ∈ ports then v j else 0

private theorem expandPulse (f : (I → Int) → Int)
    (add : ∀ v w, f (fun j => v j + w j) = f v + f w) (v : I → Int) (ports : List I) :
    f (mask ports v) = ((addresses ports).map (fun i => v i * f (pulse i))).sum := by
  induction ports with
  | nil =>
    have e := add (fun _ => 0) (fun _ => 0)
    simp only [Int.add_zero] at e
    rw [show mask [] v = fun _ => 0 by funext i; simp [mask]]
    have z : f (fun _ => 0) = 0 := by omega
    exact z
  | cons i is ih =>
    by_cases old : i ∈ is
    · have drop : mask (i::is) v = mask is v := by
        funext j
        by_cases eq : j = i
        · subst j; simp [mask,old]
        simp [mask,eq]
      rw [drop,addresses,ite_eq_left old,ih]
    have split : mask (i::is) v = fun j => v i * pulse i j + mask is v j := by
      funext j
      by_cases eq : j = i
      · subst j; simp [mask,pulse,old]
      simp [mask,pulse,eq]
    rw [split,add,scaled f add,ih,addresses,ite_eq_right old,List.map_cons,List.sum_cons]

theorem linearTable (ports : List I) (full : ∀ j, j ∈ ports) (f : (I → Int) → Int)
    (add : ∀ v w, f (fun j => v j + w j) = f v + f w) (v : I → Int) :
    f v = ((addresses ports).map (fun i => v i * f (pulse i))).sum := by
  have e := expandPulse f add v ports
  rw [show mask ports v = v by funext i; rw [mask,ite_eq_left (full i)]] at e
  exact e

theorem pulseExt (ports : List I) (full : ∀ i, i ∈ ports)
    (f g : (I → Int) → Int) (p : ∀ v w, f (fun j => v j + w j) = f v + f w)
    (r : ∀ v w, g (fun j => v j + w j) = g v + g w)
    (e : ∀ j, f (pulse j) = g (pulse j)) (v : I → Int) : f v = g v := by
  have same : mask ports v = v := by funext i; rw [mask,ite_eq_left (full i)]
  have a := expandPulse f p v ports
  have b := expandPulse g r v ports
  rw [same] at a b
  simp only [e] at a
  exact a.trans b.symm

namespace Menu
variable (M : Menu A I)

theorem skewPulse (transpose : ∀ a i j, M.run (M.back a) (pulse i) j = M.run a (pulse j) i)
    (x : List A) (i j : I) : M.drive x (pulse i) j = -M.drive x (pulse j) i := by
  induction x with
  | nil => rfl
  | cons a x ih =>
    simp only [drive,transpose,ih]
    omega

theorem squareSum (ports : List I) (full : ∀ i, i ∈ ports)
    (transpose : ∀ a i j, M.run (M.back a) (pulse i) j = M.run a (pulse j) i)
    (x : List A) (o : I) :
    M.drive x (M.drive x (pulse o)) o =
      -((addresses ports).map (fun i => (M.drive x (pulse o) i)^2)).sum := by
  let v := M.drive x (pulse o)
  have eq := expandPulse (fun s => M.drive x s o) (fun a b => M.linear x a b o) v ports
  rw [show mask ports v = v by funext i; rw [mask,ite_eq_left (full i)]] at eq
  rw [show M.drive x (pulse o) = v from rfl,eq]
  generalize addresses ports = l
  induction l with
  | nil => rfl
  | cons i l ih =>
    have opp : M.drive x (pulse i) o = -v i := M.skewPulse transpose x i o
    rw [List.map_cons,List.map_cons,List.sum_cons,List.sum_cons,ih,opp,Int.mul_neg]
    simp only [Int.pow_succ,Int.pow_zero,Int.one_mul]
    omega

theorem passive (ports : List I) (full : ∀ i, i ∈ ports)
    (transpose : ∀ a i j, M.run (M.back a) (pulse i) j = M.run a (pulse j) i)
    (x : List A) (o : I) : M.drive x (M.drive x (pulse o)) o ≤ 0 := by
  rw [M.squareSum ports full transpose]
  generalize addresses ports = l
  induction l with
  | nil => exact Int.le_refl 0
  | cons i l ih =>
    rw [List.map_cons,List.sum_cons]
    have := Int.sq_nonneg (M.drive x (pulse o) i)
    omega

#print axioms skewPulse
#print axioms squareSum
#print axioms passive
end Menu
end OperationalNetwork.EchoSource
