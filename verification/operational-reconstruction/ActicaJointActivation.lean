import ActicaMotionLaw
import ActicaMoveEffect
import ActicaContactIndependence
set_option autoImplicit false

/-! A joint change in the response of a fixed command must be
distinguished from a newly usable direction on an old command.
No finiteness or one-departure bound in the rectangle theorem. -/
namespace UHM.JointActivation
open BondTree SingleContact MotionLaw
variable {V A : Type} {x u v w : Field V} {F : Field V → Field V}

def Rectangle (x u v w : Field V) :=
  ∀ i, (x i).toNat + (w i).toNat = (u i).toNat + (v i).toNat

def Linear (F : Field V → Field V) :=
  ∀ x u v w, Rectangle x u v w → Rectangle (F x) (F u) (F v) (F w)

private def low (x y : Field V) : Field V := fun i => x i && y i
private def high (x y : Field V) : Field V := fun i => x i || y i

private theorem ends :
    Rectangle x u v w ↔ low x w = low u v ∧ high x w = high u v := by
  have point (a b c d : Bool) :
      a.toNat + d.toNat = b.toNat + c.toNat ↔
      (a && d) = (b && c) ∧ (a || d) = (b || c) := by
    cases a <;> cases b <;> cases c <;> cases d <;> decide
  constructor
  · intro p
    exact ⟨funext fun i => ((point _ _ _ _).mp (p i)).1,
           funext fun i => ((point _ _ _ _).mp (p i)).2⟩
  rintro ⟨l,h⟩ i
  exact (point _ _ _ _).mpr ⟨congrFun l i,congrFun h i⟩

private theorem equal {x y : Field V} (h : Below x y) (k : Below y x) : x = y := by
  funext i
  have a := h i
  have b := k i
  cases e : x i <;> cases t : y i <;> simp [e,t] at a b ⊢

theorem forward {G : Field V → Field V}
    (m : SingleContact.Monotone F) (p : SingleContact.Monotone G)
    (l : ∀ z, G (F z) = z) (r : ∀ z, F (G z) = z) : Linear F := by
  have a {H : Field V → Field V} (t : SingleContact.Monotone H) (s z : Field V) :
      Below (H (low s z)) (low (H s) (H z)) := by
    intro i e
    exact Bool.and_eq_true_iff.mpr
      ⟨t _ s (fun _ h => (Bool.and_eq_true_iff.mp h).1) i e,
       t _ z (fun _ h => (Bool.and_eq_true_iff.mp h).2) i e⟩
  have b {H : Field V → Field V} (t : SingleContact.Monotone H) (s z : Field V) :
      Below (high (H s) (H z)) (H (high s z)) := by
    intro i e
    rcases Bool.or_eq_true_iff.mp e with j|j
    · exact t s _ (fun _ h => Bool.or_eq_true_iff.mpr (.inl h)) i j
    exact t z _ (fun _ h => Bool.or_eq_true_iff.mpr (.inr h)) i j
  have lo (s z) : low (F s) (F z) = F (low s z) := by
    have k := m _ _ (a p (F s) (F z))
    rw [r,l,l] at k
    exact equal k (a m s z)
  have hi (s z) : high (F s) (F z) = F (high s z) := by
    have k := m _ _ (b p (F s) (F z))
    rw [r,l,l] at k
    exact equal (b m s z) k
  intro x u v w j
  obtain ⟨d,e⟩ := ends.mp j
  exact ends.mpr ⟨by rw [lo,lo,d],by rw [hi,hi,e]⟩

/-- Return after a second application makes preservation of order
equivalent to an empty baseline and zero mixed response at each site. -/
theorem criterion (ret : ∀ z, F (F z) = z) :
    SingleContact.Monotone F ↔ F (fun _ => false) = (fun _ => false) ∧ Linear F := by
  constructor
  · intro m
    refine ⟨?_,forward m m ret ret⟩
    let z : Field V := fun _ => false
    have a : Below z (F z) := fun _ e => False.elim (Bool.noConfusion e)
    have t := m _ _ a
    rw [ret] at t
    exact equal t (fun _ e => False.elim (Bool.noConfusion e))
  rintro ⟨zero,add⟩ x y h i e
  let rest : Field V := fun j => y j && !x j
  have p : Rectangle (fun _ => false) x rest y := by
    intro j
    have k := h j
    cases a : x j <;> cases b : y j <;> simp [rest,a,b] at k ⊢
  have t := add _ _ _ _ p i
  rw [zero,e] at t
  cases k : F y i with
  | true => rfl
  | false => simp [k] at t; omega

