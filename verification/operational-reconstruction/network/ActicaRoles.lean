import ActicaChoice
import ActicaWireStream
import ActicaScreen
set_option autoImplicit false

/-! A role is the position in the acquired order of a physical
receiver. The same construction supplies the two operation lists.
Only a validated order may be handed to the assembler. -/
namespace OperationalNetwork.Actica.Temporal
open Wire SingleRun SingleRun.Inquiry
variable {K P A B C : Type}

structure Keys (P A : Type) where
  site : Site → Nat
  pulse : P → Nat
  action : A → Nat

variable (r : Keys P A) (U : Bus P K) (H : Arena A)

def Keys.Clear := Distinct r.site ∧ Distinct r.pulse ∧ Distinct r.action

def Keys.check [DecidableEq P] [DecidableEq A] :=
  ready slots r.site && ready U.letters r.pulse && ready H.names r.action

theorem Keys.checkIff [DecidableEq P] [DecidableEq A] : r.check U H = true ↔ r.Clear := by
  simp only [check,Bool.and_eq_true,readyIff slots List.mem_finRange,
    readyIff U.letters U.full,readyIff H.names H.full,Clear,and_assoc]

def role (k : Site → Nat) (i : Site) :=
  (sorted slots k)[i.val]'(by rw [(reorder slots k).length_eq]; exact i.isLt)

theorem roleOnto (k : Site → Nat) (j : Site) : ∃ i, role k i = j := by
  have mem := (reorder slots k).mem_iff.mpr (List.mem_finRange j)
  obtain ⟨a,b,e⟩ := List.mem_iff_getElem.mp mem
  rw [(reorder slots k).length_eq] at b
  exact ⟨⟨a,b⟩,e⟩

theorem roleInj (k : Site → Nat) (i j : Site) (eq : role k i = role k j) : i = j :=
  Fin.ext (((List.nodup_finRange 3).perm (reorder slots k).symm).getElem_inj.mp eq)

/-- Materialize the physical permutation once per bus. Recomputing
the temporal sort for every field multiplication replays the tape. -/
@[noinline] private def assign (l : List Site) (size : l.length = 3) : Bus P K where
  G := U.G
  port p i := U.port p (l[i.val]'(by rw [size]; exact i.isLt))
  letters := sorted U.letters r.pulse
  full p := (reorder U.letters r.pulse).mem_iff.mpr (U.full p)
  width := U.width

def Keys.bus : Bus P K :=
  assign r U (sorted slots r.site) (reorder slots r.site).length_eq

def Keys.cell : Arena A :=
  {H with names := sorted H.names r.action
          full := fun a => (reorder H.names r.action).mem_iff.mpr (H.full a)}

theorem field (w : List P) (i : Site) : pattern U.G (r.bus U).port w i =
    pattern U.G U.port w (role r.site i) := by
  have general (v : Site → K) :
      w.foldl (fun v p => send U.G (r.bus U).port p v) (fun j => v (role r.site j)) i =
        w.foldl (fun v p => send U.G U.port p v) v (role r.site i) := by
    induction w generalizing v with
    | nil => rfl
    | cons p w ih => exact ih (send U.G U.port p v)
  exact general (origin U.G)

theorem coverage : (r.bus U).possible ↔ U.possible := by
  constructor
  · intro ok j
    obtain ⟨i,rfl⟩ := roleOnto r.site j
    obtain ⟨w,small,hit⟩ := ok i
    refine ⟨w,small,fun k => ?_⟩
    obtain ⟨t,rfl⟩ := roleOnto r.site k
    rw [← field]
    exact (hit t).trans ⟨congrArg _,roleInj _ _ _⟩
  intro ok i
  obtain ⟨w,small,hit⟩ := ok (role r.site i)
  refine ⟨w,small,fun t => ?_⟩
  change pattern U.G (r.bus U).port w t ≠ U.G.e ↔ _
  rw [field]
  exact (hit _).trans ⟨roleInj _ _ _,congrArg _⟩

private theorem sameWord (w : Word A) (x : A) : last (r.cell H) w x = last H w x := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    cases a
    · exact ih (H.mul x x)
    · exact ih _

variable (f : A → B)

private theorem sameAnswer (p : Plan A B C) (x : A) :
    answer (r.cell H) f p x = answer H f p x := by
  induction p generalizing x with
  | done => rfl
  | query choose next ih =>
    rw [answer,answer]
    exact ih (f x) _

variable [DecidableEq A] [DecidableEq B]

omit [DecidableEq A] in
theorem sameTask : Won (r.cell H) f (demands (r.cell H) f) ↔ Won H f (demands H f) := by
  have req (x y : A) : (x,y) ∈ demands (r.cell H) f ↔ (x,y) ∈ demands H f := by
    rw [requested,requested]
    rfl
  constructor
  · rintro ⟨C,p,ok⟩
    exact ⟨C,p,fun x y t e => ok x y ((req ..).mpr t)
      ((sameAnswer r H f p x).trans (e.trans (sameAnswer r H f p y).symm))⟩
  rintro ⟨C,p,ok⟩
  refine ⟨C,p,fun x y t e => ok x y ((req ..).mp t) ?_⟩
  rwa [sameAnswer,sameAnswer] at e

theorem viable [DecidableEq K] (h : Contrast f) :
    (r.bus U).Viable (r.cell H) f ↔ U.independent H ∧ Won H f (demands H f) := by
  have blank : Prepare.Blank (r.cell H) ↔ Prepare.Blank H := by
    unfold Prepare.Blank
    simp only [sameWord]
    rfl
  rw [Bus.Viable,coverage,blank,sameTask,Bus.independentIff _ f U h,and_assoc]

#print axioms roleOnto
#print axioms roleInj
#print axioms viable
end OperationalNetwork.Actica.Temporal
