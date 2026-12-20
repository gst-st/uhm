import ActicaClosedRoute
import InquiryBranching
set_option autoImplicit false

/-! Reuse the same operation in opposite directions. The two success
conditions differ only on overshoots. No response label is part of them. -/
namespace UHM.Source.Feedback
open OperationalNetwork.Inquiry.Brood Contact

variable {m g : Table} {s i j : Nat}

def Advance (m : Table) (i j : Nat) := j < m i j ∧ i < m j i
def Together (m : Table) (i j : Nat) := m i j = j+1 ∧ m j i = i+1
def Lag (m : Table) (s : Nat) := Tracks m s (s+1)
def Lead (m : Table) (s : Nat) := Tracks m (s+1) s
def Locked (m : Table) (s : Nat) := Lag m s ∨ Lead m s

/-- Only stages at least s are refreshed, including actuator stages.
There is no bound on the number of available actions. -/
def Exclusive (test : Nat → Nat → Prop) (s : Nat) :=
  ∀ i j a, s ≤ i → s ≤ j → s ≤ a → test i a → test j a → i = j

theorem Local.lag (h : Local m) (slow : Lag m s) (hi : s ≤ i) (lt : i < j) :
    m i j = j := by
  have f := slow (j-(s+1))
  rw [show s+(j-(s+1)) = j-1 by omega,show s+1+(j-(s+1)) = j by omega] at f
  have le := h.command (show i ≤ j-1 by omega) j
  have := h.retain i j
  omega

theorem Local.lead (h : Local m) (fast : Lead m s) (hi : s ≤ i) (lt : i < j) :
    i+1 < m j i := by
  have f := fast (i-s)
  rw [show s+1+(i-s) = i+1 by omega,show s+(i-s) = i by omega] at f
  have := h.command (show i+1 ≤ j by omega) i
  omega

theorem Local.progress (h : Local m) (slow : Lag m s) (hi : s ≤ i) (hj : s ≤ j) :
    Advance m i j ↔ i = j := by
  refine ⟨fun e => ?_,?_⟩
  · rcases Nat.lt_trichotomy i j with l|same|r
    · exact False.elim (Nat.ne_of_gt e.1 (h.lag slow hi l))
    · exact same
    exact False.elim (Nat.ne_of_gt e.2 (h.lag slow hj r))
  rintro rfl
  simp [Advance,h.sync i]

theorem Local.advance_iff (h : Local m) :
    Exclusive (Advance m) s ↔ Lag m s := by
  refine ⟨fun ex t => ?_,fun slow i j a hi hj ha x y =>
    ((h.progress slow hi ha).mp x).trans ((h.progress slow hj ha).mp y).symm⟩
  let k := s+t
  have le : s ≤ k := Nat.le_add_right _ _
  rw [show s+1+t = k+1 by unfold k;omega]
  change m k (k+1) = k+1
  have lo := h.retain k (k+1)
  apply Nat.le_antisymm _ lo
  apply Nat.le_of_not_gt
  intro bad
  have other := h.command (Nat.le_succ k) k
  rw [h.sync k] at other
  have e := ex k (k+1) (k+1) le (by omega) (by omega) ⟨bad,other⟩
    (by simp [Advance,h.sync (k+1)])
  omega

theorem Local.rigid (h : Local m) (lock : Locked m s) (hi : s ≤ i) (hj : s ≤ j) :
    Together m i j ↔ i = j := by
  have off {p q : Nat} (hp : s ≤ p) (l : p < q) (e : Together m p q) : False := by
    rcases lock with a|a
    · exact Nat.ne_of_lt (show q < m p q from e.1.symm ▸ Nat.lt_succ_self q)
        (h.lag a hp l).symm
    exact Nat.ne_of_lt (h.lead a hp l) e.2.symm
  constructor
  · intro e
    rcases Nat.lt_trichotomy i j with lt|eq|gt
    · exact False.elim (off hi lt e)
    · exact eq
    exact False.elim (off hj gt ⟨e.2,e.1⟩)
  rintro rfl
  exact ⟨h.sync _,h.sync _⟩

