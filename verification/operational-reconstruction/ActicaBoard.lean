import ActicaCountermodels
import ActicaOrigin
set_option autoImplicit false

/-! The action of a driver on a receiver only uses the pointer of
the driver. Sensor and operands come from the receiver. In the closed
source these two are the very same object at every evaluation. -/
namespace UHM.ActicaBoard
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels OperationalNetwork.Actica
open OperationalNetwork.Actica.SingleRun.Inquiry.Engine
variable {A B : Type} [DecidableEq B] (D : Circuit A B)

abbrev Active := {s : Cell A B // Legal D s.phase}

def couple (a z : Active D) : Active D :=
  let probe : Cell A B := {z.val with phase := a.val.phase}
  let i := issue D a.val.phase (sense D probe)
  ⟨applyOp D.G i z.val,by
    have h : Legal D i.1 := by
      have sensed : ∃ x, sense D probe = D.read x := by
        unfold sense
        split <;> exact ⟨_,rfl⟩
      obtain ⟨x,eq⟩ := sensed
      unfold i
      rw [eq]
      exact closed D a.property _
    generalize i = pair at *
    rcases pair with ⟨q,o⟩
    cases o <;> exact h⟩

theorem sameWire (a b z : Active D) (h : a.val.phase = b.val.phase) :
    couple D a z = couple D b z := by
  apply Subtype.ext
  change applyOp D.G (issue D a.val.phase (sense D {z.val with phase := a.val.phase})) z.val =
    applyOp D.G (issue D b.val.phase (sense D {z.val with phase := b.val.phase})) z.val
  rw [h]

/-- Idle is a genuine extra label. No claim of a start at the inert anchor. -/
def table : Table (Option (Active D)) where
  idle := none
  apply
    | none,x => x
    | some _,none => none
    | some a,some z => some (couple D a z)
  rest _ := rfl

abbrev M := source (table D)
abbrev Obj := Nat × Option (Active D)

def diagonal (z : Obj D) : Obj D := ((M D).eval ((M D).ρ z)).obj z

theorem step (k : Nat) (z : Active D) :
    diagonal D (k,some z) = (k+k,some (couple D z z)) ∧
      (couple D z z).val = tick D z.val := ⟨rfl,rfl⟩

def Shows (z : Obj D) (s : Cell A B) := ∃ c, z.2 = some c ∧ c.val = s

theorem simulation (i j : Nat) (z : Active D) :
    Shows D (Autonomy.run (diagonal D) j (i,some z)) (Autonomy.run (tick D) j z.val) := by
  induction j generalizing i z with
  | zero => exact ⟨_,rfl,rfl⟩
  | succ j ih => exact ih (i+i) (couple D z z)

/-- Quantifiers range over every active pointer and all three raw
payloads. No privileged root or register value is required. -/
theorem realized {n : Nat} (ok : Correct D n) :
    SatAll13Act (M D) ∧ SatA5_inj (M D) ∧
    (∀ i, diagonal D (i,none) = (i+i,none)) ∧
    ∀ i (z : Active D), ∃ k t x,
      0 < k ∧ k ≤ limit D n ∧ k < t ∧ t ≤ k + limit D n ∧
      (∃ s, Shows D (Autonomy.run (diagonal D) k (i,some z)) s ∧ s.subject = x) ∧
      ∀ l, t ≤ l → ∃ s, Shows D (Autonomy.run (diagonal D) l (i,some z)) s ∧ Steady D n s x := by
  refine ⟨allThirteen (table D),injective (table D),fun _ => rfl,?_⟩
  intro i z
  obtain ⟨k,t,x,a,b,c,d,start,forever⟩ := selfStart D ok z.val (sized D ok z.property)
  exact ⟨k,t,x,a,b,c,d,⟨_,simulation D i k z,start⟩,
    fun l h => ⟨_,simulation D i l z,forever l h⟩⟩

/-- All pointers come from the synthesized circuit, the three banks
vary independently. The census may repeat equal residual subtrees. -/
def activeList : List (Active D) :=
  (pointers D).attach.flatMap fun i => D.G.names.flatMap fun x =>
    D.G.names.flatMap fun w => D.G.names.map fun b =>
      ⟨⟨i.val,x,w,b⟩,(census D _).mp i.property⟩

theorem covered (s : Active D) : s ∈ activeList D := by
  obtain ⟨⟨i,x,w,b⟩,h⟩ := s
  let a : {j // j ∈ pointers D} := ⟨i,(census D _).mpr h⟩
  exact List.mem_flatMap.mpr ⟨a,List.mem_attach _ _,List.mem_flatMap.mpr
    ⟨x,D.G.full _,List.mem_flatMap.mpr ⟨w,D.G.full _,List.mem_map.mpr ⟨b,D.G.full _,rfl⟩⟩⟩⟩

/-- The active coupling cannot inherit the sector's associative law.
The same impossibility holds for any associative realization with a
closed finite active carrier and an everywhere advancing phase. -/
theorem orderMatters {n : Nat} (ok : Correct D n) :
    ¬ ∀ x y z, couple D (couple D x y) z = couple D x (couple D y z) := by
  intro assoc
  let start : Active D := ⟨root D D.G.e D.G.e D.G.e,List.suffix_refl _⟩
  obtain ⟨k,fix⟩ := SelfClock.Bare.idempotent (couple D) assoc (activeList D) (covered D) start
  let s := SelfClock.Bare.series (couple D) start k
  exact moves D ok s.property (congrArg (fun z : Active D => z.val.phase) fix)

#print axioms orderMatters
#print axioms sameWire
#print axioms realized
end UHM.ActicaBoard
