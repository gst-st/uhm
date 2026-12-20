import ActicaLawScale
set_option autoImplicit false

/-! On the discrete chain, staying or advancing by one preserves signal
order for every choice of responses. We keep the boundary programs and
the production interface fixed and vary the entire interior table. -/
namespace UHM.SourceFreedom
open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open MathFoundations.Autogeny.AutReal2 MathFoundations.Autogeny.Autopoiema
open OperationalNetwork.Inquiry Threshold Point
open FirstSource ActicaProduction SelfTrace

variable (b : Int → Int → Bool)

def extend (f : Int → Int → Int) : Point → Point → Point
  | low, x => x
  | high, x => shift 1 x
  | cell i, cell j => cell (f i j)
  | cell _, x => x

abbrev table := extend (fun i j => if b i j then j+1 else j)

theorem two (a x : Point) : table b a x = x ∨ table b a x = shift 1 x := by
  cases a with
  | low => exact .inl rfl
  | high => exact .inr rfl
  | cell i =>
    cases x with
    | low => exact .inl rfl
    | high => exact .inl rfl
    | cell j => cases h : b i j <;> simp [table,extend,shift,h]

theorem signal_order (a : Point) {x y : Point} (h : arrow x y) :
    arrow (table b a x) (table b a y) := by
  cases a with
  | low => exact h
  | high => exact (shift_arrow 1 _ _).mpr h
  | cell i =>
    cases x <;> cases y <;> simp_all [arrow,table,extend]
    rename_i j k
    by_cases eq : j = k
    · subst j
      exact Int.le_refl _
    split <;> split <;> omega

abbrev interior (f : Int → Int → Int)
    (ok : ∀ a, ∀ {x y}, arrow x y → arrow (extend f a x) (extend f a y)) : Actica13Sig :=
  { model 0 with
    ρ := id
    eval := fun a => lift (extend f a) (ok a)
    act := extend f }

theorem interior_signature (f : Int → Int → Int)
    (ok : ∀ a, ∀ {x y}, arrow x y → arrow (extend f a x) (extend f a y)) :
    SatAll13Act (interior f ok) ∧ SatA5_inj (interior f ok) := by
  obtain ⟨⟨h0,h1,h2,h3,_,h5,_,_,_,h9,v,s,t⟩,inj⟩ := Selective.signature id
  have active : (interior f ok).IsA high := fun h => nomatch h
  have ne : ¬ ObjEquiv space (cell 1) anchor :=
    fun e => (by decide : (1 : Int) ≠ 0) (Point.cell.inj ((equivalent _ _).mp e))
  refine ⟨⟨h0,h1,h2,h3,fun _ _ => rfl,h5,⟨high,active,anchor,ne⟩,
    ⟨idStrict2Functor _,rfl,high,active,fun _ => objEquiv_refl _ _⟩,
    ⟨high,active,anchor,rfl,⟨show (0:Int) ≤ 1 by decide⟩,?_⟩,h9,v,s,t⟩,inj⟩
  intro u rep
  have orbit (n : Nat) : iterA (interior f ok) high n anchor = stages n := by
    induction n with
    | zero => rfl
    | succ n ih => exact congrArg (shift 1) ih
  apply nonprincipal
  refine ⟨u,fun x => ⟨?_,?_⟩⟩
  · rintro ⟨n,h⟩
    exact (rep.toRep x ⟨n,⟨by rwa [orbit]⟩⟩).down
  intro e
  let g := rep.fromRep x ⟨e⟩
  exact ⟨g.stage,by rw [← orbit]; exact g.hom.down⟩

abbrev system := interior (fun i j => if b i j then j+1 else j) (signal_order b)

theorem signature : SatAll13Act (system b) ∧ SatA5_inj (system b) :=
  interior_signature _ _

abbrev machine : AutRealObj :=
  { plant 0 with
    ev := fun a x => some ((system b).act a x)
    prod := fun x a r => if r = 0 then none else some ((system b).act a x) }

/-- The threshold specialization recovers the old action and the
entire Autogeny machine, including the zero-resource refusal. -/
theorem threshold (p : Int → Int) :
    let q := fun i j => decide (j < p i)
    (system q).act = (Selective.system p).act ∧ machine q = LawSource.machine p := by
  intro q
  have eq : table q = Selective.table p := by
    funext a x
    cases a <;> cases x <;> simp [table,extend,q,Selective.table,Selective.code,applyAt]
  refine ⟨eq,?_⟩
  unfold machine system
  simp only [eq]

def certificate : SelfReproCert (machine b) where
  witnessRes _ := (1 : Nat)
  admissible _ _ := Nat.zero_lt_succ 0
  defined_next s _ := by
    refine ⟨table b s s,rfl,trivial,?_⟩
    change organization (table b s s) = organization s
    cases s <;> rfl

