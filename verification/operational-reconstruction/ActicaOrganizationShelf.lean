import ActicaOrganizationReturn
set_option autoImplicit false

/-! Only materialize operations that the line can already perform.
The sweep bounds a complete route test. No type equality enters it. -/
namespace UHM.Organization
open ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {t : X}
  {p d : X × X} {ps qs : Path X} {n m : Nat}

def offers (L : X → X → X) (lamp : X → Bool) (t : X) (ps : Path X) (n : Nat)
    (p : X × X) : Bool := knows L lamp t (layer L lamp t ps n) [p]

theorem offer (b : Bench L lamp t) (ps : Path X) (n : Nat) (p : X × X) :
    offers L lamp t ps n p = true ↔ WithinSteps L t ps n (effect L p t) := by
  rw [offers,recognized b]
  constructor
  · rintro ⟨w,m,e⟩
    exact ⟨w,(actual m).1,(actual m).2,e⟩
  rintro ⟨w,l,k,g⟩
  obtain ⟨v,m,e⟩ := exhaustive b l k
  exact ⟨v,m,e.trans g⟩

theorem whole (b : Bench L lamp t) (all : Visits L d t)
    (clock : Period L d m) (ps : Path X) :
    closed L lamp t ps (layer L lamp t ps m) = true := by
  apply terminates b
  intro xs nd _
  let ys := (List.range m).map (run L d t)
  have sub : xs ⊆ ys := by
    intro x _
    obtain ⟨i,rfl⟩ := all x
    exact List.mem_map.mpr ⟨i%m,List.mem_range.mpr (Nat.mod_lt _ clock.pos),
      (clock.reduce t i).symm⟩
  have lim := OperationalNetwork.ChangeSpectrum.Gap.subsetLength nd sub
  simp only [ys,List.length_map,List.length_range] at lim
  exact Nat.le.step lim

theorem enough (b : Bench L lamp t) (h : Flat L) (all : Visits L d t)
    (clock : Period L d m) (ps : Path X) (p : X × X) :
    offers L lamp t ps m p = true ↔ ∃ w, Legal ps w ∧ play L w = effect L p := by
  exact ((audit b h all (whole b all clock ps) p).trans
    (unchanged h all p ps)).trans (synthesizes h all)

def shelf (L : X → X → X) (lamp : X → Bool) (t : X) (d : X × X)
    (m : Nat) (ps : Path X) (spare : X × X) :=
  let ws := layer L lamp t ps m
  let scan := (List.range m).map fun i => store L spare t (run L d t i) i
  scan.filter fun p => knows L lamp t ws [p]

theorem indexed [DecidableEq X] {a c : X} (e : Encounter L a c)
    (g : OrbitSupport.Chain L a c) (span : e.frame.Spans a)
    (b : Bench L lamp t) (clock : Period L (a,c) m) (ps : Path X) (spare p : X × X) :
    (∃ q ∈ shelf L lamp t (a,c) m ps spare, effect L p = effect L q) ↔
    ∃ w, Legal ps w ∧ play L w = effect L p := by
  have cert := enough b (flat e g.faithful span) (visits e g.faithful span t) clock ps
  constructor
  · rintro ⟨q,h,same⟩
    rw [same]
    exact (cert q).mp (List.mem_filter.mp h).2
  intro ok
  obtain ⟨_,f,s⟩ := successor e g span t
  obtain ⟨i,hit⟩ := visits f g.faithful s t (effect L p t)
  let q := store L spare t (run L (a,c) t (i%m)) (i%m)
  have same : effect L p = effect L q := by
    dsimp only [q]
    rw [kept g.law,← clock.reduce]
    apply (determined e g.faithful span _ _ t).mp
    exact hit.symm.trans (track e g span (a,c) t t i).symm
  exact ⟨q,List.mem_filter.mpr ⟨List.mem_map.mpr ⟨i%m,
    List.mem_range.mpr (Nat.mod_lt _ clock.pos),rfl⟩,(cert q).mpr (same ▸ ok)⟩,same⟩

end UHM.Organization
