import DefectSelection
import CompletedCycles
set_option autoImplicit false

/-! Reconstruct the exchanges with no fixed input size, prescribed
exclusions or inverses. Read a return by the equality of its endpoints.
Only successful steps count towards short circuits. -/
namespace UHM.EndogenousActions
open OperationalNetwork.Refusal
open UHM.DefectSelection
open OperationalNetwork.ChangeSpectrum

variable {X : Type} {m : X → X → X} {x y z w p q s : X}

structure Census (X : Type) where
  states : List X
  once : states.Nodup
  all : ∀ x, x ∈ states

/-- Any other observed class can be attained in one evaluation.
The commands themselves are indexed by classes. -/
def Direct (m : X → X → X) := ∀ x y, x ≠ y → ∃ p, m p x = y

structure Edge (m : X → X → X) (p x y : X) : Prop where
  to : m p x = y
  moves : x ≠ y

/-- On a closed circuit of length two or four, there cannot be
precisely two labels of odd multiplicity. Adjacent repetitions in
a four-circuit will be handled by the two-circuit rule. -/
structure Checks (m : X → X → X) : Prop where
  two : ∀ {p q x y}, Edge m p x y → Edge m q y x → p = q
  four : ∀ {p q s x y z w}, Edge m p x y → Edge m q y z →
    Edge m p z w → Edge m s w x → q = s

theorem edge (e : m p x ≠ x) : Edge m p x (m p x) := ⟨rfl,e.symm⟩

theorem back (d : Direct m) (h : Checks m) (e : Edge m p x y) : Edge m p y x := by
  obtain ⟨q,eq⟩ := d y x e.moves.symm
  obtain rfl := h.two e (show Edge m q y x from ⟨eq,e.moves.symm⟩)
  exact ⟨eq,e.moves.symm⟩

theorem single (d : Direct m) (h : Checks m) (a : Edge m p x y) (b : Edge m q x y) :
    p = q := h.two a (back d h b)

/-- A successful p,q,p path has the same endpoint as one q step.
The closing edge is supplied by reachability before its label is known. -/
theorem shorten (d : Direct m) (h : Checks m)
    (a : Edge m p x y) (b : Edge m q y z) (c : Edge m p z w) : Edge m q x w := by
  have ne : w ≠ x := by
    rintro rfl
    exact b.moves (a.to.symm.trans (back d h c).to)
  obtain ⟨s,eq⟩ := d w x ne
  have t : Edge m s w x := ⟨eq,ne⟩
  obtain rfl := h.four a b c t
  exact back d h t

theorem square (d : Direct m) (h : Checks m) (a : Edge m p x y) (b : Edge m q y z)
    (c : Edge m q x w) : m p w = z := by
  -- Force the other side by closing with q in the reverse direction.
  have r := shorten d h (back d h b) (back d h a) c
  exact (back d h r).to

variable [DecidableEq X]

theorem undo (d : Direct m) (h : Checks m) (p x : X) : m p (m p x) = x := by
  by_cases a : m p x = x
  · rw [a,a]
  exact (back d h (edge a)).to

omit [DecidableEq X] in
private theorem mapOnce {f : X → X} (inj : ∀ x y, f x = f y → x = y)
    {l : List X} (once : l.Nodup) : (l.map f).Nodup := by
  induction l with
  | nil => exact .nil
  | cons a l ih =>
    obtain ⟨ne,rest⟩ := List.nodup_cons.mp once
    refine List.nodup_cons.mpr ⟨?_,ih rest⟩
    intro hit
    obtain ⟨b,inL,e⟩ := List.mem_map.mp hit
    exact ne (inj b a e ▸ inL)

theorem onto (c : Census X) (f : X → X) (inj : ∀ x y, f x = f y → x = y)
    (y : X) : ∃ x, f x = y := by
  by_cases hit : y ∈ c.states.map f
  · obtain ⟨x,_,e⟩ := List.mem_map.mp hit
    exact ⟨x,e⟩
  have le := Gap.subsetLength (List.nodup_cons.mpr ⟨hit,mapOnce inj c.once⟩)
    (show y :: c.states.map f ⊆ c.states from fun {_} _ => c.all _)
  rw [List.length_cons,List.length_map] at le
  exact False.elim (Nat.not_succ_le_self _ le)

