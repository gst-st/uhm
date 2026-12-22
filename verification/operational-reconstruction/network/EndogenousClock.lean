import EndogenousPhase
import OrderPhase
set_option autoImplicit false

/-! A common return of all trajectories and a clock readable on each
trajectory have opposite divisibility conditions. The list fixes only a
choice of origin within each basin. It need not be a list of phases. -/
namespace UHM.EndogenousClock
open OperationalNetwork.Bell
open OrderPhase (Clock tick)
variable {X : Type} {F : X → X} {m : Nat}

def Internal (F : X → X) (m : Nat) :=
  ∃ c : X → Clock m, ∀ x, c (F x) = tick (c x)

def Divides (F : X → X) (p : Nat) := ∀ x n, orbit F n x = x → p ∣ n

theorem tick_iff (i j : Clock m) : j = tick i ↔ (j.val+1) % (m+1) = i.val := by
  have eq : (j.val+1) % (m+1) = if j.val = m then 0 else j.val+1 := by
    split
    · rename_i e; rw [e,Nat.mod_self]
    · exact Nat.mod_eq_of_lt (by omega)
  rw [eq,Fin.ext_iff]
  unfold tick OrderPhase.top
  split <;> split <;> simp only <;> constructor <;> intro <;> omega

theorem necessary (h : Internal F m) : Divides F (m+1) := by
  obtain ⟨c,step⟩ := h
  intro x n ret
  have move (i : Nat) : ((c (orbit F i x)).val+i) % (m+1) = (c x).val := by
    induction i with
    | zero => exact Nat.mod_eq_of_lt (c x).isLt
    | succ i ih =>
      rw [orbit,Nat.add_comm i 1,← Nat.add_assoc,← Nat.mod_add_mod,
        (tick_iff _ _).mp (step _),ih]
  have e := move n
  rw [ret] at e
  have more := Nat.add_mod_eq_add_mod_left (m+1-(c x).val)
    (show ((c x).val+n) % (m+1) = (c x).val % (m+1) from
      e.trans (Nat.mod_eq_of_lt (c x).isLt).symm)
  rw [← Nat.add_assoc,Nat.sub_add_cancel (Nat.le_of_lt (c x).isLt),Nat.mod_self,
    Nat.add_comm,Nat.add_mod_right] at more
  exact Nat.dvd_of_mod_eq_zero more

theorem congruent (h : Divides F (m+1)) (x : X) (u v : Nat)
    (e : orbit F u x = orbit F v x) : u % (m+1) = v % (m+1) := by
  have forward (a b : Nat) (le : a ≤ b) (eq : orbit F a x = orbit F b x) :
      a % (m+1) = b % (m+1) := by
    have d := h (orbit F a x) (b-a) (by rw [EffectRetention.plus,Nat.add_sub_of_le le,eq])
    have r := Nat.add_mod_eq_add_mod_left a
      (show (b-a) % (m+1) = 0 % (m+1) by rw [Nat.mod_eq_zero_of_dvd d,Nat.zero_mod])
    rw [Nat.add_sub_of_le le,Nat.add_zero] at r
    exact r.symm
  rcases Nat.le_total u v with le|le
  · exact forward u v le e
  · exact (forward v u le e.symm).symm

theorem found {Z : Type} {xs : List Z} {p : Z → Bool}
    (hit : ∃ z ∈ xs, p z = true) (fallback : Z) :
    p ((xs.find? p).getD fallback) = true := by
  cases h : xs.find? p with
  | none =>
    obtain ⟨x,mem,ok⟩ := hit
    exact False.elim (List.find?_eq_none.mp h x mem ok)
  | some x => exact List.find?_some h

variable [DecidableEq X]

def visits (F : X → X) (t p : Nat) (x y : X) :=
  (List.range p).any fun i => decide (orbit F (t+i) x = y)

theorem visits_iff (t p : Nat) (x y : X) :
    visits F t p x y = true ↔ ∃ i < p, orbit F (t+i) x = y := by
  simp only [visits,List.any_eq_true,List.mem_range,decide_eq_true_eq]

theorem rotate {t p : Nat} (pos : 0 < p)
    (ret : ∀ x, orbit F (t+p) x = orbit F t x) (x : X) :
    visits F t p (F x) = visits F t p x := by
  funext y
  apply Bool.eq_iff_iff.mpr
  rw [visits_iff,visits_iff]
  constructor
  · rintro ⟨i,lt,e⟩
    rw [OrderFeedback.shift, Nat.add_assoc] at e
    rcases Nat.eq_or_lt_of_le lt with eq|below
    · change i+1 = p at eq
      rw [eq,ret] at e
      exact ⟨0,pos,e⟩
    · exact ⟨_,below,e⟩
  · rintro ⟨(_|i),lt,e⟩
    · exact ⟨p-1,by omega,by rw [OrderFeedback.shift,Nat.add_assoc,Nat.sub_add_cancel pos,ret]; exact e⟩
    · exact ⟨i,by omega,by rw [OrderFeedback.shift,Nat.add_assoc]; exact e⟩

/-- A deterministic offset to the first recurrent state in enumeration
order. Only the residue is stored. No given sensor or initial clock. -/
theorem available (states : List X) (full : ∀ x, x ∈ states) (F : X → X) (m : Nat) :
    Internal F m ↔ Divides F (m+1) := by
  refine ⟨necessary,fun h => ?_⟩
  obtain ⟨p,pos,ret⟩ := EndogenousPhase.commonPeriod states full F
  let t := states.length - 1
  let entry (x : X) := states.find? (visits F t p x)
  have hit (x : X) : ∃ z ∈ states, visits F t p x z = true :=
    ⟨orbit F t x,full _,(visits_iff ..).mpr ⟨0,pos,rfl⟩⟩
  let anchor (x : X) := (entry x).getD x
  have same (x : X) : anchor (F x) = anchor x := by
    have a : entry (F x) = entry x := by
      unfold entry
      rw [rotate pos (fun y => ret y t (Nat.le_refl _))]
    have b : (entry x).isSome = true := List.find?_isSome.mpr (hit x)
    unfold anchor
    rw [a]
    cases e : entry x with
    | none => rw [e] at b; contradiction
    | some _ => rfl
  let arrive (x : X) (i : Nat) := decide (orbit F (t+i) x = anchor x)
  let time (x : X) := t + ((List.range p).find? (arrive x)).getD 0
  have reached (x : X) : orbit F (time x) x = anchor x := by
    have a : visits F t p x (anchor x) = true := found (hit x) x
    have ok : ∃ i ∈ List.range p, arrive x i = true := List.any_eq_true.mp a
    exact of_decide_eq_true (found ok 0)
  refine ⟨fun x => ⟨time x % (m+1),Nat.mod_lt _ (Nat.zero_lt_succ _)⟩,fun x => ?_⟩
  apply (tick_iff ..).mpr
  simp only [Nat.mod_add_mod]
  exact congruent h x _ _ (by rw [← OrderFeedback.shift,reached,same,reached])

end UHM.EndogenousClock
