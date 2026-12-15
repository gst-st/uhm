import ResponseOrder
import MathFoundations.Autogeny.ActionObservation
import Lean
set_option autoImplicit false

/-! How much of an interference response is a state under Autogeny?
Initial selections can differ, but available *future* switches are
shared. Turning on the same alternative twice has no effect. -/
namespace UHM.InterferenceMemory
open MathFoundations.Autogeny.ActionObservation OperationalNetwork.ResponseOrder

variable {H : Type} [DecidableEq H] {menu future s t : List H}
  {r : Response H} {a b : H}

def add (future : List H) (a : H) (s : List H) : List H :=
  if a ∈ future ∧ a ∉ s then a :: s else s

def apparatus (future : List H) (r : Response H) : System (List H) H Unit Int where
  step := add future
  read _ := r

def Shared (future s t : List H) :=
  ∀ a ∈ future, a ∈ s ↔ a ∈ t

def Profile (future : List H) (r : Response H) (s t : List H) :=
  r s = r t ∧ ∀ a ∈ future, a ∉ s → r (a :: s) = r (a :: t)

omit [DecidableEq H] in
theorem Shared.next (h : Shared future s t) (a : H) : Shared future (a :: s) (a :: t) := by
  intro x hx
  rw [List.mem_cons,List.mem_cons,h x hx]

omit [DecidableEq H] in
theorem more (ok : Available menu s) (old : a ∈ menu) (fresh : a ∉ s) :
    Available menu (a :: s) := by
  refine ⟨List.nodup_cons.mpr ⟨fresh,ok.1⟩,?_⟩
  intro i hi
  rcases List.mem_cons.mp hi with rfl|inc
  · exact old
  exact ok.2 inc

omit [DecidableEq H] in
/-- The one-step law is itself equivalent to absence of third order.
A reading with a switch armed is predicted by the old reading, that
switch's previous marginal, and a calibrated pair correction. -/
theorem updateIff (menu : List H) (r : Response H) :
    NoThird menu r ↔ ∀ a b s, Available menu (a :: b :: s) →
      r (a :: b :: s) = r (a :: s) + r (b :: s) - r s + pair r a b := by
  constructor
  · intro h a b s ok
    have e := h.stable ok
    unfold second at e
    omega
  intro h a b c s ok
  have e := h a b _ ok
  have k := h a b _ ok.dropThird
  unfold third second
  omega

omit [DecidableEq H] in
theorem carry (h : NoThird menu r) (sub : future ⊆ menu)
    (ls : Available menu s) (lt : Available menu t)
    (same : Shared future s t) (eq : Profile future r s t) (on : a ∈ future) (new : a ∉ s) :
    Profile future r (a :: s) (a :: t) := by
  have fresh := mt (same a on).mpr new
  refine ⟨eq.2 a on new,?_⟩
  intro b hb nb
  have nb' : b ∉ a :: t := mt (same.next a b hb).mpr nb
  have off : b ∉ s := fun e => nb (List.mem_cons_of_mem _ e)
  have act := (updateIff menu r).mp h
  rw [act b a s (more (more ls (sub on) new) (sub hb) nb),
      act b a t (more (more lt (sub on) fresh) (sub hb) nb'),
      eq.1,eq.2 a on new,eq.2 b hb off]

theorem exactProfile (h : NoThird menu r) (sub : future ⊆ menu)
    (ls : Available menu s) (lt : Available menu t) (same : Shared future s t) :
    Equivalent (apparatus future r) s t ↔ Profile future r s t := by
  rw [equivalent_iff_all_words]
  constructor
  · intro all
    refine ⟨all () [],?_⟩
    intro a on new
    have fresh := mt (same a on).mpr new
    simpa only [apparatus,run,add,ite_eq_left (And.intro on new),
      ite_eq_left (And.intro on fresh)] using all () [a]
  intro eq _ w
  induction w generalizing s t with
  | nil => exact eq.1
  | cons a w ih =>
    have enabled : (a ∈ future ∧ a ∉ s) ↔ (a ∈ future ∧ a ∉ t) :=
      and_congr_right fun on => not_congr (same a on)
    rw [run,run]
    change r (run (apparatus future r) w (add future a s)) =
      r (run (apparatus future r) w (add future a t))
    unfold add
    by_cases e : a ∈ future ∧ a ∉ s
    · rw [ite_eq_left e,ite_eq_left (enabled.mp e)]
      exact ih (more ls (sub e.1) e.2) (more lt (sub e.1) (enabled.mp e).2)
        (same.next a) (carry h sub ls lt same eq e.1 e.2)
    rw [ite_eq_right e,ite_eq_right (mt enabled.mpr e)]
    exact ih ls lt same eq

/-- A switchable fourth-order detector hides a distinction from every
single fresh probe. Two successive switches expose it. -/
theorem twoNeeded :
    let w : List (Fin 4) := [0,1]
    let s : List (Fin 4) := [2,3]
    let t : List (Fin 4) := [2]
    Shared w s t ∧ Profile w fourWay s t ∧ ¬ Equivalent (apparatus w fourWay) s t := by
  intro w s t
  refine ⟨?_,⟨rfl,fun _ _ _ => rfl⟩,?_⟩
  · intro a h
    rcases List.mem_cons.mp h with rfl|h
    · simp only [s,t,List.mem_cons,List.not_mem_nil,or_false]
      decide
    obtain rfl := List.mem_singleton.mp h
    simp only [s,t,List.mem_cons,List.not_mem_nil,or_false]
    decide
  intro e
  have bad := (equivalent_iff_all_words _ _ _).mp e () [0,1]
  exact (by decide : (1:Int) ≠ 0) bad

#print axioms updateIff
#print axioms exactProfile
#print axioms twoNeeded
end UHM.InterferenceMemory
