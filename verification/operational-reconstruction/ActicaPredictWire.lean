import ActicaAccessProfile
import ActicaArrowCut
set_option autoImplicit false

/-! One writing site, one reader and local directed copies. The network
and the alphabet may both be infinite. A command changes a single cell.
Paths are finite and may revisit a site. -/
namespace UHM.PredictWire
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open OperationalNetwork.Inquiry.Waiting (Path)

variable {V : Type} (g : V → V → Bool) (s d : V)

abbrev Edge (i j : V) := g i j = true
def Core (i : V) := Path (Edge g) s i ∧ Path (Edge g) i d
abbrev State (V : Type) := V → Bool
def blank : State V := fun _ => false

inductive Cmd (g : V → V → Bool) where
  | write (b : Bool)
  | copy (i j : V) (h : g i j = true)

def target : Cmd g → V
  | .write _ => s
  | .copy _ j _ => j

/-- A directed walk in at most k transfers. Waiting consumes a bound,
without requiring an idle command to be physically available. -/
inductive Near : Nat → V → V → Prop
  | nil {i} : Near 0 i i
  | wait {n i j} : Near n i j → Near (n+1) i j
  | hop {n i j k} : Edge g i j → Near n j k → Near (n+1) i k

theorem path {i j : V} {n} (p : Near g n i j) : Path (Edge g) i j := by
  induction p with
  | nil => exact .nil
  | wait _ ih => exact ih
  | hop e _ ih => exact .cons e ih

variable [DecidableEq V]

def put (x : State V) (i : V) (b : Bool) : State V := fun j => if j = i then b else x j

def step : Cmd g → State V → State V
  | .write b, x => put x s b
  | .copy i j _, x => put x j (x i)

def lab : System (State V) (Cmd g) Unit Bool := ⟨step g s,fun _ x => x d⟩
abbrev fire := run (lab g s d)
abbrev key := atWord (lab g s d) blank
abbrev Classes := Reach (lab g s d) blank

theorem relay {x y : V} {n} (p : Near g n x y) :
    ∃ w : List (Cmd g), w.length ≤ n ∧ ∀ z, fire g s d w z y = z x := by
  induction p with
  | nil => exact ⟨[],Nat.le_refl _,fun _ => rfl⟩
  | wait _ ih =>
    obtain ⟨w,b,f⟩ := ih
    exact ⟨w,Nat.le_succ_of_le b,f⟩
  | @hop _ i j _ e _ ih =>
    obtain ⟨w,b,f⟩ := ih
    refine ⟨Cmd.copy i j e :: w,Nat.succ_le_succ b,fun z => ?_⟩
    change fire g s d w (put z j (z i)) _ = _
    rw [f]
    exact ite_eq_left rfl

theorem span {x y : V} (p : Path (Edge g) x y) :
    ∃ w, ∀ z, fire g s d w z y = z x := by
  have h : ∃ n, Near g n x y := by
    induction p with
    | nil => exact ⟨0,.nil⟩
    | cons e _ ih =>
      obtain ⟨n,t⟩ := ih
      exact ⟨n+1,.hop e t⟩
  obtain ⟨_,r⟩ := h
  obtain ⟨w,_,f⟩ := relay g s d r
  exact ⟨w,f⟩

theorem trace (p : List (Cmd g)) (z : State V) {i : V} (h : fire g s d p z i = true) :
    ∃ j, z j = true ∧ Path (Edge g) j i ∨ j = s ∧ Path (Edge g) s i := by
  induction p generalizing z with
  | nil => exact ⟨i,.inl ⟨h,.nil⟩⟩
  | cons a p ih =>
    obtain ⟨j,r⟩ := ih (step g s a z) h
    rcases r with ⟨e,f⟩|r
    · cases a with
      | write b =>
        by_cases m : j = s
        · exact ⟨s,.inr ⟨rfl,m ▸ f⟩⟩
        exact ⟨j,.inl ⟨by simpa only [step,put,ite_eq_right m] using e,f⟩⟩
      | copy x y k =>
        by_cases m : j = y
        · subst j
          exact ⟨x,.inl ⟨by simpa only [step,put,ite_true] using e,.cons k f⟩⟩
        exact ⟨j,.inl ⟨by simpa only [step,put,ite_eq_right m] using e,f⟩⟩
    exact ⟨j,.inr r⟩

theorem origin (p : List (Cmd g)) {i : V} (h : fire g s d p blank i = true) :
    Path (Edge g) s i := by
  obtain ⟨_,⟨e,_⟩|⟨_,f⟩⟩ := trace g s d p _ h
  · contradiction
  exact f

theorem backwards (w : List (Cmd g)) (x y : State V) {i : V}
    (h : fire g s d w x i ≠ fire g s d w y i) :
    ∃ j, Near g w.length j i ∧ x j ≠ y j := by
  induction w generalizing x y with
  | nil => exact ⟨i,.nil,h⟩
  | cons a w ih =>
    obtain ⟨j,f,e⟩ := ih (step g s a x) (step g s a y) h
    cases a with
    | write b =>
      by_cases m : j = s
      · exact False.elim (e (by simp only [step,put,m,ite_true]))
      exact ⟨j,.wait f,by simpa only [step,put,ite_eq_right m] using e⟩
    | copy u v k =>
      by_cases m : j = v
      · subst j
        exact ⟨u,.hop k f,by simpa only [step,put,ite_true] using e⟩
      exact ⟨j,.wait f,by simpa only [step,put,ite_eq_right m] using e⟩

theorem exactClass (p q : List (Cmd g)) :
    key g s d p = key g s d q ↔
      ∀ i, Core g s d i → fire g s d p blank i = fire g s d q blank i := by
  unfold key
  rw [AccessProfile.same,equivalent_iff_all_words]
  constructor
  · intro e i h
    obtain ⟨w,m⟩ := span g s d h.2
    exact (m _).symm.trans ((e () w).trans (m _))
  intro agree _ w
  change fire g s d w (fire g s d p blank) d = fire g s d w (fire g s d q blank) d
  apply Decidable.byContradiction
  intro ne
  obtain ⟨i,f,e⟩ := backwards g s d w _ _ ne
  apply e
  apply agree
  refine ⟨?_,path g f⟩
  cases a : fire g s d p blank i with
  | true => exact origin g s d p a
  | false =>
    cases b : fire g s d q blank i with
    | true => exact origin g s d q b
    | false => exact False.elim (e (a.trans b.symm))

theorem untouched (w : List (Cmd g)) (x : State V) (i : V)
    (h : i ∉ w.map (target g s)) : fire g s d w x i = x i := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    have t : i ≠ target g s a := fun e => h (List.mem_cons.mpr (.inl e))
    have r := ih (step g s a x) (fun m => h (.tail _ m))
    apply r.trans
    cases a <;> exact ite_eq_right t

end UHM.PredictWire
