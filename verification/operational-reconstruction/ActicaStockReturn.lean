import ActicaStockPool
set_option autoImplicit false

/-! Repeating a closed program cannot leave any port in deficit
if every finite prefix can run on one fixed advance. Since receipts
are paired, not even a surplus at one port is possible. -/
namespace UHM.StockReturn
open StockScale StockPool MathFoundations.Autogeny.ActionObservation
variable {X Q : Type} [Zero Q] [Add Q] {d : Nat} (P : Trial X Q d)

def tally (f : X → X → Fin d → Q) : List X → X → Fin d → Q
  | [], _, _ => 0
  | a::w, x, i => f a x i + tally f w (P.act a x) i

abbrev spent := tally P (debit P)
abbrev made := tally P (credit P)

variable (o : X) (B : Fin d → Q)

/-- Independent data for this test are just debits, receipts and a
single initial allowance. No on-board state variable is postulated. -/
def Solvent := ∀ (w : List X) a i,
  Fits (spent P w o i + debit P a (run (lab P) w o) i) (B i + made P w o i)

def Closed := ∀ (w : List X), run (lab P) w o = o → spent P w o = made P w o

theorem appendRun (x : X) (u v : List X) :
    run (lab P) (u++v) x = run (lab P) v (run (lab P) u x) := by
  induction u generalizing x with
  | nil => rfl
  | cons a u ih => exact ih (P.act a x)

variable (s : Scale Q)
include s

theorem join (f : X → X → Fin d → Q) (x : X) (u v : List X) (i : Fin d) :
    tally P f (u++v) x i = tally P f u x i + tally P f v (run (lab P) u x) i := by
  induction u generalizing x with
  | nil => exact (s.empty _).symm
  | cons a u ih =>
    rw [List.cons_append,tally,ih,tally,s.assoc]
    rfl

theorem pooledWord (w : List X) (x : X) :
    Fits (total (made P w x)) (total (spent P w x)) := by
  induction w generalizing x with
  | nil => exact s.refl _
  | cons a w ih =>
    change Fits (total fun i => credit P a x i + made P w (P.act a x) i)
      (total fun i => debit P a x i + spent P w (P.act a x) i)
    rw [plus s,plus s]
    exact s.add (pooled P s a x) (ih _)

theorem covered (h : Solvent P o B) (w : List X) (i : Fin d) :
    Fits (spent P w o i) (B i + made P w o i) :=
  s.trans (s.left _ _) (h w o i)

theorem repeatWord (w : List X) (returns : run (lab P) w o = o) (n : Nat) :
    ∃ v : List X, ∀ (f : X → X → Fin d → Q) i,
      tally P f v o i = copies (tally P f w o i) n := by
  induction n with
  | zero => exact ⟨[],fun _ _ => rfl⟩
  | succ n ih =>
    obtain ⟨v,l⟩ := ih
    exact ⟨w++v,fun f i => by rw [join P s,returns,l,copies]⟩

theorem closes (h : Solvent P o B) : Closed P o := by
  intro w loop
  refine rigid s (fun i => noDebt s _ _ (B i) ?_) (pooledWord P s w o)
  intro n
  obtain ⟨v,l⟩ := repeatWord P o s w loop n
  have a := covered P o B s h v i
  unfold made spent at a ⊢
  rwa [l,l] at a

/-- Parallel histories need not be invertible. A common continuation
back to the reference preparation suffices. -/
theorem merge (h : Closed P o) (u v r : List X)
    (same : run (lab P) u o = run (lab P) v o)
    (back : run (lab P) r (run (lab P) v o) = o) (i : Fin d) :
    spent P u o i + made P v o i = spent P v o i + made P u o i := by
  have a := congrFun (h (u++r) (by rw [appendRun,same,back])) i
  have b := congrFun (h (v++r) (by rw [appendRun,back])) i
  unfold made spent at a b
  rw [join P s,join P s,same] at a
  rw [join P s,join P s] at b
  have exchange (t x y j : Q) (p : x+t = y+j) (z : Q) : t+(x+z) = j+(y+z) := by
    rw [← s.assoc, s.comm t x,p,s.comm y j,s.assoc]
  apply s.cancel (tally P (debit P) r (run (lab P) v o) i)
  unfold spent made
  rw [exchange _ _ _ _ a,exchange _ _ _ _ b,s.comm (tally P (credit P) u o i)]

end UHM.StockReturn
