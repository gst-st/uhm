import ActicaIteration
import ActicaThreshold
set_option autoImplicit false

/-! A finite height bound per interval. There need not be a common
bound for the source. No hypothesis compares the rates of two runs. -/
namespace UHM.ActicaHeight
open MathFoundations.Metatheory.Pronk2Cat
open MathFoundations.Metatheory.Pronk2Cat.Strict2Cat
open MathFoundations.Metatheory.Diakrisis13
open MathFoundations.Metatheory.DualActica13
open OperationalNetwork.Inquiry
open ActicaIteration ActicaSupport

variable {S : Actica13Sig} {A : S.EndCat.Obj} {e : S.C.Obj}
    {F : Strict2FunctorP S.EndCat S.C}

section Theory
local notation "c" => code (S := S) F A e
local notation "a" => F.obj A
local notation "d" => Iteration.name S.act (F.obj A)
local notation "R" => Arrow S

theorem monotone (h : SatA4 S) (b : S.C.Obj) {u v} (g : R u v) :
    R (S.act b u) (S.act b v) := by
  rw [h,h]
  exact g.elim fun f => ⟨(S.eval (S.ρ b)).map1 f⟩

/-- If a contains the encoded seed, even a *downward* self-step
makes it an upper bound for every encoded stage. -/
theorem bounds (h : Link S F A e) (base : R a (c 0))
    (back : R a (S.act a a)) (i : Nat) : R a (c i) := by
  induction i with
  | zero => exact base
  | succ i ih =>
    rw [← advances h i]
    exact h.stages_ok.trans back (monotone h.realize _ ih)

/-- At a greatest element that is also the least upper bound, the
same monotonicity forces rest. No limit-preservation axiom is needed. -/
theorem at_top (h : Link S F A e) (top : ∀ x, R a x)
    (least : ∀ u, (∀ i, R u (c i)) → R u a)
    (down : R (c 1) (c 0)) (anti : ∀ x y, R x y → R y x → x = y) :
    S.act a a = a := by
  have next (i : Nat) : R (S.act a a) (c (i+1)) := by
    rw [← advances h i]
    exact monotone h.realize _ (top _)
  apply anti _ _ _ (top _)
  apply least
  rintro (_|i)
  · exact h.stages_ok.trans (next 0) down
  exact next i

/-- The height certificate is local to [bottom, roof]. Equal heights
are permitted for incomparable elements. -/
def Ranked (S : Actica13Sig) (bottom roof : S.C.Obj) (r : S.C.Obj → Nat) :=
  ∀ {u v}, Arrow S roof u → Arrow S u v → Arrow S v bottom → v ≠ u → r v < r u

theorem escape (h : Link S F A e) (down : ∀ i, R (c (i+1)) (c i))
    {roof : S.C.Obj} {r : S.C.Obj → Nat} (rank : Ranked S (c 0) roof r) :
    ¬ R roof (c (r roof + 1)) := by
  have later {i j : Nat} (le : i ≤ j) : R (c j) (c i) := by
    induction le with
    | refl => exact h.stages_ok.refl _
    | step _ ih => exact h.stages_ok.trans (down _) ih
  have grow (n : Nat) (cover : R roof (c n)) : n ≤ r (c n) := by
    induction n with
    | zero => exact Nat.zero_le _
    | succ n ih =>
      have lt := rank cover (down n) (later (Nat.zero_le n)) (apart h n (n+1) (Nat.lt_succ_self n))
      exact Nat.lt_of_le_of_lt (ih (h.stages_ok.trans cover (down n))) lt
  intro cover
  have hi := grow _ cover
  have ne : c (r roof + 1) ≠ roof := by
    intro eq
    exact Nat.not_succ_le_self _ (Nat.le_trans hi (Nat.le_of_eq (congrArg r eq)))
  exact Nat.lt_asymm hi (rank (h.stages_ok.refl _) cover (later (Nat.zero_le _)) ne)

theorem first (h : Link S F A e) (base : R a (c 0)) (down : ∀ i, R (c (i+1)) (c i))
    {r : S.C.Obj → Nat} (rank : Ranked S (c 0) a r) : ¬ R a (S.act a a) :=
  fun back => escape h down rank (bounds h base back _)

