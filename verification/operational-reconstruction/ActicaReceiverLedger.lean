import ActicaReceiverRights
set_option autoImplicit false

/-! Deferred delivery. The vault receives each fresh input once.
The new claim is added to the old claims without withdrawing it.
At each prefix all outstanding claims are protected simultaneously. -/
namespace UHM.ReceiverLedger
open StockScale ReceiverRights Necessity NecessityReturn DivisionBatch
open MathFoundations.Autogeny.ActionObservation
variable {X Q A I Y H : Type} [Zero Q] [Add Q]

def Series (V : Vault X Q) (D : Device Q A I Y) (target : Q → Prop) (z : Q) :
    X → List Q → Nat → Prop
  | _, _, 0 => True
  | x, l, n+1 => ∃ w t y, route D z w t ∧ target t ∧
      Fits (V.stock y) (z + V.stock x) ∧ Protected V y (t::l) ∧
      Series V D target z y (t::l) n

def Deferred (V : Vault X Q) (D : Device Q A I Y) (target : Q → Prop) (z : Q) :=
  ∃ x, ∀ n, Series V D target z x [] n

variable (s : Scale Q) {V : Vault X Q} {D : Device Q A I Y} {target : Q → Prop}
  {z r t u v b : Q} {w p : List A} {S : System H A I Y} {o : H} {R : List A → Q → Prop}
include s

private theorem rotate (x y z : Q) : x+(y+z) = y+(x+z) := by
  rw [← s.assoc,s.comm x y,s.assoc]

/-- The older claims occur unchanged on both sides of the account. -/
private theorem remove (l : List Q) :
    Fits ((t::l).sum+u) (z+(l.sum+v)) ↔ Fits (t+u) (z+v) := by
  rw [List.sum_cons,s.assoc t,rotate s t l.sum,rotate s z l.sum]
  exact ⟨s.subtract,s.add (s.refl _)⟩

theorem issue (h : Service D target z) : Deferred pool D target z := by
  obtain ⟨r,all⟩ := h
  have keep (n : Nat) (l : List Q) (v : Q) (paid : Batch D target z v n) :
      Series pool D target z (l.sum+v) l n := by
    induction n generalizing l v with
    | zero => exact True.intro
    | succ n ih =>
      obtain ⟨w,t,u,step,hit,tail⟩ := paid
      obtain ⟨path,fit⟩ := account s step
      exact ⟨w,t,(t::l).sum+u,path,hit,(remove s l).mpr fit,
        (protectedPool s).mpr (s.left _ _),ih _ _ tail⟩
  exact ⟨[].sum+r,fun n => keep n [] r (all n)⟩

/-- Retain the whole available amount at intermediate steps by
assigning the unobserved remainder to the temporary reserve. -/
private theorem fund (ok : Reliable S o R D) (cap : ∀ q t, R q t → Fits t b)
    (start : R p z) (path : route D z w t) (nonempty : w ≠ [])
    (buffer : Fits b (z+r)) (last : Fits (t+u) (z+r)) : Paid D z r w t u := by
  induction w generalizing p z r with
  | nil => contradiction
  | cons a w ih =>
    obtain ⟨y,move,tail⟩ := path
    cases w with
    | nil =>
      have e : y = t := tail
      exact ⟨t,u,e ▸ move,last,rfl,rfl⟩
    | cons d w =>
      have here := (ok.act p z start a).2 y move
      obtain ⟨v,eq⟩ := s.trans (cap _ _ here) buffer
      refine ⟨y,v,move,?_,ih here tail (by simp) ?_ ?_⟩
      · rw [eq]; exact s.refl _
      · rw [← eq]; exact buffer
      rw [← eq]; exact last

/-- The extra buffer b is available again after payment. A route of
length zero does not discard any surplus. -/
private theorem pay (ok : Reliable S o R D) (cap : ∀ q t, R q t → Fits t b)
    (start : R p z) (path : route D z w t) (fit : Fits (t+u) (z+v)) :
    ∃ v', Paid D z (b+v) w t (b+v') ∧ Fits u v' := by
  cases w with
  | nil =>
    have e : z = t := path
    rw [← e] at fit
    exact ⟨v,⟨e,rfl⟩,s.subtract fit⟩
  | cons a w =>
    refine ⟨u,fund s ok cap start path (by simp) ?_ ?_,s.refl _⟩
    · rw [rotate s z b]
      exact s.left _ _
    rw [rotate s z b,rotate s t b]
    exact s.add (s.refl _) fit

theorem settle (ok : Reliable S o R D) (cap : ∀ q t, R q t → Fits t b)
    (start : R p z) (h : Deferred V D target z) : Service D target z := by
  obtain ⟨initial,all⟩ := h
  have cash (n : Nat) (x : X) (l : List Q) (v : Q) (free : Fits (V.stock x) (l.sum+v))
      (series : Series V D target z x l n) : Batch D target z (b+v) n := by
    induction n generalizing x l v with
    | zero => exact True.intro
    | succ n ih =>
      obtain ⟨w,t,y,path,hit,step,secure,tail⟩ := series
      obtain ⟨u,eq⟩ := bound s (safe secure)
      have fit := s.trans step (s.add (s.refl z) free)
      rw [eq,remove s] at fit
      obtain ⟨v',paid,enough⟩ := pay s ok cap start path fit
      refine ⟨w,t,b+v',paid,hit,ih y (t::l) v' ?_ tail⟩
      rw [eq]
      exact s.add (s.refl _) enough
  refine ⟨b+V.stock initial,fun n => cash n initial [] _ ?_ (all n)⟩
  rw [List.sum_nil,s.empty]
  exact s.refl _

theorem equivalence (ok : Reliable S o R D) (cap : ∀ q t, R q t → Fits t b)
    (start : R p z) : Deferred pool D target z ↔ Service D target z :=
  ⟨settle s ok cap start,issue s⟩

end UHM.ReceiverLedger