theorem Local.conflict (h : Local m) (lock : Locked m s) :
    Exclusive (Together m) s := by
  intro i j a hi hj ha x y
  exact ((h.rigid lock hi ha).mp x).trans ((h.rigid lock hj ha).mp y).symm

theorem Local.at_boundary (h : Local m) (settled : Settles m g) :
    ¬ Together g s (s+1) ↔ Locked m s := by
  have n := h.next settled
  rw [Locked,Lag,Lead,← h.tracking settled,← h.tracking settled]
  have l := n.retain s (s+1)
  have u := n.command (show s ≤ s+1 by omega) (s+1)
  have a := n.command (show s ≤ s+1 by omega) s
  have b := n.signal (s+1) (show s ≤ s+1 by omega)
  rw [n.sync _] at u a b
  unfold Together
  constructor
  · intro no
    by_cases eq : g s (s+1) = s+1
    · exact Or.inl eq
    exact Or.inr (by apply Decidable.byContradiction;intro bad;exact no ⟨by omega,by omega⟩)
  rintro (e|e) ⟨x,y⟩ <;> omega

theorem Local.lock_next (h : Local m) (settled : Settles m g) (lock : Locked m s) :
    Locked g s := by
  rcases lock with slow|fast
  · left
    exact fun t => (h.tracking settled _ _).mpr (Tracks.later slow t)
  right
  exact fun t => (h.tracking settled _ _).mpr (Tracks.later fast t)

/-- A single boundary contact decides conflict over the entire tail. -/
theorem Local.exclusive_iff (h : Local m) (settled : Settles m g) :
    Exclusive (Together g) s ↔ Locked m s := by
  refine ⟨fun ex => (h.at_boundary settled).mp ?_,fun lock =>
    (h.next settled).conflict (h.lock_next settled lock)⟩
  intro e
  have n := h.next settled
  exact Nat.ne_of_lt (Nat.lt_succ_self s) (ex s (s+1) (s+1) (by omega) (by omega)
    (by omega) e ⟨n.sync _,n.sync _⟩)

def Responds (g : Table) := ∃ i j, g i j ≠ j+1

/-- Any residual dependence on the command forces a one-step lock
somewhere, even when the last transient differs between preparations. -/
theorem Local.eventual (h : Local m) (settled : Settles m g) :
    Responds g ↔ ∃ s, Exclusive (Together m) s ∧ Exclusive (Together g) s := by
  constructor
  · rintro ⟨i,j,ne⟩
    obtain ⟨s,p⟩ := settled i j
    have echo : Tracks m (g i j+s) (j+1+s) := by
      intro t
      have e := p (s+t+1) (by omega)
      rw [play,p _ (by omega)] at e
      rw [Nat.add_assoc,Nat.add_assoc (j+1),show j+1+(s+t)=j+(s+t+1) by omega]
      exact e
    suffices z : ∃ k, Locked m k by
      obtain ⟨k,lock⟩ := z
      exact ⟨k,h.conflict lock,(h.exclusive_iff settled).mpr lock⟩
    rcases Nat.lt_or_ge (g i j) (j+1) with lt|ge
    · have lo := (h.bounds settled i j).2
      rw [show g i j = j by omega,show j+1+s=j+s+1 by omega] at echo
      exact ⟨j+s,Or.inl echo⟩
    refine ⟨g i j+s-1,Or.inr ?_⟩
    intro t
    rw [show g i j+s-1+1=g i j+s by omega]
    have l := h.signal (g i j+s+t) (show j+1+s+t ≤ g i j+s-1+t by omega)
    have u := h.signal (g i j+s+t) (show g i j+s-1+t ≤ g i j+s+t by omega)
    rw [h.sync _] at u
    rw [echo] at l
    omega
  rintro ⟨s,_,ex⟩
  have no := (h.at_boundary settled).mpr ((h.exclusive_iff settled).mp ex)
  by_cases e : g s (s+1) = s+1+1
  · exact ⟨s+1,s,fun x => no ⟨e,x⟩⟩
  exact ⟨s,s+1,e⟩

