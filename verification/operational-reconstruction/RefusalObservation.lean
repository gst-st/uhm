import MathFoundations.Autogeny.ActionObservation
import JointMotion
import Lean

/-! Which distinctions are stable for the actual observation closure?
The only sensor is refusal. A failed command leaves the state unchanged.
The shortest separating question is asked before the first failed command. -/
set_option autoImplicit false
namespace UHM.RefusalObservation
open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.Refusal

variable {X : Type} [DecidableEq X] {F G T : Exchange X} {x y : X}

def sensor (F G T : Exchange X) : System X Key Key Bool where
  step q z := (q.exchange F G T).go z
  read o z := decide (z = (o.exchange F G T).stop)

def target (F G T : Exchange X) (o : Key) : List Key → X
  | [] => (o.exchange F G T).stop
  | q :: w => (q.exchange F G T).go (target F G T o w)

theorem reply (o : Key) (w : List Key) :
    (sensor F G T).read o (run (sensor F G T) w x) = true ↔ x = target F G T o w := by
  induction w generalizing x with
  | nil => exact decide_eq_true_iff
  | cons q w ih =>
    rw [run, ih, target]
    change (q.exchange F G T).go x = _ ↔ _
    constructor
    · intro e
      rw [← e, Exchange.undo]
    · intro e
      rw [e, Exchange.undo]

omit [DecidableEq X] in
theorem names (F G T : Exchange X) (i : Fin 7) :
    ∃ o w, w.length ≤ 2 ∧ target F G T o w = slot F G T i := by
  revert i
  simp only [Fin.forall_fin_succ, Fin.forall_fin_zero, and_true]
  exact ⟨⟨.f, [], by decide, rfl⟩, ⟨.g, [], by decide, rfl⟩,
    ⟨.f, [.g], by decide, rfl⟩, ⟨.t, [], by decide, rfl⟩,
    ⟨.t, [.f], by decide, rfl⟩, ⟨.t, [.g], by decide, rfl⟩,
    ⟨.t, [.f,.g], by decide, rfl⟩⟩

theorem confined (h : Triad F G T) (o : Key) (w : List Key) :
    ∃ i, target F G T o w = slot F G T i := by
  induction w with
  | nil => exact ⟨o.index, stopAt _ _ _ o⟩
  | cons q w ih =>
    obtain ⟨i,eq⟩ := ih
    exact ⟨q.next i, by rw [target,eq,h.step]⟩

def Agree (F G T : Exchange X) (x y : X) :=
  ∀ o w, List.length w ≤ 2 →
    (sensor F G T).read o (run (sensor F G T) w x) =
    (sensor F G T).read o (run (sensor F G T) w y)

theorem separate (same : Agree F G T x y) :
    x = y ∨ (Outside F G T x ∧ Outside F G T y) := by
  by_cases eq : x = y
  · exact .inl eq
  have iffAt (i : Fin 7) : x = slot F G T i ↔ y = slot F G T i := by
    obtain ⟨o,w,short,e⟩ := names F G T i
    rw [← e, ← reply, ← reply, same o w short]
  exact .inr ⟨fun i a => eq (a.trans ((iffAt i).mp a).symm),
    fun i a => eq (((iffAt i).mpr a).trans a.symm)⟩

theorem classification (h : Triad F G T) :
    Equivalent (sensor F G T) x y ↔ x = y ∨ (Outside F G T x ∧ Outside F G T y) := by
  rw [equivalent_iff_all_words]
  constructor
  · exact fun e => separate (fun o w _ => e o w)
  · rintro (rfl | ⟨hx,hy⟩) o w
    · rfl
    obtain ⟨i,e⟩ := confined h o w
    have miss {z : X} (hz : Outside F G T z) :
        (sensor F G T).read o (run (sensor F G T) w z) = false :=
      Bool.eq_false_iff.mpr (fun r => hz i ((reply o w).mp r |>.trans e))
    exact (miss hx).trans (miss hy).symm

