import BellClock
set_option autoImplicit false

/-! The weights of possible starts are arbitrary. Only the event under
test has to be insensitive to the delay before looking. We need only
the additive fragment of probability, so the result applies to real
weights without a rationality or division hypothesis. -/
namespace OperationalNetwork.Bell.Phase
open Clock
variable {K R : Type}

structure Accum (K : Type) where
  empty : K
  add : K → K → K
  left : ∀ x, add empty x = x
  right : ∀ x, add x empty = x
  interchange : ∀ a b c d, add (add a b) (add c d) = add (add a c) (add b d)

variable (m : Accum K)
def copies (n : Nat) (x : K) : K := Nat.rec (motive := fun _ => K) m.empty (fun _ z => m.add x z) n

theorem distribute (x y : K) (n : Nat) :
    copies m n (m.add x y) = m.add (copies m n x) (copies m n y) := by
  induction n with
  | zero => exact (m.left _).symm
  | succ n ih =>
    change m.add (m.add x y) (copies m n (m.add x y)) = _
    rw [ih,m.interchange]
    rfl

def integral (f : Nat → K → K) : List (Nat × K) → K
  | [] => m.empty
  | (i,x) :: l => m.add (f i x) (integral f l)

def total := integral m (fun _ x => x)

def span (f : Nat → K) (t : Nat) : Nat → K
  | 0 => m.empty
  | n+1 => m.add (f t) (span f (t+1) n)

private theorem constant {f : Nat → K} (x : K) (t n : Nat)
    (stable : ∀ j < n, f (t+j) = x) : span m f t n = copies m n x := by
  induction n generalizing t with
  | zero => rfl
  | succ n ih =>
    rw [span,show f t = x from stable 0 (Nat.zero_lt_succ _),ih (t+1) (by
      intro j h
      rw [show t+1+j = t+(j+1) by omega]
      exact stable _ (by omega))]
    rfl

private theorem combine (f g : Nat → K) (t n : Nat) :
    span m (fun j => m.add (f j) (g j)) t n = m.add (span m f t n) (span m g t n) := by
  induction n generalizing t with
  | zero => exact (m.left _).symm
  | succ n ih => rw [span,span,span,ih,m.interchange]

variable (s : Nat → R) (p : R → Bool)

def observation (t i : Nat) (x : K) := if p (s (i+t)) then x else m.empty

def mass (l : List (Nat × K)) (t : Nat) := integral m (observation m s p t) l

private theorem visits (x : K) (i t n : Nat) :
    span m (fun j => observation m s p j i x) t n =
    copies m ((block s (i+t) n).countP p) x := by
  induction n generalizing t with
  | zero => rfl
  | succ n ih =>
    rw [span,block,List.countP_cons,ih,← Nat.add_assoc i t 1,observation]
    cases h : p (s (i+t)) with
    | false => exact m.left _
    | true => rfl

variable {s} {slots : List R}

/-- Average over delays for any finite law of initial phases. The
list may repeat a phase or omit phases entirely. -/
theorem average (h : Exact slots s) (l : List (Nat × K)) :
    span m (mass m s p l) 0 slots.length = copies m (slots.countP p) (total m l) := by
  induction l with
  | nil =>
    have z := constant m (f := mass m s p []) m.empty 0 slots.length (fun _ _ => rfl)
    have e (n : Nat) : copies m n m.empty = m.empty := by
      induction n with
      | zero => rfl
      | succ n ih => exact (m.left _).trans ih
    rw [z,e]
    exact (e _).symm
  | cons head l ih =>
    obtain ⟨i,x⟩ := head
    change span m (fun j => m.add (observation m s p j i x) (mass m s p l j)) 0 _ =
      copies m _ (m.add x (total m l))
    rw [combine m (fun j => observation m s p j i x) (mass m s p l),
      visits,readout h,ih,distribute]

theorem law (h : Exact slots s) (l : List (Nat × K))
    (stable : ∀ t < slots.length, mass m s p l t = mass m s p l 0) :
    copies m slots.length (mass m s p l 0) = copies m (slots.countP p) (total m l) := by
  rw [← constant m (f := mass m s p l) _ 0 _ (by simpa only [Nat.zero_add] using stable)]
  exact average m p h l

#print axioms average
#print axioms law
end OperationalNetwork.Bell.Phase
