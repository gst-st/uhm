import ActicaIndividuationBus
import ActicaIndividuationLinear
import ActicaIndividuationRepair
set_option autoImplicit false

/-! Scaling the cyclic lengths also scales the calibrated gains. The
counts requested from each sender and the number of control cycles
stay unchanged. The image of this scaling is only one residue class
when the common factor is greater than one. -/
namespace UHM.IndividuationScale
open IndividuationBus IndividuationLinear

def cell (x : Nat) (a : Cell) : Cell := ⟨x*a.period,x*a.gain⟩
def pair (x : Nat) (p : Pair) : Pair := (cell x p.1,cell x p.2)
def phases (x : Nat) (z : Phases) : Phases := (x*z.1,x*z.2)

/-- Only readings in the scaled image constrain the new controller. -/
def Aligned (x : Nat) (f F : Nat → Nat) := ∀ a, F (x*a) = f a

variable (x : Nat)

theorem injective (px : 0 < x) : Function.Injective (phases x) := by
  intro a b e
  exact Prod.ext (Nat.mul_left_cancel px (congrArg Prod.fst e))
    (Nat.mul_left_cancel px (congrArg Prod.snd e))

theorem range (px : 0 < x) (a : Cell) (u : Nat) :
    x*u < (cell x a).period ↔ u < a.period :=
  ⟨fun h => Nat.lt_of_not_ge (fun le => Nat.not_le_of_gt h (Nat.mul_le_mul_left x le)),
    fun lt => Nat.mul_lt_mul_of_pos_left lt px⟩

/-- The two gains come from the same shared calibration signal. -/
theorem tuneScale (m n : Nat) : tune (x*m) (x*n) = pair x (tune m n) := by
  rw [residual,residual]
  rfl

theorem emission (p : Pair) (i j : Nat) :
    (pair x p).1.gain*i + (pair x p).2.gain*j = x*(p.1.gain*i + p.2.gain*j) := by
  change x*p.1.gain*i + x*p.2.gain*j = _
  rw [Nat.mul_assoc,Nat.mul_assoc,Nat.mul_add]

theorem hearScale (a : Cell) (u s : Nat) :
    hear (cell x a) (x*u) (x*s) = x * hear a u s := by
  change (x*u+x*s)%(x*a.period) = _
  rw [← Nat.mul_add,Nat.mul_mod_mul_left]
  rfl

theorem responseScale (a : Cell) (u i : Nat) :
    response (cell x a) (x*u) i = x * response a u i := by
  change hear (cell x a) (x*u) (x*a.gain*i) = _
  rw [Nat.mul_assoc,hearScale]
  rfl

theorem packetScale (p : Pair) (z : Phases) (i j : Nat) :
    packet (pair x p) (phases x z) i j = phases x (packet p z i j) := by
  unfold packet
  rw [emission]
  exact Prod.ext (hearScale x p.1 z.1 _) (hearScale x p.2 z.2 _)

variable {f g F H : Nat → Nat}

theorem cycleScale (p : Pair) (z : Phases) (l : Aligned x f F) (r : Aligned x g H) :
    cycle (pair x p) F H (phases x z) = phases x (cycle p f g z) := by
  change packet (pair x p) (phases x z) (F (x*z.1)) (H (x*z.2)) = _
  rw [l _,r _,packetScale]
  rfl

theorem iterateScale (p : Pair) (z : Phases) (l : Aligned x f F) (r : Aligned x g H) (k : Nat) :
    iterate (cycle (pair x p) F H) (phases x z) k = phases x (iterate (cycle p f g) z k) := by
  induction k with
  | zero => rfl
  | succ k ih => rw [iterate,ih,cycleScale x p _ l r,iterate]

theorem requestScale (px : 0 < x) (y : Nat) : Aligned x (request y) (request (x*y)) := by
  intro a
  unfold request
  simp only [Nat.mul_right_inj (Nat.ne_of_gt px)]

