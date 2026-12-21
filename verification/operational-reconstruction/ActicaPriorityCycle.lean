import ActicaPriorityChoice
set_option autoImplicit false

namespace UHM.Priority
open LearningLoop Recontact
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema
open SelfTrace InquirySource

structure Frame where
  level : Nat
  x : Nat
  y : Nat
  deriving DecidableEq

def choice (z : Frame) := pick z.x z.y

/-- A tie moves both traces but releases neither action. The other branch
summarizes productive writing up to refusal and then balancing the pair. -/
def turn (g : Nat → Nat) (w : Bool → Bool) (z : Frame) : Frame :=
  let t := probe z.x z.y
  match choice z with
  | none => ⟨z.level,t.1,t.2⟩
  | some i =>
    let a := outcome g z.level i
    let u := settle w a.main a.peer t.1 t.2
    ⟨max a.main a.peer,u.1,u.2⟩

def prepared (z : Frame) (i : Bool) :=
  choice z = some i ∧ z.x ≤ z.level+1 ∧ z.y ≤ z.level+1

theorem balanced (g : Nat → Nat) (w : Bool → Bool) (m x n : Nat) :
    Nat.repeat (turn g w) n ⟨m,x,x⟩ = ⟨m,x+n,x+n⟩ := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change turn _ _ (Nat.repeat _ n _) = _
    rw [ih]
    simp only [turn,choice,(tied _).1,(tied _).2]
    rfl

theorem bounded {m x y : Nat} {i : Bool}
    (h : prepared ⟨m,x,y⟩ i) : (probe x y).1 ≤ m+1 ∧ (probe x y).2 ≤ m+1 := by
  rcases h with ⟨h,l,r⟩
  change pick x y = some i at h
  change x ≤ m+1 at l
  change y ≤ m+1 at r
  have ne : x ≠ y := by
    rintro rfl
    rw [(tied _).1] at h
    contradiction
  change hit y x ≤ m+1 ∧ hit x y ≤ m+1
  unfold hit
  constructor <;> split <;> omega

variable {g : Nat → Nat} {z : Frame} {i : Bool}

theorem update_peak (low : g z.level ≤ z.level) (w : Bool → Bool) (h : prepared z i) :
    let u := turn g w z
    u.level = z.level+1 ∧ peak (levels u.x u.y) (w i) (z.level+2) := by
  obtain ⟨l,r⟩ := bounded h
  obtain ⟨top,height⟩ := conflict low i
  simp only [turn,h.1]
  exact ⟨height,routed w l r top⟩

theorem renewal (low : g z.level ≤ z.level) (w : Bool → Bool) (h : prepared z i) :
    (turn g w z).level = z.level+1 ∧ prepared (turn g w z) (w i) := by
  obtain ⟨eq,top⟩ := update_peak low w h
  have bound (k : Bool) : levels (turn g w z).x (turn g w z).y k ≤ (turn g w z).level+1 := by
    rw [eq]
    by_cases e : k = w i
    · exact Nat.le_of_eq (e.symm ▸ top.1)
    exact Nat.le_of_lt (top.2 k e)
  exact ⟨eq,(elected _ _ _).mpr (peak_first top),bound true,bound false⟩

theorem trajectory (low : ∀ m, g m ≤ m) (w : Bool → Bool) (h : prepared z i) (n : Nat) :
    let u := Nat.repeat (turn g w) n z
    u.level = z.level+n ∧ prepared u (Nat.repeat w n i) := by
  induction n with
  | zero => exact ⟨rfl,h⟩
  | succ n ih =>
    obtain ⟨lev,p⟩ := ih
    obtain ⟨eq,b⟩ := renewal (low _) w p
    exact ⟨eq.trans (congrArg Nat.succ lev),b⟩

/-- The certificate preserves only the trivial label. Neither the
feedback routing nor the phase protocol follows from this embedding. -/
theorem primary (g : Nat → Nat) (w : Bool → Bool) (s : Frame) :
    let F := turn g w
    SatAll13Act (Rooted.rooted F s) ∧ SatA5_inj (Rooted.rooted F s) ∧
      ∃ C : SelfReproCert (Rooted.realization F (fun _ => ())),
        ∀ n, let S := Rooted.rooted F s
             let a : State (Rooted.realization F (fun _ => ())) := ⟨s,trivial⟩
             (Nat.repeat (update C) n a).val = Nat.repeat F n s ∧
             Nat.repeat (fun y => S.act y y) n (Loom.loc s) = Loom.loc (Nat.repeat F n s) := by
  intro F
  have h := Rooted.axioms F s
  exact ⟨h.1,h.2.1,Rooted.certificate _ _ (fun _ => rfl),
    fun n => ⟨(Rooted.same F s (fun _ => ()) (fun _ => rfl) n).1,Rooted.iterate F s n⟩⟩

end UHM.Priority
