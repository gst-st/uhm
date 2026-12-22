import OrderDynamics
set_option autoImplicit false

/-! Two implementations of every injective visible law. In the first,
the branches are injective, but their endogenous selection forgets a
coordinate. The second has an erasing command and needs no sensing. -/
namespace UHM.OrderLab
open OperationalNetwork.Bell OrderFeedback OrderDynamics
variable {Y : Type} (T : Y → Y)

def a (i : Fin 3) : Fin 3 := if i = 0 then 1 else if i = 1 then 0 else 2
def b (i : Fin 3) : Fin 3 := if a i = 0 then 0 else if a i = 1 then 2 else 1
def bit (i : Fin 3) := decide (i = 2)
def hidden := loop (order a b) bit id

theorem table : (∀ i, hidden (hidden i) = 0) ∧
    (∀ r i, order a b r (order a b r i) = i) ∧
    (∀ i, a (a i) = i ∧ b (b (b i)) = i) := by decide

def command (r : Bool) (x : Y × Fin 3) : Y × Fin 3 :=
  if r then (x.1,b x.2) else (T x.1,a x.2)

def act := order (command T false) (command T true)
def sense (x : Y × Fin 3) := bit x.2
def visible (r : Bool) : Y → Y := if r then id else T

theorem comm (u v : Bool) (y : Y) : visible T u (visible T v y) = visible T v (visible T u y) := by
  cases u <;> cases v <;> rfl

theorem branch (r : Bool) (x : Y × Fin 3) : act T r x = (T x.1,order a b r x.2) := by
  cases r <;> rfl

variable (inj : Function.Injective T)
include inj

theorem square : Projects (act T) Prod.fst T :=
  ⟨fun r x => congrArg Prod.fst (branch T r x),inj⟩

theorem faithful (r : Bool) : Function.Injective (act T r) := by
  intro x y e
  rw [branch,branch] at e
  obtain ⟨p,h⟩ := Prod.mk.inj e
  exact Prod.ext (inj p) (by rw [← table.2.1 r x.2,h,table.2.1])

theorem twoRounds : Exact (loop (act T) sense id) Prod.fst 2 := by
  have e (x : Y × Fin 3) : orbit (loop (act T) sense id) 2 x = (T (T x.1),0) := by
    change act T (id (sense (act T (id (sense x)) x))) (act T (id (sense x)) x) = _
    rw [branch,branch]
    exact Prod.ext rfl (table.1 x.2)
  intro x y
  rw [e,e,Prod.mk.injEq]
  exact ⟨fun h => inj (inj h.1),fun h => ⟨congrArg T (congrArg T h),rfl⟩⟩

theorem identified (x y : Y × Fin 3) :
    law (command T) x = law (command T) y ↔ x.1 = y.1 := by
  refine recognize (command T) (visible T) Prod.fst ?_ (comm T) inj sense id
    (twoRounds T inj) x y
  intro r _
  cases r <;> rfl

theorem coarseFails {O : Type} (y : Y) (read : Y × Fin 3 → O)
    (coarse : ∀ x z, x.1 = z.1 → read x = read z) (choose : O → Bool) (n : Nat) :
    ¬ Exact (loop (act T) read choose) Prod.fst n := by
  intro e
  have h := blind (square T inj) (faithful T inj) read coarse choose e
  exact (by decide : (0 : Fin 3) ≠ 1) (congrArg Prod.snd (h (a₁ := (y,0)) (a₂ := (y,1)) rfl))

omit inj in
theorem oneFails {O : Type} (y : Y) (read : Y × Fin 3 → O) (choose : O → Bool) :
    ¬ Exact (loop (act T) read choose) Prod.fst 1 := by
  intro e
  have h (i : Fin 3) : order a b (choose (read (y,0))) 0 = order a b (choose (read (y,i))) i := by
    have eq : act T (choose (read (y,0))) (y,0) = act T (choose (read (y,i))) (y,i) :=
      (e (y,0) (y,i)).mpr rfl
    rw [branch,branch] at eq
    exact congrArg Prod.snd eq
  have bad : ∀ u v w, order a b u 0 = order a b v 1 → order a b u 0 ≠ order a b w 2 := by decide
  exact bad _ _ _ (h 1) (h 2)

def reset (r : Bool) (x : Y × Fin 3) : Y × Fin 3 := (visible T r x.1,0)

theorem sameLaw (x y : Y × Fin 3) :
    law (reset T) x = law (reset T) y ↔ law (command T) x = law (command T) y := by
  rw [identified T inj]
  refine recognize (reset T) (visible T) Prod.fst (fun _ _ => rfl) (comm T) inj
    (fun _ => ()) (fun _ => false) (n := 1) ?_ x y
  intro u v
  change (T u.1,(0 : Fin 3)) = (T v.1,0) ↔ _
  rw [Prod.mk.injEq]
  exact ⟨fun e => inj e.1,fun e => ⟨congrArg T e,rfl⟩⟩

end UHM.OrderLab
