import ActicaDivisionDevice
set_option autoImplicit false

/-! A winner's value does not identify its port. Separating the two
orientations of every strict cut requires smaller transfers that a
complete set of unlabelled readings can do without. -/
namespace UHM.ReceiverSmall
open StockScale Necessity DivisionAccess DivisionRule DivisionContact DivisionProbe DivisionDevice
variable {Q : Type} [Zero Q] [Add Q] {G : Q → Prop} {c u : Q}

private theorem zero : Generated G (0 : Q) :=
  ⟨[],fun _ h => False.elim (List.not_mem_nil h),rfl⟩

variable (s : Scale Q)
include s

private theorem below (lt : ¬ Fits c u) :
    ∃ z, z+u = c+c ∧ Strict z u := by
  obtain ⟨d,_,e⟩ := residue s lt
  exact ⟨c+d,by rw [s.assoc,s.comm d,← e],fun h => lt (s.trans (s.left _ _) h)⟩

theorem cut (gen : Generated G c) (small : Generated G u) (pos : u ≠ 0)
    (lt : ¬ Fits c u) : ∃ z, Probe G c z ∧ ¬ Fits (c+c) z := by
  obtain ⟨z,sum,win⟩ := below s lt
  obtain ⟨w,menu,word⟩ := gen
  refine ⟨z,⟨z,u,realize _ _ _ s sum small,w,menu,word,?_⟩,?_⟩
  · exact (result s sum word z).mpr (.inl ⟨win,rfl⟩)
  rw [← sum]
  exact greater s pos

theorem calibrated (gen : Generated G c) : Probe G c (c+c) := by
  have path : Reach G false (c+c) c c := realize _ _ _ s rfl gen
  rw [agreement s path]
  exact ⟨c,c,path,.inr (.inr ⟨rfl,rfl⟩)⟩

/-- Includes both ways an exceptional transfer can be exposed.
A transferred winner is just as observable as a retained winner. -/
theorem threshold (gen : Generated G c) :
    (∀ z, Probe G c z → z = c+c) ↔
      ∀ u, Generated G u → Fits u (c+c) → u = 0 ∨ u = c ∨ u = c+c := by
  constructor
  · rintro only y gy ⟨x,h⟩
    have sum : x+y = c+c := (s.comm _ _).trans h.symm
    obtain ⟨w,menu,word⟩ := gen
    obtain ⟨z,out⟩ := total s sum word
    have e := only z ⟨x,y,realize _ _ _ s sum gy,w,menu,word,out⟩
    rcases (result s sum word z).mp out with ⟨_,rfl⟩|⟨_,rfl⟩|⟨rfl,_⟩
    · exact .inl (s.cancel _ _ _ (sum.trans (e.symm.trans (s.rightEmpty _).symm)))
    · exact .inr (.inr e)
    have a := (pays s word x).mp ((tie s sum word).mpr rfl).1
    have b : Fits (c+x) (c+c) := sum ▸ s.add a (s.refl x)
    exact .inr (.inl (s.antisymm (s.subtract b) a))
  intro bounded z output
  obtain ⟨x,y,path,w,_,word,out⟩ := output
  obtain ⟨sum,gy⟩ := (oneWay _ _ s _ _).mp path
  have casesCut : (x = c+c ∧ y = 0) ∨ x = y ∨ (x = 0 ∧ y = c+c) := by
    rcases bounded y gy ⟨x,sum.symm.trans (s.comm _ _)⟩ with rfl|rfl|rfl
    · exact .inl ⟨(s.rightEmpty _).symm.trans sum,rfl⟩
    · exact .inr (.inl (s.cancel _ _ _ ((s.comm _ _).trans sum)))
    exact .inr (.inr ⟨s.cancel _ _ _ ((s.comm _ _).trans (sum.trans (s.rightEmpty _).symm)),rfl⟩)
  rcases (result s sum word z).mp out with ⟨win,rfl⟩|⟨win,rfl⟩|⟨_,rfl⟩
  · rcases casesCut with ⟨h,_⟩|rfl|⟨h,_⟩
    · exact h
    · exact False.elim (win (s.refl _))
    exact False.elim ((consistent s).occupied _ _ win h)
  · rcases casesCut with ⟨_,h⟩|rfl|⟨_,h⟩
    · exact False.elim ((consistent s).occupied _ _ win h)
    · exact False.elim (win (s.refl _))
    exact h
  exact sum

def SendsSmaller (G : Q → Prop) (c : Q) :=
  ∀ z r, z+r = c+c → Strict z r → Reach G false (c+c) z r

/-- One common calibration word, with actual refunds and release on
both orders of every strict split. Transfers are still one-way. -/
def Both (D : Debit Q) (G : Q → Prop) (c : Q) :=
  ∃ w : List Q, (∀ d ∈ w, G d) ∧ w.sum = c ∧
    ∀ z r, z+r = c+c → Strict z r →
      (Reach G false (c+c) z r ∧ release D w z r = some z) ∧
      (Reach G false (c+c) r z ∧ release D w r z = some z)

