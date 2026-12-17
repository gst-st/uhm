import ActicaMisfire
import ActicaSelectionPulse
set_option autoImplicit false

/-! An error detector is compiled from the response table. At run time
it can see only the command, the old display and the new display. -/
namespace OperationalNetwork.Actica.Policy
open Autonomy
variable {S B A P : Type} (D : Plant S B A)

def mismatch (alarm : A → B → B → Bool) (a : A) (x : S) : Bool :=
  alarm a (D.f x) (D.f (D.act a x))

def Sound (alarm : A → B → B → Bool) :=
  ∀ a x, Fits D x a → mismatch D alarm a x = false

variable [DecidableEq B] [DecidableEq S]

/-- Reject precisely those triples with no correct explanation. -/
def alarm (a : A) (b c : B) :=
  !(D.states.any fun x => decide (D.f x = b ∧ D.f (D.act a x) = c ∧ D.act a x = D.T x))

theorem soundAlarm : Sound D (alarm D) := by
  intro a x ok
  have hit : (D.states.any fun y => decide (D.f y = D.f x ∧
      D.f (D.act a y) = D.f (D.act a x) ∧ D.act a y = D.T y)) = true :=
    List.any_eq_true.mpr ⟨x,D.full _,decide_eq_true ⟨rfl,rfl,ok⟩⟩
  unfold mismatch alarm
  rw [hit]
  rfl

