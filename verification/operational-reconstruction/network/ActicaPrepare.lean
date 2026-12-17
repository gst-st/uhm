import ActicaInquiryWord
import ActicaTriangle
set_option autoImplicit false

/-! A blank is the result of one fixed sequence from *every* starting
value. Left commands can move a reference but do not shrink uncertainty.
Squaring propagates a relative displacement by conjugation and product.
The previous value of a synchronized cell is deliberately discarded. -/
namespace OperationalNetwork.Actica.SingleRun.Inquiry.Prepare
variable {A B : Type} {G : Arena A} {x h : A} {w : Word A}
local infixl:70 " ◇ " => G.mul

def Blank (G : Arena A) := ∃ w : Word A, ∀ x, last G w x = G.e

variable [DecidableEq A]

def next (G : Arena A) (t h : A) := G.mul (G.mul (G.mul (G.rev t) h) t) h

theorem square (t h : A) :
    (t ◇ h) ◇ (t ◇ h) = (t ◇ t) ◇ next G t h := by
  simp only [next,G.assoc,G.restore]

/-- The t's are simulated reference states immediately before each square. -/
def path (G : Arena A) : List A → A → A
  | [],h => h
  | t::ts,h => path G ts (next G t h)

/-- Compile any such list using only known left actions and squares.
The last left action puts the reference at idle. -/
def target (G : Arena A) : A → List A → Word A
  | x,[] => [some (G.rev x)]
  | x,t::ts => some (G.mul t (G.rev x)) :: none :: target G (G.mul t t) ts

theorem targetLaw (p : List A) (x h : A) :
    last G (target G x p) (x ◇ h) = path G p h := by
  induction p generalizing x h with
  | nil => exact G.cancel _ _
  | cons t ts ih =>
    rw [target,last,last,step,step,G.assoc t,G.cancel,square,ih,path]

theorem targetIdle (p : List A) (x : A) : last G (target G x p) x = G.e := by
  induction p generalizing x with
  | nil => exact G.undo _
  | cons t ts ih =>
    rw [target,last,last,step,step,G.assoc t,G.undo,G.right,ih]

theorem targetLength (p : List A) (x : A) :
    (target G x p).length = 2 * p.length + 1 := by
  induction p generalizing x with
  | nil => rfl
  | cons t ts ih =>
    rw [target,List.length_cons,List.length_cons,ih,List.length_cons,Nat.mul_succ]

/-- Extract the relative path of any candidate reset word. -/
theorem collisionIff (x h : A) :
    (∃ w : Word A, last G w x = last G w (x ◇ h)) ↔
      ∃ p : List A, path G p h = G.e := by
  constructor
  · rintro ⟨w,hit⟩
    induction w generalizing x h with
    | nil =>
      change x = x ◇ h at hit
      exact ⟨[],G.sameLeft (hit.symm.trans (G.right _).symm)⟩
    | cons cmd w ih =>
      cases cmd with
      | some a =>
        rw [last,last,step,step,← G.assoc a x h] at hit
        exact ih _ _ hit
      | none =>
        rw [last,last,step,step,square] at hit
        obtain ⟨p,ok⟩ := ih _ _ hit
        exact ⟨x::p,ok⟩
  rintro ⟨p,ok⟩
  exact ⟨target G x p,by rw [targetIdle,targetLaw,ok]⟩

/-- A finite table is materialized once per level, including failed
lookups. The recursion never enumerates words. -/
private def memo (G : Arena A) (f : A → Option (List A)) :=
  let rows := G.names.map fun h => (h,f h)
  fun h => (rows.lookup h).join

private theorem memoAt (f : A → Option (List A)) (h : A) : memo G f h = f h := by
  unfold memo
  have mem := G.full h
  generalize G.names = zs at mem ⊢
  induction zs with
  | nil => exact False.elim (List.not_mem_nil mem)
  | cons a l ih =>
    rw [List.map_cons,List.lookup_cons]
    cases eq : h == a with
    | true => rw [eq_of_beq eq]; rfl
    | false => exact ih ((List.mem_cons.mp mem).resolve_left (ne_of_beq_false eq))