theorem depthTwo (h : Triad F G T) :
    Equivalent (sensor F G T) x y ↔ Agree F G T x y :=
  ⟨fun e o w _ => (equivalent_iff_all_words _ _ _).mp e o w,
   fun a => (classification h).mpr (separate a)⟩

/-- Every state can face refusal iff the three-action dynamics has no
residual class. A reachable refusal always has a short witness. -/
theorem complete (h : Triad F G T) :
    (∀ x, ∃ o w, (sensor F G T).read o (run (sensor F G T) w x) = true) ↔
      Flips F G T := by
  rw [h.criterion]
  constructor
  · intro all
    refine ⟨block F G T.stop,h.fg.distinct h.fresh,rfl,fun z => ?_⟩
    obtain ⟨o,w,r⟩ := all z
    obtain ⟨i,e⟩ := confined h o w
    rw [(reply o w).mp r,e]
    exact List.get_mem (block F G T.stop) i
  · intro count z
    obtain ⟨i,rfl⟩ := h.exhaust count z
    obtain ⟨o,w,_,e⟩ := names F G T i
    exact ⟨o,w,(reply o w).mpr e.symm⟩

/-- Checking the three reachability flags against the full future. -/
theorem faithful (h : Triad F G T) :
    (∀ x y, read F G T x = read F G T y ↔ Equivalent (sensor F G T) x y) ↔
      Flips F G T := by
  rw [h.criterion, ← h.exact]
  constructor
  · intro matchAll x y same
    rcases (classification h).mp ((matchAll x y).mp same) with eq | ⟨out,_⟩
    · exact eq
    have clash := (matchAll x (slot F G T 6)).mp (by rw [h.outsideRead out,h.readout];rfl)
    rcases (classification h).mp clash with bad | ⟨_,bad⟩
    · exact False.elim (out 6 bad)
    · exact False.elim (bad 6 rfl)
  · intro injective x y
    rw [classification h]
    constructor
    · exact fun e => .inl (injective _ _ e)
    · rintro (rfl | ⟨ox,oy⟩)
      · rfl
      · rw [h.outsideRead ox,h.outsideRead oy]

/-- A common word on two identical copies is just a legal path.
No bound on path length or on the cardinality of X. -/
def Connected (F G T : Exchange X) := ∀ x y, SameChange F G T x x y y

theorem irreducible (fg : Pair F G) (ft : Pair F T) (gt : Pair G T) :
    ((∃ u, ¬ Risk F G u) ∧ Connected F G T) ↔ Triad F G T ∧ Count X 7 := by
  constructor
  · rintro ⟨⟨u,safe⟩,conn⟩
    have fresh : ¬ Risk F G T.stop := by
      intro r
      have c : T.stop = G.go F.stop := by
        simpa [broken,ft.different.symm,gt.different.symm] using fg.risk.mp r
      have ta : T.go F.stop = G.stop := by rw [← ft.middle,c,← fg.middle,F.undo]
      have tb : T.go G.stop = F.stop := by rw [← gt.middle,c,G.undo]
      have stable {z} (q : Key) (ok : z ≠ (q.exchange F G T).stop)
          (p : Risk F G z) : Risk F G ((q.exchange F G T).go z) := by
        cases q with
        | f => exact Risk.first (x := F.go z) (F.avoids ok) (by rw [F.undo];exact p)
        | g => exact Risk.second (x := G.go z) (G.avoids ok) (by rw [G.undo];exact p)
        | t =>
          change Risk F G (T.go z)
          simp only [fg.risk, broken,List.mem_cons,List.not_mem_nil,or_false] at p
          rcases p with e | e | e
          · rw [e,ta]; exact .right
          · rw [e,tb]; exact .left
          · exact False.elim (ok (e.trans c.symm))
      have keeps {i j k l} (path : SameChange F G T i j k l) (p : Risk F G i) :
          Risk F G k := by
        induction path with
        | stay => exact p
        | step q ok _ _ ih => exact ih (stable q ok p)
      exact safe (keeps (conn F.stop u) .left)
    have h : Triad F G T := ⟨fg,ft,gt,fresh⟩
    have within {i j k l} (path : SameChange F G T i j k l) (p : ∃ n, slot F G T n = i) :
        ∃ n, slot F G T n = k := by
      induction path with
      | stay => exact p
      | step q _ _ _ ih =>
        obtain ⟨n,e⟩ := p
        exact ih ⟨q.next n, by rw [← h.step,e]⟩
    refine ⟨h,block F G T.stop,fg.distinct fresh,rfl,fun z => ?_⟩
    obtain ⟨i,rfl⟩ := within (conn F.stop z) ⟨0,rfl⟩
    exact List.get_mem (block F G T.stop) i
  · rintro ⟨h,count⟩
    exact ⟨⟨_,h.fresh⟩,fun x y => (h.orbits count).mpr (by rw [BitVec.xor_self,BitVec.xor_self])⟩