/-- Monotonicity of the diagonal and one comparable pair suffice.
Joint monotonicity of the full table is unnecessary. -/
theorem forward (h : Link S F A e) (base : R a (c 0)) (down : ∀ i, R (c (i+1)) (c i))
    (finite : ∀ u, ∃ r, Ranked S (c 0) u r)
    (comp : R (S.act a a) a ∨ R a (S.act a a))
    (mono : ∀ {x y}, R x y → R (S.act x x) (S.act y y))
    (i : Nat) : R (d (i+1)) (d i) := by
  induction i with
  | zero =>
    obtain ⟨r,rank⟩ := finite a
    exact comp.resolve_right (first h base down rank)
  | succ i ih => exact mono ih

/-- Domination of the selected action is needed only at addresses above
its name, and only on their own operand. -/
theorem follows (h : Link S F A e) (base : R a (c 0))
    (up : ∀ i, R (d (i+1)) (d i))
    (dom : ∀ u, R u a → R (S.act u u) (S.act a u))
    (i : Nat) : R (d i) a ∧ R (d i) (c i) := by
  induction i with
  | zero => exact ⟨h.stages_ok.refl _,base⟩
  | succ i ih =>
    refine ⟨h.stages_ok.trans (up i) ih.1,?_⟩
    rw [← advances h i]
    exact h.stages_ok.trans (dom _ ih.1) (monotone h.realize a ih.2)

theorem no_return (h : Link S F A e) (base : R a (c 0))
    (down : ∀ i, R (c (i+1)) (c i)) (finite : ∀ u, ∃ r, Ranked S (c 0) u r)
    (comp : R (S.act a a) a ∨ R a (S.act a a))
    (mono : ∀ {x y}, R x y → R (S.act x x) (S.act y y))
    (dom : ∀ u, R u a → R (S.act u u) (S.act a u))
    {i j : Nat} (lt : i < j) : ¬ R (d i) (d j) := by
  intro back
  have up := forward h base down finite comp mono
  have later : R (d j) (d (i+1)) := by
    suffices all : ∀ n, i+1 ≤ n → R (d n) (d (i+1)) from all j lt
    intro n le
    induction le with
    | refl => exact h.stages_ok.refl _
    | step _ ih => exact h.stages_ok.trans (up _) ih
  have above := (follows h base up dom i).1
  have pre := h.stages_ok.trans (h.stages_ok.trans back later) (dom _ above)
  have cover (n : Nat) : R (d i) (c n) := by
    induction n with
    | zero => exact h.stages_ok.trans above base
    | succ n ih =>
      rw [← advances h n]
      exact h.stages_ok.trans pre (monotone h.realize a ih)
  obtain ⟨r,rank⟩ := finite (d i)
  exact escape h down rank (cover _)

end Theory

section Examples
open ActicaCountermodels
variable {L : Type} (T : Table L) (tag : L)
abbrev op : Nat × L := (1,tag)
abbrev seed : Nat × L := (0,T.idle)
abbrev layer := idStrict2Functor (level L)

theorem height (n : Nat) : (stages (source T) (op tag) (seed T) n).1 = n := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg Nat.succ ih

theorem linkAny : Link (source T) (layer (L := L)) (op tag) (seed T) := by
  refine ⟨articulation T,fun _ => objEquiv_refl _ _,fun x y => (equivalentLevel x y).mp,
    ?_,fun _ _ eq => ⟨⟨.inr eq⟩⟩⟩
  refine ⟨fun x => ⟨(source T).C.id1 x⟩,?_,fun n => ⟨coOrbitStep (source T) (op tag)
    (seed T) ⟨.inl (Nat.lt_succ_self 0)⟩ n⟩,?_⟩
  · rintro x y z ⟨f⟩ ⟨g⟩
    exact ⟨(source T).C.comp1 f g⟩
  rintro ⟨u,rep⟩
  let y := stages (source T) (op tag) (seed T) (u.1+1)
  obtain ⟨p⟩ := (rep y).mp ⟨u.1+1,⟨(source T).C.id1 y⟩⟩
  have deeper : y.1 = u.1+1 := height T tag _
  rcases p.down with lt|eq
  · omega
  · have := congrArg Prod.fst eq; omega