private def layer (G : Arena A) (f : A → Option (List A)) :=
  memo G fun h => match f h with
    | some p => some p
    | none => G.names.findSome? (fun t => (f (next G t h)).map (t :: ·))

private def missing (g : A → Option (List A)) (xs : List A) :=
  xs.filter fun h => (g h).isNone

private def fill (G : Arena A) (f : A → Option (List A)) (xs : List A) : A → Option (List A) :=
  let g := layer G f
  let ys := missing g xs
  if ys.length < xs.length then fill G g ys else f
termination_by xs.length
decreasing_by assumption

private structure Partial (G : Arena A) (f : A → Option (List A)) (xs : List A) : Prop where
  idle : f G.e = some []
  cover : ∀ h, f h = none → h ∈ xs
  valid : ∀ h p, f h = some p → path G p h = G.e ∧ p.length + xs.length ≤ G.names.length

private structure Solved (G : Arena A) (f : A → Option (List A)) : Prop where
  idle : f G.e = some []
  closed : ∀ h, f h = none → ∀ t, f (next G t h) = none
  valid : ∀ h p, f h = some p → path G p h = G.e ∧ p.length ≤ G.names.length

private theorem stuck {f : A → Option (List A)} (no : layer G f h = none) :
    f h = none ∧ ∀ t, f (next G t h) = none := by
  rw [layer,memoAt] at no
  split at no
  · contradiction
  next fail =>
    refine ⟨fail,fun t => ?_⟩
    have bad := List.findSome?_eq_none_iff.mp no t (G.full t)
    exact Option.map_eq_none_iff.mp bad

private theorem finish (f : A → Option (List A)) (xs : List A)
    (ok : Partial G f xs) : Solved G (fill G f xs) := by
  induction f, xs using fill.induct G with
  | case1 f xs g ys lt ih =>
    rw [fill,ite_eq_left lt]
    apply ih
    constructor
    · unfold g
      rw [layer,memoAt,ok.idle]
    · intro h no
      exact List.mem_filter.mpr ⟨ok.cover _ (stuck no).1,by simp [no]⟩
    intro h p hit
    unfold g at hit
    rw [layer,memoAt] at hit
    split at hit
    next q prev =>
      have cert := ok.valid h q prev
      obtain rfl := Option.some.inj hit
      exact ⟨cert.1,Nat.le_trans (Nat.add_le_add_left (Nat.le_of_lt lt) _) cert.2⟩
    next =>
      obtain ⟨_,t,_,_,find,_⟩ := List.findSome?_eq_some_iff.mp hit
      obtain ⟨q,prev,rfl⟩ := Option.map_eq_some_iff.mp find
      have cert := ok.valid _ _ prev
      refine ⟨cert.1,?_⟩
      rw [List.length_cons,Nat.succ_add]
      exact Nat.le_trans (Nat.add_le_add_left lt _) cert.2
  | case2 f xs g ys stop =>
    rw [fill,ite_eq_right stop]
    refine ⟨ok.idle,?_,?_⟩
    · intro h no
      have same : ys.length = xs.length := Nat.le_antisymm (List.length_filter_le _ _)
        (Nat.le_of_not_lt stop)
      have fail := List.length_filter_eq_length_iff.mp same h (ok.cover _ no)
      exact (stuck (Option.isNone_iff_eq_none.mp fail)).2
    intro h p hit
    have cert := ok.valid h p hit
    exact ⟨cert.1,Nat.le_trans (Nat.le_add_right _ _) cert.2⟩

def routes (G : Arena A) : A → Option (List A) :=
  fill G (fun h => if h = G.e then some [] else none) G.names

private theorem table : Solved G (routes G) := by
  apply finish
  constructor
  · exact ite_eq_left rfl
  · exact fun h _ => G.full _
  intro h p hit
  split at hit
  next eq =>
    obtain rfl := Option.some.inj hit
    exact ⟨eq,by simp⟩
  contradiction