/-- From the raw dynamical conditions to both quotients at once. -/
theorem reconstruction (fg : Pair F G) (ft : Pair F T) (gt : Pair G T)
    (live : ∃ u, ¬ Risk F G u) (conn : Connected F G T) :
    Count X 7 ∧ (∀ x y, Equivalent (sensor F G T) x y ↔ x = y) ∧
    (∀ x y u v, SameChange F G T x y u v ↔
      read F G T x ^^^ read F G T y = read F G T u ^^^ read F G T v) ∧
    (∀ d e : BitVec 3, ∃ x y z, read F G T x ^^^ read F G T y = d ∧
      read F G T y ^^^ read F G T z = e ∧ read F G T x ^^^ read F G T z = d ^^^ e) := by
  obtain ⟨h,count⟩ := (irreducible fg ft gt).mp ⟨live,conn⟩
  refine ⟨count,fun x y => ?_,fun _ _ _ _ => h.orbits count,h.chain⟩
  rw [← (faithful h).mpr (h.criterion.mpr count)]
  exact ⟨(h.exact.mpr count) x y,congrArg _⟩

/-- The short alternative is forced as well. No finiteness premise. -/
theorem dichotomy (fg : Pair F G) (ft : Pair F T) (gt : Pair G T) (conn : Connected F G T) :
    ((∃ u, ¬ Risk F G u) ↔ Count X 7) ∧ ((∀ u, Risk F G u) ↔ Count X 3) := by
  have seven : (∃ u, ¬ Risk F G u) ↔ Count X 7 :=
    ⟨fun live => ((irreducible fg ft gt).mp ⟨live,conn⟩).2,
     fun count => (fg.minimum.mpr count).1⟩
  refine ⟨seven,fun all => ⟨broken F G,?_,rfl,fun x => fg.risk.mp (all x)⟩,?_⟩
  · have ca : G.go F.stop ≠ F.stop := fun e => fg.different ((G.fixed _).mp e)
    have cb : G.go F.stop ≠ G.stop := G.avoids fg.different
    simp [broken,fg.different,ca.symm,cb.symm]
  · rintro ⟨l,_,len,covers⟩ u
    by_cases e : u ∈ broken F G
    · exact fg.risk.mpr e
    have outside : ¬ Risk F G u := fun r => e (fg.risk.mp r)
    have le := OperationalNetwork.ChangeSpectrum.Gap.subsetLength (fg.distinct outside)
      (show block F G u ⊆ l from fun {_} _ => covers _)
    rw [len] at le
    exact False.elim ((by decide : ¬ 7 ≤ 3) le)

