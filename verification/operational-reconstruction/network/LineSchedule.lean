import ReportCode

/-! A fixed schedule selects seven relative product signs, allowing
omissions and repetitions. Correction of one flipped reading forces a
permutation of the seven lines. -/
set_option autoImplicit false
namespace UHM.LineSchedule

open SignRigidity ReportCode

/-- Index i denotes the nonzero binary label i+1, in the order of read. -/
abbrev Index := Fin 7
abbrev Schedule := Index → Index
abbrev Transcript := Index → Bool

def coordinate (y : Report) (l : Index) : Bool :=
  let (a,b,c,d,e,f,g) := y
  match l.val with
  | 0 => a
  | 1 => b
  | 2 => c
  | 3 => d
  | 4 => e
  | 5 => f
  | _ => g

def observe (s : Schedule) (f : Table) : Transcript :=
  fun i => coordinate (read f) (s i)

def Correct (s : Schedule) (reconstruct : Transcript → Table) : Prop :=
  ∀ f, Valid f → ∀ y, AtMostOne (observe s f) y → reconstruct y = f

def total (u : Index → Nat) : Nat :=
  u 0 + u 1 + u 2 + u 3 + u 4 + u 5 + u 6

def mark (l j : Index) : Nat := if l = j then 1 else 0

def multiplicity (s : Schedule) (l : Index) : Nat :=
  total (fun i => mark (s i) l)

private theorem single : ∀ i : Index, total (mark i) = 1 := by decide

private theorem mono {u v : Index → Nat} (h : ∀ i, u i ≤ v i) : total u ≤ total v := by
  have h0 := h 0
  have h1 := h 1
  have h2 := h 2
  have h3 := h 3
  have h4 := h 4
  have h5 := h 5
  have h6 := h 6
  unfold total
  omega

private theorem exchange (u : Index → Index → Nat) :
    total (fun i => total (u i)) = total (fun j => total (fun i => u i j)) := by
  simp only [total]
  omega

private theorem scale (a : Nat) (u : Index → Nat) :
    a * total u = total (fun i => a * u i) := by
  simp only [total, Nat.mul_add]

/-- If the zero transcript and y are distinguishable after one fault,
then y must contain at least three ones. -/
private theorem weight {y : Transcript}
    (sep : ∀ w, AtMostOne (fun _ => false) w → AtMostOne y w → False) :
    3 ≤ total (fun i => (y i).toNat) := by
  have pos : ¬ ∀ i, y i = false := by
    intro all
    exact sep y (fun i j hi _ => (hi (all i).symm).elim) (fun i j hi _ => (hi rfl).elim)
  obtain ⟨a, ha⟩ := Decidable.not_forall.mp pos
  let w : Transcript := fun i => if a = i then true else false
  have first : AtMostOne (fun _ => false) w := by
    have one (i : Index) (hi : false ≠ w i) : a = i := by
      by_cases eq : a = i
      · exact eq
      exact (hi (ite_eq_right eq).symm).elim
    exact fun i j hi hj => (one i hi).symm.trans (one j hj)
  have two : ∃ b c, y b ≠ w b ∧ y c ≠ w c ∧ b ≠ c := by
    apply Decidable.byContradiction
    intro none
    apply sep w first
    intro b c hb hc
    by_cases eq : b = c
    · exact eq
    exact (none ⟨b,c,hb,hc,eq⟩).elim
  obtain ⟨b,c,hb,hc,bc⟩ := two
  have posBit : ∀ {b : Bool}, b ≠ false → b = true := by decide
  have yes : y a = true := posBit ha
  have rest (i : Index) (hi : y i ≠ w i) : a ≠ i ∧ y i = true := by
    by_cases eq : a = i
    · subst i
      exact (hi (by simp only [w, yes, ite_true])).elim
    exact ⟨eq, posBit (fun h => hi (h.trans (ite_eq_right eq).symm))⟩
  obtain ⟨ab, yb⟩ := rest b hb
  obtain ⟨ac, yc⟩ := rest c hc
  calc
    3 = total (fun i => mark a i + mark b i + mark c i) := by
      have sa := single a
      have sb := single b
      have sc := single c
      simp only [total] at sa sb sc ⊢
      omega
    _ ≤ _ := by
      apply mono
      intro i
      by_cases ai : a = i
      · subst i
        simp [mark, yes, Ne.symm ab, Ne.symm ac]
      by_cases bi : b = i
      · subst i
        simp [mark, yb, ab, Ne.symm bc]
      by_cases ci : c = i
      · subst i
        simp [mark, yc, ac, bc]
      simp [mark, ai, bi, ci]

/-- The point p lies on the line of normal l when their binary dot
product vanishes. Both indices start at zero. -/
def incident (p l : Index) : Bool :=
  let v := (p.val + 1) &&& (l.val + 1)
  !(v.testBit 0 ^^ v.testBit 1 ^^ v.testBit 2)

