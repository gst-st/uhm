import ActicaSignal
import ActicaInquiry
set_option autoImplicit false

/-! The experimenter can read changes at the recipients, never the
coupling table. Both halves of a probe use the same physical route.
Each trial, including a failed one, returns all payloads exactly. -/
namespace OperationalNetwork.Actica.Wire
variable {A B I K P : Type}
variable [DecidableEq A] [DecidableEq B] [DecidableEq K]
  (G : Arena K) (port : P → I → K) (D : Arena A) (f : A → B)

def through (w : List P) (a : Option A) (z : I → A) (i : I) :=
  if pattern G port w i = G.e then z i else SingleRun.Inquiry.step D a (z i)

def test (w : List P) (a : A) (z : I → A) : (I → Bool) × (I → A) :=
  let y := through G port D w (some a) z
  (fun i => decide (f (y i) ≠ f (z i)), through G port D w (some (D.rev a)) y)

theorem restored (w : List P) (a : A) (z : I → A) :
    (test G port D f w a z).2 = z := by
  funext i
  by_cases u : pattern G port w i = G.e <;>
    simp [test,through,u,SingleRun.Inquiry.step,D.cancel]

def survey (w : List P) : List A → (I → A) → (I → Bool) × (I → A)
  | [],z => (fun _ => false,z)
  | a::l,z =>
    let t := test G port D f w a z
    let r := survey w l t.2
    (fun i => t.1 i || r.1 i,r.2)

theorem surveyed (w : List P) (l : List A) (z : I → A) :
    (survey G port D f w l z).2 = z ∧
    ∀ i, (survey G port D f w l z).1 i = true ↔
      pattern G port w i ≠ G.e ∧ ∃ a ∈ l, f (D.mul a (z i)) ≠ f (z i) := by
  induction l with
  | nil => simp [survey]
  | cons a l ih =>
    rw [survey]
    simp only [restored,ih.1,true_and,Bool.or_eq_true,ih.2]
    intro i
    by_cases e : pattern G port w i = G.e
    · simp [test,through,e]
    simp [test,through,e,SingleRun.Inquiry.step]

def Contrast := ∃ x y, f x ≠ f y

theorem response (h : Contrast f) (w : List P) (z : I → A) (i : I) :
    (survey G port D f w D.names z).1 i = true ↔ pattern G port w i ≠ G.e := by
  rw [(surveyed G port D f w D.names z).2,and_iff_left_iff_imp]
  intro _
  obtain ⟨x,y,ne⟩ := h
  have see (u : A) (diff : f u ≠ f (z i)) : ∃ a ∈ D.names, f (D.mul a (z i)) ≠ f (z i) := by
    exact ⟨D.mul u (D.rev (z i)),D.full _,by rwa [D.assoc,D.undo,D.right]⟩
  by_cases t : f x = f (z i)
  · exact see y (fun e => ne (t.trans e.symm))
  exact see x t

variable [DecidableEq I] (sites : List I)

def accept (i : I) (w : List P) (z : I → A) :=
  let hit := (survey G port D f w D.names z).1
  sites.all fun j => hit j == decide (j = i)

theorem acceptIff (all : ∀ i, i ∈ sites) (h : Contrast f) (i : I) (w : List P) (z : I → A) :
    accept G port D f sites i w z = true ↔ Selects G port i w := by
  simp only [accept,List.all_eq_true,beq_iff_eq]
  have atSite (j : I) :
      (survey G port D f w D.names z).1 j = decide (j = i) ↔
        (pattern G port w j ≠ G.e ↔ j = i) := by
    rw [← response G port D f h w z j]
    cases (survey G port D f w D.names z).1 j <;> simp
  exact ⟨fun k j => (atSite j).mp (k j (all j)),fun k j _ => (atSite j).mpr (k j)⟩

omit [DecidableEq A] in
theorem isolated {i : I} {w : List P} (ok : Selects G port i w)
    (a : Option A) (z : I → A) (j : I) :
    through G port D w a z j =
      if j = i then SingleRun.Inquiry.step D a (z j) else z j := by
  by_cases e : pattern G port w j = G.e
  · simp [through,e,show j ≠ i from fun eq => (ok j).mpr eq e]
  · simp only [through,e,↓reduceIte]
    simp [(ok j).mp e]

#print axioms acceptIff
#print axioms isolated
end OperationalNetwork.Actica.Wire
