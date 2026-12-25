import ActicaReceiverBound
set_option autoImplicit false

/-! Recognition of the extra level from individual allowed transfers.
No closures, tests, words or receiver states occur in the menu test. -/
namespace UHM.Receiver
open StockScale Necessity DivisionRule DivisionProbe
open DivisionAccess (Generated)
variable {Q : Type} [Zero Q] [Add Q] {G : Q → Prop} {a c d t : Q}

def Boundary (G : Q → Prop) (a : Q) :=
  ∃ c, c ≠ 0 ∧ c+c = a ∧ G c ∧
    (∀ d, G d → Fits d a → d = 0 ∨ d = c ∨ d = a) ∧
    ∀ g, g ≠ 0 → ∃ t, G t ∧ ¬ Fits t a ∧ ¬ Fits (a+g) t

variable (s : Scale Q)
include s

private theorem single (h : G d) : Generated G d :=
  ⟨[d],fun _ m => (List.mem_singleton.mp m).symm ▸ h,
    by rw [List.sum_cons,List.sum_nil,s.rightEmpty]⟩

/-- Two nonzero terms give exactly a, or at least a+c. Zero
transfers can be interspersed without any bound on word length. -/
private theorem form (half : c+c = a)
    (gap : ∀ d, G d → Fits d a → d = 0 ∨ d = c ∨ d = a)
    (gen : Generated G t) :
    t = 0 ∨ (t = c ∧ G c) ∨ (Fits a t ∧ (t = a ∨ G t ∨ Fits (a+c) t)) := by
  have ca : Fits c a := ⟨c,half.symm⟩
  obtain ⟨w,menu,rfl⟩ := gen
  induction w with
  | nil => exact .inl rfl
  | cons d w ih =>
    have h := menu d (.head _)
    have rest := ih (fun _ m => menu _ (.tail _ m))
    rw [List.sum_cons]
    rcases s.zeroTest d with rfl|pd
    · rw [s.empty]
      exact rest
    have step : d = c ∨ Fits a d := by
      rcases s.compare d a with k|k
      · rcases (gap d h k).resolve_left pd with e|e
        · exact .inl e
        exact .inr (e.symm ▸ s.refl a)
      exact .inr k
    rcases rest with e|⟨e,_⟩|⟨big,_⟩
    · rw [e,s.rightEmpty]
      rcases step with rfl|large
      · exact .inr (.inl ⟨rfl,h⟩)
      exact .inr (.inr ⟨large,.inr (.inl h)⟩)
    · rw [e]
      rcases step with rfl|large
      · rw [half]
        exact .inr (.inr ⟨s.refl _,.inl rfl⟩)
      exact .inr (.inr ⟨s.trans large (s.left _ _),.inr (.inr (s.add large (s.refl _)))⟩)
    have fits : Fits c d := step.elim (fun e => e.symm ▸ s.refl c) (s.trans ca)
    rw [s.comm d w.sum]
    exact .inr (.inr ⟨s.trans big (s.left _ _),.inr (.inr (s.add big fits))⟩)

private theorem below (half : c+c = a)
    (gap : ∀ d, G d → Fits d a → d = 0 ∨ d = c ∨ d = a)
    (gen : Generated G t) (fit : Fits t a) : t = 0 ∨ t = c ∨ t = a := by
  rcases form s half gap gen with h|⟨h,_⟩|⟨h,_⟩
  · exact .inl h
  · exact .inr (.inl h)
  exact .inr (.inr (s.antisymm fit h))

