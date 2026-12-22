import ActicaTraceDelay
import LayerRenewal
import TraceBoundary
set_option autoImplicit false

/-! Count operational profiles from a local circuit cut.
The cut values must be common across tests. No enumeration of the
carrier or assumption of independent wires enters this count. -/
namespace UHM.TraceWindow
open LayerRenewal TraceBoundary TraceDelay
open MathFoundations.Autogeny.ActionObservation
variable {X A O V W : Type} {k : Nat}
variable (cut : Fin k → X → Bool)

def digit (b : Bool) : Fin 2 := if b then 1 else 0
def code (x : X) : Tape.Word 2 k :=
  ⟨List.ofFn (fun i => digit (cut i x)),by simp⟩

theorem wires {x y : X} (e : code cut x = code cut y) (i : Fin k) :
    cut i x = cut i y := by
  let u := fun z : X => List.ofFn (fun j => digit (cut j z))
  have h : u x = u y := congrArg Subtype.val e
  have read (z : X) (lt : i.val < (u z).length) :
      (u z)[i.val] = digit (cut i z) := List.getElem_ofFn lt
  have le : i.val < (u x).length := by simp [u]
  have eq := read x le
  simp only [h,read] at eq
  exact (by decide : ∀ a b, digit b = digit a → a = b) _ _ eq

variable {probe : W → X → V}
def Separates (probe : W → X → V) := ∀ x y, (∀ w, probe w x = probe w y) → x = y

theorem size (graphs : ∀ w, Through cut (probe w)) (sep : Separates probe)
    (xs : List X) (nd : xs.Nodup) : xs.length ≤ 2^k := by
  have inj : Function.Injective (code cut) :=
    fun {x y} eq => sep x y (determines graphs x y (wires cut eq))
  have nd' : (xs.map (code cut)).Nodup :=
    List.pairwise_map.mpr (nd.imp (fun ne eq => ne (inj eq)))
  have le := fit nd' (ys := Tape.words 2 k) (fun _ _ => Tape.covers _)
  rwa [List.length_map,Tape.count] at le

/-- Pairwise inequivalent states, without requiring separation of
the microscopic carrier. The graph argument is local to each probe. -/
abbrev answer (S : System X A O V) (w : O × List A) (x : X) :=
  S.read w.1 (run S w.2 x)

variable (S : System X A O V) (graphs : ∀ w, Through cut (answer S w))
include graphs

theorem profile (x y : X) (eq : code cut x = code cut y) : Equivalent S x y :=
  (equivalent_iff_all_words _ _ _).mpr
    (fun o w => determines graphs x y (wires cut eq) (o,w))

theorem capacity (xs : List X) (nd : xs.Pairwise fun x y => ¬ Equivalent S x y) :
    xs.length ≤ 2^k := by
  have unique : (xs.map (code cut)).Nodup :=
    List.pairwise_map.mpr (nd.imp (fun ne eq => ne (profile cut S graphs _ _ eq)))
  have le := fit unique (ys := Tape.words 2 k) (fun _ _ => Tape.covers _)
  rwa [List.length_map,Tape.count] at le

theorem exactTest (d : A) (hold : Protects S d) : Reflects S d ↔ Postpone S d :=
  TraceDelay.finite S d (Tape.words 2 k) (code cut) Tape.covers (profile cut S graphs) hold

theorem deadline (d : A) (h : Reflects S d) (x : X) :
    ∃ p, 0 < p ∧ p ≤ 2^k ∧ Period S d x p := by
  have ret := TraceDelay.period S d (Tape.words 2 k) (code cut) Tape.covers
    (profile cut S graphs) h x
  rwa [Tape.count] at ret

end UHM.TraceWindow
