import ActicaValueCalibration
set_option autoImplicit false

namespace UHM.InternalValue
open LearningLoop Recontact
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.Autopoiema
open SelfTrace InquirySource

variable {A M : Type} (g : Nat → Nat) (c : Nat → Bool → A)
    (store : A → M) (read : M → A → Bool)

/-- Store the return actually emitted during engagement in the
encoding of the newly active channel. The register has an arbitrary
initial content. The decoder sees only the two symbols. -/
def body (p : Pair × M) : Pair × M :=
  let z := p.1
  if z.awake then
    let u := tick g z
    if u.awake then p
    else (u,store (c u.main (refused z.peer z.main)))
  else
    let s := hit z.main z.peer
    let b := read p.2 (c z.main (refused s z.main))
    (drive g b z,p.2)

def Stored (p : Pair × M) :=
  p.1.awake = false → p.2 = store (c p.1.main false)

theorem implementation (p : Pair × M) (h : Stored c store p) :
    let u := body g c store read p
    u.1 = wired g (policy c store read 0) p.1 ∧ Stored c store u := by
  rcases p with ⟨⟨m,s,b⟩,v⟩
  cases b
  · have eq : v = store (c m false) := h rfl
    subst v
    constructor
    · rfl
    intro _
    simp only [body,Bool.false_eq_true,ite_false,drive]
    split <;> rfl
  by_cases e : m = s
  · subst s
    have reply : refused m m = false := Bool.eq_false_iff.mpr (mt (bit _ _).mp (Nat.lt_irrefl _))
    have eq : tick g ⟨m,m,true⟩ = spent m (g m) := engage g m
    simp only [body,ite_true,eq,reply,spent,Bool.false_eq_true,ite_false]
    exact ⟨eq.symm,fun _ => rfl⟩
  simp only [body,ite_true,stalled g m s e]
  exact ⟨(stalled g m s e).symm,h⟩

/-- Only real motion of the pair counts. Changing a memory cell on
its own cannot certify progress. -/
def Moving (p : Pair × M) : Nat → Prop
  | 0 => True
  | n+1 => (body g c store read p).1 ≠ p.1 ∧ Moving (body g c store read p) n

theorem faithful (p : Pair × M) (h : Stored c store p) (t n : Nat) :
    Moving g c store read p n ↔ run g (policy c store read) t p.1 n := by
  induction n generalizing p t with
  | zero => exact Iff.rfl
  | succ n ih =>
    obtain ⟨eq,inv⟩ := implementation g c store read p h
    rw [Moving,run,ih _ inv (if p.1.awake then t else t+1),eq]
    exact Iff.rfl

theorem from_contact (v : M) :
    (∀ n, Moving g c store read (ready 0,v) n) ↔
      Productive g (policy c store read) := by
  have start : Stored c store (ready 0,v) := fun e => False.elim (Bool.false_ne_true e.symm)
  exact ⟨fun f n => (faithful _ _ _ _ _ start 0 n).mp (f n),
    fun f n => (faithful _ _ _ _ _ start 0 n).mpr (f n)⟩

/-- Both the responsive and the blind bodies admit exactly the
same primary realization contract, with a single invariant label. -/
theorem source [DecidableEq M] (v : M) :
    let F := body g c store read
    let s := (ready 0,v)
    SatAll13Act (Rooted.rooted F s) ∧ SatA5_inj (Rooted.rooted F s) ∧
      ∃ C : SelfReproCert (Rooted.realization F (fun _ => ())),
        ∀ n, let S := Rooted.rooted F s
             let a : State (Rooted.realization F (fun _ => ())) := ⟨s,trivial⟩
             (Nat.repeat (update C) n a).val = Nat.repeat F n s ∧
             Nat.repeat (fun y => S.act y y) n (Loom.loc s) = Loom.loc (Nat.repeat F n s) := by
  intro F s
  have h := Rooted.axioms F s
  exact ⟨h.1,h.2.1,Rooted.certificate _ _ (fun _ => rfl),
    fun n => ⟨(Rooted.same F s (fun _ => ()) (fun _ => rfl) n).1,Rooted.iterate F s n⟩⟩

end UHM.InternalValue