/-- In this open interval it is impossible to send the complementary
side instead. The emitted amount must itself be an allowed transfer. -/
theorem direct (half : c+c = a) (allowed : G c)
    (gap : ∀ d, G d → Fits d a → d = 0 ∨ d = c ∨ d = a)
    (gt : ¬ Fits t a) (lt : ¬ Fits (a+c) t) : Probe G a t ↔ G t := by
  have ca : Fits c a := ⟨c,half.symm⟩
  have top := s.add (s.refl a) ca
  constructor
  · rintro ⟨x,y,path,w,_,word,out⟩
    obtain ⟨sum,gen⟩ := (DivisionAccess.oneWay _ _ s _ _).mp path
    rcases (result s sum word t).mp out with ⟨_,e⟩|⟨_,e⟩|⟨_,e⟩
    · subst t
      have ax := (s.compare a x).resolve_right gt
      have ya : Fits y a := s.subtract (x:=a) (by rw [← sum]; exact s.add ax (s.refl _))
      have yc : Fits y c := by
        rcases below s half gap gen ya with e|e|e
        · rw [e]
          exact ⟨c,(s.empty c).symm⟩
        · rw [e]
          exact s.refl _
        rw [e] at sum
        have eq : x = a := s.cancel a _ _ ((s.comm _ _).trans sum)
        exact False.elim (gt (eq.symm ▸ s.refl a))
      have k := s.add (s.refl x) yc
      rw [sum,show a+a = (a+c)+c by rw [s.assoc,half],s.comm (a+c) c,s.comm x c] at k
      exact False.elim (lt (s.subtract k))
    · subst t
      rcases form s half gap gen with h|⟨h,_⟩|⟨_,h|h|h⟩
      · exact False.elim (gt ⟨a,by rw [h,s.empty]⟩)
      · exact False.elim (gt (h.symm ▸ ca))
      · exact False.elim (gt (h.symm ▸ s.refl a))
      · exact h
      exact False.elim (lt h)
    exact False.elim (lt (by rw [e,sum]; exact top))
  intro h
  have gen : Generated G a := half ▸ ReceiverSmall.combine s (single s allowed) (single s allowed)
  exact emit s gen (single s h) ⟨gt,s.trans ((s.compare t (a+c)).resolve_right lt) top⟩

private theorem restrict {P : Q → Prop} (pc : c ≠ 0) {g : Q} (pg : g ≠ 0)
    (near : ∀ u, u ≠ 0 → ∃ x, P x ∧ ¬ Fits (a+u) x) :
    ∃ t, P t ∧ ¬ Fits (a+c) t ∧ ¬ Fits (a+g) t := by
  rcases s.compare c g with le|le
  · obtain ⟨x,h,k⟩ := near c pc
    exact ⟨x,h,k,fun f => k (s.trans (s.add (s.refl _) le) f)⟩
  obtain ⟨x,h,k⟩ := near g pg
  exact ⟨x,h,fun f => k (s.trans (s.add (s.refl _) le) f),k⟩

theorem extraIff (pa : a ≠ 0) : Extra G a ↔ Boundary G a := by
  constructor
  · rintro ⟨c,pc,half,gen,only,thin⟩
    have gap (d : Q) (h : G d) (k : Fits d a) : d = 0 ∨ d = c ∨ d = a := by
      rw [← half] at k ⊢
      exact (ReceiverSmall.threshold s gen).mp (fun z m => (only z m).trans half.symm)
        _ (single s h) k
    have allowed : G c := by
      rcases form s half gap gen with h|⟨_,h⟩|⟨h,_⟩
      · exact False.elim (pc h)
      · exact h
      exact False.elim (greater s (x:=c) pc (by rw [half]; exact h))
    refine ⟨c,pc,half,allowed,gap,fun g pg => ?_⟩
    obtain ⟨t,h,lt,small⟩ := restrict s pc pg ((limitIff s pa).mp thin)
    have gt := (inside s pa h).1
    exact ⟨t,(direct s half allowed gap gt lt).mp h,gt,small⟩
  rintro ⟨c,pc,half,allowed,gap,near⟩
  have gen := single s allowed
  refine ⟨c,pc,half,gen,?_,(limitIff s pa).mpr ?_⟩
  · rw [← half]
    apply (ReceiverSmall.threshold s gen).mpr
    intro d h le
    rw [half] at le ⊢
    exact below s half gap h le
  intro g pg
  obtain ⟨t,⟨h,gt⟩,lt,small⟩ := restrict s pc pg
    (P:=fun z => G z ∧ ¬ Fits z a) (a:=a) (by
      intro u pu
      obtain ⟨z,k,l,r⟩ := near u pu
      exact ⟨z,⟨k,l⟩,r⟩)
  exact ⟨t,(direct s half allowed gap gt lt).mpr h,small⟩

end UHM.Receiver