theorem diagonal (live : ∀ i, b i i = true) (x : Point) :
    (system b).act x x = shift 1 x := by
  change table b x x = _
  cases x <;> simp [table,extend,shift,live]

def powered (i : Int) := Carry.orbit (update (certificate b)) ⟨cell i,trivial⟩

theorem executed (live : ∀ i, b i i = true) (i : Int) (n : Nat) :
    (powered b i n).val = cell (i+n) := by
  induction n with
  | zero => exact congrArg cell (Int.add_zero i).symm
  | succ n ih =>
    have step : (powered b i (n+1)).val =
        (system b).act (powered b i n).val (powered b i n).val :=
      (Option.some.inj (executes (certificate b) (powered b i n)).2.1).symm
    rw [step,diagonal b live,ih]
    simp [shift,Int.add_assoc]

/-- Every threshold has persistent refusal under self-application of
the operand. This implication uses only the binary operation. -/
theorem persistent (p : Int → Int) (a x : Point) (h : Selective.table p a x = x) :
    Selective.table p a (Selective.table p x x) = Selective.table p x x := by
  cases a with
  | low => rfl
  | high =>
    cases x with
    | low | high => rfl
    | cell j => exact False.elim ((show j+1 ≠ j by omega) (cell.inj h))
  | cell i =>
    cases x with
    | low | high => rfl
    | cell j =>
      have rest : ¬ j < p i := by
        intro lt
        change cell (if j < p i then j+1 else j) = cell j at h
        rw [ite_eq_left lt] at h
        exact (show j+1 ≠ j by omega) (cell.inj h)
      rcases Selective.two p (cell j) (cell j) with fixed | moves
      · rw [fixed]
        exact h
      rw [moves]
      change cell (if j+1 < p i then j+1+1 else j+1) = cell (j+1)
      rw [ite_eq_right (show ¬ j+1 < p i by omega)]

/-- No change of coordinates can hide a failure of persistent refusal.
In fact any such map must identify the two successive outputs. -/
theorem collision (stay : b 0 1 = false) (go : b 0 2 = true) (live : b 1 1 = true)
    (p : Int → Int) (f : Point → Point)
    (map : ∀ a x, f (table b a x) = Selective.table p (f a) (f x)) :
    f (cell 3) = f (cell 2) := by
  have h : Selective.table p (f anchor) (f (cell 1)) = f (cell 1) := by
    rw [← map]
    simp [table,extend,stay]
  have eq := persistent p _ _ h
  rw [← map,← map] at eq
  simpa [anchor,table,extend,live,go] using eq

theorem faithful (apart : ∀ i k : Int, i < k → ∃ j, b i j = false ∧ b k j = true) :
    Function.Injective (system b).act := by
  have sep (i k : Int) (lt : i < k) : table b (cell i) ≠ table b (cell k) := by
    obtain ⟨j,h,g⟩ := apart i k lt
    intro eq
    have bad := congrFun eq (cell j)
    simp [table,extend,h,g] at bad
    omega
  have lo (i : Int) : table b low ≠ table b (cell i) := by
    obtain ⟨j,_,g⟩ := apart (i-1) i (by omega)
    intro eq
    have bad := congrFun eq (cell j)
    simp [table,extend,g] at bad
    omega
  have hi (i : Int) : table b high ≠ table b (cell i) := by
    obtain ⟨j,h,_⟩ := apart i (i+1) (by omega)
    intro eq
    have bad := congrFun eq (cell j)
    simp [table,extend,shift,h] at bad
    omega
  have ends : table b low ≠ table b high :=
    fun eq => (by decide : cell 0 ≠ cell 1) (congrFun eq anchor)
  intro a x eq
  change table b a = table b x at eq
  cases a <;> cases x
  · rfl
  · exact False.elim (lo _ eq)
  · exact False.elim (ends eq)
  · exact False.elim (lo _ eq.symm)
  · rename_i i k
    exact congrArg cell (Int.le_antisymm (Int.le_of_not_gt fun lt => sep k i lt eq.symm)
      (Int.le_of_not_gt fun lt => sep i k lt eq))
  · exact False.elim (hi _ eq.symm)
  · exact False.elim (ends eq.symm)
  · exact False.elim (hi _ eq)
  · rfl

/-- Probe the actual production trace from the anchor with the same
address at both stages. The observer can compare the output with the
input because the observation port of the machine is the identity. -/
def refusal (n : Nat) : Prop :=
  let x := (powered b 0 n).val
  (machine b).ev anchor x = some x

