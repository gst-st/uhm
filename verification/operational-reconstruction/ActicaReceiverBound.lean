import ActicaReceiverOverlap
set_option autoImplicit false

namespace UHM.Receiver
open StockScale Necessity NecessityReturn DivisionRule DivisionProbe DivisionBatch
open DivisionAccess (Generated)
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {Q X A I Y : Type} [Zero Q] [Add Q]
variable {G : Q → Prop} {a b c d z r : Q} {n : Nat}
    {S : System X A I Y} {o : X} {D : Device Q A I Y}

variable (s : Scale Q)
include s

/-- There is no positive minimum gain. This is constructive approach
from above, with a witness for each tolerance. -/
theorem limitIff (pa : a ≠ 0) :
    Thin G a ↔ ∀ g, g ≠ 0 → ∃ t, Probe G a t ∧ ¬ Fits (a+g) t := by
  refine ⟨fun k _ p => margin s k p,?_⟩
  intro reach
  have small (g : Q) (p : g ≠ 0) :
      ∃ e, e ≠ 0 ∧ Probe G a (a+e) ∧ Strict g e := by
    obtain ⟨_,h,k⟩ := reach g p
    obtain ⟨e,pe,rfl⟩ := residue s (inside s pa h).1
    exact ⟨e,pe,h,fun f => k (s.add (s.refl _) f)⟩
  have fine : ArbitrarilyFine Q := by
    apply s.fine_iff_splits.mpr
    intro g p
    obtain ⟨e,pe,_,l⟩ := small g p
    obtain ⟨d,q,k⟩ := residue s l
    exact ⟨e,d,pe,q,k⟩
  refine ⟨a,fun i => ?_⟩
  obtain ⟨u,p,f⟩ := fine _ pa i
  obtain ⟨e,pe,k,l⟩ := small _ p
  have le := (s.compare u e).resolve_left l
  refine ⟨e,pe,k,s.trans ?_ f⟩
  clear f
  induction i with
  | zero => exact s.refl _
  | succ _ ih => exact s.add le ih

omit s [Zero Q] [Add Q] in
/-- Either a particular spare amount can be used at the boundary, or
every class has a representative in the ordinary grid. This finite
separation uses no decision procedure for membership in G. -/
private theorem collect {P : List A → Prop} {E : Prop}
    (step : ∀ p, E ∨ ∃ q, atWord S o p = atWord S o q ∧ P q)
    (size : Size S o n) : E ∨ ∀ p, ∃ q, atWord S o p = atWord S o q ∧ P q := by
  obtain ⟨xs,rfl,covers⟩ := size
  suffices h : E ∨ ∀ x ∈ xs, ∃ q, x = atWord S o q ∧ P q from
    h.imp_right fun k p => k _ (covers p)
  clear covers
  induction xs with
  | nil => exact .inr (fun _ h => False.elim (List.not_mem_nil h))
  | cons x xs ih =>
    have one : E ∨ ∃ q, x = atWord S o q ∧ P q := Quotient.inductionOn x step
    rcases one with e|u
    · exact .inl e
    refine ih.imp_right fun k z m => ?_
    rcases List.mem_cons.mp m with rfl|mem
    · exact u
    exact k _ mem

theorem bound (pa : a ≠ 0) (lim : Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs)
    (h : DivisionContact.Transfer S o (Probe G) a b) :
    Generated G a ∧ Fits (a+a) b ∧ (∀ p, ∃ w, atWord S o (p++w) = atWord S o []) ∧
      (Size S o n ∨ (Extra G a ∧ Size S o (n+1))) := by
  obtain ⟨f,init,cap,D,ok,live⟩ := h
  have gen (p) : Generated G (f p) := (ok.present p).elim fun _ k => calibrated k
  have same {p q} (m : Touch (signal f) p q) : atWord S o p = atWord S o q :=
    ok.same ((overlap s (gen p) (gen q) (cap p).1 (cap q).1).mpr m)
  have ret (p) : ∃ w, atWord S o (p++w) = atWord S o [] := by
    obtain ⟨z,k⟩ := ok.present p
    obtain ⟨_,series⟩ := live p z k
    obtain ⟨w,t,_,paid,hit,_⟩ := series 1
    exact ⟨w,ok.same ⟨t,(trace ok k w).2 t (account s paid).1,hit⟩⟩
  refine ⟨init ▸ gen [],by rw [← init]; exact (cap []).2,ret,?_⟩
  rw [init] at live
  have floorAll (p) (z) (k : Probe G (f p) z) : Fits a z := floorAt s pa (live p z k)
  have low (p) := floorAll p _ (ReceiverSmall.calibrated s (gen p))
  let marks := (List.range n).map (fun i => tier a (i+1))
  have hit (p) (lo : Fits a (f p)) : ∃ z ∈ marks, signal f p z := by
    obtain ⟨i,k,v⟩ := NecessityReturn.crosses s pa lim lo (cap p).2
    exact ⟨_,List.mem_map.mpr ⟨i,List.mem_range.mpr k,rfl⟩,v⟩
  have plus : Size S o (n+1) := by
    suffices h : Size S o (a::marks).length by
      simpa only [marks,List.length_cons,List.length_map,List.length_range] using h
    apply chart (f:=f) same cs menu
    intro p
    refine ⟨p,rfl,?_⟩
    rcases s.compare a (f p) with lo|⟨u,e⟩
    · obtain ⟨z,m,k⟩ := hit p lo
      exact ⟨z,.tail _ m,k⟩
    rcases s.zeroTest u with rfl|pu
    · rw [s.rightEmpty] at e
      obtain ⟨z,m,k⟩ := hit p (by rw [e]; exact s.refl _)
      exact ⟨z,.tail _ m,k⟩
    exact ⟨a,.head _,by rw [e]; exact greater s pu,low p⟩
  have step (p) : Extra G a ∨ ∃ q, atWord S o p = atWord S o q ∧ Fits a (f q) := by
    rcases s.compare a (f p) with lo|lo
    · exact .inr ⟨p,rfl,lo⟩
    obtain ⟨d,e⟩ := low p
    rcases s.zeroTest d with rfl|pd
    · rw [s.rightEmpty] at e
      have k := ReceiverSmall.calibrated s (gen p)
      rw [e] at k
      refine .inl ⟨f p,(cap p).1,e,gen p,fun z m => ?_,thin s pa (live p a k)⟩
      exact s.antisymm (e ▸ (inside s (cap p).1 m).2) (floorAll p z m)
    have t : signal f [] (f p+f p) := by
      unfold signal
      rw [init]
      exact ⟨by rw [e]; exact greater s pd,s.add lo lo⟩
    exact .inr ⟨[],same ⟨_,high s _ (cap p).1,t⟩,by rw [init]; exact s.refl _⟩
  rcases collect (P:=fun q => Fits a (f q)) step plus with e|rep
  · exact .inr ⟨e,plus⟩
  left
  suffices h : Size S o marks.length by simpa only [marks,List.length_map,List.length_range] using h
  apply chart (f:=f) same cs menu
  intro p
  obtain ⟨q,k,lo⟩ := rep p
  exact ⟨q,k,hit q lo⟩

end UHM.Receiver