theorem threeControl :
    ∃ A B C : Exchange (Fin 3), Pair A B ∧ Pair A C ∧ Pair B C ∧
      Connected A B C ∧ ∀ u, Risk A B u := by
  let A : Exchange (Fin 3) := ⟨0, fun i => [0,2,1].get i,by decide,by decide⟩
  let B : Exchange (Fin 3) := ⟨1, fun i => [2,1,0].get i,by decide,by decide⟩
  let C : Exchange (Fin 3) := ⟨2, fun i => [1,0,2].get i,by decide,by decide⟩
  have ab : Pair A B := by unfold A B; exact ⟨by decide,by decide,by decide⟩
  have ac : Pair A C := by unfold A C; exact ⟨by decide,by decide,by decide⟩
  have bc : Pair B C := by unfold B C; exact ⟨by decide,by decide,by decide⟩
  have direct : ∀ x y, x = y ∨ ∃ q ∈ [Key.f,.g,.t],
      x ≠ (q.exchange A B C).stop ∧ (q.exchange A B C).go x = y := by
    unfold A B C
    decide
  have conn : Connected A B C := by
    intro x y
    rcases direct x y with rfl | ⟨q,_,ok,rfl⟩
    · exact .stay _ _
    · exact .step q ok ok (.stay _ _)
  exact ⟨A,B,C,ab,ac,bc,conn,(dichotomy ab ac bc conn).2.mpr
    ⟨_,List.nodup_finRange 3,List.length_finRange,List.mem_finRange⟩⟩

theorem sevenControl :
    ∃ A B C : Exchange (Fin 7), Pair A B ∧ Pair A C ∧ Pair B C ∧
      Connected A B C ∧ ∃ u, ¬ Risk A B u := by
  obtain ⟨A,B,C,h,flips,m⟩ := attained
  exact ⟨A,B,C,h.fg,h.ft,h.gt,((irreducible h.fg h.ft h.gt).mpr
    ⟨h,h.criterion.mp flips⟩).2,m.1⟩

/-! Sharp homogeneous realization. The observation contract is only
about actual refusal responses. The lower bound uses their linearity
on mixtures, never an independence hypothesis on named positions. -/
namespace Rank

structure Scalars (K : Type) [Zero K] [One K] [Add K] [Mul K] : Prop where
  distinct : (1 : K) ≠ 0
  zeroAdd : ∀ a : K, 0 + a = a
  addZero : ∀ a : K, a + 0 = a
  mulZero : ∀ a : K, a * 0 = 0
  mulOne : ∀ a : K, a * 1 = a

variable {K V : Type} [Zero K] [One K] [Add K] [Mul K]

/-- `mix a v u` is a·v + u. An ordinary homogeneous linear representation
with linear transitions and a linear refusal sensor supplies these laws
by composing the sensor with each finite transition word. -/
structure Realizes (F G T : Exchange X) (K V : Type) [Zero K] [One K] [Add K] [Mul K] where
  encode : X → V
  origin : V
  mix : K → V → V → V
  ask : Key → List Key → V → K
  nil : ∀ o w, ask o w origin = 0
  linear : ∀ o w a v u, ask o w (mix a v u) = a * ask o w v + ask o w u
  correct : ∀ o w x, ask o w (encode x) =
    if (sensor F G T).read o (run (sensor F G T) w x) then 1 else 0

variable (M : Realizes F G T K V)

def combine (a : Fin 7 → K) : List (Fin 7) → V
  | [] => M.origin
  | i :: is => M.mix (a i) (M.encode (slot F G T i)) (combine a is)

