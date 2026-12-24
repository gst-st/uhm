import ActicaAccessProfile
set_option autoImplicit false

/-! Two independent obstructions to a finite predictor. The menu of
short answers can be unbounded, or each additional step can separate
previously equal rows. Neither predicate asks about an infinite future. -/
namespace UHM.PredictClosure
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X A I Y : Type} (S : System X A I Y) (o : X)

def Row (k : Nat) (p q : List A) := ∀ i (w : List A), w.length ≤ k →
    S.read i (run S (p++w) o) = S.read i (run S (q++w) o)

def Width (k : Nat) (sample : List (List A)) :=
  ∀ p, ∃ q ∈ sample, Row S o k p q

def Stops (k : Nat) := ∀ p q, Row S o k p q → Row S o (k+1) p q

def Finite := ∃ xs, AccessProfile.Covers S o xs

theorem rowOfEq {p q : List A} (e : atWord S o p = atWord S o q) (k : Nat) :
    Row S o k p q := by
  rw [AccessProfile.same,equivalent_iff_all_words] at e
  intro i w _
  rw [append,append]
  exact e i w

theorem predicts {k : Nat} (stop : Stops S o k) (p q : List A) :
    Row S o k p q ↔ atWord S o p = atWord S o q := by
  refine ⟨?_,fun e => rowOfEq S o e k⟩
  rw [AccessProfile.same,equivalent_iff_all_words]
  intro h i w
  induction w generalizing p q with
  | nil =>
    have a := h i [] (Nat.zero_le _)
    rw [List.append_nil,List.append_nil] at a
    exact a
  | cons a w ih =>
    have step : Row S o k (p++[a]) (q++[a]) := by
      intro j v len
      rw [List.append_assoc,List.append_assoc]
      exact stop p q h j (a::v) (Nat.succ_le_succ len)
    have t := ih _ _ step
    rw [append,append] at t
    exact t

theorem fromTests {k : Nat} {sample : List (List A)}
    (width : Width S o k sample) (stop : Stops S o k) :
    AccessProfile.Covers S o (sample.map (atWord S o)) := by
  intro p
  obtain ⟨q,m,e⟩ := width p
  exact List.mem_map.mpr ⟨q,m,((predicts S o stop p q).mp e).symm⟩

/-- Representatives of a finite list exist by quotient induction in Prop.
No decision of equivalence or selection from an infinite family. -/
theorem representatives (xs : List (Reach S o)) :
    ∃ ps : List (List A), ps.map (atWord S o) = xs := by
  induction xs with
  | nil => exact ⟨[],rfl⟩
  | cons a l ih =>
    obtain ⟨ps,rfl⟩ := ih
    exact Quotient.inductionOn a fun p => ⟨p::ps,rfl⟩

theorem criterion : Finite S o ↔ ∃ k sample, Width S o k sample ∧ Stops S o k := by
  constructor
  · rintro ⟨xs,h⟩
    obtain ⟨ps,rfl⟩ := representatives S o xs
    let n := (ps.map (atWord S o)).length
    refine ⟨n*n,ps,?_,?_⟩
    · intro p
      obtain ⟨q,m,e⟩ := List.mem_map.mp (h p)
      exact ⟨q,m,rowOfEq _ _ e.symm _⟩
    intro p q e
    exact rowOfEq S o ((AccessProfile.finiteTest S o _ h p q).mpr
      (fun i w lt => e i w (Nat.le_of_lt lt))) _
  rintro ⟨_,_,width,stop⟩
  exact ⟨_,fromTests S o width stop⟩

/-- Restarting is a stronger property than preserving an upper bound.
An exact return of the initial response class reproduces the full set
of reachable predictions even from the state after p. -/
theorem restart (p : List A) :
    (∀ w, ∃ t, atWord S o (p++t) = atWord S o w) ↔
    ∃ r, atWord S o (p++r) = atWord S o [] := by
  refine ⟨fun h => h [],?_⟩
  rintro ⟨r,e⟩ w
  refine ⟨r++w,?_⟩
  rw [← List.append_assoc,AccessProfile.same,append S (p++r)]
  rw [AccessProfile.same] at e
  have later (x y) (same : Equivalent S x y) :
      Equivalent S (run S w x) (run S w y) := by
    induction w generalizing x y with
    | nil => exact same
    | cons a w ih => exact ih _ _ (equivalent_step S same a)
  exact later _ _ e

end UHM.PredictClosure
