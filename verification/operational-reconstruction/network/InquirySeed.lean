import InquiryCircuit
import InquiryRack
import InquiryNucleation
set_option autoImplicit false

/-! No initial live controls. All four wires of each contact, including
the two residual supply wires, enter the first physical scan. -/
namespace OperationalNetwork.Inquiry.Seed
open Circuit Product

def cold (u v : Bool) : Four := (false,false,u,v)

theorem discharge (u v : Bool) :
    step (cold u v) = (u && v,u && v,u && !v,v && !u) := by
  cases u <;> cases v <;> rfl

theorem entry (u v : Bool) :
    ¬ Nucleation.Works false (cold u v) ∧
      (Nucleation.Works false (step (cold u v)) ↔ u = true ∧ v = true) := by
  rw [Nucleation.test,Nucleation.test,discharge]
  simp [cold]

/-- Deterministic zeros are allowed in this experiment. No use of
the full-support independence criterion. -/
def law (a b : Bias) := tensor (fun x => if x then 0 else 1)
  (fun y => if y then 0 else 1) a.value b.value
def live (a b : Bias) := a.mark * b.mark
def dead (a b : Bias) :=
  a.blank * b.blank + a.mark * b.blank + a.blank * b.mark

theorem table (a b : Bias) :
    Nucleation.both (law a b) = 0 ∧ Nucleation.cov (law a b) = 0 ∧
    total (law a b) = dead a b + live a b ∧
    let w := Nucleation.move (law a b)
    Nucleation.left w = live a b ∧ Nucleation.right w = live a b ∧
    Nucleation.both w = live a b := by
  let w := Nucleation.move (law a b)
  have active : ∀ u v, law a b (false,false,u,v) = a.value u * b.value v := by
    intro u v
    simp [law,tensor]
  have totalEq : total (law a b) = dead a b + live a b := by
    let row (u v : Bool) := law a b (false,false,u,v) + law a b (true,false,u,v) +
      (law a b (false,true,u,v) + law a b (true,true,u,v))
    change row false false + row true false + (row false true + row true true) = _
    simp [row,law,tensor,Bias.value,dead,live,Nat.add_assoc]
  have l : Nucleation.left w = live a b := by
    let row (u v : Bool) := w (true,false,u,v) + w (true,true,u,v)
    change ((row false false + row true false + (row false true + row true true) : Nat) : Int) = _
    simp [row,w,Nucleation.move,step,weight,Product.flip,law,tensor,Bias.value,live]
  have r : Nucleation.right w = live a b := by
    let row (u v : Bool) := w (false,true,u,v) + w (true,true,u,v)
    change ((row false false + row true false + (row false true + row true true) : Nat) : Int) = _
    simp [row,w,Nucleation.move,step,weight,Product.flip,law,tensor,Bias.value,live]
  have start : Nucleation.both (law a b) = 0 := by
    change ((0 * a.blank * b.blank + 0 * a.mark * b.blank +
      (0 * a.blank * b.mark + 0 * a.mark * b.mark) : Nat) : Int) = 0
    simp
  refine ⟨start,?_,totalEq,l,r,?_⟩
  · have f : Nucleation.left (law a b) = 0 := by
      let row (u v : Bool) := law a b (true,false,u,v) + law a b (true,true,u,v)
      change ((row false false + row true false + (row false true + row true true) : Nat) : Int) = _
      simp [row,law,tensor]
    simp [Nucleation.cov,start,f]
  rw [Nucleation.balance,start,Nucleation.flux,Nucleation.incoming,active]
  simp [Nucleation.outgoing,law,tensor,Bias.value,live]

theorem first_correlation (a b : Bias) :
    let w := Nucleation.move (law a b)
    Nucleation.cov w = (live a b : Int) * dead a b ∧ 0 < Nucleation.cov w := by
  intro w
  obtain ⟨_,_,mass,l,r,j⟩ := table a b
  have h : Nucleation.cov w = (live a b : Int) * dead a b := by
    unfold Nucleation.cov w
    rw [j,l,r,show total (Nucleation.move (law a b)) = _ from total_step (law a b),
      mass,Int.natCast_add,Int.mul_add,Int.add_sub_cancel]
  rw [h]
  exact ⟨rfl,Int.mul_pos (Int.natCast_pos.mpr (Nat.mul_pos a.mark_pos b.mark_pos))
    (Int.natCast_pos.mpr (Nat.add_pos_left (Nat.add_pos_left
      (Nat.mul_pos a.blank_pos b.blank_pos) _) _))⟩

variable {n m : Nat}

def meet (u v : Matrix n m) : Matrix n m := fun i j => u i j && v i j

/-- A single raw contact at each possible edge. Its two supply wires
are retained even if the would-be controls are both off. -/
def contacts (u v : Matrix n m) : Rack.Rails (Address n m) := fun a =>
  let q := step (cold (u a.1 a.2.1) (v a.1 a.2.1))
  if a.2.2 then (q.2.1,q.2.2.2) else (q.1,q.2.2.1)

theorem control (u v : Matrix n m) (a : Address n m) :
    (contacts u v a).1 = install (meet u v) a := by
  rcases a with ⟨i,j,b⟩
  cases b <;> simp [contacts,discharge,install,meet]

def placed (u v : Matrix n m) : Rack.Plant (Address n m) :=
  ⟨contacts u v,Rack.coded false Descent.blank,(false,false,false),
    Conveyor.blank,Conveyor.blank⟩

theorem start (u v : Matrix n m) :
    Rack.advance (layout n m) false (placed u v) (addresses n m) =
      Rack.ready false (install (meet u v)) Descent.blank := by
  let rear := fun a => (contacts u v a).2
  have h := Rack.raw_serial (layout n m) false rear (install (meet u v))
    Descent.blank (addresses n m) ⟨addresses_nodup _ _,addresses_full⟩
  have eq : Rack.loaded false rear (install (meet u v)) Descent.blank = placed u v := by
    unfold Rack.loaded placed
    congr 1
    funext a
    simp [rear,← control]
  rw [eq] at h
  have stable : Descent.build (layout n m) false (install (meet u v)) Descent.blank =
      install (meet u v) := reproduced (meet u v) false 1
  rw [stable] at h
  rw [Rack.advance,h]
  rfl

theorem detached (u v : Matrix n m) (k : Nat) :
    Rack.line (layout n m) false (addresses n m) (k+1) (placed u v) =
      Rack.ready false (install (meet u v)) Descent.blank := by
  induction k with
  | zero => exact start u v
  | succ k ih =>
    rw [Rack.line,ih,Rack.advance,Rack.serial _ _ _ _ _ ⟨addresses_nodup _ _,addresses_full⟩,
      show Descent.build (layout n m) false (install (meet u v)) Descent.blank =
        install (meet u v) from reproduced (meet u v) false 1]
    rfl

theorem message (u v : Matrix n m) (k : Nat) (channel : Bool) (x : Fin n → Bool) :
    let q := Rack.line (layout n m) false (addresses n m) (k+1) (placed u v)
    output false (fun a => (q.source a).1) channel x = action (meet u v) x := by
  dsimp only
  rw [detached]
  have h : (fun a => ((Rack.ready false (install (meet u v)) Descent.blank).source a).1) =
      install (meet u v) := by
    funext a
    simp [Rack.ready,Rack.loaded]
  rw [h]
  exact inherited_action (meet u v) false 0 channel x

#print axioms first_correlation
#print axioms start
#print axioms detached
#print axioms message
end OperationalNetwork.Inquiry.Seed
