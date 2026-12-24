import ActicaAccessLaw
import ActicaAccessProbe
import ActicaStockReconstruction
set_option autoImplicit false

/-! The selected self-application is the existing Autogeny test. The
calibration path need only reach a preparation with the same responses
to all future commands. No assertion that arbitrary stocks or routes
are observable is made. -/
namespace UHM.AccessReconstruction
open StockScale StockPool StockReturn StockBasis StockEncoding StockReconstruction
open TransferForest StockDescent ExistenceLaw SelfSupply AccessLoop AccessTour
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open MathFoundations.Autogeny.Autopoiema

variable {X Q : Type} [Zero Q] [Add Q] {d : Nat} (P : Trial X Q d) (o : X)
  (V : X → Fin d → Q)

def Calibration := ∀ x, ∃ w, Same P (run (lab P) w o) x ∧ ∀ i,
  spent P w o i + V x i = V o i + made P w o i

theorem localLaw (law : AccessLaw.Law P o (V o)) (cal : Calibration P o V) :
    Local P V := by
  intro a x i
  obtain ⟨u,e,l⟩ := cal x
  obtain ⟨v,f,r⟩ := cal (P.act a x)
  have next : atWord (panel P) o v = push (panel P) o a (atWord (panel P) o u) := by
    change atWord (panel P) o v = atWord (panel P) o (u++[a])
    rw [AccessProfile.same,runPanel,runPanel,appendRun]
    exact equivalent_trans _ f (equivalent_symm _ (equivalent_step _ e a))
  have h := law.2 _ i a (V x i) (V (P.act a x) i) ⟨u,rfl,l i⟩ ⟨v,next,r i⟩
  change Fits (debit P a (run (panel P) u o) i) (V x i) ∧
    debit P a (run (panel P) u o) i + V (P.act a x) i =
    V x i + credit P a (run (panel P) u o) i at h
  rw [runPanel,(reading P e a i).1,(reading P e a i).2] at h
  exact h

theorem reconstruct [DecidableEq Q] (s : Scale Q)
    (b : Q) (pos : b ≠ 0) (menu : List Q) (positive : ∀ u ∈ menu, u ≠ 0)
    (live : AccessProbe.Live (· ∈ menu) b)
    (xs : List (Reach (panel P) o)) (cover : AccessProfile.Covers (panel P) o xs)
    (tour : Tour (ReachReturn.classes (panel P) o) (atWord (panel P) o []))
    (roots : RootChecks o P (xs.length + xs.length)) (draw : Short P o xs.length (V o))
    (cal : Calibration P o V)
    (H : Mask d) (tree : forest H = true) (obs : Tests P V H)
    (prepare : (Fin d → Q) → X) (hit : ∀ x, V (prepare (V x)) = V x) :
    ∃ C : Code Q, ∃ M : Meter d,
      Realizes (encode C P) (level C V) M ∧
      Checked (source (encode C P) (level C V)) M ∧
      ∀ x, selects (source (encode C P) (level C V)) x = true ↔
        ∃ K, K x ∧ Nonempty (SelfReproCert
          (Survivor.source (source (encode C P) (level C V)) K)) := by
  have disc := (AccessProbe.finiteIff b s pos).mp
    ⟨menu,positive,(AccessProbe.liveIff _ _ s).mp live⟩
  have back := returns _ _ tour
  have paid := (rooted o P s xs cover back (V o)).mpr ⟨roots,draw⟩
  have law := (AccessLaw.criterion P o _ s back).mp paid
  exact assemble P V H s (fromDiscrete disc) (localLaw P o V law cal) tree obs prepare hit

end UHM.AccessReconstruction
