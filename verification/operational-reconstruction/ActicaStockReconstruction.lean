import ActicaStockDescent
set_option autoImplicit false

/-! All hypotheses are on unencoded actions, comparisons, transfers
and preparations. The conclusion uses the actual meter and selector
of the self-supply theorem. -/
namespace UHM.StockReconstruction
open StockScale StockCapacity StockPool StockReturn StockBasis StockEncoding
open TransferForest StockDescent ExistenceLaw SelfSupply
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.Autopoiema

variable {X Q : Type} [Zero Q] [Add Q] {d : Nat}
  (P : Trial X Q d) (V : X → Fin d → Q) (H : Mask d)

def Tests := ∀ x y, V x = V y →
  V (P.act x x) = V (P.act y y) ∧ P.loss x x = P.loss y y ∧
    ∀ i j, H i j = false → P.send x x i j = P.send y y i j

theorem encodedTests (C : Code Q) (h : Tests P V H) :
    Observable (encode C P) (level C V) H := by
  intro x y e
  have same : V x = V y := funext fun i => reflects C (congrFun e i)
  obtain ⟨next,loss,read⟩ := h x y same
  refine ⟨congrArg (fun v i => C.read (v i)) next,
    congrArg (fun v i => C.read (v i)) loss,fun i j b => congrArg C.read (read i j b)⟩

theorem assemble (s : Scale Q) (code : Nonempty (Code Q)) (l : Local P V)
    (tree : forest H = true) (obs : Tests P V H)
    (prepare : (Fin d → Q) → X) (hit : ∀ x, V (prepare (V x)) = V x) :
    ∃ C : Code Q, ∃ M : Meter d,
      Realizes (encode C P) (level C V) M ∧
      Checked (source (encode C P) (level C V)) M ∧
      ∀ x, selects (source (encode C P) (level C V)) x = true ↔
        ∃ K, K x ∧ Nonempty (SelfReproCert
          (Survivor.source (source (encode C P) (level C V)) K)) := by
  obtain ⟨C⟩ := code
  let prep := fun a : Stock d => prepare (fun i => copies C.unit (a i))
  have hit' (x : X) : level C V (prep (level C V x)) = level C V x := by
    have e : prep (level C V x) = prepare (V x) :=
      congrArg prepare (funext fun i => (C.exactRead (V x i)).symm)
    rw [e]
    exact congrArg (fun v i => C.read (v i)) (hit x)
  exact ⟨C,carry _ _ ((localIff C s P V).mp l) H tree (encodedTests P V H C obs) prep hit'⟩

theorem reconstruct [DecidableEq Q]
    (s : Scale Q) (split : SplitTest Q) (capacity : Bounded Q)
    (o : X) (ret : Returnable P o) (budget : Solvent P o (V o))
    (cal : ∀ x, ∃ w, run (lab P) w o = x ∧ ∀ i,
      spent P w o i + V x i = V o i + made P w o i)
    (tree : forest H = true) (obs : Tests P V H)
    (prepare : (Fin d → Q) → X) (hit : ∀ x, V (prepare (V x)) = V x) :
    ∃ C : Code Q, ∃ M : Meter d,
      Realizes (encode C P) (level C V) M ∧
      Checked (source (encode C P) (level C V)) M ∧
      ∀ x, selects (source (encode C P) (level C V)) x = true ↔
        ∃ K, K x ∧ Nonempty (SelfReproCert
          (Survivor.source (source (encode C P) (level C V)) K)) :=
  assemble P V H s (fromRecord s split capacity) ((criterion P o s ret cal).mp budget)
    tree obs prepare hit

/-- A non-returning merger can hide an arbitrary unrecorded residual.
Either the first command discards a unit or it keeps it. Every later
step is idle. A single unit covers every word, but the endpoint has
no consistent stock value. -/
def merger : Trial Bool Nat 1 where
  act _ _ := true
  send _ _ _ _ := 0
  loss a x _ := if !x && a then 1 else 0

theorem transient : Solvent merger false (fun _ => 1) ∧
    ¬ Returnable merger false ∧ ¬ ∃ V, Local merger V := by
  have stays (w : List Bool) : run (lab merger) w true = true := by
    induction w with
    | nil => rfl
    | cons _ _ ih => exact ih
  have none (w : List Bool) (i) : spent merger w true i = 0 := by
    induction w with
    | nil => rfl
    | cons a w ih =>
      change 0 + spent merger w true i = 0
      exact (Nat.zero_add _).trans ih
  refine ⟨?_,fun h => ?_,?_⟩
  · intro w a i
    have m : spent merger w false i + debit merger a (run (lab merger) w false) i ≤ 1 := by
      cases w with
      | nil => cases a <;> decide +revert
      | cons c w =>
        change debit merger c false i + spent merger w true i +
          debit merger a (run (lab merger) w true) i ≤ 1
        rw [none,stays]
        cases c <;> cases a <;> decide +revert
    exact Nat.exists_eq_add_of_le (Nat.le_trans m (Nat.le_add_right _ _))
  · obtain ⟨w,e⟩ := h true
    exact Bool.false_ne_true (e.symm.trans (stays w))
  · rintro ⟨W,l⟩
    have a : 0 + W true 0 = W false 0 + 0 := (l false false 0).2
    have b : 1 + W true 0 = W false 0 + 0 := (l true false 0).2
    omega

end UHM.StockReconstruction
