import ActicaStockReturn
set_option autoImplicit false

/-! From a prefix experiment to a state variable. No choice of a
representative history, no initial assumption of path independence.
The readings here can be divisible. -/
namespace UHM.StockBasis
open StockScale StockPool StockReturn MathFoundations.Autogeny.ActionObservation

variable {X Q : Type} [Zero Q] [Add Q] {d : Nat} (P : Trial X Q d)
  (o : X) (B : Fin d → Q)

def Returnable := ∀ x, ∃ r, run (lab P) r x = o

def At (x : X) (i : Fin d) (q : Q) := ∃ w, run (lab P) w o = x ∧
  spent P w o i + q = B i + made P w o i

def Local (V : X → Fin d → Q) := ∀ a x i,
  Fits (debit P a x i) (V x i) ∧
  debit P a x i + V (P.act a x) i = V x i + credit P a x i

variable (s : Scale Q)
include s

theorem initial (i : Fin d) : At P o B o i (B i) :=
  ⟨[],rfl,(s.empty _).trans (s.rightEmpty _).symm⟩

theorem existsAt (h : Solvent P o B) (w : List X) (i : Fin d) :
    ∃ q, At P o B (run (lab P) w o) i q := by
  obtain ⟨q,e⟩ := covered P o B s h w i
  exact ⟨q,w,rfl,e.symm⟩

theorem unique (h : Solvent P o B) (ret : Returnable P o)
    {x : X} {i : Fin d} {p q : Q} (u : At P o B x i p) (v : At P o B x i q) :
    p = q := by
  obtain ⟨l,lx,a⟩ := u
  obtain ⟨r,rx,b⟩ := v
  obtain ⟨w,back⟩ := ret x
  have t := merge P o s (closes P o B s h) l r w (lx.trans rx.symm) (rx.symm ▸ back) i
  have pair (j m n f : Q) (eq : j+f = B i + m) :
      j+n+f = B i + (m+n) := by
    rw [s.assoc j,s.comm n f,← s.assoc,eq,s.assoc]
  apply s.cancel (spent P r o i + made P l o i)
  rw [pair _ _ _ _ b, ← t,pair _ _ _ _ a,s.comm (made P l o i)]

theorem advance (h : Solvent P o B) (a : X) {x : X} {i : Fin d} {p : Q}
    (u : At P o B x i p) : Fits (debit P a x i) p ∧
      ∃ q, At P o B (P.act a x) i q ∧ debit P a x i + q = p + credit P a x i := by
  obtain ⟨w,rfl,e⟩ := u
  have b := h w a i
  rw [← e] at b
  have fit := s.subtract b
  obtain ⟨r,paid⟩ := fit
  refine ⟨⟨_,paid⟩,r + credit P a (run (lab P) w o) i,?_,?_⟩
  · refine ⟨w++[a],by rw [appendRun]; rfl,?_⟩
    unfold spent made
    rw [join P s,join P s]
    simp only [tally,s.rightEmpty]
    unfold spent made at e
    rw [s.assoc,← s.assoc (debit P a _ i),← paid,← s.assoc,e,s.assoc]
  · rw [paid,s.assoc]

theorem forced (h : Solvent P o B) (ret : Returnable P o) (a : X)
    {x : X} {i : Fin d} {p q : Q}
    (u : At P o B x i p) (v : At P o B (P.act a x) i q) :
    Fits (debit P a x i) p ∧ debit P a x i + q = p + credit P a x i := by
  obtain ⟨f,_,r,e⟩ := advance P o B s h a u
  rw [unique P o B s h ret r v] at e
  exact ⟨f,e⟩

theorem accumulated {V : X → Fin d → Q} (l : Local P V)
    (x : X) (w : List X) (i : Fin d) :
    spent P w x i + V (run (lab P) w x) i = V x i + made P w x i := by
  induction w generalizing x with
  | nil => exact (s.empty _).trans (s.rightEmpty _).symm
  | cons a w ih =>
    change debit P a x i + spent P w (P.act a x) i + V (run (lab P) w (P.act a x)) i =
      V x i + (credit P a x i + made P w (P.act a x) i)
    rw [s.assoc,ih,← s.assoc,(l a x i).2,s.assoc]

/-- Calibration needs one reaching word for each preparation, not all
incoming transitions. Every other history is a prediction. -/
theorem criterion {V : X → Fin d → Q} (ret : Returnable P o)
    (cal : ∀ x, ∃ w, run (lab P) w o = x ∧ ∀ i,
      spent P w o i + V x i = V o i + made P w o i) :
    Solvent P o (V o) ↔ Local P V := by
  constructor
  · intro h
    have measured (x : X) (i : Fin d) : At P o (V o) x i (V x i) := by
      obtain ⟨w,e,r⟩ := cal x
      exact ⟨w,e,r i⟩
    exact fun a x i => forced P o _ s h ret a (measured x i) (measured _ _)
  · intro l w a i
    rw [← accumulated P s l o w i]
    exact s.add (s.refl _) (l a _ i).1

end UHM.StockBasis