theorem Local.immediate (h : Local m) (settled : Settles m g) (no : NoLastLoss m) :
    Responds g ↔ Exclusive (Together g) 0 := by
  rw [h.eventual settled]
  refine ⟨?_,fun ex => ⟨0,h.conflict ((h.exclusive_iff settled).mp ex),ex⟩⟩
  rintro ⟨s,_,ex⟩
  apply (h.exclusive_iff settled).mpr
  rcases (h.exclusive_iff settled).mp ex with slow|fast
  · left
    exact no 0 1 s (by rw [Nat.zero_add,Nat.add_comm 1 s];exact slow)
  right
  exact no 1 0 s (by rw [Nat.zero_add,Nat.add_comm 1 s];exact fast)

/- A genuine production test. Both calls use the descriptions,
states and resources of the respective rays. -/
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open SelfTrace
variable {M : AutRealObj} {S : Actica13Sig} {c : Nat → S.C.Obj}
  {C : SelfReproCert M} {x : State M} {place : State M → S.C.Obj}

def MatchAt (C : SelfReproCert M) (x : State M) (i j : Nat) :=
  callAt C x i j = some (history C x (j+1)).val ∧
  callAt C x j i = some (history C x (i+1)).val

theorem matches_iff (link : Link S c C x m place) (ord : OrderedRay S c)
    (fuel : Cross C x m) (i j : Nat) :
    MatchAt C x i j ↔ Together m i j := by
  simp only [MatchAt,Together,call_eq fuel,Option.some.injEq,ages link ord]

theorem Local.activation (h : Local m) : Influence m := by
  exact ⟨0,0,2,by have := h.retain 0 2;rw [h.sync 0];omega⟩

def stage (s : Nat) (u : Bool) := if u then s+1 else s

theorem stage_le (s : Nat) (u : Bool) : s ≤ stage s u := by
  cases u
  · exact Nat.le_refl s
  exact Nat.le_succ s

theorem stage_inj (s : Nat) (p q : Bool) : stage s p = stage s q ↔ p = q := by
  refine ⟨fun e => ?_,congrArg (stage s)⟩
  cases p <;> cases q
  · rfl
  · exact False.elim (Nat.ne_of_lt (Nat.lt_succ_self s) e)
  · exact False.elim (Nat.ne_of_lt (Nat.lt_succ_self s) e.symm)
  rfl

/-- Both orientations actuate via an ordinary extra self-application.
We test changes in the two products, never equality of labels. -/
def meet (m : Table) (s : Nat) : Bed Bool Bool Unit where
  sites := [false,true]
  slots p a :=
    let i := stage s p
    let j := stage s a
    if m i j = j+1 ∧ m j i = i+1 then [()] else []

theorem Local.reduce (h : Local m) (lock : Locked m s) : meet m s = pair := by
  have one (p a : Bool) :
      Together m (stage s p) (stage s a) ↔ p = a := by
    rw [h.rigid lock (stage_le _ _) (stage_le _ _)]
    exact stage_inj _ _ _
  unfold Together at one
  unfold meet pair
  congr 1
  funext p a
  simp only [one]

variable {B n A : Nat} {d : Pair n}

/-- A contact takes two raw renewals. Its display can be calibrated at a
different time scale. No selection test occurs inside the birth rule. -/
def descendants (m g : Table) (s A : Nat) (d : Pair n) (t : Nat) :=
  if (List.range t).all d.live then
    (meet m s).total (displayAt g A d) (bank n) t else 0

theorem Local.count (h : Local m) (lock : Locked m s) (g : Table) (A : Nat)
    (d : Pair n) : descendants m g s A d = population g A d := by
  funext t
  rw [descendants,h.reduce lock,population_at]
  rfl

theorem from_contact (h : Motion m B) (slow : Lag m 0) (wide : n ≤ A)
    (consistent : LawInterval.Congruent (dyn (effective m B)) (kernel d.view)) :
    Expands (descendants m (effective m B) 0 A d) ↔ Compatible (effective m B) d := by
  rw [h.toLocal.count (Or.inl slow)]
  exact selection (h.candidate slow) h.fw wide consistent

