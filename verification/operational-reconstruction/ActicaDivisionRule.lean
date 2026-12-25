import ActicaNecessityReturn
import ActicaStockPool
set_option autoImplicit false

/-! Symmetric scoring of an ordered pair of shares. The same test is
used after exchanging ports. Composition only pools victories on one
side. No probability distribution on the available cuts is used. -/
namespace UHM.DivisionRule
open StockScale Necessity
variable {Q : Type} [Zero Q] [Add Q]

structure Verdict (W : Q → Q → Prop) : Prop where
  exclusive : ∀ x y, W x y → W y x → False
  responds : ∀ x y, x ≠ y → W x y ∨ W y x
  occupied : ∀ x y, W x y → x ≠ 0

def Pools (W : Q → Q → Prop) :=
  ∀ x y u v, W x y → W u v → W (x+u) (y+v)

/-- The only parallel trials needed to exclude a reversed verdict
are additions of a successful unopposed signal to the winning side. -/
def Unopposed (W : Q → Q → Prop) :=
  ∀ x y d, W x y → W d 0 → W (x+d) y

def Strict (x y : Q) := ¬ Fits x y

variable (s : Scale Q) {W : Q → Q → Prop} {x y : Q}

omit [Add Q] in
theorem solo (h : Verdict W) (p : x ≠ 0) : W x 0 :=
  (h.responds x 0 p).resolve_right (fun e => h.occupied _ _ e rfl)

include s

theorem residue (h : Strict x y) : ∃ r, r ≠ 0 ∧ x = y+r := by
  obtain ⟨r,e⟩ := (s.compare x y).resolve_left h
  refine ⟨r,?_,e⟩
  intro a
  rw [a,s.rightEmpty] at e
  exact h (e.symm ▸ s.refl _)

theorem greater {r : Q} (p : r ≠ 0) : Strict (x+r) x := by
  rintro ⟨t,e⟩
  exact s.positive p t
    (s.cancel x _ _ (((s.assoc _ _ _).symm.trans e.symm).trans (s.rightEmpty x).symm))

theorem consistent : Verdict (Strict (Q:=Q)) := by
  refine ⟨fun x y a b => b ((s.compare x y).resolve_left a),?_,?_⟩
  · intro x y ne
    rcases s.compare y x with ⟨d,e⟩|⟨d,e⟩
    · have p : d ≠ 0 := fun z => ne (by rw [e,z,s.rightEmpty])
      exact .inl (e.symm ▸ greater s p)
    have p : d ≠ 0 := fun z => ne (by rw [e,z,s.rightEmpty])
    exact .inr (e.symm ▸ greater s p)
  rintro _ y f rfl
  exact f ⟨y,(s.empty y).symm⟩

theorem pooled : Pools (Strict (Q:=Q)) := by
  intro x y u v h k
  obtain ⟨r,p,rfl⟩ := residue s h
  obtain ⟨t,_,rfl⟩ := residue s k
  rw [StockPool.cross s]
  exact greater s (s.positive p _)

theorem isolate (p : Pools W) : Unopposed W := by
  intro x y d h k
  have v := p x y d 0 h k
  rwa [s.rightEmpty] at v

theorem sound (h : Verdict W) (p : Unopposed W) (w : W x y) : Strict x y := by
  rintro ⟨d,e⟩
  rcases s.zeroTest d with rfl|dpos
  · rw [s.rightEmpty] at e
    subst y
    exact h.exclusive _ _ w w
  have tie := p x y d w (solo h dpos)
  rw [← e] at tie
  exact h.exclusive _ _ tie tie

theorem forced (h : Verdict W) (p : Unopposed W) (x y : Q) :
    W x y ↔ Strict x y := by
  refine ⟨sound s h p,fun g => ?_⟩
  have ne : x ≠ y := fun e => g (e ▸ s.refl _)
  exact (h.responds x y ne).resolve_right
    (fun k => sound s h p k ((s.compare x y).resolve_left g))

theorem characterization :
    (Verdict W ∧ Unopposed W) ↔ W = Strict := by
  constructor
  · rintro ⟨h,p⟩
    funext x y
    exact propext (forced s h p x y)
  rintro rfl
  exact ⟨consistent s,isolate s (pooled s)⟩

theorem fullComposition (h : Verdict W) : Unopposed W ↔ Pools W := by
  refine ⟨fun p => ?_,isolate s⟩
  rw [(characterization s).mp ⟨h,p⟩]
  exact pooled s

/-- The retained amount is observed before any destructive comparison.
Access to the complement is not part of the receiver's state. -/
def Recorded (cut : Q → Q → Prop) (W : Q → Q → Prop) (z : Q) :=
  ∃ r, cut z r ∧ W z r

theorem band (h : Verdict W) (p : Unopposed W) (c z : Q)
    (cut : Q → Q → Prop) (access : ∀ x y, cut x y ↔ x+y = c+c) :
    Recorded cut W z ↔ Band c c z := by
  rw [NecessityReturn.division s]
  exact ⟨fun ⟨r,m,v⟩ => ⟨r,((access z r).mp m).symm,(forced s h p z r).mp v⟩,
    fun ⟨r,e,v⟩ => ⟨r,(access z r).mpr e.symm,(forced s h p z r).mpr v⟩⟩

end UHM.DivisionRule