private theorem search (c : Census X) (f : X → X) {x : X} (existsPre : ∃ y, f y = x) :
    f ((c.states.find? (fun y => decide (f y = x))).getD x) = x := by
  cases eq : c.states.find? (fun y => decide (f y = x)) with
  | some y =>
    have e : decide (f y = x) = true := List.find?_some (p := fun u => decide (f u = x)) eq
    exact of_decide_eq_true e
  | none =>
    obtain ⟨y,hy⟩ := existsPre
    exact False.elim ((List.find?_eq_none.mp eq) y (c.all y) (decide_eq_true hy))

def pre (c : Census X) (f : X → X) (x : X) :=
  (c.states.find? (fun y => decide (f y = x))).getD x

theorem one (c : Census X) (f : X → X) (sur : ∀ y, ∃ x, f x = y)
    (x y : X) (eq : f x = f y) : x = y := by
  have rt (x) : f (pre c f x) = x := search c f (sur x)
  have sur' := onto c (pre c f) (fun x y e => (rt x).symm.trans ((congrArg f e).trans (rt y)))
  obtain ⟨u,rfl⟩ := sur' x
  obtain ⟨v,rfl⟩ := sur' y
  rw [rt,rt] at eq
  rw [eq]

/-- A class with no idle command would have an injection into its
proper complement. This is the only finite counting step for existence. -/
theorem idleAt (c : Census X) (d : Direct m) (h : Checks m) (x : X) :
    ∃ p, m p x = x := by
  by_cases hit : c.states.any (fun p => decide (m p x = x)) = true
  · obtain ⟨p,_,e⟩ := List.any_eq_true.mp hit
    exact ⟨p,of_decide_eq_true e⟩
  have active (p) : m p x ≠ x := fun e =>
    hit (List.any_eq_true.mpr ⟨p,c.all p,decide_eq_true e⟩)
  exact onto c (fun p => m p x) (fun p q e => single d h (edge (active p))
    (show Edge m q x (m p x) from ⟨e.symm,(active p).symm⟩)) x

theorem onlyIdle (c : Census X) (d : Direct m) (h : Checks m)
    (a : m p x = x) (b : m q x = x) : p = q :=
  one c (fun p => m p x) (fun y => by
    by_cases e : x = y
    · rw [← e];exact idleAt c d h x
    exact d x y e) p q (a.trans b.symm)

/-- Moving the start of a successful q edge to a refused position
transports the refusal to the opposite end, with the roles interchanged. -/
theorem transport (d : Direct m) (h : Checks m) (e : Edge m q x y)
    (a : Edge m p x z) (stop : m q z = z) : m p y = y := by
  by_cases hit : m p y = y
  · exact hit
  have b := shorten d h (back d h a) e (edge hit)
  exact False.elim (b.moves (stop.symm.trans b.to))

def Active (m : X → X → X) := ∀ p, ∃ x, m p x ≠ x