theorem smallerIff :
    SendsSmaller G c ↔ ∀ u, u ≠ 0 → ¬ Fits c u → Generated G u := by
  constructor
  · intro h r _ lt
    obtain ⟨z,e,k⟩ := below s lt
    exact ((oneWay _ _ s _ _).mp (h z r e k)).2
  intro small z r sum win
  have inside : Band c c z := (NecessityReturn.division s).mpr ⟨r,sum.symm,win⟩
  have lt : ¬ Fits c r := by
    intro h
    have k := s.add (s.refl z) h
    rw [sum,s.comm z] at k
    exact inside.1 (s.subtract k)
  apply realize _ _ _ s sum
  rcases s.zeroTest r with rfl|p
  · exact zero
  exact small r p lt

theorem combine {x y : Q} (gx : Generated G x) (gy : Generated G y) :
    Generated G (x+y) := by
  obtain ⟨p,h,rfl⟩ := gx
  obtain ⟨q,k,rfl⟩ := gy
  refine ⟨p++q,fun d m => (List.mem_append.mp m).elim (h d) (k d),?_⟩
  clear h
  induction p with
  | nil => exact (s.empty _).symm
  | cons d p ih => rw [List.cons_append,List.sum_cons,List.sum_cons,ih,s.assoc]

theorem saturation :
    Saturated G false (c+c) ↔ Generated G c ∧ SendsSmaller G c := by
  refine ⟨fun h => ⟨((oneWay _ _ s _ _).mp (h c c rfl)).2,fun z r e _ => h z r e⟩,?_⟩
  rintro ⟨gen,sends⟩
  have low (x : Q) (h : Fits x c) : Generated G x := by
    rcases s.zeroTest x with rfl|px
    · exact zero
    obtain ⟨d,e⟩ := h
    rcases s.zeroTest d with rfl|pd
    · rw [s.rightEmpty] at e
      exact e ▸ gen
    exact (smallerIff s).mp sends x px (by rw [e]; exact greater s pd)
  apply (DivisionAccess.criterion _ _ s).mpr
  intro y fit
  rcases s.compare y c with h|⟨x,rfl⟩
  · exact low _ h
  exact combine s gen (low _ (s.subtract fit))

theorem orientations (D : Debit Q) :
    Both D G c ↔ Generated G c ∧ SendsSmaller G c := by
  constructor
  · rintro ⟨w,h,e,all⟩
    exact ⟨⟨w,h,e⟩,fun z r t win => (all z r t win).1.1⟩
  intro h
  have all := (saturation s).mpr h
  obtain ⟨w,menu,word⟩ := h.1
  refine ⟨w,menu,word,fun z r sum win => ?_⟩
  have rev := (s.comm r z).trans sum
  rw [correct s,correct s,result s sum word,result s rev word]
  exact ⟨⟨all z r sum,.inl ⟨win,rfl⟩⟩,⟨all r z rev,.inr (.inl ⟨win,rfl⟩)⟩⟩

theorem allSmall (D : Debit Q) :
    Both D G c ↔ Generated G c ∧ ∀ u, u ≠ 0 → ¬ Fits c u → Generated G u := by
  rw [orientations s,smallerIff s]

omit s in
private theorem finiteMenu (x : Nat) (h : twoThree x) : Generated twoThree x :=
  ⟨[x],fun _ m => (List.mem_singleton.mp m).symm ▸ h,by simp⟩

omit s in
/-- Both winners 3 and 4 are available at calibration 2, but the
opposite orientation of (3,1) would require a transfer of one. -/
theorem exampleRange :
    Probe twoThree 2 = Band 2 2 ∧ Output natural twoThree 2 = Band 2 2 ∧
    ¬ Generated twoThree 1 ∧ (∀ z, ¬ Probe twoThree 1 z) ∧ ¬ Both natural twoThree 2 := by
  have miss : ¬ Generated twoThree 1 := by
    rintro ⟨w,h,e⟩
    cases w with
    | nil => contradiction
    | cons d w =>
      have k := h d (.head _)
      rw [List.sum_cons] at e
      unfold twoThree at k
      omega
  have menu : Available twoThree false 2 := by
    apply (oneDirection AccessWitness.natural).mpr
    intro z r eq win
    rw [Strict,AccessMinimum.fits] at win
    rcases (show r = 0 ∨ z = 3 by omega) with rfl|rfl
    · exact .inl zero
    exact .inr (finiteMenu _ (.inr rfl))
  have p := AccessWitness.natural
  have split : Reach twoThree false (2+2) 2 2 := realize _ _ _ p rfl (finiteMenu _ (.inl rfl))
  have full : Probe twoThree 2 = Band 2 2 := by
    rw [agreement p split]
    exact records p (consistent p) (isolate p (pooled p)) (by decide) menu
  refine ⟨full,by rw [operational p,full],miss,?_,?_⟩
  · rintro z ⟨_,_,_,w,h,e,_⟩
    exact miss ⟨w,h,e⟩
  intro both
  exact miss (((allSmall p natural).mp both).2 1 (by decide)
    (by rw [AccessMinimum.fits]; decide))

end UHM.ReceiverSmall