theorem pathIff (h : A) : (routes G h).isSome ↔ ∃ p : List A, path G p h = G.e := by
  constructor
  · intro hit
    exact ⟨_,(table.valid h _ (Option.some_get hit).symm).1⟩
  rintro ⟨p,finish⟩
  induction p generalizing h with
  | nil =>
    change h = G.e at finish
    rw [finish,table.idle]
    rfl
  | cons t ts ih =>
    cases hit : routes G h with
    | some => rfl
    | none =>
      have solved := ih (next G t h) finish
      rw [table.closed h hit t] at solved
      contradiction

/-- Incorporate one more start into the class already taken to idle.
All simulated starts are from the model. No command reads the memory. -/
private def gather (G : Arena A) (f : A → List A) : List A → Word A
  | [] => []
  | x::xs =>
    let w := gather G f xs
    let h := last G w x
    if h = G.e then w else w ++ target G G.e (f h)

private theorem covers (f : A → List A)
    (ok : ∀ h, path G (f h) h = G.e ∧ (f h).length ≤ G.names.length) (xs : List A) :
    (∀ x ∈ xs, last G (gather G f xs) x = G.e) ∧
    (gather G f xs).length ≤ xs.length * (2 * G.names.length + 1) := by
  induction xs with
  | nil => exact ⟨fun _ m => False.elim (List.not_mem_nil m),by simp [gather]⟩
  | cons x xs ih =>
    rw [gather,List.length_cons,Nat.succ_mul]
    split
    next already =>
      refine ⟨?_,Nat.le_trans ih.2 (Nat.le_add_right _ _)⟩
      exact List.forall_mem_cons.mpr ⟨already,ih.1⟩
    next =>
      let h := last G (gather G f xs) x
      constructor
      · intro y mem
        rw [lastAppend]
        rcases List.mem_cons.mp mem with rfl|m
        · have t := targetLaw (G := G) (f h) G.e h
          rw [G.left] at t
          exact t.trans (ok h).1
        rw [ih.1 y m,targetIdle]
      rw [List.length_append,targetLength]
      exact Nat.add_le_add ih.2 (Nat.succ_le_succ (Nat.mul_le_mul_left _ (ok h).2))

def prepare (G : Arena A) : Option (Word A) :=
  let f := routes G
  if hit : G.names.all (fun h => (f h).isSome) then
    some (gather G (fun h => (f h).get (List.all_eq_true.mp hit h (G.full _))) G.names)
  else none

theorem certified (hit : prepare G = some w) :
    (∀ x, last G w x = G.e) ∧ w.length ≤ G.names.length * (2 * G.names.length + 1) := by
  simp only [prepare] at hit
  split at hit
  next all =>
    obtain rfl := Option.some.inj hit
    have cert := covers (G := G)
      (fun h => (routes G h).get (List.all_eq_true.mp all h (G.full _)))
      (fun h => table.valid h _ (Option.some_get _).symm) G.names
    exact ⟨fun x => cert.1 x (G.full _),cert.2⟩
  contradiction

theorem prepared (hit : prepare G = some w) : ∀ x, last G w x = G.e := (certified hit).1

theorem pathCriterion : Blank G ↔ ∀ h, ∃ p : List A, path G p h = G.e := by
  constructor
  · rintro ⟨u,all⟩ h
    exact (collisionIff G.e h).mp ⟨u,(all _).trans (all _).symm⟩
  intro paths
  have enough : (prepare G).isSome := by
    have ok : G.names.all (fun h => (routes G h).isSome) :=
      List.all_eq_true.mpr fun h _ => (pathIff h).mpr (paths h)
    simp only [prepare]
    split
    · rfl
    contradiction
  exact ⟨_,prepared (Option.some_get enough).symm⟩