theorem uniqueStop (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    (a : m p x = x) (b : m p y = y) : x = y := by
  obtain ⟨s,ok⟩ := live p
  have sx : s ≠ x := fun e => ok (by rw [e,a])
  have sy : s ≠ y := fun e => ok (by rw [e,b])
  obtain ⟨q,f⟩ := d s x sx
  obtain ⟨r,g⟩ := d s y sy
  have qr := onlyIdle c d h (transport d h (edge ok) ⟨f,sx⟩ a)
    (transport d h (edge ok) ⟨g,sy⟩ b)
  exact f.symm.trans ((congrArg (fun l => m l s) qr).trans g)

def idle (c : Census X) (m : X → X → X) (x : X) := pre c (fun p => m p x) x

theorem rests (c : Census X) (d : Direct m) (h : Checks m) (x : X) :
    m (idle c m x) x = x := search c (fun p => m p x) (idleAt c d h x)

theorem stopExists (c : Census X) (d : Direct m) (h : Checks m) (live : Active m) (p : X) :
    ∃ x, m p x = x := by
  have inj (x y) (e : idle c m x = idle c m y) : x = y :=
    uniqueStop c d h live (rests c d h x) (by rw [e];exact rests c d h y)
  obtain ⟨x,rfl⟩ := onto c (idle c m) inj p
  exact ⟨x,rests c d h x⟩

def exchange (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    (p : X) : Exchange X where
  stop := (c.states.find? (fun x => decide (m p x = x))).getD p
  go := m p
  undo := undo d h p
  fixed x := by
    have fixed : m p ((c.states.find? (fun x => decide (m p x = x))).getD p) =
        (c.states.find? (fun x => decide (m p x = x))).getD p := by
      cases eq : c.states.find? (fun x => decide (m p x = x)) with
      | some z =>
        have e : decide (m p z = z) = true :=
          List.find?_some (p := fun u => decide (m p u = u)) eq
        exact of_decide_eq_true e
      | none =>
        obtain ⟨z,hz⟩ := stopExists c d h live p
        exact False.elim ((List.find?_eq_none.mp eq) z (c.all z) (decide_eq_true hz))
    exact ⟨fun e => uniqueStop c d h live e fixed,fun e => by rw [e];exact fixed⟩

theorem cover (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    (x : X) : ∃ p, (exchange c d h live p).stop = x :=
  ⟨idle c m x, ((exchange c d h live _).fixed x |>.mp (rests c d h x)).symm⟩

theorem pairs (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    (p q : X) (ne : p ≠ q) : Pair (exchange c d h live p) (exchange c d h live q) := by
  let C := exchange c d h live
  have real {i x} (e : x ≠ (C i).stop) : m i x ≠ x := fun f => e (((C i).fixed x).mp f)
  constructor
  · intro e
    exact ne (onlyIdle c d h (p:=p) (q:=q) (x:=(C q).stop)
      ((C p).fixed _ |>.mpr e.symm) (C q).atStop)
  · intro x e
    change m p x = m q x at e
    by_cases a : m p x = x
    · exact ne (onlyIdle c d h a (e.symm.trans a))
    exact ne (single d h (edge a) ⟨e.symm,Ne.symm a⟩)
  · intro x a b _ e
    exact square d h (edge (real a)) (edge (real e)) (edge (real b))

def conflict (m : X → X → X) (p q x : X) := m p (m q x) ≠ m q (m p x)

def Focus (m : X → X → X) :=
  ∃ i j, i ≠ j ∧ (∃ x, ¬ conflict m i j x) ∧
    ∀ k l, k ≠ l → ∃ x, conflict m i j x ∧ conflict m k l x

theorem activeOfFocus (o : Focus m) : Active m := by
  obtain ⟨i,j,ij,_,meet⟩ := o
  intro p
  have other : ∃ q, p ≠ q := by
    by_cases e : p = i
    · exact ⟨j, e.symm ▸ ij⟩
    exact ⟨i,e⟩
  obtain ⟨q,pq⟩ := other
  obtain ⟨x,_,bad⟩ := meet p q pq
  by_cases a : m p x = x
  · exact ⟨m q x,fun b => bad (by rw [a,b])⟩
  exact ⟨x,a⟩

theorem sevenActive (c : Census X) (d : Direct m) (h : Checks m) :
    Focus m ↔ Active m ∧ Count X 7 := by
  constructor
  · intro o
    have a := activeOfFocus o
    exact ⟨a,(centralCriterion (pairs c d h a) (cover c d h a)).mp o⟩
  · rintro ⟨a,count⟩
    exact (centralCriterion (pairs c d h a) (cover c d h a)).mpr count

omit [DecidableEq X] in
/-- Removing a two-cycle preserves the parity of an invariant carrier. -/
private theorem evenFree (f : X → X) (back : ∀ x, f (f x) = x) (free : ∀ x, f x ≠ x)
    (l : List X) (one : l.Nodup) (closed : ∀ x ∈ l, f x ∈ l) : l.length % 2 = 0 := by
  generalize eq : l.length = n
  induction n using Nat.strongRecOn generalizing l with
  | ind n ih =>
    subst n
    match l with
    | [] => rfl
    | x :: xs =>
      have fx := closed x List.mem_cons_self
      have rest := (List.nodup_cons.mp one).2
      have hit := (List.mem_cons.mp fx).resolve_left (free x)
      obtain ⟨l,r,sp⟩ := List.append_of_mem hit
      subst xs
      have drop {l r : List X} {y : X} (nd : (l ++ y :: r).Nodup) :
          (l ++ r).Nodup ∧ y ∉ l ++ r := by
        induction l with
        | nil => exact ⟨(List.nodup_cons.mp nd).2,(List.nodup_cons.mp nd).1⟩
        | cons a l ih =>
          obtain ⟨ne,n⟩ := List.nodup_cons.mp nd
          obtain ⟨once,absent⟩ := ih n
          have ab : a ≠ y := fun e => ne (List.mem_append.mpr (.inr (List.mem_cons.mpr (.inl e))))
          refine ⟨List.nodup_cons.mpr ⟨?_,once⟩,fun e => absent ((List.mem_cons.mp e).resolve_left ab.symm)⟩
          intro e
          exact ne (List.mem_append.mpr ((List.mem_append.mp e).imp id (fun hr =>
            List.mem_cons.mpr (.inr hr))))
      obtain ⟨sub,miss⟩ := drop rest
      have next (z) (h : z ∈ l ++ r) : f z ∈ l ++ r := by
        have hz : z ∈ l ++ f x :: r := List.mem_append.mpr ((List.mem_append.mp h).imp id
          (fun hr => List.mem_cons.mpr (.inr hr)))
        have zx : z ≠ x := fun e => (List.nodup_cons.mp one).1 (e ▸ hz)
        have avoid : f z ≠ x := fun e => miss (((back z).symm.trans (congrArg f e)) ▸ h)
        have away : f z ≠ f x := fun e => zx
          ((back z).symm.trans ((congrArg f e).trans (back x)))
        have incl := (List.mem_cons.mp (closed z (List.mem_cons.mpr (.inr hz)))).resolve_left avoid
        exact List.mem_append.mpr ((List.mem_append.mp incl).imp id
          (fun hr => (List.mem_cons.mp hr).resolve_left away))
      have lt : (l ++ r).length < (x :: (l ++ f x :: r)).length := by
        simp only [List.length_append,List.length_cons]
        omega
      have small := ih _ lt _ sub next rfl
      simp only [List.length_append,List.length_cons] at small ⊢
      omega

/-- A completely idle label would force every other command to be
a fixed-point-free involution, impossible at any nontrivial odd size. -/
theorem oddActive (c : Census X) (d : Direct m) (h : Checks m) {n : Nat}
    (count : Count X n) (odd : n % 2 = 1) (many : 1 < n) : Active m := by
  obtain ⟨l,nd,len,all⟩ := count
  intro p
  by_cases hit : l.any (fun x => decide (m p x ≠ x)) = true
  · obtain ⟨x,_,ok⟩ := List.any_eq_true.mp hit
    exact ⟨x,of_decide_eq_true ok⟩
  have atRest (x) : m p x = x := Decidable.byContradiction fun ne =>
    hit (List.any_eq_true.mpr ⟨x,all x,decide_eq_true ne⟩)
  have existsOther : ∃ q, p ≠ q := by
    have small : ¬ l ⊆ [p] := fun sub => by
      have le := Gap.subsetLength nd sub
      rw [len] at le
      exact Nat.not_le.mpr many le
    by_cases hx : l.any (fun q => decide (p ≠ q)) = true
    · obtain ⟨q,_,e⟩ := List.any_eq_true.mp hx
      exact ⟨q,of_decide_eq_true e⟩
    exact False.elim (small fun {x} mem => List.mem_singleton.mpr (Eq.symm
      (Decidable.byContradiction fun ne => hx (List.any_eq_true.mpr ⟨x,mem,decide_eq_true ne⟩))))
  obtain ⟨q,ne⟩ := existsOther
  have free (x) : m q x ≠ x := fun eq => ne (onlyIdle c d h (atRest x) eq)
  have even := evenFree _ (undo d h q) free l nd (fun x _ => all _)
  rw [len,odd] at even
  contradiction

theorem seven (c : Census X) (d : Direct m) (h : Checks m) :
    Focus m ↔ Count X 7 :=
  ⟨fun o => ((sevenActive c d h).mp o).2, fun ct =>
    (sevenActive c d h).mpr ⟨oddActive c d h ct (by decide) (by decide),ct⟩⟩

/-- No postulated stop map or padding occurs on the left. The reverse
direction only needs the local pair rules on the right. -/
theorem characterize (c : Census X) (d : Direct m) (many : ∃ x y : X, x ≠ y) :
    Checks m ∧ Active m ↔
    ∃ C : X → Exchange X, (∀ i, (C i).go = m i) ∧
      (∀ i j, i ≠ j → Pair (C i) (C j)) ∧ ∀ x, ∃ i, (C i).stop = x := by
  constructor
  · rintro ⟨h,live⟩
    exact ⟨exchange c d h live,fun _ => rfl,pairs c d h live,cover c d h live⟩
  · rintro ⟨C,out,compat,_⟩
    have real {i a b} (e : Edge m i a b) : (C i).go a = b := by rw [out,e.to]
    have ret {p x y} (a : Edge m p x y) : m p y = x := by
      rw [← out,← real a, Exchange.undo]
    have laws : Checks m := by
      constructor
      · intro p q x y a b
        by_cases same : p = q
        · exact same
        exact False.elim ((compat p q same).separate x ((real a).trans
          ((ret b).symm.trans (congrFun (out q).symm x))))
      · intro p q s x y z w a b r t
        exact CompletedCycles.four compat (real a) a.moves (real b) b.moves
          (real r) r.moves (real t) t.moves
    refine ⟨laws,?_⟩
    intro i
    have movable : ∃ x, x ≠ (C i).stop := by
      obtain ⟨x,y,ne⟩ := many
      by_cases e : x = (C i).stop
      · exact ⟨y,fun b => ne (e.trans b.symm)⟩
      exact ⟨x,e⟩
    obtain ⟨x,e⟩ := movable
    exact ⟨x,fun eq => e (((C i).fixed x).mp ((congrFun (out i) x).trans eq))⟩

/-- No command names or excluded states are read as sensor values.
Only changed endpoints contribute to a word. -/
inductive Walk (m : X → X → X) : X → List X → X → Prop where
  | done (x : X) : Walk m x [] x
  | more {a x y z : X} {l : List X} : Edge m a x y → Walk m y l z → Walk m x (a :: l) z

/-- The local test uses no data on inverse transitions or on the
order in which the two repeated labels occur. -/
def ShortTest (m : X → X → X) := ∀ x w, Walk m x w x → w.length ≤ 4 →
  ∀ i j, CompletedCycles.Reduce w [i,j] → i = j

def GlobalTest (m : X → X → X) := ∀ x w, Walk m x w x →
  (∀ i, ¬ CompletedCycles.Reduce w [i]) ∧ (∀ i j, CompletedCycles.Reduce w [i,j] → i = j)

omit [DecidableEq X] in
theorem localChecks (short : ShortTest m) : Checks m := by
  constructor
  · intro p q x y a b
    exact short _ _ (.more a (.more b (.done _))) (by decide : 2 ≤ 4) p q (.perm (.refl _))
  · intro p q s x y z w a b r t
    exact short _ _ (.more a (.more b (.more r (.more t (.done _))))) (Nat.le_refl 4) q s
      (.trans (.perm (.cons p (.swap p q [s]))) (.erase p [q,s]))

theorem globalChecks (c : Census X) (d : Direct m) (live : Active m) :
    Checks m ↔ GlobalTest m := by
  constructor
  · intro h x w walk
    have lift {i j l} (path : Walk m i l j) :
        CompletedCycles.Path (exchange c d h live) i l j := by
      induction path with
      | done => exact .stay _
      | @more a x y z l e _ ih => exact .step a e.to e.moves ih
    exact CompletedCycles.cycle (pairs c d h live) (lift walk)
  · exact fun test => localChecks fun x w path _ => (test x w path).2

theorem localToGlobal (c : Census X) (d : Direct m) (live : Active m) :
    ShortTest m ↔ GlobalTest m :=
  ⟨fun sh => (globalChecks c d live).mp (localChecks sh),
   fun test x w path _ => (test x w path).2⟩

/-- A reply of "no change" alone is a separating family after
reconstruction. The original quotient need not have had this sensor. -/
theorem distinguish (c : Census X) (d : Direct m) (h : Checks m) (live : Active m)
    (x y : X) (ne : x ≠ y) : ∃ a, ¬ (m a x = x ↔ m a y = y) :=
  ⟨idle c m x,fun e => ne (uniqueStop c d h live (rests c d h x) (e.mp (rests c d h x)))⟩

open Lean Elab Command in
run_cmd
  for decl in [``edge, ``back, ``single, ``shorten, ``square, ``undo, ``mapOnce,
      ``onto, ``search, ``one, ``idleAt, ``onlyIdle, ``transport, ``uniqueStop,
      ``rests, ``stopExists, ``exchange, ``cover, ``pairs, ``activeOfFocus, ``sevenActive,
      ``evenFree, ``oddActive, ``seven, ``characterize, ``localChecks, ``globalChecks,
      ``localToGlobal, ``distinguish] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms localToGlobal
#print axioms characterize
#print axioms seven
end UHM.EndogenousActions
