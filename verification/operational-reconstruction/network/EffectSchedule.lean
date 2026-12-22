import EffectReplay

/-! Replay from the stream of transmitted symbols alone. The output may
carry a transient tag invisible to all experimental probes. The receiver
knows the alphabet, not the generator or the prefix before handoff. -/
set_option autoImplicit false
namespace UHM.EffectRetention.Schedule
open OperationalNetwork.Bell
open OperationalNetwork.Actica.Tail (repeatVisit)

variable {M : Nat}
abbrev Word (M : Nat) := Nat → Fin M
abbrev Pair (M : Nat) := Fin (M+1) × Fin (M+1)

def pairs (M : Nat) : List (Pair M) :=
  (List.finRange (M+1)).flatMap fun i => (List.finRange (M+1)).map (i, ·)

def matchesAt (w : Word M) (ij : Pair M) : Bool :=
  decide (ij.1.val < ij.2.val ∧ w ij.1.val = w ij.2.val)

theorem existsMatch (w : Word M) :
    ((pairs M).find? (matchesAt w)).isSome := by
  obtain ⟨i,j,lt,le,e⟩ := repeatVisit (List.finRange M) List.mem_finRange w
  rw [List.length_finRange] at le
  let a : Fin (M+1) := ⟨i,by omega⟩
  let b : Fin (M+1) := ⟨j,by omega⟩
  have mem : (a,b) ∈ pairs M :=
    List.mem_flatMap.mpr ⟨a,List.mem_finRange _,List.mem_map.mpr ⟨b,List.mem_finRange _,rfl⟩⟩
  cases h : (pairs M).find? (matchesAt w) with
  | some => rfl
  | none =>
    exact False.elim ((List.find?_eq_none.mp h _ mem) (decide_eq_true (show
      a.val < b.val ∧ w a.val = w b.val from ⟨lt,e⟩)))

def collision (w : Word M) : Pair M :=
  ((pairs M).find? (matchesAt w)).get (existsMatch w)

theorem same (w : Word M) :
    (collision w).1.val < (collision w).2.val ∧ w (collision w).1.val = w (collision w).2.val := by
  apply of_decide_eq_true
  change matchesAt w (collision w) = true
  apply List.find?_some (l := pairs M)
  exact (Option.some_get (existsMatch w)).symm

/-- First multiple of p at or beyond m. -/
def align (m p : Nat) := if m % p = 0 then m else m - m % p + p

def cost (m : Nat) := max m (2*m-2)

theorem bounds {m p : Nat} (pos : 0 < p) (le : p ≤ m) :
    m ≤ align m p ∧ align m p ≤ cost m ∧ p ∣ align m p := by
  unfold align cost
  split
  · rename_i h
    exact ⟨Nat.le_refl _,by omega,Nat.dvd_of_mod_eq_zero h⟩
  · rename_i h
    have strict : p < m := by
      by_cases e : p = m
      · exact False.elim (h (e ▸ Nat.mod_self _))
      · omega
    have small := Nat.mod_lt m pos
    refine ⟨by omega,by omega,?_⟩
    have eq := Nat.mod_add_div m p
    rw [show m - m%p = p*(m/p) by omega]
    exact Nat.dvd_add (Nat.dvd_mul_right _ _) (Nat.dvd_refl _)

def plan (w : Word M) := align M ((collision w).2.val - (collision w).1.val)

def Causal (s : Word M → Nat) :=
  ∀ u v, (∀ k ≤ s u, u k = v k) → s v = s u

theorem planCausal : Causal (M := M) plan := by
  intro u v agree
  have lo : M ≤ plan u := (bounds (Nat.sub_pos_of_lt (same u).1) (by omega : _ ≤ M)).1
  have eq : matchesAt v = matchesAt u := by
    funext ij
    unfold matchesAt
    rw [agree _ (by omega : ij.1.val ≤ plan u),agree _ (by omega : ij.2.val ≤ plan u)]
  have matched : collision v = collision u := by
    apply Option.some.inj
    exact (Option.some_get (existsMatch v)).trans
      ((congrArg (fun f => (pairs M).find? f) eq).trans (Option.some_get (existsMatch u)).symm)
  unfold plan
  rw [matched]

