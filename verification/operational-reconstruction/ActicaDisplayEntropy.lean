import ActicaRecordLift
import ActicaEntropyLedger
set_option autoImplicit false

/-! Count visible distinctions on a fixed population, allowing repeated
states. A class of size m contributes m factors m to the product below.
There is no gain from a split outside the occupied support. -/
namespace UHM.DisplayEntropy
open RecordLift

variable {S V : Type} [DecidableEq V] {o : S → V} {F : S → S}

def mass (xs : List S) (read : S → V) (v : V) :=
  xs.countP fun x => decide (read x = v)

def weight (xs : List S) (read : S → V) :=
  (xs.map fun x => mass xs read (read x)).prod

def Split (xs : List S) (o : S → V) (F : S → S) :=
  ∃ x ∈ xs, ∃ y ∈ xs, o x = o y ∧ o (F x) ≠ o (F y)

theorem positive (xs : List S) (o : S → V) {x : S} (m : x ∈ xs) :
    0 < mass xs o (o x) :=
  List.countP_pos_iff.mpr ⟨x,m,decide_eq_true rfl⟩

private theorem existsCons {a : S} {l : List S} (p : S → Prop) :
    (∃ x ∈ a :: l, p x) ↔ p a ∨ ∃ x ∈ l, p x := by
  constructor
  · rintro ⟨x,m,h⟩
    rcases List.mem_cons.mp m with rfl|m
    · exact .inl h
    exact .inr ⟨x,m,h⟩
  rintro (h|⟨x,m,h⟩)
  · exact ⟨a,List.mem_cons_self,h⟩
  exact ⟨x,.tail _ m,h⟩

private theorem compare (xs : List S) (p q : S → Bool)
    (sub : ∀ x, p x = true → q x = true) :
    xs.countP p ≤ xs.countP q ∧
    (xs.countP p < xs.countP q ↔ ∃ x ∈ xs, q x = true ∧ p x = false) := by
  induction xs with
  | nil => simp
  | cons a l ih =>
    rw [List.countP_cons,List.countP_cons,existsCons]
    have h := sub a
    cases hp : p a <;> cases hq : q a <;> simp [hp,hq] at h ⊢
    all_goals first | exact ih | exact ⟨Nat.le_succ_of_le ih.1, Nat.lt_succ_of_le ih.1⟩

private theorem products (xs : List S) (f g : S → Nat)
    (pos : ∀ x ∈ xs, 0 < f x) (le : ∀ x ∈ xs, f x ≤ g x) :
    0 < (xs.map f).prod ∧ (xs.map f).prod ≤ (xs.map g).prod ∧
    ((xs.map f).prod < (xs.map g).prod ↔ ∃ x ∈ xs, f x < g x) := by
  induction xs with
  | nil => simp
  | cons a l ih =>
    obtain ⟨p,h,e⟩ := ih (fun x m => pos x (.tail a m)) (fun x m => le x (.tail a m))
    have q := pos a List.mem_cons_self
    have t := le a List.mem_cons_self
    rw [List.map_cons,List.map_cons,List.prod_cons,List.prod_cons,existsCons]
    refine ⟨Nat.mul_pos q p,Nat.mul_le_mul t h,?_,?_⟩
    · intro lt
      rcases Nat.eq_or_lt_of_le t with eq|u
      · rw [eq] at lt
        exact .inr (e.mp (Nat.lt_of_not_ge (fun le =>
          Nat.not_le_of_gt lt (Nat.mul_le_mul_left _ le))))
      exact .inl u
    rintro (lt|m)
    · exact Nat.lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_right lt p) (Nat.mul_le_mul_left _ h)
    exact Nat.lt_of_lt_of_le (Nat.mul_lt_mul_of_pos_left (e.mpr m) q) (Nat.mul_le_mul_right _ t)

theorem strict (xs : List S) (keep : Retains o F) :
    0 < weight xs (o ∘ F) ∧ weight xs (o ∘ F) ≤ weight xs o ∧
    (weight xs (o ∘ F) < weight xs o ↔ Split xs o F) := by
  have h (x : S) := compare xs
    (fun y => decide (o (F x) = o (F y))) (fun y => decide (o x = o y))
    (fun y m => decide_eq_true (keep x y (of_decide_eq_true m)))
  have one (x : S) :
      mass xs (o ∘ F) (o (F x)) ≤ mass xs o (o x) ∧
      (mass xs (o ∘ F) (o (F x)) < mass xs o (o x) ↔
        ∃ y ∈ xs, o x = o y ∧ o (F x) ≠ o (F y)) := by
    simpa [mass,Function.comp_def,eq_comm] using h x
  obtain ⟨p,le,e⟩ := products xs (fun x => mass xs (o ∘ F) (o (F x)))
    (fun x => mass xs o (o x)) (fun x m => positive xs (o ∘ F) m) (fun x _ => (one x).1)
  refine ⟨p,le,e.trans ?_⟩
  exact ⟨fun ⟨x,m,h⟩ => ⟨x,m,(one x).2.mp h⟩,fun ⟨x,m,h⟩ => ⟨x,m,(one x).2.mpr h⟩⟩

theorem stationary {xs : List S} (keep : Retains o F) (same : (xs.map F).Perm xs) :
    ¬ Split xs o F := by
  have eq (v : V) : mass xs (o ∘ F) v = mass xs o v := by
    simpa only [mass,List.countP_map,Function.comp_def] using
      List.Perm.countP_eq (fun x => decide (o x = v)) same
  have sameWeight : weight xs (o ∘ F) = weight xs o := by
    unfold weight
    simp only [eq]
    simpa only [List.map_map,Function.comp_def] using
      (same.map (fun x => mass xs o (o x))).prod_nat
  exact fun h => Nat.ne_of_lt ((strict xs keep).2.2.mpr h) sameWeight

/-- The support can also be presented as one block per label. This
connects the occurrence product to the finite Shannon ledger. -/
theorem grouped (vs : List V) (blocks : V → List S) (read : S → V) (xs : List S)
    (catalogue : xs.Perm (vs.flatMap blocks))
    (same : ∀ v ∈ vs, ∀ x ∈ blocks v, read x = v)
    (complete : ∀ v ∈ vs, (blocks v).length = mass xs read v) :
    weight xs read = EntropyLedger.weight (vs.map (mass xs read)) := by
  unfold weight
  rw [(catalogue.map _).prod_nat]
  clear catalogue
  induction vs with
  | nil => rfl
  | cons v vs ih =>
    have eq : ((blocks v).map fun x => mass xs read (read x)) =
        List.replicate (mass xs read v) (mass xs read v) := by
      have h := List.map_congr_left (l := blocks v) (f := fun x => mass xs read (read x))
        (g := fun _ => mass xs read v) (fun x m => congrArg _ (same _ List.mem_cons_self x m))
      rw [h,List.map_const',complete _ List.mem_cons_self]
    rw [List.flatMap_cons,List.map_append,List.prod_append,eq,List.prod_replicate_nat,
      ih (fun u m => same u (.tail _ m)) (fun u m => complete u (.tail _ m))]
    rfl
end UHM.DisplayEntropy
