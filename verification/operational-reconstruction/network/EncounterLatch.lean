import EncounterSocket
import JunctionSwitch
set_option autoImplicit false

/-! One moving pulse, one orientation of the pair and one socket.
The two parts of a junction advance whether or not the encounter
can take a step. Only joint visits permit a reading or a step. -/
namespace UHM.EncounterLatch
open EncounterSocket ContactTransport JunctionAccess

variable {X Y : Type} {T : Y → Y} (A B : Route T) (y : Y)

def count : Nat → Nat
  | 0 => 0
  | t+1 => if gate A B t y then count t + 1 else count t

theorem mono {s t : Nat} (h : s ≤ t) : count A B y s ≤ count A B y t := by
  induction h with
  | refl => exact Nat.le_refl _
  | step _ ih => rw [count]; split <;> omega

theorem slots (h : Compatible A B y) (n : Nat) :
    n ≤ count A B y (n * Nat.lcm A.period B.period) := by
  induction n with
  | zero => exact Nat.zero_le _
  | succ n ih =>
    obtain ⟨t,lo,hi,m⟩ := (window A B y (n * Nat.lcm A.period B.period)).mpr h
    rw [Nat.succ_mul]
    apply Nat.le_trans _ (mono A B y hi)
    rw [count,(detected A B y t).mpr m,ite_eq_left rfl]
    exact Nat.succ_le_succ (Nat.le_trans ih (mono A B y lo))

theorem visit (n : Nat) :
    (∃ t, t < (n+1) * Nat.lcm A.period B.period ∧ Meeting A B y t ∧ count A B y t = n) ↔
    Compatible A B y := by
  refine ⟨fun ⟨t,_,m,_⟩ => (accessible A B y).mp ⟨t,m⟩,fun h => ?_⟩
  suffices ∀ k, n < count A B y k → ∃ t, t < k ∧ Meeting A B y t ∧ count A B y t = n from
    this _ (slots A B y h (n+1))
  intro k
  induction k with
  | zero => exact fun lt => False.elim (Nat.not_lt_zero n lt)
  | succ k ih =>
    intro lt
    by_cases earlier : n < count A B y k
    · obtain ⟨t,e,p⟩ := ih earlier
      exact ⟨t,Nat.lt_succ_of_lt e,p⟩
    rw [count] at lt
    split at lt
    · rename_i m
      exact ⟨k,Nat.lt_succ_self _,(detected A B y k).mp m,by omega⟩
    · exact False.elim (earlier lt)

abbrev Cell (X : Type) := Field X × X × X
variable (L : X → X → X) (p : Mirror X) (x : X)

def tick (s : Cell X) : Cell X :=
  if s.1 x then s else (double p s.1,renew L s.2)

def drive (s : Y × Cell X) : Y × Cell X :=
  (T s.1,if touch A B s.1 then tick L p x s.2 else s.2)

def report (s : Y × Cell X) : Option X :=
  if touch A B s.1 && s.2.1 x then some s.2.2.2 else none

theorem clock (s : Cell X) (t : Nat) :
    Nat.repeat (drive A B L p x) t (y,s) =
    (Nat.repeat T t y,Nat.repeat (tick L p x) (count A B y t) s) := by
  induction t with
  | zero => rfl
  | succ t ih =>
    rw [Nat.repeat,ih,drive,count,gate]
    split <;> rfl

variable (a b : X) (f : Field X)
def stage (n : Nat) : Cell X := (signal p f n,line L a b n)

theorem latch (n : Nat) :
    ∃ k, k ≤ n ∧ Nat.repeat (tick L p x) n (stage L p a b f 0) = stage L p a b f k ∧
      (k = n ∨ signal p f k x = true) ∧ (∀ j, j < k → signal p f j x = false) := by
  induction n with
  | zero => exact ⟨0,Nat.le_refl _,rfl,.inl rfl,fun _ h => False.elim (by omega)⟩
  | succ n ih =>
    obtain ⟨k,le,eq,ok,old⟩ := ih
    rw [Nat.repeat,eq,tick]
    change ∃ j, j ≤ n+1 ∧ (if signal p f k x then _ else _) = _ ∧ _
    cases h : signal p f k x with
    | true => exact ⟨k,Nat.le_succ_of_le le,rfl,.inr h,old⟩
    | false =>
      have e : k = n := ok.resolve_right (by rw [h]; decide)
      subst k
      refine ⟨n+1,Nat.le_refl _,rfl,.inl rfl,fun j hj => ?_⟩
      rcases Nat.eq_or_lt_of_le (Nat.le_of_lt_succ hj) with rfl|lt
      · exact h
      · exact old j lt

def machine (t : Nat) :=
  Nat.repeat (drive A B L p x) t (y,stage L p a b f 0)

variable {a b x L f} (e : Encounter L a b)

theorem first (h : One f x) (span : e.frame.Spans x) (t : Nat) :
    ∃ k, k ≤ count A B y t ∧
    (report A B x (machine A B y L e.frame x a b f t) =
      if gate A B t y && signal e.frame f k x then some (line L a b k).2 else none) ∧
    (k = count A B y t ∨ signal e.frame f k x = true) ∧
    (∀ j, j < k → L (line L a b j).2 ≠ L (line L b a j).2) := by
  obtain ⟨k,le,eq,ok,old⟩ := latch L e.frame x a b f (count A B y t)
  rw [machine,clock,eq]
  refine ⟨k,le,rfl,ok,fun j lt same => ?_⟩
  have hit := (atSocket e h span j).mpr same
  rw [old j lt] at hit
  contradiction

def Emits (W : X → X) := ∃ t c,
  report A B x (machine A B y L e.frame x a b f t) = some c ∧ L c = W

theorem exactOutput (h : One f x) (span : e.frame.Spans x) (W : X → X) :
    Emits A B y (x := x) (f := f) e W ↔ Compatible A B y ∧ Neutral L a b W := by
  constructor
  · rintro ⟨t,c,hit,rfl⟩
    obtain ⟨k,_,eq,_,_⟩ := first A B y e h span t
    rw [eq] at hit
    split at hit
    · rename_i ok
      obtain ⟨contact,sig⟩ := Bool.and_eq_true _ _ |>.mp ok
      cases Option.some.inj hit
      refine ⟨(accessible A B y).mp ⟨_,(detected A B y t).mp contact⟩,?_⟩
      exact (e.exhaustive _).mpr ⟨k,rfl,((atSocket e h span k).mp sig).symm⟩
    · contradiction
  · rintro ⟨access,choice⟩
    obtain ⟨n,u,v⟩ := (e.exhaustive W).mp choice
    obtain ⟨t,_,meeting,idx⟩ := (visit A B y n).mpr access
    obtain ⟨k,_,eq,ok,_⟩ := first A B y e h span t
    have sig : signal e.frame f k x = true := by
      rcases ok with same|stop
      · rw [same,idx]
        exact (atSocket e h span n).mpr (u.trans v.symm)
      · exact stop
    refine ⟨t,(line L a b k).2,?_,e.only ((e.exhaustive _).mpr
      ⟨k,rfl,((atSocket e h span k).mp sig).symm⟩) choice⟩
    rw [eq,(detected A B y t).mpr meeting,sig]
    rfl

end UHM.EncounterLatch
