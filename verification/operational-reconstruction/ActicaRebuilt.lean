import ActicaSurvivor
set_option autoImplicit false

/-! The target of this test is a measured mode of operation. Its
initial phase is taken from the actual selection algorithm. A different
seed y may reproduce that mode with less immobilized stock. -/
namespace UHM.Rebuilt
open ExistenceLaw Regeneration SelfSupply StockWord
variable {d : Nat} {X : Type} (P : Source X d) (M : Meter d) (x y : X)

theorem inheritsMotion (c : Complete P) (h : Checked P M)
    (s : selects P x = true) (first : Matches P M x y 0) : selects P y = true := by
  have nx := closed P x (account P M x h)
  have ny := closed P y (account P M y h)
  have ne := (allSteps P x c).mp ((selection P x c nx).mp s) (start P x)
  apply (selection P y c ny).mpr
  intro n
  refine ⟨n*span P x,Nat.le_mul_of_pos_right n (positive P x),?_⟩
  intro fixed
  apply ne
  obtain ⟨e,b⟩ := (forever P M x c h y).mp first n 0 (positive P x)
  simp only [Nat.add_zero] at e b
  funext i
  have eq : entry M (stock P y (n*span P x)) i = entry M (stock P x (start P x)) i := by
    simp only [entry,e,b]
  have law (z : X) (k : Nat) :
      stock P z (k+1) i + (entry M (stock P z k) i).take =
      stock P z k i + (entry M (stock P z k) i).give := h.balance _ _
  have moved := law y (n*span P x)
  rw [eq,← fixed] at moved
  have orig := law x (start P x)
  omega

theorem resetAt (c : Complete P) (h : Checked P M) (first : Matches P M x y 0)
    (k : Nat) : stock P y (k*span P x) = P.read y := by
  induction k with
  | zero => rw [Nat.zero_mul]; rfl
  | succ k ih =>
    have eq := transport P y c (replay P M x h first).1 (k*span P x)
    rw [Nat.zero_add] at eq
    rw [Nat.succ_mul,Nat.add_comm,← eq,ih]

/-- No inherited unit in any counted port can have remained there
untouched throughout each lap. Different ports can empty at different
contacts. This does not require new matter or replacement of an
unmeasured catalyst. -/
def Regenerates := Persists P y ∧ ∀ k,
  Matches P M x y (k*span P x) ∧ stock P y (k*span P x) = P.read y ∧
  ∀ i, Exhausts (word P M y i (k*span P x) (span P x)) (P.read y i) (P.read y i)

theorem criterion (c : Complete P) (h : Checked P M) (s : selects P x = true) :
    Regenerates P M x y ↔ P.read y = need P M x ∧ Matches P M x y 0 := by
  constructor
  · rintro ⟨_,all⟩
    have atZero := all 0
    rw [Nat.zero_mul] at atZero
    exact ⟨(replacement P M x h atZero.1).mpr atZero.2.2,atZero.1⟩
  · rintro ⟨minimum,first⟩
    have sel := inheritsMotion P M x y c h s first
    refine ⟨(selection P y c (closed P y (account P M y h))).mp sel,?_⟩
    intro k
    have next := (forever P M x c h y).mp first k
    refine ⟨next,resetAt P M x y c h first k,fun i => ?_⟩
    have cut := (replacement P M x h first).mp minimum i
    rwa [sameWord P M x next,← sameWord P M x first]

/-- All inherited stock is actually drawn upon on the original
recurring trajectory precisely at this boundary. -/
theorem original (c : Complete P) (h : Checked P M) (s : selects P x = true) :
    Regenerates P M x (state P x (start P x)) ↔ stock P x (start P x) = need P M x := by
  rw [criterion P M x _ c h s]
  refine ⟨And.left,fun e => ⟨e,?_⟩⟩
  intro t _
  simp only [Same,stock,Nat.zero_add,shift P x (start P x),and_self]

end UHM.Rebuilt