structure Counterexample : Prop where
  axioms : SatAll13Act (system b)
  names : SatA5_inj (system b)
  cert : Nonempty (SelfReproCert (machine b))
  programs : Function.Injective (system b).act
  motion : ∀ x, (system b).act x x = shift 1 x
  trace : ∀ i n, (powered b i n).val = cell (i+n)
  trial : refusal b 1 ∧ ¬ refusal b 2
  no_embedding : ∀ p f, Function.Injective f →
    ¬ ∀ a x, f ((system b).act a x) = Selective.table p (f a) (f x)

private theorem witness (live : ∀ i, b i i = true)
    (apart : ∀ i k : Int, i < k → ∃ j, b i j = false ∧ b k j = true)
    (stay : b 0 1 = false) (go : b 0 2 = true) : Counterexample b := by
  refine ⟨(signature b).1,(signature b).2,⟨certificate b⟩,faithful b apart,
    diagonal b live,executed b live,?_,?_⟩
  · simp [refusal,executed b live,machine,system,interior,extend,anchor,stay,go]
  intro p f inj map
  exact (by decide : cell 3 ≠ cell 2) (inj (collision b stay go (live 1) p f map))

/-- Every row has one extra advance beyond a one-cell gap. -/
def gap (i j : Int) := decide (j ≤ i ∨ j = i+2)

private theorem gap_test : Counterexample gap := by
  refine witness gap (fun i => decide_eq_true (Or.inl (Int.le_refl i))) ?_ rfl rfl
  intro i k lt
  refine ⟨k+2,decide_eq_false ?_,decide_eq_true (Or.inr rfl)⟩
  rintro (h | h) <;> omega

theorem covariant_example : Counterexample gap ∧
    ∀ k, Covariance.Respects (system gap).act (shift k) := by
  refine ⟨gap_test,?_⟩
  intro k a x
  change shift k (table gap a x) = table gap (shift k a) (shift k x)
  have stable (i j : Int) : gap (i+k) (j+k) = gap i j := by
    simp [gap,show i+k+2 = i+2+k by omega]
  cases a <;> cases x <;> simp [table,extend,shift,stable] <;> first | split <;> omega | omega

/-- An advance at signal j is first available at name slot j.
Every name still occurs. Signals 0 and 2 share the first slot. -/
def slot (j : Int) := if j < 2 then j else if j = 2 then 0 else j-1
def ordered (i j : Int) := decide (slot j ≤ i)

private theorem ordered_test : Counterexample ordered := by
  refine witness ordered ?_ ?_ rfl rfl
  · intro i
    unfold ordered
    rw [decide_eq_true_iff]
    unfold slot
    split
    · exact Int.le_refl _
    split <;> omega
  intro i k lt
  obtain ⟨j,h⟩ : ∃ j, slot j = k := by
    by_cases small : k < 2
    · exact ⟨k,by simp [slot,small]⟩
    exact ⟨k+1,by simp [slot,show ¬ k+1 < 2 by omega,show k+1 ≠ 2 by omega]⟩
  exact ⟨j,decide_eq_false (by rw [h]; omega),decide_eq_true (by rw [h]; exact Int.le_refl _)⟩

theorem name_order (mono : ∀ i j u : Int, j ≤ i → b j u = true → b i u = true)
    (a c x : Point) (ac : arrow a c) : arrow (table b a x) (table b c x) := by
  have advances : arrow (shift 1 x) x := by cases x <;> simp [shift,arrow] <;> omega
  cases a with
  | low =>
    change c = low at ac
    rw [ac]
    exact refl _
  | high =>
    rcases two b c x with eq | eq
    · rw [eq]; exact advances
    rw [eq]; exact refl _
  | cell i =>
    cases c with
    | high => exact False.elim ac
    | low =>
      rcases two b (cell i) x with eq | eq
      · rw [eq]; exact refl _
      rw [eq]; exact advances
    | cell j =>
      cases x with
      | low => rfl
      | high => trivial
      | cell u =>
        simp only [table,extend,arrow]
        split <;> split <;> try omega
        rename_i h g
        exact False.elim (g (mono i j u ac h))

theorem ordered_example : Counterexample ordered ∧
    ∀ a c x y, arrow a c → arrow x y →
      arrow ((system ordered).act a x) ((system ordered).act c y) := by
  refine ⟨ordered_test,?_⟩
  intro a c x y ac xy
  refine Threshold.trans (name_order ordered ?_ a c x ac) (signal_order ordered c xy)
  exact fun _ _ _ le h => decide_eq_true (Int.le_trans (of_decide_eq_true h) le)

#print axioms signature
#print axioms threshold
#print axioms certificate
#print axioms executed
#print axioms collision
#print axioms covariant_example
#print axioms ordered_example

end UHM.SourceFreedom
