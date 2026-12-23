import ActicaPhaseWord
set_option autoImplicit false

/-! One physical contact, at two wirings. A parallel pair of contacts
compares pulses; a single contact acts inside one pulse. Reversing
its input order leaves the charged preparation unchanged. -/
namespace UHM.PhaseFrame
open ContactAlgebra BornChannel PhaseMeter PhaseWord
open OperationalNetwork.SevenReadout (G sq)
variable {X : Type} (C : Contact X) (p : X) (r : X × X → Int)

def reading (z : G) := r (send C p z)
def load (u v : X × X) :=
  let q := parallel C u v
  r q.1 + r q.2

local notation "W" => reading C p r

def Balance (m n : Int) : Prop := 0 < n ∧ W ⟨0,0⟩ = 0 ∧ 0 < W unit ∧
  Buffered (m*(W unit + W ⟨0,0⟩)) (n*load C r (send C p unit) (send C p ⟨0,0⟩)) ∧
  ∀ z i, Buffered (m*(W z + W (axis i))) (n*load C r (send C p z) (send C p (axis i)))

/-- i is the charged input. j is its destination under direct or
crossed wiring. There is no assumption of equal readings. -/
def Address (m n : Int) : Prop := ∀ i j,
  Passive (m*W (axis i)) (n*r (C.mix (send C p (axis j))))

def Calibrated := ∃ m n, Balance C p r m n ∧ Address C p r m n

theorem externalLoad (u v : G) :
    load C r (send C p u) (send C p v) = W (plus u v) + W (minus u v) := by
  unfold load
  rw [route]
  rfl

theorem reduce {m n : Int} (h : Balance C p r m n) : m = n+n ∧ Lines W ∧ Sweep W := by
  obtain ⟨hn,dark,pos,ref,s⟩ := h
  rw [externalLoad] at ref
  change Buffered _ (n*(W unit + W unit)) at ref
  have g := gain W dark pos ref
  simp only [externalLoad] at s
  refine ⟨g,?_,m,n,hn,ref,fun z => s z false⟩
  intro z i
  have e := (noLeak _ _).mp (s z i)
  rw [g,Int.add_mul,← Int.mul_add] at e
  have a := Int.eq_of_mul_eq_mul_left (Int.ne_of_gt hn) e
  rw [← a]
  omega

theorem addresses {m n : Int} (hn : 0 < n) (g : m = n+n) :
    Address C p r m n ↔ Checks W := by
  unfold Address
  simp only [PhaseWord.fold,budget,g,Int.add_mul,← Int.mul_add]
  exact ⟨fun h i j => Int.le_of_mul_le_mul_left (h i j) hn,
    fun h i j => Int.mul_le_mul_of_nonneg_left (h i j) (Int.le_of_lt hn)⟩

theorem tests (h : Calibrated C p r) : Tests W := by
  obtain ⟨m,n,b,a⟩ := h
  obtain ⟨g,s,t⟩ := reduce C p r b
  exact ⟨b.2.1,b.2.2.1,(criterion W b.2.1 s).mp ((addresses C p r b.1 g).mp a),t⟩

theorem exactTest : Calibrated C p r ↔ ∃ c : Int, 0 < c ∧ ∀ z, W z = c * sq z := by
  constructor
  · exact fun h => (characterization W).mp (tests C p r h)
  · rintro ⟨c,pos,e⟩
    have eq : W = diagonal c c := funext fun z => by rw [e]; simp [diagonal,sq,Int.mul_add]
    have t := (characterization W).mpr ⟨c,pos,e⟩
    have b : Balance C p r 2 1 := by
      refine ⟨by decide,t.1,t.2.1,?_,?_⟩
      · rw [externalLoad,eq,Int.one_mul]
        exact twoPort c c unit ⟨0,0⟩
      · intro z i
        rw [externalLoad,eq,Int.one_mul]
        exact twoPort c c z (axis i)
    exact ⟨2,1,b,(addresses C p r b.1 rfl).mpr
      ((criterion W t.1 (reduce C p r b).2.1).mpr t.2.2.1)⟩

theorem invariant (h : Calibrated C p r) (z : G) :
    r (C.spin (send C p z).1 (send C p z).2) = r (send C p z) := by
  rw [word]
  exact (tests C p r h).2.2.1 z

/-- Only the generated part has to be torsion free. Even the external
balance without passive addressing already rules out a periodic pulse. -/
theorem faithful {m n : Int} (b : Balance C p r m n) (x y : Int)
    (e : multiples C p x = multiples C p y) : x = y := by
  have t : send C p ⟨x-y,0⟩ = send C p ⟨0,0⟩ := by
    refine Prod.ext ?_ rfl
    change multiples C p (x-y) = multiples C p 0
    rw [← low,e,C.dark,zero]
  have f : W ⟨x-y,0⟩ = 0 := (congrArg r t).trans b.2.1
  rw [classify W b.2.1 (reduce C p r b).2.1] at f
  simp only [form,Int.mul_zero,Int.add_zero] at f
  rcases Int.mul_eq_zero.mp f with g | g
  · exact False.elim ((Int.ne_of_gt b.2.2.1) g)
  · rcases Int.mul_eq_zero.mp g with a|a <;> omega

theorem distinct (h : Calibrated C p r) (x y : G) (e : send C p x = send C p y) : x = y := by
  obtain ⟨_,_,b,_⟩ := h
  have a := faithful C p r b x.re y.re (congrArg Prod.fst e)
  have f := faithful C p r b x.im y.im (congrArg Prod.snd e)
  exact congr (congrArg G.mk a) f

/-- The quarter turn on a nonzero prepared pulse cannot collapse
to an involution, even if the ambient group contains such pulses. -/
theorem fullTurn (h : Calibrated C p r) (z : G)
    (e : send C p (turn (turn z)) = send C p z) : z = ⟨0,0⟩ := by
  have f := distinct C p r h _ _ e
  obtain ⟨x,y⟩ := z
  have a : -x = x := congrArg G.re f
  have b : -y = y := congrArg G.im f
  rw [show x = 0 by omega, show y = 0 by omega]

end UHM.PhaseFrame
