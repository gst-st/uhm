import ActicaReceiverSmall

set_option autoImplicit false

namespace UHM.Receiver
open StockScale Necessity NecessityReturn DivisionRule DivisionProbe DivisionBatch
open DivisionAccess (Generated)
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {Q X A I Y : Type} [Zero Q] [Add Q]
variable {G : Q → Prop} {a b c d z r : Q} {n : Nat}
    {S : System X A I Y} {o : X} {D : Device Q A I Y}

theorem calibrated (h : Probe G c z) : Generated G c := by
  obtain ⟨_,_,_,w,k,e,_⟩ := h
  exact ⟨w,k,e⟩

variable (s : Scale Q)
include s

theorem runTier (gen : Generated G a) (i : Nat) : Generated G (tier a i) := by
  induction i with
  | zero => exact gen
  | succ _ ih => exact ReceiverSmall.combine s ih ih

theorem inside (pos : c ≠ 0) (h : Probe G c z) : Band c c z := by
  obtain ⟨x,y,path,w,_,word,k⟩ := h
  have e := DivisionAccess.conserved _ _ _ s path
  rcases (result s e word _).mp k with ⟨u,rfl⟩|⟨u,rfl⟩|⟨_,rfl⟩
  · exact (division s).mpr ⟨y,e.symm,u⟩
  · exact (division s).mpr ⟨x,e.symm.trans (s.comm _ _),u⟩
  rw [e]
  exact high s _ pos

theorem emit (gen : Generated G c) (send : Generated G z) (k : Band c c z) :
    Probe G c z := by
  obtain ⟨t,e,h⟩ := (division s).mp k
  rw [agreement s (DivisionAccess.realize G false _ s (x:=c) rfl gen)]
  exact ⟨t,z,DivisionAccess.realize _ _ _ s ((s.comm _ _).trans e.symm) send,
    .inr (.inl ⟨h,rfl⟩)⟩

/-- The entire output sets need not be intervals. Their intersection
graph is exactly that of the intervals. The smaller word repeated twice
gives an actual common output. -/
theorem overlap (gc : Generated G c) (gd : Generated G d) (pc : c ≠ 0) (pd : d ≠ 0) :
    (∃ z, Probe G c z ∧ Probe G d z) ↔ ∃ z, Band c c z ∧ Band d d z := by
  constructor
  · rintro ⟨t,u,v⟩
    exact ⟨t,inside s pc u,inside s pd v⟩
  rintro ⟨t,u,v⟩
  rcases s.compare c d with k|k
  · exact ⟨_,ReceiverSmall.calibrated s gc,emit s gd (ReceiverSmall.combine s gc gc) ⟨fun e => v.1 (s.trans u.2 e),s.add k k⟩⟩
  exact ⟨_,emit s gc (ReceiverSmall.combine s gd gd) ⟨fun e => u.1 (s.trans v.2 e),s.add k k⟩,ReceiverSmall.calibrated s gd⟩

/-- A fixed buffer can pay an arbitrarily long finite series of
identical positive surcharges. The surcharge may depend on the length. -/
def Thin (G : Q → Prop) (a : Q) :=
  ∃ r, ∀ n, ∃ e, e ≠ 0 ∧ Probe G a (a+e) ∧ Fits (copies e n) r

def Extra (G : Q → Prop) (a : Q) :=
  ∃ c, c ≠ 0 ∧ c+c = a ∧ Generated G c ∧ (∀ z, Probe G c z → z = a) ∧ Thin G a

theorem floorAt (pa : a ≠ 0) (h : Service D (Probe G a) z) : Fits a z := by
  rcases s.compare a z with k|⟨g,e⟩
  · exact k
  rcases s.zeroTest g with rfl|p
  · rw [s.rightEmpty] at e
    rw [e]
    exact s.refl _
  obtain ⟨v,live⟩ := h
  have gap : ∀ y, Probe G a y → Fits (z+g) y :=
    fun y k => e ▸ (s.compare a y).resolve_right (inside s pa k).1
  obtain ⟨i,stop⟩ := obstruction s gap p D v
  exact False.elim (stop (live i))

private theorem many (k : Fits c d) (i : Nat) : Fits (copies c i) (copies d i) := by
  induction i with
  | zero => exact s.refl _
  | succ _ ih => exact s.add k ih

/-- Extract the cheapest actually paid surcharge in a finite batch.
There is no assumption that two paths have the same cost. -/
theorem cheapest (pa : a ≠ 0) (h : Batch D (Probe G a) a r (n+1)) :
    ∃ e, e ≠ 0 ∧ Probe G a (a+e) ∧ Fits (copies e (n+1)) r := by
  induction n generalizing r with
  | zero =>
    obtain ⟨_,t,_,k,v,_⟩ := h
    obtain ⟨u,p,rfl⟩ := residue s (inside s pa v).1
    have f := (account s k).2
    rw [s.assoc] at f
    exact ⟨u,p,v,by rw [copies,copies,s.rightEmpty]; exact s.trans (s.left _ _) (s.subtract f)⟩
  | succ n ih =>
    obtain ⟨_,t,l,k,v,tail⟩ := h
    obtain ⟨u,p,rfl⟩ := residue s (inside s pa v).1
    obtain ⟨e,m,q,f⟩ := ih tail
    have bound := (account s k).2
    rw [s.assoc] at bound
    rcases s.compare u e with le|le
    · exact ⟨u,p,v,s.trans (s.add (s.refl _) (s.trans (many s le _) f)) (s.subtract bound)⟩
    exact ⟨e,m,q,s.trans (s.add le f) (s.subtract bound)⟩

theorem thin (pa : a ≠ 0) (h : Service D (Probe G a) a) : Thin G a := by
  obtain ⟨v,l⟩ := h
  refine ⟨v,fun i => ?_⟩
  obtain ⟨e,p,j,f⟩ := cheapest s pa (l (i+1))
  exact ⟨e,p,j,s.trans (by rw [copies,s.comm]; exact s.left _ _) f⟩

theorem margin (h : Thin G a) {g : Q} (p : g ≠ 0) :
    ∃ t, Probe G a t ∧ ¬ Fits (a+g) t := by
  obtain ⟨v,l⟩ := h
  obtain ⟨i,stop⟩ := s.arch _ p v
  obtain ⟨e,_,j,f⟩ := l i
  exact ⟨_,j,fun k => stop (s.trans (many s (s.subtract k) i) f)⟩

end UHM.Receiver