theorem coordinate (h : Triad F G T) (s : Scalars K) (i : Fin 7) :
    ∃ o w, List.length w ≤ 2 ∧ ∀ a : Fin 7 → K,
      M.ask o w (combine M a (List.finRange 7)) = a i := by
  obtain ⟨o,w,short,e⟩ := names F G T i
  refine ⟨o,w,short,fun a => ?_⟩
  have test (j : Fin 7) :
      M.ask o w (M.encode (slot F G T j)) = if j = i then 1 else 0 := by
    simp only [M.correct,reply,e,h.inj]
  have miss (l : List (Fin 7)) (ne : i ∉ l) :
      M.ask o w (combine M a l) = 0 := by
    induction l with
    | nil => exact M.nil o w
    | cons j l ih =>
      have ji : j ≠ i := fun eq => ne (List.mem_cons.mpr (.inl eq.symm))
      rw [combine,M.linear,test,ite_eq_right ji,s.mulZero,s.zeroAdd]
      exact ih (fun m => ne (List.mem_cons.mpr (.inr m)))
  have sum (l : List (Fin 7)) (nd : l.Nodup) (yes : i ∈ l) :
      M.ask o w (combine M a l) = a i := by
    induction l with
    | nil => exact False.elim (List.not_mem_nil yes)
    | cons j l ih =>
      obtain ⟨fresh,rest⟩ := List.nodup_cons.mp nd
      rw [combine,M.linear,test]
      rcases List.mem_cons.mp yes with e | m
      · subst j
        rw [ite_eq_left rfl,miss l fresh,s.mulOne,s.addZero]
      · have ji : j ≠ i := fun eq => fresh (eq.symm ▸ m)
        rw [ite_eq_right ji,s.mulZero,s.zeroAdd]
        exact ih rest m
  exact sum _ (List.nodup_finRange 7) (List.mem_finRange _)

/-- Uniqueness of every coefficient, for any model with the stated
homogeneous observations. Over a field this is linear independence. -/
theorem independent (h : Triad F G T) (s : Scalars K) (a b : Fin 7 → K)
    (e : combine M a (List.finRange 7) = combine M b (List.finRange 7)) : a = b := by
  funext i
  obtain ⟨o,w,_,recover⟩ := coordinate M h s i
  rw [← recover a,← recover b,e]

def unit (F G T : Exchange X) (x : X) (i : Fin 7) : K :=
  if x = slot F G T i then 1 else 0

def follow : Key → List Key → Fin 7
  | o, [] => o.index
  | o, q :: w => q.next (follow o w)

theorem follow_spec (h : Triad F G T) (o : Key) (w : List Key) :
    target F G T o w = slot F G T (follow o w) := by
  induction w with
  | nil => exact stopAt _ _ _ _
  | cons q w ih => rw [target,ih,h.step,follow]

/-- Seven coordinates suffice for all histories. -/
def canonical (K : Type) [Zero K] [One K] [Add K] [Mul K] (h : Triad F G T) :
    Realizes F G T K (Fin 7 → K) where
  encode := unit F G T
  origin := fun _ => 0
  mix a v u i := a * v i + u i
  ask o w v := v (follow o w)
  nil _ _ := rfl
  linear _ _ _ _ _ := rfl
  correct o w x := by simp only [unit,reply,follow_spec h]

omit [Add K] [Mul K] in
/-- The coordinates evolve by actual permutations, including the
unchanged storage point on refusal. -/
theorem advance (h : Triad F G T) (q : Key) (z : X) (i : Fin 7) :
    unit (K := K) F G T ((q.exchange F G T).go z) i = unit F G T z (q.next i) := by
  have eq : (q.exchange F G T).go z = slot F G T i ↔ z = slot F G T (q.next i) := by
    rw [← h.step]
    exact ⟨fun e => by rw [← e,Exchange.undo],fun e => by rw [e,Exchange.undo]⟩
  simp only [unit,eq]

end Rank

open Lean Elab Command in
run_cmd
  for decl in [``reply, ``names, ``confined, ``separate, ``classification,
      ``depthTwo, ``complete, ``faithful, ``irreducible, ``reconstruction,
      ``dichotomy, ``threeControl, ``sevenControl, ``Rank.coordinate, ``Rank.independent,
      ``Rank.follow_spec, ``Rank.canonical, ``Rank.advance] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms classification
#print axioms faithful
#print axioms reconstruction
end UHM.RefusalObservation