/- Two identical channels from a conservative reversible interaction.
The chosen outputs and the other input bits stay fixed across both
preparations. Actions can be any stages in the accessible tail. -/
open OperationalNetwork.Inquiry.Branching

theorem generated {F : OperationalNetwork.Inquiry.Branching.State n →
      OperationalNetwork.Inquiry.Branching.State n}
    (rev : Reversible F) (mass : Conserves F) (mix : ¬ Wires F)
    (link : Link S c C x m place) (ord : OrderedRay S c) (fuel : Cross C x m)
    (h : Local m) (lock : Locked m s) :
    ∃ l r i p q, Edge l r i ∧ p ≠ q ∧
      ∀ z, z = l ∨ z = r →
        let u := stage s (F z p)
        let v := stage s (F z q)
        MatchAt C x u u ∧ MatchAt C x v v ∧
        ∀ a, s ≤ a → MatchAt C x u a → ¬ MatchAt C x v a := by
  obtain ⟨l,r,i,p,_,q,edge,_,ne,_,rise,_,fall⟩ := (branching_iff rev mass).mpr mix
  refine ⟨l,r,i,p,q,edge,ne,fun z which => ?_⟩
  simp only [matches_iff link ord fuel]
  refine ⟨⟨h.sync _,h.sync _⟩,⟨h.sync _,h.sync _⟩,fun a ha e f => ?_⟩
  have same := h.conflict lock _ _ a (stage_le _ _) (stage_le _ _) ha e f
  have e := (stage_inj _ _ _).mp same
  rcases which with rfl|rfl
  · exact Bool.false_ne_true (rise.1.symm.trans (e.trans fall.2))
  exact Bool.false_ne_true (fall.1.symm.trans (e.symm.trans rise.2))

def Covers (m : Table) (s w n : Nat) :=
  ∃ (read : Nat → Fin n) (choose : Fin n → Nat), ∀ i, s ≤ i → i < s+w →
    s ≤ choose (read i) ∧ Together m i (choose (read i))

/-- One fresh report, any deterministic actuator. Exact cost including
the zero-width case (no total encoder into the empty alphabet). -/
theorem Local.capacity (h : Local m) (lock : Locked m s) (w n : Nat) :
    Covers m s w n ↔ 0 < n ∧ w ≤ n := by
  constructor
  · rintro ⟨read,choose,ok⟩
    refine ⟨Nat.lt_of_le_of_lt (Nat.zero_le _) (read s).isLt,Nat.le_of_not_gt ?_⟩
    intro small
    apply noInjection n (fun i => (read (s+i)).val) (fun i => (read _).isLt)
    intro i j li lj same
    have e : read (s+i) = read (s+j) := Fin.ext same
    have a := ok (s+i) (by omega) (by omega)
    have b := ok (s+j) (by omega) (by omega)
    rw [e] at a
    exact Nat.add_left_cancel (h.conflict lock _ _ _ (by omega : s ≤ s+i)
      (by omega : s ≤ s+j) a.1 a.2 b.2)
  rintro ⟨pos,bound⟩
  refine ⟨fun i => ⟨min (i-s) (n-1),by omega⟩,fun a => s+a.val,fun i lo hi => ?_⟩
  change s ≤ s+min (i-s) (n-1) ∧ Together m i (s+min (i-s) (n-1))
  rw [show s+min (i-s) (n-1)=i by omega]
  exact ⟨lo,h.sync _,h.sync _⟩

/-- With no final loss, sensitivity at any preparation turns into a
sharp cost on every initial segment of the raw and settled dynamics. -/
theorem Local.price (h : Local m) (settled : Settles m g) (no : NoLastLoss m)
    (sensitive : Responds g) (w n : Nat) :
    (Covers m 0 w n ↔ 0 < n ∧ w ≤ n) ∧ (Covers g 0 w n ↔ 0 < n ∧ w ≤ n) := by
  have lock := (h.exclusive_iff settled).mp ((h.immediate settled no).mp sensitive)
  exact ⟨h.capacity lock w n,(h.next settled).capacity (h.lock_next settled lock) w n⟩

end UHM.Source.Feedback