theorem any_table {i j : Nat} (lt : i < j) :
    ¬ Arrow (source T) (Iteration.name (source T).act (op tag) i)
        (Iteration.name (source T).act (op tag) j) := by
  have link := linkAny T tag
  refine no_return link ⟨⟨.inl (Nat.lt_succ_self 0)⟩⟩ link.stages_ok.down
    (fun _ => ⟨Prod.fst,?_⟩) (.inl ⟨⟨.inl (Nat.lt_succ_self 1)⟩⟩) ?_ ?_ lt
  · rintro u v _ ⟨f⟩ _ ne
    exact f.down.resolve_right (Ne.symm ne)
  · rintro x y ⟨f⟩
    rcases f.down with smaller|rfl
    · exact ⟨⟨.inl (Nat.add_lt_add smaller smaller)⟩⟩
    · exact ⟨⟨.inr rfl⟩⟩
  · rintro x ⟨f⟩
    rcases f.down with smaller|eq
    · exact ⟨⟨.inl (Nat.add_lt_add_left smaller x.1)⟩⟩
    · rw [eq]
      exact ⟨⟨.inr rfl⟩⟩

def three : Table (Fin 3) :=
  ⟨0,fun b x => if b = 1 then (if x = 1 then 0 else 2) else x,fun _ => rfl⟩

theorem without_square :
    let t := source three
    let b := op (1 : Fin 3)
    let x := seed three
    SatAll13Act t ∧ t.act (t.act b b) x ≠ t.act b (t.act b x) ∧
      ∀ i j, i < j → ¬ Arrow t (Iteration.name t.act b i) (Iteration.name t.act b j) :=
  ⟨allThirteen three, fun eq => (by decide : (0:Fin 3) ≠ 2) (congrArg Prod.snd eq),
   fun _ _ lt => any_table three 1 lt⟩
end Examples

section Limit
open FirstSource Threshold Point
abbrev view := idStrict2Functor space
abbrev tick := code (S := model 0) view high anchor

theorem output (i : Nat) : tick i = cell i := by
  change shift 0 (iterA (model 0) high i anchor) = _
  rw [orbit,shift_zero]

theorem link_limit : Link (model 0) view high anchor := by
  have dyn := ActicaSupport.chain (S := model 0) (A := high) (a := anchor)
    (R := arrow) (refl := Threshold.refl) (trans := Threshold.trans) rfl
    ⟨show (0:Int) ≤ 1 by decide⟩ (no_rep 0 _)
  refine ⟨fun _ _ => rfl,fun x => (equivalent _ _).mpr (sync 0 x),
    fun x y => (equivalent _ _).mp,dyn,?_⟩
  intro i j eq
  change shift 0 (iterA (model 0) high i anchor) = shift 0 (iterA (model 0) high j anchor) at eq
  rw [shift_zero,shift_zero] at eq
  exact ⟨⟨(congrArg (arrow (iterA (model 0) high i anchor)) eq).mp (Threshold.refl _)⟩⟩

theorem limit_rest : (model 0).act high high = high := by
  refine at_top link_limit (fun _ => ⟨⟨trivial⟩⟩) ?_
    ⟨⟨show (0:Int) ≤ 1 by decide⟩⟩ ?_
  · intro u upper
    have reach (i : Nat) : arrow u (cell i) := by
      rw [← output]
      exact (upper i).elim fun f => f.down
    change Point at u
    cases u with
    | low => exact False.elim (Point.noConfusion (show cell 0 = low from reach 0))
    | high => exact ⟨⟨trivial⟩⟩
    | cell z =>
      have bad : (↑(z.toNat+1 : Nat) : Int) ≤ z := reach _
      exact False.elim ((Int.not_lt_of_ge bad) (Int.lt_add_one_of_le (Int.self_le_toNat z)))
  · rintro u v ⟨p⟩ ⟨q⟩
    exact antisymm p.down q.down

end Limit

end UHM.ActicaHeight
