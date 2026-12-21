import ActicaReturnSelection
import ActicaCarrierContact
set_option autoImplicit false

/-! Two contacts on separate components supply both the commuting
square and recovery. Neither contact has to be reversible. -/
namespace UHM.ReturnLocal
open ReturnSelection ReturnTest ReachableMemory
variable {A B : Type} (f : A → A) (g : B → B)

def first (z : A × B) := (f z.1,z.2)
def second (z : A × B) := (z.1,g z.2)

theorem recover : Function.Injective (fun z : A × B => (first f z,second g z)) := by
  intro x y e
  exact Prod.ext (congrArg (fun p => p.2.1) e) (congrArg (fun p => p.1.2) e)

theorem local_law [DecidableEq A] [DecidableEq B] (a : A) (b : B)
    (xs : List A) (ys : List B) (allA : ∀ x, x ∈ xs) (allB : ∀ y, y ∈ ys) :
    (∀ n, Growth (plant (first f) (second g) (a,b)) n) ↔ f a ≠ a ∨ g b ≠ b := by
  let cover := xs.flatMap fun x => ys.map fun y => (x,y)
  have full (x : A × B) : x ∈ cover :=
    List.mem_flatMap.mpr ⟨_,allA x.1,List.mem_map.mpr ⟨_,allB x.2,rfl⟩⟩
  rw [ReturnSelection.split (first f) (second g) (a,b) cover full ⟨0,rfl⟩ (recover f g)]
  constructor
  · intro h
    by_cases ha : f a = a
    · exact .inr (fun hb => h ⟨Prod.ext ha.symm rfl,Prod.ext rfl hb.symm⟩)
    exact .inl ha
  rintro (h|h) ⟨u,v⟩
  · exact h (congrArg Prod.fst u.symm)
  exact h (congrArg Prod.snd v.symm)

open CarrierContact

def sockets : List Cell :=
  let bits := [false,true]
  bits.flatMap fun a => bits.flatMap fun b => bits.map fun c => (a,b,c)

theorem all_sockets (x : Cell) : x ∈ sockets := by
  obtain ⟨a,b,c⟩ := x
  cases a <;> cases b <;> cases c <;> decide

/-- Same conservative gates, one token per component, different preparations. -/
theorem gates (x y : Cell) :
    (∀ n, Growth (plant (first flip) (second flip) (x,y)) n) ↔
    flip x ≠ x ∨ flip y ≠ y :=
  local_law flip flip x y sockets sockets all_sockets all_sockets

theorem active (a b : Bool) :
    ∀ n, Growth (plant (first flip) (second flip) (digit a,digit b)) n := by
  apply (gates _ _).mpr
  left
  cases a <;> decide

theorem dormant :
    ¬ (∀ n, Growth (plant (first flip) (second flip) (idle,idle)) n) := by
  rw [gates]
  exact fun h => h.elim (fun e => e rfl) (fun e => e rfl)

end UHM.ReturnLocal
