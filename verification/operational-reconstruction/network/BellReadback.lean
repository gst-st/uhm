import BellControl
set_option autoImplicit false

/-! Replaying a pair record on a physical transducer. The gain is measured
by repetition and may be any positive integer. Signs choose a pulse and
its eraser. The apparatus neither squares outcomes nor looks up a score. -/
namespace OperationalNetwork.Bell
open WordResponse
variable {A B : Type}

structure Cell (B : Type) where
  q : List B → Int
  pulse : Bool → List B
  dyn : Experiment q
  erase : Erases q (pulse true ++ pulse false)
  live : 0 < sq q (pulse true)

namespace Cell
variable (s : Cell B)
def gain := sq s.q (s.pulse true)

theorem single (x : Bool) : sq s.q (s.pulse x) = s.gain := by
  have p : Undo s.q (s.pulse true) (s.pulse false) := (s.dyn.check _).mp s.erase
  cases x
  · unfold sq
    rw [p.first s.dyn.toPairLaw,p.last s.dyn.toPairLaw,Int.neg_neg]
    rfl
  rfl

theorem double (x y : Bool) :
    sq s.q (s.pulse x ++ s.pulse y) = if x = y then 4*s.gain else 0 := by
  have p : Undo s.q (s.pulse true) (s.pulse false) := (s.dyn.check _).mp s.erase
  by_cases same : x = y
  · rw [ite_eq_left same,same,s.dyn.plus,← sq,s.single]; omega
  rw [ite_eq_right same,s.dyn.plus,s.single,s.single]
  have k : effect s.q (s.pulse x) (s.pulse y) = -s.gain := by
    cases x <;> cases y
    · exact False.elim (same rfl)
    · exact p.first s.dyn.toPairLaw _
    · exact p.last s.dyn.toPairLaw _
    exact False.elim (same rfl)
  rw [k]; omega

def wire (x y b : Bool) := s.pulse (if b then y else x)

def repeatPair (c : Counts) (u v : List Bool) :=
  let result (x y : Bool) := effect s.q (u.flatMap (s.wire x y)) (v.flatMap (s.wire x y))
  c.pp*result true true + c.pm*result true false + c.mp*result false true + c.mm*result false false

theorem one (c : Counts) (a : Bool) : s.repeatPair c [a] [a] = c.size*s.gain := by
  simp only [repeatPair,List.flatMap_cons,List.flatMap_nil,List.append_nil,← sq.eq_def,s.single,wire]
  simp only [Counts.size,Int.add_mul]

theorem two (c : Counts) : s.repeatPair c [false,true] [false,true] = 4*c.agree*s.gain := by
  simp only [repeatPair,List.flatMap_cons,List.flatMap_nil,List.append_nil,wire,
    Bool.false_eq_true,↓reduceIte,← sq.eq_def,s.double,Bool.true_eq_false,Int.mul_zero,
    Int.add_zero,Counts.agree,Int.add_mul,Int.mul_assoc,Int.mul_comm]

theorem first (c : Counts) (a : Bool) (u v : List Bool) :
    s.repeatPair c (a::u) v = s.repeatPair c [a] v + s.repeatPair c u v := by
  simp only [repeatPair,List.flatMap_cons,List.flatMap_nil,List.append_nil,s.dyn.left,
    Int.mul_add,Int.add_assoc,Int.add_comm,Int.add_left_comm]

theorem flip (c : Counts) (u v : List Bool) :
    s.repeatPair c u v = s.repeatPair c v u := by
  simp only [repeatPair]
  rw [s.dyn.symm,s.dyn.symm (u.flatMap (s.wire true false)),
    s.dyn.symm (u.flatMap (s.wire false true)),s.dyn.symm (u.flatMap (s.wire false false))]

theorem second (c : Counts) (a : Bool) (u v : List Bool) :
    s.repeatPair c u (a::v) = s.repeatPair c u [a] + s.repeatPair c u v := by
  rw [s.flip,s.first,s.flip _ [a],s.flip _ v]
end Cell

def Row.menu (r : Row A) (j k : Bool) := if k then r.b j else r.a

/-- Words in a single recorded context. Each event contributes the
actual reading of its pulse train, counted with its multiplicity. -/
def Replay (s : Cell B) (r : Row A) (C : Bool → Counts) :=
  ∀ j w, sq r.q (w.flatMap (r.menu j))*s.gain = s.repeatPair (C j) w w

theorem readback {r : Row A} {C : Bool → Counts} (s : Cell B) (h : Experiment r.q) :
    Replay s r C ↔ r.Match C := by
  have pos : 0 < s.gain := s.live
  have cancel {x y : Int} (k : x*s.gain = y*s.gain) : x = y :=
    Int.eq_of_mul_eq_mul_right (Int.ne_of_gt pos) k
  constructor
  · intro same j
    rw [Counts.oneLeft,Counts.oneRight,Counts.together]
    exact ⟨cancel (by simpa [Row.menu] using (same j [false]).trans (s.one _ _)),
      cancel (by simpa [Row.menu] using (same j [true]).trans (s.one _ _)),
      cancel (by simpa [Row.menu] using (same j [false,true]).trans (s.two _))⟩
  intro fit j w
  obtain ⟨e,f,g⟩ := fit j
  rw [Counts.oneLeft] at e
  rw [Counts.oneRight] at f
  rw [Counts.together] at g
  have cross : effect r.q r.a (r.b j)*s.gain = s.repeatPair (C j) [false] [true] := by
    have k := s.two (C j)
    rw [s.first,s.second _ false [false] [true],s.second _ false [true] [true],
      s.one,s.one,s.flip _ [true] [false],← g,
      h.plus,e,f,Int.add_mul,Int.add_mul,Int.mul_assoc] at k
    omega
  have atom (a b : Bool) : effect r.q (r.menu j a) (r.menu j b)*s.gain =
      s.repeatPair (C j) [a] [b] := by
    cases a <;> cases b
    · rw [s.one,← sq]; change sq r.q r.a * _ = _; rw [e]
    · exact cross
    · rw [h.symm,s.flip]; exact cross
    rw [s.one,← sq]; change sq r.q (r.b j) * _ = _; rw [f]
  have chord (a : Bool) (v : List Bool) : effect r.q (r.menu j a) (v.flatMap (r.menu j)) *
      s.gain = s.repeatPair (C j) [a] v := by
    induction v with
    | nil => simp [Cell.repeatPair,effect,h.zero,s.dyn.zero]
    | cons b v ih => rw [List.flatMap_cons,h.right,Int.add_mul,s.second,atom,ih]
  suffices all : ∀ u : List Bool, effect r.q (u.flatMap (r.menu j)) (w.flatMap (r.menu j)) *
      s.gain = s.repeatPair (C j) u w from all w
  intro u
  induction u with
  | nil => simp [Cell.repeatPair,effect,h.zero,s.dyn.zero]
  | cons a u ih => rw [List.flatMap_cons,h.left,Int.add_mul,s.first,chord,ih]

#print axioms readback
end OperationalNetwork.Bell
