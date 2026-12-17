import ActicaGovern
set_option autoImplicit false

/-! Two actuators pass exactly the same tests on all reference
histories at every width. A single changed counterfactual transition
makes one impossible for every finite sensor window. -/
namespace OperationalNetwork.Actica.Policy.Misfire
open Autonomy Recall

def device (escape : Bool) : Plant (Fin 3) Bool Bool where
  states := List.finRange 3
  full := by intro i; exact List.mem_finRange i
  T i := i + 1
  f i := decide (i = 2)
  menu := [false,true]
  act a i :=
    if i = 0 then (if a then (if escape then 2 else 0) else 1)
    else if i = 1 then (if a then 2 else 0)
    else 0

def rule (w : List Bool) := decide (w = [false,false])

theorem sameTests (x : Fin 3) (a : Bool) :
    Fits (device true) x a ↔ Fits (device false) x a := by
  unfold Fits
  revert x a
  decide

theorem reference (b : Bool) : Agrees (device b) 1 rule := by
  unfold Agrees Fits
  cases b <;> decide

theorem needsMemory (b : Bool) : ¬ Common (device b) 0 := by
  intro h
  obtain ⟨a,_,works⟩ := h 0
  have x := works 0 rfl
  have y := works 1 rfl
  have sep : ∀ d c, Fits (device d) 0 c → Fits (device d) 1 c → False := by
    unfold Fits
    decide
  exact sep b a x y

theorem succeeds : Valid (device true) 1 rule := by
  refine ⟨fun _ _ => ?_,reference _,(acceptsIff _ _ _).mp ?_⟩
  · generalize rule _ = b
    cases b <;> first | exact List.mem_cons_self | exact List.mem_cons_of_mem _ List.mem_cons_self
  · decide

def dark (n : Nat) (i : Fin 3) : Frame (device false) n :=
  (i,⟨List.replicate n false,by
    apply (allowed _ _ _).mpr
    refine ⟨List.length_replicate,?_⟩
    intro b h
    rw [(List.mem_replicate.mp h).2]
    exact symbol (device false) 0⟩)

theorem darkKey (n : Nat) (i : Fin 3) (h : i ≠ 2) :
    key (dark n i) = List.replicate (n+1) false := by
  change List.replicate n false ++ [decide (i = 2)] = _
  rw [decide_eq_false h]
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg (List.cons false) ih

theorem locked (n : Nat) (p : List Bool → Bool) :
    ¬ Settles (device false) n p := by
  have turn (i : Fin 3) (h : i ≠ 2) :
      control p (dark n i) =
        dark n ((device false).act (p (List.replicate (n+1) false)) i) := by
    apply Prod.ext
    · change (device false).act (p (key (dark n i))) i = _
      rw [darkKey _ _ h]
      rfl
    apply Subtype.ext
    change (key (dark n i)).tail = List.replicate n false
    rw [darkKey _ _ h,List.replicate_succ]
    rfl
  have u := turn 0 (by decide)
  have v := turn 1 (by decide)
  have period : run (control p) 2 (dark n 0) = dark n 0 := by
    rw [run,u]
    cases a : p (List.replicate (n+1) false)
    · rw [a] at v
      exact v
    · rw [a] at u
      exact u
  intro good
  obtain ⟨t,h⟩ := good (dark n 0)
  have repeatAt (m : Nat) : run (control p) (2*m) (dark n 0) = dark n 0 := by
    induction m with
    | zero => rfl
    | succ m ih => rw [Nat.mul_succ,append,ih,period]
  have z := h (2*t) (by omega)
  have w := h (2*t+1) (by omega)
  dsimp only at z w
  rw [append,repeatAt,run,u] at w
  rw [repeatAt,darkKey _ _ (by decide)] at z
  cases a : p (List.replicate (n+1) false) with
  | true =>
    rw [a] at z
    exact (by decide : (0 : Fin 3) ≠ 1) z
  | false =>
    rw [a] at w
    change Fits _ 1 (p (key (dark n 1))) at w
    rw [darkKey _ _ (by decide),a] at w
    exact (by decide : (0 : Fin 3) ≠ 2) w

#print axioms device
#print axioms sameTests
#print axioms succeeds
#print axioms locked
end OperationalNetwork.Actica.Policy.Misfire
