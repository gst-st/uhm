import ActicaArena
set_option autoImplicit false

/-! The joint observer of all binary tests stable under future actions.
Its code is computed from the listed actions and their composition table. -/
namespace OperationalNetwork.Actica.Arena

variable {A : Type} (G : Arena A)

/-- Equal answers remain equal after executing the same command. -/
def Question (f : A → Bool) : Prop :=
  ∀ a x y, f x = f y → f (G.mul a x) = f (G.mul a y)

variable {G} {f : A → Bool}

theorem Question.reflect (h : G.Question f) (a x y : A) :
    f (G.mul a x) = f (G.mul a y) ↔ f x = f y := by
  refine ⟨fun eq => ?_, h a x y⟩
  obtain ⟨b,undo⟩ := G.access a
  have e := h b _ _ eq
  rwa [← G.assoc, ← G.assoc, undo, G.left, G.left] at e

/-- A reversible command either preserves or flips the answers. This
formula also covers tests which take only one value. -/
theorem Question.law (h : G.Question f) (a x : A) :
    f (G.mul a x) = (f a ^^ f G.e ^^ f x) := by
  have k := h.reflect a G.e x
  rw [G.right] at k
  exact (show ∀ u v w z : Bool, (v = u ↔ w = z) → u = (v ^^ w ^^ z) by decide) _ _ _ _ k

theorem Question.twice (h : G.Question f) (a x : A) :
    f (G.mul a (G.mul a x)) = f x := by
  rw [h.law a (G.mul a x), h.law a x, ← Bool.xor_assoc, Bool.xor_self, Bool.false_xor]

theorem Question.commute (h : G.Question f) (a b : A) :
    f (G.mul a b) = f (G.mul b a) := by
  rw [h.law a b, h.law b a]
  exact (show ∀ u v w : Bool, (u ^^ v ^^ w) = (w ^^ v ^^ u) by decide) _ _ _

variable (G)

theorem questionIff (f : A → Bool) :
    G.Question f ↔ ∀ a x, f (G.mul a x) = (f a ^^ f G.e ^^ f x) := by
  refine ⟨Question.law, ?_⟩
  intro h a x y eq
  rw [h a x, h a y, eq]

variable [DecidableEq A]

private def mark (a : A) (f : A → Bool) (x : A) : Bool :=
  if x = a then true else f x

/-- All bit assignments with support in the list. A repeated name
does not introduce a second independent bit. -/
private def tables : List A → List (A → Bool)
  | [] => [fun _ => false]
  | a :: l => if a ∈ l then tables l else tables l ++ (tables l).map (mark a)

private theorem tablesIff (l : List A) (f : A → Bool) :
    f ∈ tables l ↔ ∀ x, x ∉ l → f x = false := by
  induction l generalizing f with
  | nil => simp [tables, funext_iff]
  | cons a l ih =>
    rw [tables]
    by_cases old : a ∈ l
    · rw [ite_eq_left old, ih]
      constructor
      · intro h x absent
        exact h x (fun mem => absent (.tail _ mem))
      intro h x absent
      apply h x
      intro hit
      rcases List.mem_cons.mp hit with rfl | mem
      · exact absent old
      · exact absent mem
    rw [ite_eq_right old, List.mem_append, List.mem_map]
    constructor
    · rintro (mem | ⟨g,mem,rfl⟩) x absent
      · exact (ih _).mp mem x (fun t => absent (.tail _ t))
      have ne : x ≠ a := fun e => absent (List.mem_cons.mpr (.inl e))
      rw [mark, ite_eq_right ne]
      exact (ih _).mp mem x (fun t => absent (.tail _ t))
    intro outside
    have rest : ∀ x, x ≠ a → x ∉ l → f x = false := by
      intro x ne miss
      exact outside x (by simp [ne,miss])
    cases atA : f a with
    | false =>
      refine .inl ((ih f).mpr ?_)
      intro x miss
      by_cases eq : x = a
      · rwa [eq]
      exact rest x eq miss
    | true =>
      refine .inr ⟨fun x => if x = a then false else f x, (ih _).mpr ?_, ?_⟩
      · intro x miss
        by_cases eq : x = a
        · rw [ite_eq_left eq]
        rw [ite_eq_right eq, rest x eq miss]
      funext x
      by_cases eq : x = a <;> simp [mark,eq,atA]

private theorem tablesNodup (l : List A) : (tables l).Nodup := by
  induction l with
  | nil => simp [tables]
  | cons a l ih =>
    rw [tables]
    by_cases old : a ∈ l
    · rw [ite_eq_left old]
      exact ih
    rw [ite_eq_right old, List.nodup_append]
    refine ⟨ih, List.pairwise_map.mpr ?_, ?_⟩
    · refine List.Pairwise.imp_of_mem ?_ ih
      intro f g mf mg ne eq
      apply ne
      funext x
      by_cases same : x = a
      · subst x
        exact ((tablesIff _ _).mp mf a old).trans ((tablesIff _ _).mp mg a old).symm
      simpa [mark,same] using congrFun eq x
    rintro f mf g mg eq
    obtain ⟨u,_,rfl⟩ := List.mem_map.mp mg
    have t := (tablesIff _ _).mp mf a old
    rw [eq] at t
    simp [mark] at t

