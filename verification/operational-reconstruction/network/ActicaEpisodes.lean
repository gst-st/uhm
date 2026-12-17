import ActicaEngine
import ActicaPrepare
set_option autoImplicit false

/-! The first partial traverse need not identify its start. Every
subsequent traverse is complete. Proof indices never enter tick. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry.Engine
open OperationalNetwork.Actica.Autonomy
variable {A B : Type} [DecidableEq B] (D : Circuit A B)

def limit (n : Nat) := D.wipe.length + 2*n + 3

/-- Legal pointers include every branch, with arbitrary payloads.
Even a proper suffix may be present at the initial instant. -/
def Sized (n : Nat) : Phase A B → Prop
  | .clean w => w.length ≤ D.wipe.length
  | .ask p | .inspect p => Within n p

structure Tour (s : Cell A B) (n : Nat) (x b : A) (v : List B) : Prop where
  silent : ∃ t, Quiet D s n t ∧ output D t = some v ∧ tick D t = root D x s.bank b

variable {D}
theorem Tour.out {s : Cell A B} {n x b v} (h : Tour D s n x b v) :
    output D (run (tick D) n s) = some v ∧
    run (tick D) (n+1) s = root D x s.bank b := by
  obtain ⟨t,q,o,z⟩ := h.silent
  rw [append,q.endEq]
  exact ⟨o,z⟩

theorem Tour.prefix {s t : Cell A B} {m n x b v} (p : Quiet D s m t)
    (q : Tour D t n x b v) : Tour D s (m+n) x b v := by
  obtain ⟨u,h,o,z⟩ := q.silent
  have e := p.still _ (Nat.le_refl _)
  rw [p.endEq] at e
  exact ⟨u,join D p h,o,by rw [z,e]⟩

variable (D)

def stored (x m : A) := inscribe D.G D.read D.plan (answer D.G D.read D.plan x) m

theorem whole (x m b : A) :
    let y := stored D x (last D.G D.wipe m)
    Tour D (root D x m b)
      (D.wipe.length+1+(depth D D.plan x+1)+depth D D.plan y)
      (endState D.G D.read D.plan x) (endState D.G D.read D.plan y)
      (answer D.G D.read D.plan y) := by
  apply Tour.prefix (join D (erase D _ _ _ _) (interrogate D _ _ _ _))
  exact ⟨inspect D _ _ _ _⟩

structure Correct (n : Nat) : Prop where
  blank : ∀ m, last D.G D.wipe m = D.G.e
  budget : Within n D.plan
  restores : Restores D.G D.read D.plan
  exactReport : ∀ u v, answer D.G D.read D.plan u = answer D.G D.read D.plan v ↔
    Same D.G D.read u v

/-- At any legal phase, the first publish may be stale. A true start
is reached solely by descent through the remaining instructions. -/
theorem converge {n : Nat} (ok : Correct D n) (s : Cell A B) (valid : Sized D n s.phase) :
    ∃ k x m b, 0 < k ∧ k ≤ limit D n ∧ run (tick D) k s = root D x m b := by
  have arrive (z : Cell A B) (j : Nat) (x b : A) (v : List B)
      (tour : Tour D z j x b v) (cost : j+1 ≤ limit D n) :
      ∃ k x m b, 0 < k ∧ k ≤ limit D n ∧ run (tick D) k z = root D x m b :=
    ⟨j+1,_,_,_,Nat.succ_pos _,cost,tour.out.2⟩
  rcases s with ⟨w,x,m,b⟩
  cases w with
  | inspect q =>
    refine arrive _ _ _ _ _ ⟨inspect D q x m b⟩ ?_
    have h := depthBound D (q := q) (n := n) valid m
    unfold limit
    omega
  | ask q =>
    let y := inscribe D.G D.read D.plan (answer D.G D.read q x) m
    refine arrive _ _ _ _ _ (Tour.prefix (interrogate D q x m b)
      ⟨inspect D D.plan _ y b⟩) ?_
    have h := depthBound D (q := q) (n := n) valid x
    have t := depthBound D ok.budget y
    unfold limit
    omega
  | clean w =>
    let y := stored D x (last D.G w m)
    refine arrive _ _ _ _ _ (Tour.prefix
      (join D (erase D w x m b) (interrogate D D.plan _ _ _))
      ⟨inspect D D.plan _ y b⟩) ?_
    have h := depthBound D ok.budget x
    have t := depthBound D ok.budget y
    have l : w.length ≤ D.wipe.length := valid
    unfold limit
    omega

/-- phase-free after the first boundary. The read-back is executed
by the same program on work, then the two banks exchange roles. -/
theorem reliable {n : Nat} (ok : Correct D n) (x m b : A) :
    ∃ j y z, j+1 ≤ limit D n ∧
      Tour D (root D x m b) j y z (answer D.G D.read D.plan x) ∧
      Same D.G D.read y x ∧ Same D.G D.read z x := by
  have tr := whole D x m b
  dsimp only at tr
  rw [ok.blank] at tr
  let u := stored D x D.G.e
  have e : answer D.G D.read D.plan u = answer D.G D.read D.plan x := replay _ _
  rw [show answer D.G D.read D.plan (stored D x D.G.e) = _ from e] at tr
  refine ⟨_,_,_,?_,tr,ok.restores x,?_⟩
  · have h := depthBound D ok.budget x
    have t := depthBound D ok.budget (stored D x D.G.e)
    unfold limit
    omega
  exact (ok.exactReport _ _).mp ((unobservable D.plan (ok.restores u)).trans e)

#print axioms converge
#print axioms reliable
end OperationalNetwork.Actica.SingleRun.Inquiry.Engine
