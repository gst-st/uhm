import ActicaContactCuts
set_option autoImplicit false

namespace UHM.ContactCuts
open CarrierNeed OperationalNetwork.Inquiry Threshold
open ReciprocalChoice (Fires lookup)

/-- Agreement on labelled carriers, without stipulating a level, a
period, a successful direction or even equal final values. -/
def Forgets (F : Table) :=
  ∃ t x y, 0 < t ∧ Path F 0 0 t x y ∧
    ∀ u v, Path F 0 0 t u v → u = x ∧ v = y

theorem first (F : Table) {t x y : Nat} (h : Path F 0 0 t x y)
    (pos : 0 < t) : F 0 0 := by
  induction h with
  | start => exact False.elim (Nat.lt_irrefl _ pos)
  | @left n i j prev ok ih | @right n i j prev ok ih =>
    cases n with
    | zero => cases prev; exact ok
    | succ => exact ih (Nat.zero_lt_succ _)

theorem meetingCriterion (F : Table) (live : ∀ i j, j ≤ i → F i j)
    (lower : ∀ i j k, F i j → k ≤ j → F i k) :
    Forgets F ↔ ∃ K, 0 < K ∧ ClosedAt F 0 K := by
  constructor
  · rintro ⟨t,x,y,pos,h,all⟩
    have eq := (all _ _ (exchange h)).1
    obtain ⟨_,_,sum⟩ := count h
    subst y
    refine ⟨x,by omega,(barrier live lower (Nat.le_refl _) (Nat.zero_le x)).mp ?_⟩
    rwa [show 2*x-0-0 = t by omega]
  rintro ⟨K,pos,cut⟩
  exact ⟨2*K-0-0,K,K,by omega,meet live (Nat.le_refl 0) (Nat.zero_le K),
    (barrier live lower (Nat.le_refl _) (Nat.zero_le K)).mpr cut⟩

theorem unique (p : Int → Int)
    (hom : Covariance.Respects (Selective.table p) (shift 1)) :
    Forgets (Fires p) ↔ p 0 = 1 := by
  have row (i j : Nat) : Fires p i j ↔ (j:Int) < i + p 0 := by
    rw [lookup,(Selective.full p).mp hom]
  have lower (i j k : Nat) (h : Fires p i j) (le : k ≤ j) : Fires p i k :=
    (row _ _).mpr (by have := (row _ _).mp h; omega)
  have live (pos : 0 < p 0) (i j : Nat) (le : j ≤ i) : Fires p i j :=
    (row _ _).mpr (by omega)
  constructor
  · intro erase
    have pos : 0 < p 0 := by
      obtain ⟨_,_,_,t,h,_⟩ := erase
      have := (row _ _).mp (first _ h t)
      omega
    obtain ⟨K,k,cut⟩ := (meetingCriterion _ (live pos) lower).mp erase
    have := cut (K-1) (Nat.zero_le _) (by omega)
    rw [row] at this
    omega
  intro eq
  refine (meetingCriterion _ (live (by omega)) lower).mpr ⟨1,by decide,?_⟩
  intro i _ lt
  rw [row]
  omega

theorem law (p : Int → Int)
    (hom : Covariance.Respects (Selective.table p) (shift 1)) :
    Forgets (Fires p) ↔ UnitLaw (Fires p) := by
  rw [unique p hom]
  constructor
  · intro eq i j
    rw [lookup,(Selective.full p).mp hom,eq]
    exact ⟨fun _ => by omega,fun _ => by omega⟩
  intro unit
  have d := (unit 0 0).mpr (Nat.le_refl _)
  have n : ¬Fires p 0 1 := fun h => Nat.not_succ_le_self _ ((unit 0 1).mp h)
  have low : (0:Int) < p 0 := (lookup _ _ _).mp d
  have high : ¬ (1:Int) < p 0 := fun h => n ((lookup _ _ _).mpr h)
  omega

/-- An inhomogeneous table with arbitrarily high, nonconsecutive
meeting levels. Every even row can move the next higher carrier. -/
def paired (i : Int) := 2*(i/2+1)

theorem sparse (a K : Nat) (lt : a < K) :
    ClosedAt (Fires paired) a K ↔ K % 2 = 0 := by
  constructor
  · intro cut
    have := cut (K-1) (by omega) (by omega)
    rw [lookup] at this
    unfold paired at this
    omega
  intro even i _ ik
  rw [lookup]
  unfold paired
  omega

end UHM.ContactCuts
