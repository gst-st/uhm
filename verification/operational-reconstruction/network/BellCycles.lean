import Std
set_option autoImplicit false

/-! A deterministic step cannot merge two observationally distinct
recurrent classes. Two finite lists of representatives exchanged by
that step therefore have equal size. No common period is prescribed. -/
namespace OperationalNetwork.Bell

def orbit {X : Type} (f : X → X) : Nat → X → X
  | 0, x => x
  | n+1, x => f (orbit f n x)

private theorem orbitShift {X : Type} (f : X → X) (n : Nat) (x : X) :
    orbit f n (f x) = orbit f (n+1) x := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg f ih

theorem recurrentInjective {X : Type} (f : X → X) (R : X → X → Prop)
    (eq : Equivalence R) (congr : ∀ x y, R x y → R (f x) (f y))
    {x y : X} (backX : ∃ m : Nat, R (orbit f (m+1) x) x)
    (backY : ∃ n : Nat, R (orbit f (n+1) y) y) (meet : R (f x) (f y)) : R x y := by
  obtain ⟨m,a⟩ := backX
  obtain ⟨n,b⟩ := backY
  have follow (k : Nat) {u v : X} (h : R u v) : R (orbit f k u) (orbit f k v) := by
    induction k with
    | zero => exact h
    | succ _ ih => exact congr _ _ ih
  have same (k : Nat) : R (orbit f (k+1) x) (orbit f (k+1) y) := by
    rw [← orbitShift,← orbitShift]
    exact follow k meet
  -- Every point along y's orbit inherits its period.
  have periodic (k : Nat) : R (orbit f (n+1) (orbit f k y)) (orbit f k y) := by
    induction k with
    | zero => exact b
    | succ k ih =>
      change R (orbit f (n+1) (f (orbit f k y))) (f (orbit f k y))
      rw [orbitShift]
      exact congr _ _ ih
  have link := eq.trans (eq.symm (same m)) a
  have back := eq.trans (eq.symm (follow (n+1) link)) (eq.trans (periodic (m+1)) link)
  exact eq.trans (eq.symm back) (eq.trans (same n) b)

/-- Consume one target witness for each source representative. The
remaining source classes cannot require the removed witness. -/
private theorem recurrentLe {X : Type} (f : X → X) (R : X → X → Prop)
    (eq : Equivalence R) (congr : ∀ x y, R x y → R (f x) (f y)) (l r : List X)
    (apart : l.Pairwise (fun x y => ¬ R x y))
    (send : ∀ x ∈ l, ∃ y ∈ r, R (f x) y)
    (back : ∀ x ∈ l, ∃ n : Nat, R (orbit f (n+1) x) x) : l.length ≤ r.length := by
  induction l generalizing r with
  | nil => exact Nat.zero_le _
  | cons x l ih =>
    obtain ⟨y,inR,xy⟩ := send x (.head _)
    obtain ⟨s,t,rfl⟩ := List.append_of_mem inR
    obtain ⟨sep,tail⟩ := List.pairwise_cons.mp apart
    have rest (z : X) (hz : z ∈ l) : ∃ w ∈ s ++ t, R (f z) w := by
      obtain ⟨w,mem,zw⟩ := send z (.tail _ hz)
      refine ⟨w,List.mem_append.mpr ?_,zw⟩
      rcases List.mem_append.mp mem with left | right
      · exact Or.inl left
      rcases List.mem_cons.mp right with rfl | right
      · have clash := recurrentInjective f R eq congr (back x (.head _)) (back z (.tail _ hz))
          (eq.trans xy (eq.symm zw))
        exact False.elim (sep z hz clash)
      exact Or.inr right
    have smaller := ih (s ++ t) tail rest (fun z hz => back z (.tail _ hz))
    rw [List.length_append] at smaller
    rw [List.length_cons,List.length_append,List.length_cons,Nat.add_succ]
    exact Nat.succ_le_succ smaller

theorem recurrentSize {X : Type} (f : X → X) (R : X → X → Prop) (eq : Equivalence R)
    (congr : ∀ x y, R x y → R (f x) (f y)) (l r : List X)
    (apartL : l.Pairwise (fun x y => ¬ R x y)) (apartR : r.Pairwise (fun x y => ¬ R x y))
    (lr : ∀ x ∈ l, ∃ y ∈ r, R (f x) y) (rl : ∀ x ∈ r, ∃ y ∈ l, R (f x) y)
    (backL : ∀ x ∈ l, ∃ n : Nat, R (orbit f (n+1) x) x)
    (backR : ∀ x ∈ r, ∃ n : Nat, R (orbit f (n+1) x) x) : l.length = r.length :=
  Nat.le_antisymm (recurrentLe f R eq congr l r apartL lr backL)
    (recurrentLe f R eq congr r l apartR rl backR)

#print axioms recurrentInjective
#print axioms recurrentSize
end OperationalNetwork.Bell