theorem strongest {m : A → B → B → Bool} (h : Sound D m) (a : A) (b c : B)
    (no : alarm D a b c = false) : m a b c = false := by
  rw [alarm,Bool.not_eq_false'] at no
  obtain ⟨x,_,ok⟩ := List.any_eq_true.mp no
  obtain ⟨rfl,rfl,fit⟩ := of_decide_eq_true ok
  exact h a x fit

/- An actuator policy can include private state in S. Its authority
and sensor access must be specified before invoking the theorem. -/
variable (policy : P → S → A)
def forward (p : P) (x : S) := D.act (policy p x) x
def mismatchAt (m : A → B → B → Bool) (p : P) (x : S) := mismatch D m (policy p x) x
def QuietCycle (m : A → B → B → Bool) :=
  ∃ p x d, 0 < d ∧ run (forward D policy p) d x = x ∧
    (∀ i, mismatchAt D policy m p (run (forward D policy p) i x) = false) ∧
    forward D policy p x ≠ D.T x

theorem invisible {m : A → B → B → Bool} (ok : Sound D m)
    (miss : QuietCycle D policy (alarm D)) : QuietCycle D policy m := by
  obtain ⟨p,x,d,pos,ret,h,bad⟩ := miss
  exact ⟨p,x,d,pos,ret,fun i => strongest D ok _ _ _ (h i),bad⟩

variable (turn : P → P) (h : Nat)
local notation "F" => forward D policy
local notation "E" => mismatchAt D policy
local notation "R" => fun m => Pulse.step F (E m) turn h

def Tracks (m : A → B → B → Bool) :=
  ∀ start, ∃ t, ∀ k ≥ t, let z := run (R m) k start; F z.1 z.2.2 = D.T z.2.2

omit [DecidableEq S] [DecidableEq B] in
theorem obstruction {m : A → B → B → Bool} (works : Tracks D policy turn h m) :
    ¬ QuietCycle D policy m := by
  rintro ⟨p,x,d,pos,ret,off,bad⟩
  obtain ⟨t,ok⟩ := works (p,0,x)
  have again (k : Nat) : run (F p) (d*k) x = x := by
    induction k with
    | zero => rfl
    | succ k ih => rw [Nat.mul_succ,append,ih,ret]
  have atTime := ok (d*t) (Nat.le_mul_of_pos_left _ pos)
  dsimp only at atTime
  rw [Pulse.prefixRun F (E m) turn h p 0 x (d*t) (fun i _ => off i),again] at atTime
  exact bad atTime

omit [DecidableEq B] in
theorem silentTail (m : A → B → B → Bool) (z : P × Nat × S)
    (no : ¬ QuietCycle D policy m)
    (off : ∀ i, let w := run (R m) i z; E m w.1 w.2.2 = false) :
    ∀ n ≥ Recall.horizon D.states, let w := run (R m) n z; F w.1 w.2.2 = D.T w.2.2 := by
  obtain ⟨p,c,x⟩ := z
  have silent (i : Nat) : E m p (run (F p) i x) = false := by
    induction i using Nat.strongRecOn with
    | ind i ih =>
      have atTime := off i
      dsimp only at atTime
      rw [Pulse.prefixRun F (E m) turn h p c x i ih] at atTime
      exact atTime
  intro n late
  dsimp only
  rw [Pulse.prefixRun F (E m) turn h p c x n (fun i _ => silent i)]
  obtain ⟨d,pos,period⟩ := Recall.commonPeriod D.states D.full (F p)
  apply Decidable.byContradiction
  intro bad
  apply no
  refine ⟨p,run (F p) n x,d,pos,?_,?_,bad⟩
  · rw [← append,period _ _ late]
  · intro i
    rw [← append]
    exact silent _

/-- A uniformly recovering pointer need not be recognizable. Search
changes pointer only when a locally visible discrepancy consumes the
last credit. Success means eventual agreement of actual transitions. -/
theorem optimal (g : P) (reach : ∀ p, ∃ n, run turn n p = g)
    (good : ∀ x n, h ≤ n → F g (run (F g) n x) = D.T (run (F g) n x)) :
    (∃ m, Sound D m ∧ Tracks D policy turn h m) ↔ ¬ QuietCycle D policy (alarm D) := by
  constructor
  · rintro ⟨m,ok,works⟩ bad
    exact obstruction D policy turn h works (invisible D policy ok bad)
  intro no
  refine ⟨alarm D,soundAlarm D,?_⟩
  intro start
  have clean : ∀ x n, h ≤ n → E (alarm D) g (run (F g) n x) = false :=
    fun x n le => soundAlarm D _ _ (good x n le)
  obtain ⟨t,off⟩ := Pulse.settles D.states D.full F (E (alarm D)) turn h g reach clean start
  have correct := silentTail D policy turn h (alarm D) (run (R (alarm D)) t start) no
    (fun i => by rw [← append]; exact off (t+i) (Nat.le_add_right ..))
  refine ⟨t+Recall.horizon D.states,fun l hl => ?_⟩
  rw [← Nat.add_sub_of_le (show t ≤ l by omega),append]
  exact correct (l-t) (by omega)

namespace Misfire

/-- The actuator remembers the command it is about to issue. Only the
current display and this bit enter the next command. -/
def drive (D : Plant S Bool Bool) (z : Bool × S) :=
  (if D.f z.2 then false else !z.1, D.act z.1 z.2)

def phase (z : Bool × Fin 3) := z.1 = decide (z.2 = 1)

theorem recovered (z : Bool × Fin 3) (n : Nat) (le : 2 ≤ n) :
    let y := run (drive (device false)) n z; Fits (device false) y.2 y.1 := by
  have enters : ∀ q i, phase (run (drive (device false)) 2 (q,i)) := by
    unfold phase
    decide
  have keeps : ∀ q i, phase (q,i) → phase (drive (device false) (q,i)) := by
    unfold phase
    decide
  have correct : ∀ q i, phase (q,i) → Fits (device false) i q := by
    unfold phase Fits
    decide
  apply correct
  induction le with
  | refl => exact enters z.1 z.2
  | @step k _ ih =>
    rw [Nat.succ_eq_add_one,append]
    exact keeps (run (drive (device false)) k z).1 (run (drive (device false)) k z).2 ih

/-- The mechanism always updates the bit, even when a different
strategy controls the plant. The detector has no access to it. -/
def augmented : Plant (Bool × Fin 3) Bool Bool where
  states := [false,true].flatMap fun q => (List.finRange 3).map (Prod.mk q)
  full := by
    rintro ⟨q,i⟩
    exact List.mem_flatMap.mpr ⟨q,by cases q <;> simp,List.mem_map.mpr ⟨i,List.mem_finRange i,rfl⟩⟩
  T z := ((drive (device false) z).1,(device false).T z.2)
  act a z := ((drive (device false) z).1,(device false).act a z.2)
  f z := (device false).f z.2
  menu := [false,true]

def tryBit (other use : Bool) (z : Bool × Fin 3) := if use then z.1 else other

theorem success (other : Bool) (z : Bool × Fin 3) (n : Nat) (le : 2 ≤ n) :
    let f := forward augmented (tryBit other) true
    f (run f n z) = augmented.T (run f n z) :=
  Prod.ext rfl (recovered z n le)

/-- One switchable competitor can be refuted, the other can be
observationally silent forever, even though both menus include the
same successful controller. -/
theorem contrast (other : Bool) :
    (∃ m, Sound augmented m ∧ Tracks augmented (tryBit other) Bool.not 2 m) ↔
    other = true := by
  rw [optimal augmented (tryBit other) Bool.not 2 true
    (by intro p; cases p; exact ⟨1,rfl⟩; exact ⟨0,rfl⟩) (success other)]
  cases other
  · refine ⟨fun good => False.elim (good ?_),fun h => Bool.noConfusion h⟩
    let f := forward augmented (tryBit false) false
    let e := mismatchAt augmented (tryBit false) (alarm augmented) false
    have inside (n : Nat) :
        run f n (false,0) = (false,0) ∨ run f n (false,0) = (true,1) := by
      induction n with
      | zero => exact .inl rfl
      | succ n ih =>
        rw [append]
        rcases ih with h|h <;> rw [h]
        · exact .inr rfl
        · exact .inl rfl
    refine ⟨false,(true,1),2,by decide,rfl,?_,by decide⟩
    intro i
    change e (run f (i+1) (false,0)) = false
    rcases inside (i+1) with h|h <;> rw [h] <;> decide
  · refine ⟨fun _ => rfl,fun _ => ?_⟩
    rintro ⟨p,z,d,pos,ret,off,bad⟩
    cases p
    · let f := forward augmented (tryBit true) false
      let e := mismatchAt augmented (tryBit true) (alarm augmented) false
      have hit : ∀ q i, e (run f 2 (q,i)) = true := by decide
      exact Bool.noConfusion ((hit z.1 z.2).symm.trans (off 2))
    · have good := success true z (d+d) (by omega)
      dsimp only at good
      rw [append,ret,ret] at good
      exact bad good

end Misfire
#print axioms Misfire.contrast
#print axioms Misfire.recovered
#print axioms invisible
#print axioms optimal
end OperationalNetwork.Actica.Policy
