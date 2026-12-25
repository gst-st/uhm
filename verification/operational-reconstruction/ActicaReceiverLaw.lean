import ActicaReceiverPrice
import ActicaReceiverEdge
import ActicaReceiverMenu
set_option autoImplicit false

namespace UHM.Receiver
open StockScale Necessity NecessityReturn DivisionRule DivisionProbe DivisionBatch
open DivisionAccess (Generated)
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {Q X A I Y : Type} [Zero Q] [Add Q]
variable {G : Q → Prop} {a b c d z r : Q} {n : Nat}
    {S : System X A I Y} {o : X} {D : Device Q A I Y}

open ReceiverRights (Vault pool)
open ReceiverLedger (Deferred)

/-- The stock can stay with the source. Each new claim joins the
outstanding list. All orders of cashing it must remain possible. -/
def Pledged {H : Type} (V : Vault H Q) (S : System X A I Y) (o : X)
    (R : Q → Q → Prop) (a b : Q) :=
  ∃ f : List A → Q, f [] = a ∧ (∀ p, f p ≠ 0 ∧ Fits (f p+f p) b) ∧
    ∃ D, Reliable S o (fun p => R (f p)) D ∧
      ∀ p z, R (f p) z → Deferred V D (R (f [])) z

variable (s : Scale Q)
include s

theorem cash {H : Type} {V : Vault H Q} (h : Pledged V S o (Probe G) a b) :
    DivisionContact.Transfer S o (Probe G) a b := by
  obtain ⟨f,e,caps,D,ok,held⟩ := h
  refine ⟨f,e,caps,D,ok,fun p z k => ReceiverLedger.settle s (b:=b) ok ?_ k (held p z k)⟩
  exact fun q _ l => s.trans (inside s (caps q).1 l).2 (caps q).2

theorem pooled : Pledged pool S o (Probe G) a b ↔
    DivisionContact.Transfer S o (Probe G) a b := by
  refine ⟨cash s,?_⟩
  rintro ⟨f,e,caps,D,ok,h⟩
  exact ⟨f,e,caps,D,ok,fun p z k => ReceiverLedger.issue s (h p z k)⟩

/-- Only the raw menu, the budget and the predictive dynamics occur on
the right. G may be infinite, sparse and lack a membership decision. -/
theorem law [DecidableEq Y] (debit : DivisionDevice.Debit Q)
    (pa : a ≠ 0) (lim : Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (is : List I) (tests : ∀ i, i ∈ is) :
    Pledged pool S o (DivisionDevice.Output debit G) a b ↔
      Generated G a ∧ Fits (a+a) b ∧ (∀ p, ∃ w, atWord S o (p++w) = atWord S o []) ∧
        (Size S o n ∨ (Boundary G a ∧ Size S o (n+1))) := by
  rw [DivisionDevice.operational s,pooled s,classification s pa lim cs menu is tests,extraIff s pa]

private theorem away (xs : List Q) (a : Q) :
    ∃ g, g ≠ 0 ∧ ∀ t ∈ xs, ¬ Fits t a → Fits (a+g) t := by
  induction xs with
  | nil =>
    obtain ⟨g,p⟩ := s.live
    exact ⟨g,p,fun _ h => False.elim (List.not_mem_nil h)⟩
  | cons t xs ih =>
    obtain ⟨g,p,far⟩ := ih
    have step : ∃ u, u ≠ 0 ∧ Fits u g ∧ (¬ Fits t a → Fits (a+u) t) := by
      rcases s.compare t a with h|⟨d,rfl⟩
      · exact ⟨g,p,s.refl _,fun gt => False.elim (gt h)⟩
      rcases s.zeroTest d with rfl|q
      · exact ⟨g,p,s.refl _,fun gt => False.elim (gt (by rw [s.rightEmpty]; exact s.refl _))⟩
      rcases s.compare d g with k|k
      · exact ⟨d,q,k,fun _ => s.refl _⟩
      exact ⟨g,p,s.refl _,fun _ => s.add (s.refl _) k⟩
    obtain ⟨u,q,le,h⟩ := step
    refine ⟨u,q,fun y m gt => ?_⟩
    rcases List.mem_cons.mp m with rfl|k
    · exact h gt
    exact s.trans (s.add (s.refl _) le) (far _ k gt)

theorem finiteMenu (xs : List Q) (all : ∀ t, G t → t ∈ xs) : ¬ Boundary G a := by
  rintro ⟨_,_,_,_,_,near⟩
  obtain ⟨u,p,h⟩ := away s xs a
  obtain ⟨t,k,l,r⟩ := near u p
  exact r (h _ (all _ k) l)

theorem smallTransfer (use : G d) (pd : d ≠ 0) (lt : ¬ Fits a (d+d)) :
    ¬ Boundary G a := by
  rintro ⟨c,_,e,_,gap,_⟩
  have le := s.trans (s.left d d) ((s.compare a (d+d)).resolve_left lt)
  rcases (gap d use le).resolve_left pd with rfl|rfl
  · exact lt ⟨0,e.trans (s.rightEmpty _).symm⟩
  exact lt (s.left _ _)

omit s [Zero Q] [Add Q] in
/-- The *same* two-state dynamics loses all realizations at the same
budget after adding just one allowed transfer. No controller is fixed. -/
theorem reversal :
    ∃ d, d+d = ReceiverEdge.one ∧ ¬ ReceiverEdge.G d ∧
      DivisionContact.Transfer ReceiverEdge.S ReceiverEdge.o (Probe ReceiverEdge.G)
        ReceiverEdge.two ReceiverEdge.four ∧
      ¬ DivisionContact.Transfer ReceiverEdge.S ReceiverEdge.o (Probe (fun t => ReceiverEdge.G t ∨ t = d))
        ReceiverEdge.two ReceiverEdge.four := by
  obtain ⟨f,p,e,_⟩ := descendingFamily
  have k : f 0 + f 0 = ReceiverEdge.one := e
  have pos : ReceiverEdge.one ≠ 0 := fractionOne_ne_zero
  have lt : ¬ Fits ReceiverEdge.two (f 0 + f 0) := by
    rw [k]
    exact greater fractionScale pos
  refine ⟨f 0,k,?_,ReceiverEdge.transfer,?_⟩
  · rintro (h|h)
    · exact greater fractionScale (p 0) (by rw [k]; rw [h]; exact fractionScale.refl _)
    exact lt (fractionScale.trans h (fractionScale.left _ _))
  intro rich
  have pa := fractionScale.positive pos ReceiverEdge.one
  rcases (bound fractionScale pa ReceiverEdge.levels [()] (by simp) rich).2.2.2 with few|⟨more,_⟩
  · exact ReceiverEdge.classes.2 few
  exact smallTransfer fractionScale (.inr rfl) (p 0) lt ((extraIff fractionScale pa).mp more)

end UHM.Receiver