variable {X : Type} {D : X → X} {R : X → X → Prop} {q : X → Fin M}

def stream (D : X → X) (q : X → Fin M) (x : X) : Word M := fun t => q (orbit D t x)

/-- At a returning phase a collision anywhere along the next path
certifies a period at its start, even if q itself never comes back. -/
theorem replay (h : Transfer D R q) {x : X} (back : Returns D R x) :
    let t := plan (stream D q x)
    M ≤ t ∧ t ≤ cost M ∧ R (orbit D t x) x := by
  let w := stream D q x
  let i := (collision w).1.val
  let j := (collision w).2.val
  have lt : i < j := (same w).1
  have le : j ≤ M := Nat.le_of_lt_succ (collision w).2.isLt
  obtain ⟨lo,hi,k,eq⟩ := bounds (Nat.sub_pos_of_lt lt) (by omega : j-i ≤ M)
  refine ⟨lo,hi,?_⟩
  have cycle : R (orbit D (j-i) x) x := by
    obtain ⟨m,r⟩ := back
    have later : Returns D R (orbit D (j-i) x) := by
      refine ⟨m,?_⟩
      rw [plus,Nat.add_comm,← plus]
      exact h.forward r _
    apply h.reflect later ⟨m,r⟩ (m := i+1)
    rw [plus,show j-i+(i+1) = j+1 by omega]
    exact h.eq.symm (h.complete _ _ (same w).2)
  have many (a : Nat) : R (orbit D ((j-i)*a) x) x := by
    induction a with
    | zero => exact h.eq.refl _
    | succ a ih =>
      rw [Nat.mul_succ,← plus]
      exact h.eq.trans (h.forward ih _) cycle
  change R (orbit D (align M (j-i)) x) x
  rw [eq]
  exact many k

/-- The lower bound already holds for sources with a private counter.
Only the phase modulo the period is experimentally visible. -/
def phase (p a b : Nat) := a % p = b % p

theorem counter {p : Nat} (q : Nat → Fin M) (dec : ∀ a b, q a = q b → phase p a b) :
    Transfer Nat.succ (phase p) q := by
  have next (a b : Nat) (e : phase p a b) : phase p (a+1) (b+1) := by
    unfold phase at *
    rw [Nat.add_mod, Nat.add_mod b, e]
  exact ⟨⟨fun _ => rfl,Eq.symm,Eq.trans⟩,next,fun a b e => next a b (dec a b e)⟩

theorem walk (n a : Nat) : orbit Nat.succ n a = a+n := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg Nat.succ ih

theorem late (a M : Nat) (le : M ≤ a) : ∃ x, orbit Nat.succ M x = a :=
  ⟨a-M,by rw [walk]; omega⟩

def Tested (s : Word M → Nat) :=
  ∀ p (q : Nat → Fin M) a, Transfer Nat.succ (phase p) q →
    (∃ x, orbit Nat.succ M x = a) →
    let t := s (stream Nat.succ q a)
    0 < t ∧ phase p (orbit Nat.succ t a) a

theorem sufficient : Tested (M := M) plan := by
  rintro p q a h ⟨x,rfl⟩
  have back := h.recurrence (repeatAt (List.finRange M) List.mem_finRange _ _ x M
    (by simp))
  obtain ⟨lo,_,eq⟩ := replay h back
  exact ⟨Nat.lt_of_lt_of_le (q 0).pos lo, eq⟩

/-- All normal zero phases send p. At just one transfer a private
tag changes the message to 0. Both messages indicate the same phase. -/
def tagged (p a : Nat) (hp : 0 < p) (t : Nat) : Fin (p+1) :=
  if t = a then 0 else
    if t % p = 0 then Fin.last p else ⟨t % p, Nat.lt_succ_of_lt (Nat.mod_lt _ hp)⟩

theorem decode {p a : Nat} (hp : 0 < p) (ha : a % p = 0) (t : Nat) :
    (tagged p a hp t).val % p = t % p := by
  unfold tagged
  split
  · subst t
    exact (Nat.zero_mod p).trans ha.symm
  · split
    · rename_i e
      exact (Nat.mod_self p).trans e.symm
    · exact Nat.mod_mod _ _

