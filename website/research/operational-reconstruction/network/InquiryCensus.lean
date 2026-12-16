import InquiryInheritance
set_option autoImplicit false

/-! How much of an exact census determines the future? The number of
founders is visible at time zero. The contact counts of the founders
need not be known, bounded in advance or pairwise distinct. -/
namespace OperationalNetwork.Inquiry.Brood.Census

def diff (c : Nat) (u : Nat → Int) (i : Nat) := u (i+1) - c * u i

def Rec : List Nat → (Nat → Int) → Prop
  | [], u => ∀ i, u i = 0
  | c::cs, u => Rec cs (diff c u)

variable {cs : List Nat} {u v : Nat → Int}

theorem zero (cs : List Nat) : Rec cs (fun _ => 0) := by
  induction cs with
  | nil => exact fun _ => rfl
  | cons c cs ih =>
    rw [Rec]
    unfold diff
    simpa only [Int.mul_zero,Int.sub_zero] using ih

theorem add (h : Rec cs u) (k : Rec cs v) : Rec cs (fun i => u i + v i) := by
  induction cs generalizing u v with
  | nil => exact fun i => by dsimp; rw [h i,k i,Int.add_zero]
  | cons c cs ih =>
    rw [Rec]
    have e : diff c (fun i => u i + v i) = fun i => diff c u i + diff c v i := by
      funext i
      simp only [diff,Int.mul_add]
      omega
    rw [e]
    exact ih h k

theorem term (a : Nat) (ha : a ∈ cs) (weight : Int) :
    Rec cs (fun i => weight * (a : Int)^i) := by
  induction cs generalizing weight with
  | nil => cases ha
  | cons c cs ih =>
    have e : diff c (fun i => weight * (a : Int)^i) =
        fun i => (weight * a - c * weight) * (a : Int)^i := by
      funext i
      rw [diff,Int.pow_succ,Int.sub_mul,Int.mul_assoc,Int.mul_assoc,Int.mul_comm _ (a : Int)]
    rw [Rec,e]
    rcases List.mem_cons.mp ha with rfl|m
    · rw [Int.mul_comm weight,Int.sub_self]
      simpa only [Int.zero_mul] using zero cs
    exact ih m _

theorem unique (h : Rec cs u) (k : Rec cs v) (same : ∀ i < cs.length, u i = v i) :
    ∀ i, u i = v i := by
  induction cs generalizing u v with
  | nil => exact fun i => (h i).trans (k i).symm
  | cons c cs ih =>
    have agree : ∀ i, diff c u i = diff c v i := by
      apply ih h k
      intro i l
      rw [diff,diff,same i (by simp; omega),same (i+1) (by simp; omega)]
    intro i
    induction i with
    | zero => exact same 0 (Nat.zero_lt_succ _)
    | succ i eq =>
      have a := agree i
      rw [diff,diff,eq] at a
      exact (Int.sub_left_inj _).mp a

variable {W A D R U B E S : Type}
theorem sequence (b : Bed W A D) (r : W → R) (xs : List (R → A))
    (cover : ∀ p ∈ xs, b.count r p ∈ cs) :
    Rec cs (fun i => (b.total r xs i : Int)) := by
  induction xs with
  | nil => exact zero _
  | cons p ps ih =>
    have single := term _ (cover p List.mem_cons_self) 1
    have tail := ih (fun q m => cover q (List.mem_cons_of_mem _ m))
    simp only [Bed.cons,Int.natCast_add,Int.natCast_pow]
    simpa only [Int.one_mul] using add single tail

/-- The same number of living founders m on each reconstruction makes
the required indices 0 through 2m-1 inclusive. This is a sufficient
bound, with no claim of minimality. -/
theorem identified (b : Bed W A D) (r : W → R) (xs : List (R → A))
    (e : Bed U B E) (s : U → S) (ys : List (S → B))
    (same : ∀ i < xs.length + ys.length, b.total r xs i = e.total s ys i) :
    b.total r xs = e.total s ys := by
  let roots := xs.map (b.count r) ++ ys.map (e.count s)
  have one := sequence (cs := roots) b r xs (fun p m =>
    List.mem_append.mpr (.inl (List.mem_map.mpr ⟨p,m,rfl⟩)))
  have two := sequence (cs := roots) e s ys (fun p m =>
    List.mem_append.mpr (.inr (List.mem_map.mpr ⟨p,m,rfl⟩)))
  funext i
  exact Int.ofNat_inj.mp (unique one two (fun j hj =>
    Int.ofNat_inj.mpr (same j (by simpa [roots] using hj))) i)

#print axioms unique
#print axioms identified
end OperationalNetwork.Inquiry.Brood.Census