private def origin : Parameters := (false,false,false,false)

/-- Use the inverse coordinates of the sign code on the pencil of p. -/
def pencil (p : Index) : Parameters :=
  (incident p 3, incident p 1, incident p 0, incident p 5 ^^ incident p 0)

private theorem nonzero : ∀ p : Index, pencil p ≠ origin := by decide
private theorem zero_sign : ∀ l, coordinate (word origin) l = false := by decide

private theorem pencil_sign : ∀ p l, coordinate (word (pencil p)) l = incident p l := by
  decide

/-- A pencil gives an actual valid multiplication table. Its distance
from the reference transcript counts the readings through the point. -/
theorem pencil_bound {s : Schedule} {reconstruct : Transcript → Table}
    (h : Correct s reconstruct) (p : Index) :
    3 ≤ total (fun i => (incident p (s i)).toNat) := by
  have base : observe s (encode origin) = fun _ => false := by
    funext i
    simp only [observe, readings, zero_sign]
  have alt : observe s (encode (pencil p)) = fun i => incident p (s i) := by
    funext i
    simp only [observe, readings, pencil_sign]
  apply weight (y := fun i => incident p (s i))
  intro w hw hw'
  rw [← base] at hw
  rw [← alt] at hw'
  have eq := (h _ (encode_valid (pencil p)) w hw').symm.trans (h _ (encode_valid origin) w hw)
  exact nonzero p ((decode_encode _).symm.trans ((congrArg decode eq).trans (decode_encode _)))

private def hit (p l : Index) := (incident p l).toNat

private theorem three_points : ∀ l : Index, total (fun p => hit p l) = 3 := by decide

private theorem intersection : ∀ l j : Index,
    total (fun p => hit p l * hit p j) = 1 + 2 * mark j l := by decide

/-- Summing the three pencil inequalities along l counts each other
line once and l three times. -/
theorem required {s : Schedule} {reconstruct : Transcript → Table}
    (h : Correct s reconstruct) (l : Index) : 1 ≤ multiplicity s l := by
  have bound : 9 ≤ 7 + 2 * multiplicity s l := by
    calc
      9 = total (fun p => 3 * hit p l) := by
        rw [← scale, three_points]
      _ ≤ total (fun p => hit p l * total (fun i => hit p (s i))) := by
        apply mono
        intro p
        rw [Nat.mul_comm 3]
        exact Nat.mul_le_mul_left _ (pencil_bound h p)
      _ = total (fun i => total (fun p => hit p l * hit p (s i))) := by
        simp only [scale]
        exact exchange (fun p i => hit p l * hit p (s i))
      _ = 7 + 2 * multiplicity s l := by
        simp only [intersection]
        simp only [multiplicity, total]
        omega
  omega

private theorem budget (s : Schedule) : total (multiplicity s) = 7 := by
  calc
    _ = total (fun i => total (mark (s i))) := (exchange (fun i => mark (s i))).symm
    _ = 7 := by
      simp only [single]
      rfl

/-- Exactly one occurrence of every line follows from the decoder
assumption alone, even when the schedule permits repeated queries. -/
theorem exactly_once {s : Schedule} {reconstruct : Transcript → Table}
    (h : Correct s reconstruct) (l : Index) : multiplicity s l = 1 := by
  have lower := required h l
  have upper : total (fun i => 1 + mark l i * (multiplicity s l - 1)) ≤ 7 := by
    rw [← budget s]
    apply mono
    intro i
    have hi := required h i
    by_cases e : l = i
    · subst i
      simp only [mark, ite_true, Nat.one_mul]
      omega
    simp only [mark, ite_eq_right e, Nat.zero_mul, Nat.add_zero]
    exact hi
  have eq : total (fun i => 1 + mark l i * (multiplicity s l - 1)) =
      7 + total (mark l) * (multiplicity s l - 1) := by
    simp only [total, Nat.add_mul]
    omega
  rw [eq, single, Nat.one_mul] at upper
  omega

theorem permutation {s : Schedule} {reconstruct : Transcript → Table}
    (h : Correct s reconstruct) : Function.Injective s ∧ Function.Surjective s := by
  constructor
  · intro i j eq
    by_cases ij : i = j
    · exact ij
    have bound : total (fun k => mark i k + mark j k) ≤ multiplicity s (s j) := by
      apply mono
      intro k
      by_cases ik : i = k
      · subst k
        simp [mark, Ne.symm ij, eq]
      by_cases jk : j = k
      · subst k
        simp [mark, ij]
      simp [mark, ik, jk]
    rw [exactly_once h] at bound
    have si := single i
    have sj := single j
    simp only [total] at si sj bound
    omega
  · intro l
    apply Decidable.byContradiction
    intro none
    have zero (i : Index) : mark (s i) l = 0 := ite_eq_right (fun e => none ⟨i,e⟩)
    have eq := exactly_once h l
    simp [multiplicity, total, zero] at eq

end UHM.LineSchedule