theorem atZero {p a t : Nat} (ha : a % p = 0) :
    phase p (orbit Nat.succ t a) a ↔ t % p = 0 := by
  unfold phase
  rw [walk, Nat.add_mod, ha, Nat.zero_add, Nat.mod_mod]

/-- Same M-symbol stream through step M-1. The longer wheel forbids
stopping there. The shorter wheel then cannot return before 2(M-1).
Both handoffs occur at the same age, at least M. -/
theorem sharp {p : Nat} (hp : 0 < p) (s : Word (p+1) → Nat)
    (causal : Causal s) (works : Tested s) :
    ∃ (q : Nat → Fin (p+1)) (a : Nat), Transfer Nat.succ (phase p) q ∧
      (∃ x, orbit Nat.succ (p+1) x = a) ∧ cost (p+1) ≤ s (stream Nat.succ q a) := by
  let a := p*(p+1)
  have ha : a % p = 0 := Nat.mod_eq_zero_of_dvd (Nat.dvd_mul_right ..)
  have hb : a % (p+1) = 0 := Nat.mod_eq_zero_of_dvd (Nat.dvd_mul_left ..)
  obtain ⟨start,path⟩ := late a (p+1) (by unfold a; exact Nat.le_mul_of_pos_left _ hp)
  let u := tagged p a hp
  let v := fun t : Nat => (⟨t % (p+1),Nat.mod_lt _ (Nat.succ_pos p)⟩ : Fin (p+1))
  have hu : Transfer Nat.succ (phase p) u := by
    apply counter
    intro i j sameTag
    unfold phase
    rw [← decode hp ha i,← decode hp ha j]
    exact congrArg (fun z : Fin (p+1) => z.val % p) sameTag
  have hv : Transfer Nat.succ (phase (p+1)) v :=
    counter _ (fun _ _ e => congrArg Fin.val e)
  have sameWord (k : Nat) (le : k ≤ p) : stream Nat.succ u a k = stream Nat.succ v a k := by
    apply Fin.ext
    unfold stream
    rw [walk]
    change (tagged p a hp (a+k)).val = (a+k) % (p+1)
    rw [Nat.add_mod a k (p+1),hb,Nat.zero_add,Nat.mod_mod,Nat.mod_eq_of_lt (by omega : k < p+1)]
    unfold tagged
    have m : (a+k) % p = k % p := by rw [Nat.add_mod,ha,Nat.zero_add,Nat.mod_mod]
    split
    · rename_i e
      exact (show 0 = k by omega)
    · split
      · rename_i e
        rw [m] at e
        by_cases eq : k = p
        · exact eq.symm
        · rw [Nat.mod_eq_of_lt (by omega : k < p)] at e
          omega
      · rename_i miss
        rw [m] at miss
        exact m.trans (Nat.mod_eq_of_lt (by
          by_cases e : k = p
          · subst k
            have := Nat.mod_self p
            contradiction
          · omega))
  refine ⟨u,a,hu,⟨start,path⟩,?_⟩
  let t := s (stream Nat.succ u a)
  obtain ⟨pos,short⟩ := works p u a hu ⟨start,path⟩
  have r : t % p = 0 := (atZero ha).mp short
  have gt : p < t := by
    by_cases e : t ≤ p
    · have hit := causal (stream Nat.succ u a) (stream Nat.succ v a)
        (fun k le => sameWord k (Nat.le_trans le e))
      have long := (atZero hb).mp (works (p+1) v a hv ⟨start,path⟩).2
      rw [hit,Nat.mod_eq_of_lt (by omega : t < p+1)] at long
      exact False.elim ((Nat.ne_of_gt pos) long)
    · omega
  change cost (p+1) ≤ t
  unfold cost
  rw [Nat.mod_eq_sub_mod (Nat.le_of_lt gt)] at r
  by_cases e : t-p < p
  · rw [Nat.mod_eq_of_lt e] at r
    omega
  · omega

end UHM.EffectRetention.Schedule