theorem word {H : A → Field V → Field V}
    (h : ∀ a, SingleContact.Monotone (H a) ∧ ∀ z, H a (H a z) = z)
    (cs : List A) : Linear (fun s => play H s cs) := by
  induction cs with
  | nil => exact fun _ _ _ _ p => p
  | cons a cs ih =>
    intro x u v w p
    exact ih _ _ _ _ (((criterion (h a).2).mp (h a).1).2 x u v w p)

theorem fourth (h : Linear F) (p : Rectangle x u v w)
    (i : F x = x) (j : F u = u) (k : F v = v) : F w = w := by
  funext t
  have a := h _ _ _ _ p t
  rw [i,j,k,← p t] at a
  have b := Nat.add_left_cancel a
  cases c : F w t <;> cases d : w t <;> simp [c,d] at b ⊢

variable [DecidableEq V]

theorem probes {e f : Edge V} (s : MoveEffect.Separate e f) (x : Field V) :
    Rectangle x (exchange e x) (exchange f x) (exchange f (exchange e x)) := by
  intro i
  by_cases a : i = f.1
  · subst i
    simp [exchange,Ne.symm s.1,Ne.symm s.2.2.1,Ne.symm s.2.1,Ne.symm s.2.2.2]
  by_cases b : i = f.2
  · subst i
    simp [exchange,a,Ne.symm s.1,Ne.symm s.2.2.1,Ne.symm s.2.1,Ne.symm s.2.2.2]
  simp only [exchange,a,b,ite_false]
  exact Nat.add_comm _ _

/-- A single external control bit suffices for a first nontrivial
response even with involution, conservation and a single departure. -/
def control (e f : Edge V) (z : Field V) : Field V :=
  if z e.2 then exchange (e.1,f.2) z else z

open MoveEffect

theorem triggered {e f : Edge V} (a : Ready x e) (b : Ready x f) (s : Separate e f)
    (vs : List V) (nd : vs.Nodup) (all : ∀ i, i ∈ vs) :
    let Q := control e f
    let y := exchange f (exchange e x)
    ContactIndependence.Preserves vs Q ∧ (∀ z, Q (Q z) = z) ∧ OneLoss Q ∧
    Q x = x ∧ Q (exchange e x) = exchange e x ∧ Q (exchange f x) = exchange f x ∧
    Q y ≠ y ∧ ¬ SingleContact.Monotone Q := by
  intro Q y
  have swap := (SingleContact.criterion vs all _).mpr
    (.inr ⟨e.1,f.2,s.2.1,rfl⟩)
  have up : ∀ z, exchange (e.1,f.2) z e.2 = z e.2 := by
    intro z
    simp [exchange,Ne.symm a.apart,s.2.2.2]
  have ret : ∀ z, Q (Q z) = z := by
    intro z
    cases t : z e.2 <;> simp [Q,control,t,up]
  have l : Q x = x := by simp [Q,control,a.2]
  have m : Q (exchange e x) = exchange e x := by
    have eq : exchange e x (e.1,f.2).1 = exchange e x (e.1,f.2).2 := by
      simp [exchange,a.2,b.2,Ne.symm s.2.1,Ne.symm s.2.2.2]
    simp [Q,control,exchange_fixed eq]
  have n : Q (exchange f x) = exchange f x := by
    have eq : exchange f x e.2 = false := by simp [exchange,s.2.2.1,s.2.2.2,a.2]
    simp [Q,control,eq]
  have new : Q y ≠ y := by
    intro same
    have k := congrFun same e.1
    have highBit : y e.2 = true := by
      simp [y,exchange,s.2.2.1,s.2.2.2,Ne.symm a.apart,a.1]
    have lost : y e.1 = false := by simp [y,exchange,s.1,s.2.1,a.2]
    have filled : y f.2 = true := by
      simp [y,exchange,Ne.symm s.1,Ne.symm s.2.2.1,b.1]
    simp [Q,control,highBit,exchange,lost,filled] at k
  refine ⟨?_,ret,?_,l,m,n,new,fun h =>
    new (fourth ((criterion ret).mp h).2 (probes s x) l m n)⟩
  · intro z
    unfold Q control
    split
    · exact conserved vs nd all _ swap z
    rfl
  intro z i j pi pj qi qj
  cases t : z e.2 with
  | false => simp [Q,control,t,pi] at qi
  | true =>
    simp only [Q,control,t,ite_true] at qi qj
    exact swap.2.2 _ _ _ pi pj qi qj

end UHM.JointActivation
