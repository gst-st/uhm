import ActicaStockScale
import ActicaFreeLaw
set_option autoImplicit false

/-! Stocks need no numerical unit. A transfer reported at both ends
is the same physical contact. Loss counts only at the sending end.
There is no state balance or supply assumption in these definitions. -/
namespace UHM.StockPool
open StockScale MathFoundations.Autogeny.ActionObservation

variable {X Q : Type} [Zero Q] [Add Q] {d : Nat}

def total (f : Fin d → Q) := ((List.finRange d).map f).sum

section Arithmetic
variable (s : Scale Q)
include s

theorem cross (a b c t : Q) : (a+b)+(c+t) = (a+c)+(b+t) := by
  rw [s.assoc a b,← s.assoc b c,s.comm b c,s.assoc c b,← s.assoc a c]

theorem copySum (a b : Q) (n : Nat) :
    copies (a+b) n = copies a n + copies b n := by
  induction n with
  | zero => exact (s.empty 0).symm
  | succ n ih => rw [copies,ih,cross s]; rfl

/-- Arbitrarily many repetitions cannot hide even a very small
strict deficit behind one fixed finite buffer. -/
theorem noDebt (a b k : Q)
    (h : ∀ n, Fits (copies a n) (k + copies b n)) : Fits a b := by
  rcases s.compare a b with le|⟨r,e⟩
  · exact le
  rcases s.zeroTest r with rfl|pos
  · rw [s.rightEmpty] at e
    exact e.symm ▸ s.refl b
  obtain ⟨n,bad⟩ := s.arch r pos k
  have p := h n
  rw [e,copySum s,s.comm k] at p
  exact False.elim (bad (s.subtract p))

theorem zero (d : Nat) : total (fun _ : Fin d => (0:Q)) = 0 := by
  unfold total
  induction List.finRange d with
  | nil => rfl
  | cons i l ih => rw [List.map_cons,List.sum_cons,ih,s.empty]

theorem plus (f g : Fin d → Q) :
    total (fun i => f i + g i) = total f + total g := by
  unfold total
  induction List.finRange d with
  | nil => exact (s.empty 0).symm
  | cons i l ih =>
    simp only [List.map_cons,List.sum_cons,ih]
    exact cross s _ _ _ _

theorem transpose (f : Fin d → Fin d → Q) :
    total (fun i => total (fun j => f j i)) = total (fun i => total (f i)) := by
  have swap (l : List (Fin d)) :
      total (fun i => (l.map (fun j => f j i)).sum) = (l.map (fun j => total (f j))).sum := by
    induction l with
    | nil => exact zero s d
    | cons j l ih => simp only [List.map_cons,List.sum_cons,plus s,ih]
  exact swap (List.finRange d)

theorem rigid {f g : Fin d → Q} (le : ∀ i, Fits (f i) (g i))
    (bound : Fits (total g) (total f)) : f = g := by
  have each (l : List (Fin d)) : Fits (l.map f).sum (l.map g).sum ∧
      (Fits (l.map g).sum (l.map f).sum → ∀ i ∈ l, f i = g i) := by
    induction l with
    | nil => exact ⟨s.refl _,fun _ i m => by contradiction⟩
    | cons a l ih =>
      simp only [List.map_cons,List.sum_cons]
      refine ⟨s.add (le a) ih.1,fun b i m => ?_⟩
      rcases List.mem_cons.mp m with rfl|t
      · apply s.antisymm (le _)
        have q := s.trans (s.add (s.refl (g i)) ih.1) b
        rw [s.comm (g i),s.comm (f i)] at q
        exact s.subtract q
      exact ih.2 (s.subtract (s.trans (s.add (le a) (s.refl _)) b)) i t
  exact funext fun i => (each (List.finRange d)).2 bound i (List.mem_finRange i)
end Arithmetic

structure Trial (X Q : Type) (d : Nat) where
  act : X → X → X
  send : X → X → Fin d → Fin d → Q
  loss : X → X → Fin d → Q

variable (P : Trial X Q d)

def debit (a x : X) (i : Fin d) := total (P.send a x i) + P.loss a x i
def credit (a x : X) (i : Fin d) := total (fun j => P.send a x j i)

def lab : System X X (Fin d) (Q × Q) :=
  ⟨P.act,fun i x => (debit P x x i,credit P x x i)⟩

def applied : System (Nat × Option X) X (Fin d) (Q × Q) where
  step a := (FreeLaw.lift P.act).act (FreeLaw.embed a)
  read i b := match b.2 with
    | none => (0,0)
    | some x => (lab P).read i x

theorem sector : FreeLaw.Joint (FreeLaw.lift P.act) ∧
    ∀ x w, run (applied P) w (FreeLaw.embed x) =
      FreeLaw.embed (run (lab P) w x) := by
  refine ⟨FreeLaw.liftJoint _,?_⟩
  intro x w
  induction w generalizing x with
  | nil => rfl
  | cons a w ih => exact ih (P.act a x)

theorem pooled (s : Scale Q) (a x : X) :
    Fits (total (credit P a x)) (total (debit P a x)) := by
  unfold credit debit
  rw [transpose s,plus s]
  exact s.left _ _

end UHM.StockPool