theorem runScale (px : 0 < x) (p : Pair) (start goal : Phases) (k : Nat) :
    iterate (cycle (pair x p) (request (x*goal.1)) (request (x*goal.2))) (phases x start) k =
      phases x (iterate (cycle p (request goal.1) (request goal.2)) start k) :=
  iterateScale x p start (requestScale x px _) (requestScale x px _) k

/-- Every expression of the linear operation respects a common
change of seed, including the two associations used for calibration. -/
theorem treeScale (d : Nat) (t : FreeLaw.Tree Unit) :
    IndividuationTree.val (act d) x t = x * IndividuationTree.val (act d) 1 t := by
  unfold IndividuationTree.val
  induction t with
  | var => exact (Nat.mul_one _).symm
  | app a b l r =>
    rw [FreeLaw.eval,FreeLaw.eval,l,r]
    unfold act
    rw [Nat.mul_add x,Nat.mul_left_comm d x]

theorem calibration (d x : Nat) :
    tune (older d x) (younger d x) = pair x (tune (older d 1) (younger d 1)) := by
  let t := FreeLaw.Tree.var ()
  have left : older d x = x * older d 1 := treeScale x d (.app (.app t t) t)
  have right : younger d x = x * younger d 1 := treeScale x d (.app t (.app t t))
  rw [left,right,tuneScale]

theorem linearRun (d x : Nat) (px : 0 < x) (start goal : Phases) (k : Nat) :
    iterate (cycle (tune (older d x) (younger d x))
      (request (x*goal.1)) (request (x*goal.2))) (phases x start) k =
    phases x (iterate (cycle (tune (older d 1) (younger d 1))
      (request goal.1) (request goal.2)) start k) := by
  rw [calibration,runScale x px]

/-- Reach the scaled target at exactly the same horizons, with
the comparison rule acting on the current local reading each time. -/
theorem targetIff (d x : Nat) (px : 0 < x) (start goal : Phases) (k : Nat) :
    iterate (cycle (tune (older d x) (younger d x))
      (request (x*goal.1)) (request (x*goal.2))) (phases x start) k = phases x goal ↔
    iterate (cycle (tune (older d 1) (younger d 1))
      (request goal.1) (request goal.2)) start k = goal := by
  rw [linearRun d x px]
  exact ⟨fun e => injective x px e,congrArg (phases x)⟩

/-- For an arbitrary initial point and arbitrary controls each
coordinate keeps its own residue modulo x. The starting point need
not be the image of any unscaled preparation. -/
theorem residues (p : Pair) (f g : Nat → Nat) (z : Phases) (k : Nat) :
    let w := iterate (cycle (pair x p) f g) z k
    w.1 % x = z.1 % x ∧ w.2 % x = z.2 % x := by
  have keep (a : Cell) (u s : Nat) : hear (cell x a) u (x*s) % x = u % x := by
    change (u+x*s)%(x*a.period)%x = _
    rw [Nat.mod_mod_of_dvd _ (Nat.dvd_mul_right _ _),Nat.add_mul_mod_self_left]
  induction k with
  | zero => exact ⟨rfl,rfl⟩
  | succ k ih =>
    simp only [iterate,cycle,packet,emission]
    exact ⟨(keep p.1 _ _).trans ih.1,(keep p.2 _ _).trans ih.2⟩

theorem unitShift (big : 1 < x) (p : Pair) (f g : Nat → Nat) (start goal : Phases) (k : Nat) :
    iterate (cycle (pair x p) f g) (x*start.1+1,x*start.2) k ≠ phases x goal := by
  intro h
  have e := (residues x p f g (x*start.1+1,x*start.2) k).1
  rw [h] at e
  change x*goal.1%x = (x*start.1+1)%x at e
  rw [Nat.mul_mod_right,Nat.mul_add_mod,Nat.mod_eq_of_lt big] at e
  exact Nat.zero_ne_one e

end UHM.IndividuationScale
