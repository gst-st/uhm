import ActicaRouteMemory
import BellRecovery
import BellLocal
import BellExposure
import BellPhase
set_option autoImplicit false

/-! Three separate questions. Are the two inventories compatible?
Does the installed control recover the preceding distinctions? Which
frequencies are obtained by sampling its observable reports? -/
namespace UHM.ActicaBell
open OperationalNetwork Bell WordResponse
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open UHM.ObservableMetric
variable {X A O P B : Type}

namespace Gate
variable {s : System X A O P} {m n : Nat} (a : A) (l : Bank s m) (r : Bank s n)

def Visible (x : X) := ∃ y ∈ l.entries ++ r.entries, Equivalent s x y

/-- Reflect every future distinction on the joint domain. No return
or inverse control is assumed. -/
def Lossless :=
  ∀ x y, Visible l r x → Visible l r y →
    Equivalent s (s.step a x) (s.step a y) → Equivalent s x y

private theorem equiv (s : System X A O P) : Equivalence (Equivalent s) :=
  ⟨equivalent_refl s,fun h => equivalent_symm s h,fun h k => equivalent_trans s h k⟩

variable {a l r}
theorem delay (lr : Sends a l r) (rl : Sends a r l) (readable : Lossless a l r)
    {x : X} (entry : Visible l r x) :
    ∃ k < m+n, Equivalent s (orbit (s.step a) (k+1) x) x := by
  have closed (i : Nat) : Visible l r (orbit (s.step a) i x) := by
    induction i with
    | zero => exact entry
    | succ i ih =>
      obtain ⟨u,h,e⟩ := ih
      have f := equivalent_step s e a
      rcases List.mem_append.mp h with uL|uR
      · obtain ⟨z,mz,ez⟩ := lr _ uL
        exact ⟨z,List.mem_append_right _ mz,(equiv s).trans f ez⟩
      obtain ⟨z,mz,ez⟩ := rl _ uR
      exact ⟨z,List.mem_append_left _ mz,(equiv s).trans f ez⟩
  have back := Recovery.bounded _ (equiv s) (l.entries ++ r.entries)
    (fun i => orbit (s.step a) i x) closed
    (fun i j => readable _ _ (closed i) (closed j))
  rw [List.length_append,l.covers,r.covers] at back
  exact back

private theorem extendsReturn (left : Circulates a l) (right : Circulates a r)
    {x : X} (entry : Visible l r x) :
    ∃ k, Equivalent s (orbit (s.step a) (k+1) x) x := by
  obtain ⟨y,mem,e⟩ := entry
  have back : ∃ k, Equivalent s (orbit (s.step a) (k+1) y) y := by
    rcases List.mem_append.mp mem with h|h
    · exact left _ h
    exact right _ h
  obtain ⟨k,h⟩ := back
  have carry (i) : Equivalent s (orbit (s.step a) i x) (orbit (s.step a) i y) := by
    induction i with
    | zero => exact e
    | succ _ ih => exact equivalent_step s ih a
  exact ⟨k,(equiv s).trans (carry _) ((equiv s).trans h ((equiv s).symm e))⟩

theorem installed (lr : Sends a l r) (rl : Sends a r l) :
    Lossless a l r ↔ Circulates a l ∧ Circulates a r := by
  constructor
  · intro recovers
    constructor
    · intro x hx
      obtain ⟨k,_,e⟩ := delay lr rl recovers ⟨x,List.mem_append_left _ hx,equivalent_refl s x⟩
      exact ⟨k,e⟩
    intro x hx
    obtain ⟨k,_,e⟩ := delay lr rl recovers ⟨x,List.mem_append_right _ hx,equivalent_refl s x⟩
    exact ⟨k,e⟩
  rintro ⟨left,right⟩ x y hx hy meet
  exact recurrentInjective _ _ (equiv s) (fun _ _ h => equivalent_step s h a)
    (extendsReturn left right hx) (extendsReturn left right hy) meet

theorem realizesSwitch (lr : Sends a l r) (rl : Sends a r l) (safe : Lossless a l r) :
    Switches s m n :=
  ⟨l,r,a,lr,rl,(installed lr rl).mp safe⟩

end Gate

theorem localCriterion {c : List A → Nat} (blank : c [] = 0) :
    Local.Source (volume c) ↔ Transfer carousel c :=
  ⟨fun h => realizes h.route,fun k => (Local.criterion _).mpr (routed blank k)⟩

theorem sourceCriterion (S : Actica13Sig) (ok : SatA4 S) (key : A → S.C.Obj)
    (menu : S.C.Obj → List B) (o : S.C.Obj) (silent : menu o = []) :
    Local.Source (declared S key (fun x => (menu x).length) o).read ↔
    Transfer carousel (offers S key menu o) := by
  have e : (declared S key (fun x => (menu x).length) o).read = volume (offers S key menu o) := by
    rw [transfer S ok]
    funext w
    change ((offers S key menu o w : Int) - (menu o).length) = _
    simp [silent,volume]
  rw [e]
  exact localCriterion (by simp [offers,run,silent])

open Exposure

def measuredTable (traces : Bool → Bool → Nat → Tag) (c : Box) (start : Bool → Bool → Nat) :
    Box := fun i j => collect (Clock.block (traces i j) (start i j) (schedule (c i j) 0).length)

theorem observedBound {q : List A → Int} (source : Local.Source q)
    (a b : Bool → Port q) (traces : Bool → Bool → Nat → Tag)
    (pos : ∀ i j, (Port.records source.route a b i j).size > 0)
    (full : ∀ i j, Live (Port.records source.route a b i j) (traces i j))
    (start : Bool → Bool → Nat) :
    let c := measuredTable traces (Port.records source.route a b) start
    let W := Port.denominator c
    let T := Port.numerator c (Port.weights c)
    0 < W ∧ (∀ i j, Port.weights c i j * (c i j).size = W) ∧ T*T ≤ 8*(W*W) := by
  have read : measuredTable traces (Port.records source.route a b) start =
      Port.records source.route a b := funext fun i => funext fun j => faithful (full i j) _
  rw [read]
  exact Port.allTotals _ _ _ pos

#print axioms Gate.installed
#print axioms sourceCriterion
#print axioms observedBound
end UHM.ActicaBell