theorem pairIff :
    Blank G ↔ ∀ x y, ∃ u : Word A, last G u x = last G u y := by
  constructor
  · rintro ⟨u,ok⟩ x y
    exact ⟨u,(ok x).trans (ok y).symm⟩
  intro each
  exact pathCriterion.mpr fun h => (collisionIff G.e h).mp (each G.e _)

theorem failed : prepare G = none ↔ ¬ Blank G := by
  constructor
  · intro no ok
    simp only [prepare] at no
    split at no
    · contradiction
    next bad =>
      exact bad (List.all_eq_true.mpr fun h _ => (pathIff _).mpr (pathCriterion.mp ok h))
  intro no
  cases hit : prepare G with
  | none => rfl
  | some u => exact False.elim (no ⟨u,prepared hit⟩)

/-- If no blank can be prepared, the missing displacements certify
this independently of the search. Each survives every possible turn. -/
def obstruction (G : Arena A) := missing (routes G) G.names

def Barrier (G : Arena A) (xs : List A) :=
  xs ≠ [] ∧ G.e ∉ xs ∧ ∀ h ∈ xs, ∀ t, next G t h ∈ xs

theorem blocked {xs : List A} (trap : Barrier G xs) : ¬ Blank G := by
  intro ok
  obtain ⟨h,mem⟩ := List.exists_mem_of_ne_nil xs trap.1
  obtain ⟨p,hit⟩ := pathCriterion.mp ok h
  apply trap.2.1
  rw [← hit]
  clear hit
  induction p generalizing h with
  | nil => exact mem
  | cons t ts ih => exact ih _ (trap.2.2 _ mem t)

theorem barrierIff : Barrier G (obstruction G) ↔ ¬ Blank G := by
  refine ⟨blocked,fun no => ?_⟩
  have unavailable (h : A) : h ∈ obstruction G ↔ routes G h = none := by
    simp only [obstruction,missing,List.mem_filter,G.full,true_and,Option.isNone_iff_eq_none]
  refine ⟨?_,by simp only [unavailable,table.idle,not_false_eq_true,reduceCtorEq],?_⟩
  · intro empty
    apply no
    apply pathCriterion.mpr
    intro h
    apply (pathIff h).mp
    cases hit : routes G h with
    | some => rfl
    | none =>
      have mem := (unavailable _).mpr hit
      rw [empty] at mem
      contradiction
  intro h mem t
  exact (unavailable _).mpr (table.closed _ ((unavailable _).mp mem) _)

omit [DecidableEq A] in
/-- A nonconstant homomorphic image with odd returns prevents
preparation. In this image every available operation is injective. -/
theorem oddImage {H : Arena B} [DecidableEq B] (odd : OddReturns H)
    (f : A → B) (hom : ∀ u v, f (u ◇ v) = H.mul (f u) (f v))
    (different : ∃ u v, f u ≠ f v) : ¬ Blank G := by
  rintro ⟨u,ok⟩
  obtain ⟨i,j,apart⟩ := different
  have cancel (p : Word A) (x y : A) :
      f (last G p x) = f (last G p y) → f x = f y := by
    induction p generalizing x y with
    | nil => exact id
    | cons a p ih =>
      intro e
      have k := ih (step G a x) (step G a y) e
      cases a with
      | some => rw [step,step,hom,hom] at k; exact H.sameLeft k
      | none => rw [step,step,hom,hom] at k; exact odd.squareInjective k
  exact apart (cancel u _ _ (congrArg f ((ok i).trans (ok j).symm)))

/-- Rotations of the triangle include an element of order three.
The first square leaves a rotation. One reflection applied on the
left makes every survivor an involution. -/
theorem triangle :
    ∀ x, last Triangle.G [none,some (true,0),none] x = Triangle.G.e := by
  rintro ⟨b,i⟩
  revert b i
  decide

#print axioms collisionIff
#print axioms certified
#print axioms pairIff
#print axioms failed
#print axioms barrierIff
#print axioms oddImage
#print axioms triangle
end OperationalNetwork.Actica.SingleRun.Inquiry.Prepare
