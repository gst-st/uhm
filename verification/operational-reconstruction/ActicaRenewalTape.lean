import ActicaPairRenewal
import ActicaCorrelationAge
set_option autoImplicit false

/-! A finite ring with no reset. The working bit is a disagreement,
and each environmental pair meets it once per lap. Equal pairs are
active slots. Unequal pairs are retained as they are. -/
namespace UHM.RenewalTape
open PairRenewal OrientationBias CorrelationAge
abbrev Tape := Bool × List Pair

def tick : Tape → Tape
  | (x,[]) => (x,[])
  | (x,h::l) => ((gate (x,h)).1,l ++ [(gate (x,h)).2])

def turn (x : Tape) := (x.1,x.2.reverse)
def motion : Motion Tape where
  step := tick
  back := turn ∘ tick ∘ turn
  turn := turn
  invol := by intro x; simp [turn]
  flip := by intro x; simp [turn]
  undo := by
    rintro ⟨x,_|⟨h,l⟩⟩
    · rfl
    simp [turn,tick]
    exact ⟨congrArg Prod.fst (PairRenewal.undo (x,h)),congrArg Prod.snd (PairRenewal.undo (x,h))⟩

def pass : Bool → List Pair → Tape
  | x,[] => (x,[])
  | x,h::l =>
    let rest := pass (gate (x,h)).1 l
    (rest.1,(gate (x,h)).2 :: rest.2)

theorem sweep (x : Bool) (l tail : List Pair) :
    Nat.repeat tick l.length (x,l ++ tail) = ((pass x l).1,tail ++ (pass x l).2) := by
  induction l generalizing x tail with
  | nil => simp [pass,Nat.repeat]
  | cons h l ih =>
    rw [List.length_cons,Nat.add_comm,join]
    change Nat.repeat tick l.length ((gate (x,h)).1,(l ++ tail) ++ [(gate (x,h)).2]) = _
    rw [List.append_assoc,ih]
    simp [pass]

def lap (s : Tape) := pass s.1 s.2

theorem lap_eq (s : Tape) : Nat.repeat tick s.2.length s = lap s := by
  simpa [lap] using sweep s.1 s.2 []

def slots : List Pair → List Bool
  | [] => []
  | h::l => if h.1 = h.2 then h.1 :: slots l else slots l

def layout : List Pair → List Pair
  | [] => []
  | h::l => (if h.1 = h.2 then (false,false) else h) :: layout l

def code (s : Tape) := slots s.2 ++ [s.1]

theorem decode {l r : List Pair} (same : layout l = layout r) (eq : slots l = slots r) : l = r := by
  induction l generalizing r with
  | nil => cases r <;> simp [layout] at same ⊢
  | cons h l ih =>
    cases r with
    | nil => simp [layout] at same
    | cons k r =>
      rcases h with ⟨x,y⟩
      rcases k with ⟨z,u⟩
      cases x <;> cases y <;> cases z <;> cases u <;>
        simp [layout,slots] at same eq ⊢ <;> exact ih same eq

theorem rotation (x : Bool) (l : List Pair) :
    layout (pass x l).2 = layout l ∧ code (pass x l) = x :: slots l := by
  induction l generalizing x with
  | nil => exact ⟨rfl,rfl⟩
  | cons h l ih =>
    have t := ih (gate (x,h)).1
    unfold code at *
    rcases h with ⟨u,v⟩
    cases x <;> cases u <;> cases v <;>
      simp [pass,slots,layout,gate,FibreCost.exchange] at t ⊢ <;> exact t

def rotate : List Bool → List Bool
  | [] => []
  | h::l => l ++ [h]

theorem cycleWord (l tail : List Bool) :
    Nat.repeat rotate l.length (l ++ tail) = tail ++ l := by
  induction l generalizing tail with
  | nil => simp [Nat.repeat]
  | cons u l ih =>
    rw [List.length_cons,Nat.add_comm,join]
    change Nat.repeat rotate l.length ((l ++ tail) ++ [u]) = _
    rw [List.append_assoc,ih]
    simp

theorem laps (s : Tape) (n : Nat) :
    let z := Nat.repeat lap n s
    layout z.2 = layout s.2 ∧ Nat.repeat rotate n (code z) = code s := by
  induction n with
  | zero => exact ⟨rfl,rfl⟩
  | succ n ih =>
    let z := Nat.repeat lap n s
    have h := rotation z.1 z.2
    change layout (lap z).2 = _ ∧ Nat.repeat rotate (n+1) (code (lap z)) = _
    refine ⟨h.1.trans ih.1,?_⟩
    rw [Nat.add_comm,join,lap,h.2]
    exact ih.2

theorem exactReturn (s : Tape) : Nat.repeat lap (code s).length s = s := by
  let z := Nat.repeat lap (code s).length s
  obtain ⟨same,back⟩ := laps s (code s).length
  change Nat.repeat rotate (code s).length (code z) = code s at back
  have len (l : List Bool) (n : Nat) : (Nat.repeat rotate n l).length = l.length := by
    induction n with
    | zero => rfl
    | succ n ih =>
      change (rotate (Nat.repeat rotate n l)).length = _
      conv => rhs; rw [← ih]
      cases Nat.repeat rotate n l <;> simp [rotate]
  have h : (code s).length = (code z).length :=
    (congrArg List.length back).symm.trans (len _ _)
  rw [h] at back
  have loop : Nat.repeat rotate (code z).length (code z) = code z := by
    simpa using cycleWord (code z) []
  rw [loop] at back
  have t := congrArg List.reverse back
  simp [code] at t
  exact Prod.ext t.1 (decode same t.2)

def width (s : Tape) := s.2.length
theorem stable (s : Tape) : width (tick s) = width s := by
  rcases s with ⟨x,_|⟨h,l⟩⟩ <;> simp [width,tick]

theorem rounds (s : Tape) (n : Nat) : Nat.repeat tick (width s * n) s = Nat.repeat lap n s := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih =>
    have law (k : Nat) : width (Nat.repeat tick k s) = width s := by
      induction k with
      | zero => rfl
      | succ k h => exact (stable _).trans h
    rw [Nat.mul_succ,join]
    conv => lhs; arg 2; rw [← law (width s * n)]
    exact (lap_eq _).trans (congrArg lap (ih s))

open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema MathFoundations.Autogeny.AutReal2
open InquirySource SelfTrace IssuedContact
theorem issued (s : Tape) (r : Nat → Nat) (t : Nat)
    (time : paid r t = width s * (code s).length) :
    let R := Rooted.rooted tick s
    let A := Rooted.realization tick width
    let C := Rooted.certificate tick width stable
    SatAll13Act R ∧ SatA5_inj R ∧
    (∀ a, R.IsAnchor a ↔ a = Loom.loc s) ∧
    (Nat.repeat (update C) (paid r t) (⟨s,trivial⟩ : State A)).val = s ∧
    Nat.repeat (fun a => R.act a a) (paid r t) (Loom.loc s) = Loom.loc s := by
  have eq : IssuedContact.trace tick width s r t = s := by
    rw [count,time]
    exact (rounds s (code s).length).trans (exactReturn s)
  have h := bridge tick width s r stable t
  rw [eq] at h
  exact ⟨h.1,h.2.1,h.2.2.1,h.2.2.2.1,h.2.2.2.2.1⟩

end UHM.RenewalTape
