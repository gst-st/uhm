import ActicaStockScale
import ActicaPersistentCuts
set_option autoImplicit false

/-! An operational bound on the information needed to answer every
withdrawal query on the parts of a *single* nonempty preparation.
No count of possible amounts is specified. -/
namespace UHM.StockCapacity
open StockScale
variable {Q : Type} [Zero Q] [Add Q]

def Records (b : Q) {Y : Type} (slots : List Y) (record : Q → Y) :=
  (∀ x, Fits x b → record x ∈ slots) ∧
  ∀ x y, Fits x b → Fits y b → record x = record y →
    ∀ u, Fits u b → (Fits u x ↔ Fits u y)

def Bounded (Q : Type) [Zero Q] [Add Q] :=
  ∃ b : Q, b ≠ 0 ∧ ∃ (Y : Type) (slots : List Y) (record : Q → Y), Records b slots record

variable (s : Scale Q)
include s

theorem separates {Y : Type} {slots : List Y} {record : Q → Y} {b x y : Q}
    (r : Records b slots record) (p : Fits x b) (q : Fits y b)
    (e : record x = record y) : x = y := by
  have both := r.2 _ _ p q e
  exact s.antisymm ((both x p).mp (s.refl x)) ((both y q).mpr (s.refl y))

/-- n+1 cumulative, non-destructive questions suffice to defeat a
proposed n-code bound if n copies of a positive portion fit. -/
theorem limit {Y : Type} {slots : List Y} {record : Q → Y} {b : Q}
    (r : Records b slots record) (u : Q) (p : u ≠ 0) :
    ¬ Fits (copies u slots.length) b := by
  intro fits
  let f := fun i => copies u (min i slots.length)
  have sub (i) : Fits (f i) b :=
    s.trans ((s.copies_order p _ _).mpr (Nat.min_le_right _ _)) fits
  obtain ⟨i,j,pos,le,same⟩ := PersistentCuts.collision (a := fun i => record (f i))
    slots (fun i => r.1 _ (sub i))
  have equal := s.copies_injective p (separates s r (sub i) (sub (i+j)) same)
  omega

theorem exactCapacity (test : SplitTest Q) : Bounded Q ↔ Discrete Q := by
  constructor
  · rintro ⟨b,p,_,slots,record,r⟩
    exact (s.packing_iff_discrete test).mp ⟨b,p,slots.length,limit s r⟩
  · intro d
    obtain ⟨b,p⟩ := s.live
    obtain ⟨xs,h⟩ := s.finite_intervals d b
    refine ⟨b,p,Q,xs,id,fun _ e => (h _).mpr e,?_⟩
    intro x y _ _ eq u _
    exact (congrArg (Fits u) eq).to_iff

theorem obstruction (fine : ArbitrarilyFine Q) : ¬ Bounded Q := by
  rintro ⟨b,p,_,slots,record,r⟩
  obtain ⟨u,pos,f⟩ := fine b p slots.length
  exact limit s r u pos f

end UHM.StockCapacity
