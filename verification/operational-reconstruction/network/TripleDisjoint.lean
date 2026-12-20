import Std

/-! Two intersecting families of unordered pairs on seven labels leave
two disjoint pairs uncovered. Only six edges are needed: the five-cycle
01,23,16,02,36 in the disjointness graph and its common neighbour 45. -/
set_option autoImplicit false
namespace UHM.Triples.Disjoint

private theorem forced :
    ∀ a b c d : Fin 3, a ≠ b → a ≠ c → b ≠ c → d ≠ b → d ≠ c → d = a := by
  have all : ∀ a b c d : Fin 3, a = b ∨ a = c ∨ b = c ∨ d = b ∨ d = c ∨ d = a := by decide
  intro a b c d ab ac bc db dc
  exact (((((all a b c d).resolve_left ab).resolve_left ac).resolve_left bc).resolve_left db).resolve_left dc

private theorem wheel (a b c d e f : Fin 3)
    (ab : a ≠ b) (bc : b ≠ c) (cd : c ≠ d) (de : d ≠ e) (ea : e ≠ a)
    (af : a ≠ f) (bf : b ≠ f) (cf : c ≠ f) (df : d ≠ f) (ef : e ≠ f) :
    False := by
  have ca := forced a b f c ab af bf (Ne.symm bc) cf
  have eb := forced b a f e (Ne.symm ab) bf af ea ef
  have db := forced b a f d (Ne.symm ab) bf af (ca ▸ Ne.symm cd) df
  exact de (db.trans eb.symm)

/-- Each edge takes the first applicable forbidden colour, or the third
colour when neither family covers it. No symmetry hypothesis is required:
the lemma only consults edges with their endpoints in increasing order. -/
theorem pair (bad : Fin 2 → Fin 7 → Fin 7 → Prop) [∀ k i j, Decidable (bad k i j)]
    (rule : ∀ (k : Fin 2) (a b c d : Fin 7), a < b → c < d →
      a ≠ c → a ≠ d → b ≠ c → b ≠ d → bad k a b → bad k c d → False) :
    ∃ a b c d : Fin 7, a < b ∧ c < d ∧ a ≠ c ∧ a ≠ d ∧ b ≠ c ∧ b ≠ d ∧
      (∀ k, ¬bad k a b) ∧ (∀ k, ¬bad k c d) := by
  apply Decidable.byContradiction
  intro no
  let colour (a b : Fin 7) : Fin 3 :=
    if bad 0 a b then 0 else if bad 1 a b then 1 else 2
  have free (a b : Fin 7) (x : ¬bad 0 a b) (y : ¬bad 1 a b) : ∀ k, ¬bad k a b := by
    intro k
    rcases (show ∀ i : Fin 2, i = 0 ∨ i = 1 by decide) k with rfl | rfl
    · exact x
    · exact y
  have distinct (a b c d : Fin 7) (ab : a < b) (cd : c < d)
      (ac : a ≠ c) (ad : a ≠ d) (bc : b ≠ c) (bd : b ≠ d) :
      colour a b ≠ colour c d := by
    intro eq
    unfold colour at eq
    repeat' split at eq
    all_goals try contradiction
    · exact rule 0 a b c d ab cd ac ad bc bd (by assumption) (by assumption)
    · exact rule 1 a b c d ab cd ac ad bc bd (by assumption) (by assumption)
    · exact no ⟨a,b,c,d,ab,cd,ac,ad,bc,bd,free a b (by assumption) (by assumption),
        free c d (by assumption) (by assumption)⟩
  apply wheel (colour 0 1) (colour 2 3) (colour 1 6)
    (colour 0 2) (colour 3 6) (colour 4 5) <;> apply distinct <;> decide

end UHM.Triples.Disjoint