private def accepts (f : A → Bool) := G.names.all fun a =>
  G.names.all fun x => decide (f (G.mul a x) = (f a ^^ f G.e ^^ f x))

def questions : List (A → Bool) := (tables G.names).filter G.accepts

theorem mem_questions (f : A → Bool) : f ∈ G.questions ↔ G.Question f := by
  have mem : f ∈ tables G.names :=
    (tablesIff _ _).mpr (fun a n => False.elim (n (G.full a)))
  rw [questions, List.mem_filter, questionIff]
  simp only [accepts, List.all_eq_true, decide_eq_true_iff, mem, G.full, true_and, forall_const]

theorem questionsNodup : G.questions.Nodup :=
  List.Pairwise.filter G.accepts (tablesNodup G.names)

def code (x : A) : List Bool := G.questions.map (fun f => f x)

theorem codeEq (x y : A) :
    G.code x = G.code y ↔ ∀ f, G.Question f → f x = f y := by
  simp only [code, List.map_eq_map_iff, mem_questions]

abbrev Port := {l : List Bool // ∃ a, G.code a = l}

def point (a : A) : G.Port := ⟨_,a,rfl⟩

theorem onto (i : G.Port) : ∃ x, G.point x = i := by
  obtain ⟨x,e⟩ := i.property
  exact ⟨x,Subtype.ext e⟩

theorem pointEq (x y : A) :
    G.point x = G.point y ↔ ∀ f, G.Question f → f x = f y :=
  ⟨fun eq => (G.codeEq x y).mp (congrArg Subtype.val eq),
   fun h => Subtype.ext ((G.codeEq x y).mpr h)⟩

/-- A differing bit gives a concrete separating test. -/
theorem pointNe (x y : A) :
    G.point x ≠ G.point y ↔ ∃ f, G.Question f ∧ f x ≠ f y := by
  constructor
  · intro ne
    let test := fun (f : A → Bool) => decide (f x ≠ f y)
    by_cases ok : (G.questions.any test) = true
    · obtain ⟨f,m,t⟩ := List.any_eq_true.mp ok
      exact ⟨f, (G.mem_questions f).mp m, of_decide_eq_true t⟩
    apply False.elim ∘ ne
    apply (G.pointEq x y).mpr
    intro f q
    by_cases same : f x = f y
    · exact same
    exact False.elim (ok (List.any_eq_true.mpr ⟨f, (G.mem_questions f).mpr q, decide_eq_true same⟩))
  rintro ⟨f,q,ne⟩ eq
  exact ne ((G.pointEq x y).mp eq f q)

def view (hidden : ∃ a, a ≠ G.e ∧ G.point a = G.point G.e)
    (visible : ∃ a, G.point a ≠ G.point G.e) : View G G.Port where
  atPort := G.point
  onto := G.onto
  stable a x y eq := (G.pointEq _ _).mpr fun f h => h a x y ((G.pointEq _ _).mp eq f h)
  twice a x := (G.pointEq _ _).mpr fun _ h => h.twice a x
  hidden := hidden
  visible := visible

theorem hiddenOfNoncommuting (h : ∃ a b, G.mul a b ≠ G.mul b a) :
    ∃ a, a ≠ G.e ∧ G.point a = G.point G.e := by
  obtain ⟨a,b,ne⟩ := h
  let t := G.mul b a
  refine ⟨G.mul (G.rev t) (G.mul a b), ?_, ?_⟩
  · intro e
    exact ne (G.sameLeft (e.trans (G.undo t).symm))
  apply (G.pointEq _ _).mpr
  intro f p
  exact (p (G.rev t) _ _ (p.commute a b)).trans (congrArg f (G.undo t))

theorem visibleOfQuestion (h : G.Question f) {x : A} (e : f x ≠ f G.e) :
    ∃ a, G.point a ≠ G.point G.e :=
  ⟨x, fun eq => e ((G.pointEq _ _).mp eq f h)⟩

#print axioms Question.reflect
#print axioms Question.law
#print axioms Question.twice
#print axioms Question.commute
#print axioms questionIff
#print axioms mem_questions
#print axioms questionsNodup
#print axioms codeEq
#print axioms onto
#print axioms pointEq
#print axioms pointNe
#print axioms view
#print axioms hiddenOfNoncommuting
#print axioms visibleOfQuestion
end OperationalNetwork.Actica.Arena
