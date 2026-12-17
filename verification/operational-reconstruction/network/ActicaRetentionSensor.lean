import ActicaRetention
import ActicaTriangle
set_option autoImplicit false

/-! Motion and detection are different operations. The detector has a
one-bit readout, an edge latch and access to a complete list of moves.
Each trial uses the actual state returned by its predecessor. No symbol
of the arena is inspected or compared. -/
namespace OperationalNetwork.Actica.Retention.Sensor
open Autonomy ReturnLoop
variable {A : Type} (G : Arena A) (lit : A → Bool) (x y : A)
local infixl:70 " ◇ " => G.mul

/-- Prepare with a, view through b, undo b, move the probe, view again.
Only a dark-to-light edge fires. In either case unwind the whole trial. -/
def trial (a b z : A) :=
  let u := b ◇ (a ◇ z)
  let v := b ◇ probe G x y (reverse G b ◇ u)
  (!lit u && lit v, reverse G a ◇ probe G y x (reverse G b ◇ v))

theorem trialLaw (a b z : A) :
    trial G lit x y a b z =
      (!lit (b ◇ (a ◇ z)) && lit (b ◇ probe G x y (a ◇ z)), z) := by
  simp only [trial,undo,restore]

def sweep : List (A × A) → A → Bool × A
  | [], z => (false,z)
  | (a,b)::w, z =>
    let result := trial G lit x y a b z
    let rest := sweep w result.2
    (result.1 || rest.1,rest.2)

theorem sweepLaw (w : List (A × A)) (z : A) :
    (sweep G lit x y w z).2 = z ∧
    ((sweep G lit x y w z).1 = false ↔ ∀ a b, (a,b) ∈ w →
      lit (b ◇ (a ◇ z)) = false → lit (b ◇ probe G x y (a ◇ z)) = false) := by
  induction w with
  | nil => simp [sweep]
  | cons p w ih =>
    obtain ⟨u,v⟩ := p
    simp only [sweep,trialLaw,ih.1,Bool.or_eq_false_iff,ih.2,true_and]
    have edge (p q : Bool) : (!p && q) = false ↔ (p = false → q = false) := by
      cases p <;> cases q <;> decide
    rw [edge]
    constructor
    · rintro ⟨first,rest⟩ a b mem
      rcases List.mem_cons.mp mem with h|h
      · cases h; exact first
      exact rest a b h
    intro h
    exact ⟨h _ _ List.mem_cons_self,fun a b mem => h a b (List.mem_cons_of_mem _ mem)⟩

def contexts := G.names.flatMap fun a => G.names.map fun b => (a,b)
def scan := sweep G lit x y (contexts G)

theorem restored (z : A) : (scan G lit x y z).2 = z :=
  (sweepLaw G lit x y _ z).1

include G in
/-- One edge polarity suffices. If a permutation preserves darkness,
it also reflects it, since it returns after a positive number of steps. -/
private theorem dark (f : A → A) (inj : Function.Injective f)
    (closed : ∀ z, lit z = false → lit (f z) = false) (z : A) : lit (f z) = lit z := by
  apply Bool.eq_iff_iff.mpr
  have reflect (off : lit (f z) = false) : lit z = false := by
    have keep (n : Nat) (u : A) (h : lit u = false) : lit (run f n u) = false := by
      induction n generalizing u with
      | zero => exact h
      | succ n ih => exact ih _ (closed u h)
    obtain ⟨n,eq⟩ := Nat.exists_eq_succ_of_ne_zero (Nat.ne_of_gt (lengthBoundPos G.names.length))
    have ret := returns G.names G.full f inj G.names.length (Nat.le_refl _) z
    rw [eq,run] at ret
    exact ret ▸ keep n _ off
  cases h : lit z with
  | false => rw [closed z h]
  | true =>
    cases k : lit (f z) with
    | false => exact False.elim (Bool.noConfusion (h.symm.trans (reflect k)))
    | true => exact Iff.rfl

theorem blindIff (z : A) : (scan G lit x y z).1 = false ↔ Feedback G (Trial.Future G lit) x y := by
  rw [scan,(sweepLaw G lit x y _ z).2]
  constructor
  · intro quiet
    have inj : Function.Injective (probe G x y) := by
      intro u v eq
      have h := congrArg (probe G y x) eq
      rwa [restore,restore] at h
    have closed (b u : A) : lit (b ◇ u) = false → lit (b ◇ probe G x y u) = false := by
      let a := u ◇ reverse G z
      have e : a ◇ z = u := by
        have inv : reverse G z ◇ z = G.e := by simpa only [G.right] using undo G z G.e
        unfold a
        rw [G.assoc,inv,G.right]
      have mem : (a,b) ∈ contexts G :=
        List.mem_flatMap.mpr ⟨a,G.full _,List.mem_map.mpr ⟨b,G.full _,rfl⟩⟩
      simpa only [e] using quiet a b mem
    intro t b
    have eq := dark G (fun u => lit (b ◇ u)) (probe G x y) inj (closed b) (y ◇ t)
    change lit (b ◇ (x ◇ (reverse G y ◇ (y ◇ t)))) = _ at eq
    rwa [undo] at eq
  intro tied a b _ off
  have h := tied (reverse G y ◇ (a ◇ z)) b
  rw [redo] at h
  exact h.trans off

/-- A complete finite sweep misses precisely the differences invisible
to every binary expression in the original interface. -/
theorem complete (z : A) :
    (scan G lit x y z).1 = false ↔ ∀ p, lit (Trial.eval G x p) = lit (Trial.eval G y p) :=
  (blindIff G lit x y z).trans Trial.complete

/-- A permanently dark sensor cannot report even genuine motion. -/
theorem silent (z : A) : (scan G (fun _ => false) x y z).1 = false :=
  (complete ..).mpr fun _ => rfl

namespace Example
open Triangle

/-- A single contact at vertex zero cannot tell a reflection
fixing zero from a stationary triangle, at any initial placement. -/
def contact (x : Triangle.A) := decide (x.2 = 0)

theorem hidden (z : Triangle.A) :
    contact (Triangle.G.mul (true,0) z) = contact z := by
  obtain ⟨p,i⟩ := z
  revert p i
  decide

/-- Both sides may be moved. Occupancy of the same contact now
distinguishes all six commands, including that reflection. -/
theorem resolves (u v z : Triangle.A) :
    (scan Triangle.G contact u v z).1 = false ↔ u = v := by
  rw [blindIff]
  refine ⟨?_,fun h => by rw [h]; exact fun _ _ => rfl⟩
  intro tied
  apply faithful
  intro i
  have measure (a : Triangle.A) (k : Fin 3) :
      contact (Triangle.G.mul (false,0-k) (Triangle.G.mul a (false,i))) = true ↔
      vertex a i = k := by
    obtain ⟨p,j⟩ := a
    clear tied
    revert i p j k
    decide
  have eq := tied (false,i) (false,0-vertex v i)
  exact (measure u _).mp (eq.trans ((measure v _).mpr rfl))

end Example

#print axioms trialLaw
#print axioms sweepLaw
#print axioms restored
#print axioms blindIff
#print axioms complete
#print axioms silent
#print axioms Example.hidden
#print axioms Example.resolves
end OperationalNetwork.Actica.Retention.Sensor
