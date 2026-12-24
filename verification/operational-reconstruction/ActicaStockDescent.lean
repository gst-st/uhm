import ActicaStockEncoding
import ActicaFormation
set_option autoImplicit false

/-! What must be predictable for a meter to exist? Only the actual
diagonal action is used by the persistence test. Measurement of other
actions can be used to calibrate the stock during preparation. -/
namespace UHM.StockDescent
open StockPool StockBasis TransferForest ExistenceLaw SelfSupply
open MathFoundations.Autogeny.Autopoiema
variable {X : Type} {d : Nat} (P : Trial X Nat d) (V : X → Stock d)

def source : Source X d := ⟨P.act,V⟩

def Factors := ∀ x y, V x = V y →
  P.send x x = P.send y y ∧ P.loss x x = P.loss y y

def Observable (H : Mask d) := ∀ x y, V x = V y →
  V (P.act x x) = V (P.act y y) ∧ P.loss x x = P.loss y y ∧
  Seen H (P.send x x) (P.send y y)

theorem cleanNet (l : Local P V) (x y : X) (eq : V x = V y)
    (loss : P.loss x x = P.loss y y) :
    V (P.act x x) = V (P.act y y) ↔ Net (P.send x x) (P.send y y) := by
  have atPort (i : Fin d) :
      V (P.act x x) i = V (P.act y y) i ↔
      out (P.send x x) i + into (P.send y y) i =
      out (P.send y y) i + into (P.send x x) i := by
    have h (z) : out (P.send z z) i + P.loss z z i + V (P.act z z) i =
        V z i + into (P.send z z) i := (l z z i).2
    have a := h x
    rw [eq,loss] at a
    have b := h y
    constructor <;> intro <;> omega
  exact ⟨fun e i => (atPort i).mp (congrFun e i),fun n => funext fun i => (atPort i).mpr (n i)⟩

theorem sensors (l : Local P V) (H : Mask d) (tree : forest H = true) :
    Factors P V ↔ Observable P V H := by
  constructor
  · intro f x y eq
    obtain ⟨routes,loss⟩ := f x y eq
    refine ⟨(cleanNet P V l x y eq loss).mpr ?_,loss,?_⟩
    · rw [routes]
      exact fun _ => rfl
    · rw [routes]
      exact fun _ _ _ => rfl
  · intro test x y eq
    obtain ⟨next,loss,e⟩ := test x y eq
    exact ⟨determines H tree ((cleanNet P V l x y eq loss).mp next) e,loss⟩

/-- A concrete implementation requires one way of preparing each
attainable reading. Its values elsewhere have no empirical meaning. -/
def Realizes (M : Meter d) :=
  ∀ x, M.move (V x) = P.send x x ∧ M.leak (V x) = P.loss x x

theorem meter (prep : Stock d → X) (hit : ∀ x, V (prep (V x)) = V x) :
    (∃ M, Realizes P V M) ↔ Factors P V := by
  constructor
  · rintro ⟨M,h⟩ x y eq
    rw [← (h x).1,← (h x).2,eq]
    exact h y
  · intro f
    exact ⟨⟨fun v => P.send (prep v) (prep v), fun v => P.loss (prep v) (prep v)⟩,
      fun x => f _ _ (hit x)⟩

theorem checked (l : Local P V) {M : Meter d} (f : Realizes P V M) :
    Checked (source P V) M := by
  have e (x : X) (i : Fin d) :
      entry M ((source P V).read x) i = ⟨debit P x x i,credit P x x i⟩ := by
    change entry M (V x) i = _
    rw [entry,(f x).1,(f x).2]
    rfl
  constructor
  · intro x i
    rw [e]
    obtain ⟨r,b⟩ := (l x x i).1
    exact Nat.le.intro b.symm
  · intro x i
    rw [e,Nat.add_comm]
    exact (l x x i).2

theorem carry (l : Local P V) (H : Mask d) (tree : forest H = true)
    (obs : Observable P V H) (prep : Stock d → X) (hit : ∀ x, V (prep (V x)) = V x) :
    ∃ M, Realizes P V M ∧ Checked (source P V) M ∧
      ∀ x, selects (source P V) x = true ↔
      ∃ K, K x ∧ Nonempty (SelfReproCert (Survivor.source (source P V) K)) := by
  obtain ⟨M,f⟩ := (meter P V prep hit).mpr ((sensors P V l H tree).mpr obs)
  have h := checked P V l f
  exact ⟨M,f,h,Survivor.exactClass _ (Formation.determined _ M h) M h⟩

end UHM.StockDescent
