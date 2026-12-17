import SevenGap
set_option autoImplicit false

/-!
Partial exchanges on arbitrary states, before choosing any binary alphabet.
The stored fixed point flags refusal and never provides a permitted edge.
-/
namespace OperationalNetwork.Refusal
open ChangeSpectrum

structure Exchange (X : Type) where
  stop : X
  go : X → X
  undo : ∀ x, go (go x) = x
  fixed : ∀ x, go x = x ↔ x = stop

variable {X : Type} {F G T : Exchange X} {x y u : X}

theorem Exchange.inj (F : Exchange X) (h : F.go x = F.go y) : x = y :=
  (F.undo x).symm.trans ((congrArg F.go h).trans (F.undo y))

theorem Exchange.atStop (F : Exchange X) : F.go F.stop = F.stop :=
  (F.fixed _).mpr rfl

theorem Exchange.avoids (F : Exchange X) (h : x ≠ F.stop) : F.go x ≠ F.stop :=
  fun e => h (F.inj (e.trans F.atStop.symm))

/-- Different refusals, no shared edge and commutation only where
both ordered experiments are legal. -/
structure Pair (F G : Exchange X) : Prop where
  different : F.stop ≠ G.stop
  separate : ∀ x, F.go x ≠ G.go x
  square : ∀ x, x ≠ F.stop → x ≠ G.stop → G.go x ≠ F.stop → F.go x ≠ G.stop →
    F.go (G.go x) = G.go (F.go x)

theorem Pair.symm (h : Pair F G) : Pair G F :=
  ⟨h.different.symm,fun x => (h.separate x).symm,
    fun x a b c d => (h.square x b a d c).symm⟩

/-- The endpoint of an allowed word is a refused input. -/
inductive Risk (F G : Exchange X) : X → Prop where
  | left : Risk F G F.stop
  | right : Risk F G G.stop
  | first {x : X} : x ≠ F.stop → Risk F G (F.go x) → Risk F G x
  | second {x : X} : x ≠ G.stop → Risk F G (G.go x) → Risk F G x

def broken (F G : Exchange X) := [F.stop,G.stop,G.go F.stop]
def squareAt (F G : Exchange X) (x : X) := [x,F.go x,G.go x,F.go (G.go x)]
def block (F G : Exchange X) (u : X) := broken F G ++ squareAt F G u

/-- If the two-step endpoint from the first stop were not the second
stop, a legal square would end with a forbidden output. -/
theorem Pair.middle [DecidableEq X] (h : Pair F G) : F.go G.stop = G.go F.stop := by
  let c := G.go F.stop
  have ca : c ≠ F.stop := fun eq => h.different ((G.fixed _).mp eq)
  have cb : c ≠ G.stop := G.avoids h.different
  have back : G.go c = F.stop := G.undo _
  suffices e : F.go c = G.stop by rw [← e,F.undo]
  by_cases e : F.go c = G.stop
  · exact e
  have ne : G.go (F.go c) ≠ F.stop := fun bad =>
    ca ((F.fixed _).mp (G.inj (bad.trans back.symm)))
  have sq := h.square (F.go c) (F.avoids ca) e ne (by rwa [F.undo])
  rw [F.undo,back] at sq
  exact False.elim (F.avoids ne sq)

variable [DecidableEq X]

theorem Pair.risk (h : Pair F G) : Risk F G x ↔ x ∈ broken F G := by
  simp only [broken,List.mem_cons,List.not_mem_nil,or_false]
  constructor
  · intro r
    induction r with
    | left => exact .inl rfl
    | right => exact .inr (.inl rfl)
    | @first z ne _ ih =>
      rcases ih with e|e|e
      · exact False.elim (F.avoids ne e)
      · exact .inr (.inr (by rw [← h.middle,← e,F.undo]))
      · exact .inr (.inl (F.inj (e.trans h.middle.symm)))
    | @second z ne _ ih =>
      rcases ih with e|e|e
      · exact .inr (.inr (by rw [← e,G.undo]))
      · exact False.elim (G.avoids ne e)
      · exact .inl (G.inj e)
  · rintro (rfl|rfl|rfl)
    · exact .left
    · exact .right
    · exact .second (G.avoids h.different) (by rw [G.undo]; exact .left)

omit [DecidableEq X] in
theorem safeLeft (s : ¬ Risk F G x) : ¬ Risk F G (F.go x) :=
  fun h => s (.first (fun e => s (e ▸ Risk.left)) h)

omit [DecidableEq X] in
theorem safeRight (s : ¬ Risk F G x) : ¬ Risk F G (G.go x) :=
  fun h => s (.second (fun e => s (e ▸ Risk.right)) h)

omit [DecidableEq X] in
theorem Pair.commutes (h : Pair F G) (s : ¬ Risk F G x) :
    F.go (G.go x) = G.go (F.go x) :=
  h.square _ (fun e => s (e ▸ Risk.left)) (fun e => s (e ▸ Risk.right))
    (fun e => safeRight s (e ▸ Risk.left)) (fun e => safeLeft s (e ▸ Risk.right))

theorem Pair.distinct (h : Pair F G) (s : ¬ Risk F G u) : (block F G u).Nodup := by
  have a : F.stop ≠ G.go F.stop := fun e => h.different ((G.fixed _).mp e.symm)
  have b := (G.avoids h.different).symm
  have x : u ≠ F.go u := fun e => s ((F.fixed _).mp e.symm ▸ Risk.left)
  have y : u ≠ G.go u := fun e => s ((G.fixed _).mp e.symm ▸ Risk.right)
  have z : u ≠ F.go (G.go u) := fun e => h.separate u
    (F.inj ((F.undo _).trans e))
  have v : G.go u ≠ F.go (G.go u) := fun e =>
    safeRight s ((F.fixed _).mp e.symm ▸ Risk.left)
  refine List.nodup_append.mpr ⟨?_,?_,?_⟩
  · simp [broken,h.different,a,b]
  · have w : F.go u ≠ F.go (G.go u) := fun e => y (F.inj e)
    simp [squareAt,x,y,z,h.separate,w,v]
  · intro r hr t ht eq
    have danger := h.risk.mpr hr
    subst t
    simp only [squareAt,List.mem_cons,List.not_mem_nil,or_false] at ht
    rcases ht with e|e|e|e
    · exact s (e ▸ danger)
    · exact safeLeft s (e ▸ danger)
    · exact safeRight s (e ▸ danger)
    · exact safeLeft (safeRight s) (e ▸ danger)

def Invariant (F G : Exchange X) (V : X → Prop) :=
  ∀ z, V z → V (F.go z) ∧ V (G.go z)

def Mixed (F G : Exchange X) (V : X → Prop) :=
  (∃ x, V x ∧ Risk F G x) ∧ ∃ y, V y ∧ ¬ Risk F G y

/-- No proper closed subsystem can exhibit both behaviours. -/
def Minimal (F G : Exchange X) :=
  (∃ y, ¬ Risk F G y) ∧
  ∀ V, Invariant F G V → Mixed F G V → ∀ z, V z

def Count (X : Type) (n : Nat) :=
  ∃ l : List X, l.Nodup ∧ l.length = n ∧ ∀ x, x ∈ l

private theorem full {l : List X} (nd : l.Nodup) (count : Count X l.length) (x : X) :
    x ∈ l := by
  obtain ⟨r,_,len,all⟩ := count
  by_cases hit : x ∈ l
  · exact hit
  have bound := Gap.subsetLength (List.nodup_cons.mpr ⟨hit,nd⟩)
    (show x :: l ⊆ r from fun {_} _ => all _)
  rw [len,List.length_cons] at bound
  exact False.elim (Nat.not_succ_le_self _ bound)

theorem Pair.closedBlock (h : Pair F G) (s : ¬ Risk F G u) :
    Invariant F G (· ∈ block F G u) := by
  have back : F.go (G.go F.stop) = G.stop := by rw [← h.middle,F.undo]
  have last : G.go (F.go (G.go u)) = F.go u := by rw [h.commutes s,G.undo]
  intro z hz
  simp only [block,broken,squareAt,List.mem_append,List.mem_cons,List.not_mem_nil,or_false] at *
  rcases hz with (rfl|rfl|rfl)|(rfl|rfl|rfl|rfl) <;>
    simp [F.atStop,G.atStop,h.middle,back,F.undo,G.undo,last,← h.commutes s]

theorem Pair.containsBlock (h : Pair F G) {V : X → Prop} (closed : Invariant F G V)
    (touch : ∃ x, V x ∧ Risk F G x) (vu : V u) :
    ∀ z ∈ block F G u, V z := by
  obtain ⟨x,vx,danger⟩ := touch
  have a : V F.stop := by
    have inside := h.risk.mp danger
    simp only [broken,List.mem_cons,List.not_mem_nil,or_false] at inside
    rcases inside with rfl|rfl|rfl
    · exact vx
    · have v := (closed _ (closed _ vx).1).2
      rwa [h.middle,G.undo] at v
    · have v := (closed _ vx).2
      rwa [G.undo] at v
  have c := (closed _ a).2
  have b := (closed _ c).1
  rw [← h.middle,F.undo] at b
  intro z hz
  simp only [block,broken,squareAt,List.mem_append,List.mem_cons,List.not_mem_nil,or_false] at hz
  rcases hz with (rfl|rfl|rfl)|(rfl|rfl|rfl|rfl)
  · exact a
  · exact b
  · exact c
  · exact vu
  · exact (closed _ vu).1
  · exact (closed _ vu).2
  · exact (closed _ (closed _ vu).2).1

theorem Pair.minimum (h : Pair F G) : Minimal F G ↔ Count X 7 := by
  constructor
  · rintro ⟨⟨u,s⟩,least⟩
    exact ⟨block F G u,h.distinct s,rfl,least _ (h.closedBlock s)
      ⟨⟨_,by simp [block,broken], Risk.left⟩,⟨u,by simp [block,squareAt],s⟩⟩⟩
  · intro count
    constructor
    · obtain ⟨l,nd,len,_⟩ := count
      have hit : l.any (fun i => !(broken F G).contains i) = true := by
        apply Decidable.byContradiction
        intro no
        have sub : l ⊆ broken F G := by
          intro x hx
          by_cases e : x ∈ broken F G
          · exact e
          exact False.elim (no (List.any_eq_true.mpr ⟨x,hx,by simp [e]⟩))
        have low := Gap.subsetLength nd sub
        rw [len] at low
        exact (by decide : ¬ 7 ≤ 3) low
      obtain ⟨z,_,ok⟩ := List.any_eq_true.mp hit
      exact ⟨z,fun e => by simp [h.risk.mp e] at ok⟩
    · rintro V closed ⟨touch,⟨u,vu,s⟩⟩ z
      exact h.containsBlock closed touch vu z (full (h.distinct s) count z)

/-- Every permitted third exchange reverses the reachability of a refusal. -/
def Flips (F G T : Exchange X) :=
  ∀ x, x ≠ T.stop → (Risk F G (T.go x) ↔ ¬ Risk F G x)

/-- The upper bound does not require the third exchange to commute.
Every safe input is its refusal or the preimage of a risky input. -/
theorem Pair.selection (h : Pair F G) (flip : Flips F G T) : Count X 7 := by
  have s : ∃ u, ¬ Risk F G u := by
    by_cases hit : F.stop = T.stop
    · have e : G.stop ≠ T.stop := fun e => h.different (hit.trans e.symm)
      exact ⟨_,fun bad => (flip _ e).mp bad .right⟩
    · exact ⟨_,fun bad => (flip _ hit).mp bad .left⟩
  obtain ⟨u,s⟩ := s
  let l := broken F G ++ T.stop :: (broken F G).map T.go
  have all (x) : x ∈ l := by
    by_cases risk : x ∈ broken F G
    · exact List.mem_append.mpr (.inl risk)
    refine List.mem_append.mpr (.inr (List.mem_cons.mpr ?_))
    by_cases eq : x = T.stop
    · exact .inl eq
    exact .inr (List.mem_map.mpr ⟨T.go x,h.risk.mp ((flip _ eq).mpr
      (fun r => risk (h.risk.mp r))),T.undo x⟩)
  refine ⟨block F G u,h.distinct s,rfl,fun x => ?_⟩
  by_cases e : x ∈ block F G u
  · exact e
  have absurd := Gap.subsetLength (List.nodup_cons.mpr ⟨e,h.distinct s⟩)
    (show x :: block F G u ⊆ l from fun {_} _ => all _)
  exact False.elim ((by decide : ¬ 8 ≤ 7) absurd)

structure Triad (F G T : Exchange X) : Prop where
  fg : Pair F G
  ft : Pair F T
  gt : Pair G T
  fresh : ¬ Risk F G T.stop

/-- The block seeded by the new refusal. Seven is the proved length of
this invariant block, not a parameter of Exchange, Pair or Triad. -/
def slot (F G T : Exchange X) (i : Fin 7) : X :=
  (block F G T.stop).get i

theorem Triad.inj (h : Triad F G T) {i j : Fin 7} :
    slot F G T i = slot F G T j ↔ i = j := by
  constructor
  · intro e
    exact Fin.ext ((h.fg.distinct h.fresh).eq_of_getElem_eq i.isLt j.isLt e)
  · exact fun e => congrArg _ e

theorem Triad.last (h : Triad F G T) :
    T.go (G.go F.stop) = F.go (G.go T.stop) := by
  have d : F.go G.stop ≠ T.stop := by
    rw [h.fg.middle]
    exact fun e => h.fresh (h.fg.risk.mpr (by simp [broken,← e]))
  have k : T.go G.stop ≠ F.stop := by
    rw [← h.gt.middle]
    exact fun e => safeRight h.fresh (e ▸ Risk.left)
  rw [← h.fg.middle,← h.ft.square _ h.fg.different.symm h.gt.different k d,← h.gt.middle]

/-- Finite normal forms for the three exchanges, fixed entries denoting
refusals. The following equations derive each table from the actual maps. -/
def fa (i : Fin 7) : Fin 7 := [0,2,1,4,3,6,5].get i
def ga (i : Fin 7) : Fin 7 := [2,1,0,5,6,3,4].get i
def ta (i : Fin 7) : Fin 7 := [4,5,6,3,0,1,2].get i

theorem Triad.first (h : Triad F G T) :
    ∀ i, F.go (slot F G T i) = slot F G T (fa i) := by
  simp only [Fin.forall_fin_succ,Fin.forall_fin_zero, and_true]
  exact ⟨F.atStop,h.fg.middle,(congrArg F.go h.fg.middle.symm).trans (F.undo _),
    rfl,F.undo _,rfl,F.undo _⟩

omit [DecidableEq X] in
theorem Triad.second (h : Triad F G T) :
    ∀ i, G.go (slot F G T i) = slot F G T (ga i) := by
  simp only [Fin.forall_fin_succ,Fin.forall_fin_zero, and_true]
  exact ⟨rfl,G.atStop,G.undo _,rfl,(h.fg.commutes h.fresh).symm,G.undo _,
    (congrArg G.go (h.fg.commutes h.fresh)).trans (G.undo _)⟩

theorem Triad.third (h : Triad F G T) :
    ∀ i, T.go (slot F G T i) = slot F G T (ta i) := by
  simp only [Fin.forall_fin_succ,Fin.forall_fin_zero, and_true]
  exact ⟨h.ft.middle.symm,h.gt.middle.symm,h.last,T.atStop,
    (congrArg T.go h.ft.middle).trans (T.undo _),
    (congrArg T.go h.gt.middle).trans (T.undo _),
    (congrArg T.go h.last.symm).trans (T.undo _)⟩

theorem Triad.exhaust (h : Triad F G T) (count : Count X 7) (x : X) :
    ∃ i, slot F G T i = x :=
  List.mem_iff_get.mp (full (h.fg.distinct h.fresh) count x)

def clear (F G : Exchange X) (x : X) : Bool := !(broken F G).contains x

theorem Pair.clear_iff (h : Pair F G) : clear F G x = true ↔ ¬ Risk F G x := by
  simp [clear,h.risk]

/-- All three bits are reachability questions. They can be evaluated
without an address choice by checking the stops and their common neighbour. -/
def read (F G T : Exchange X) (x : X) : BitVec 3 :=
  BitVec.ofBoolListLE [clear G T x,clear F T x,clear F G x]

def code (i : Fin 7) := BitVec.ofNat 3 (i.val+1)

private theorem testSlots (h : Triad F G T) (i j k l : Fin 7) :
    (!( [slot F G T j,slot F G T k,slot F G T l].contains (slot F G T i))) =
      (!decide (i = j ∨ i = k ∨ i = l)) := by
  apply congrArg Bool.not
  apply Bool.eq_iff_iff.mpr
  simp only [List.contains_iff_mem,List.mem_cons,List.not_mem_nil,or_false,h.inj,decide_eq_true_eq]

theorem Triad.readout (h : Triad F G T) (i : Fin 7) :
    read F G T (slot F G T i) = code i := by
  unfold read clear broken
  rw [← h.gt.middle,← h.ft.middle]
  change BitVec.ofBoolListLE
    [!([slot F G T 1,slot F G T 3,slot F G T 5].contains (slot F G T i)),
     !([slot F G T 0,slot F G T 3,slot F G T 4].contains (slot F G T i)),
     !([slot F G T 0,slot F G T 1,slot F G T 2].contains (slot F G T i))] = _
  rw [testSlots h i 1 3 5,testSlots h i 0 3 4,testSlots h i 0 1 2]
  exact (show ∀ j : Fin 7, BitVec.ofBoolListLE
    [!decide (j = 1 ∨ j = 3 ∨ j = 5), !decide (j = 0 ∨ j = 3 ∨ j = 4),
     !decide (j = 0 ∨ j = 1 ∨ j = 2)] = code j
    by decide) i

theorem Triad.criterion (h : Triad F G T) : Flips F G T ↔ Count X 7 := by
  refine ⟨h.fg.selection,fun count x ne => ?_⟩
  obtain ⟨i,rfl⟩ := h.exhaust count x
  have nz : i ≠ 3 := fun e => ne (congrArg (slot F G T) e)
  rw [h.third,h.fg.risk,h.fg.risk]
  change slot F G T (ta i) ∈ [slot F G T 0,slot F G T 1,slot F G T 2] ↔
    slot F G T i ∉ [slot F G T 0,slot F G T 1,slot F G T 2]
  simp only [List.mem_cons,List.not_mem_nil,or_false,h.inj]
  exact (show ∀ j : Fin 7, j ≠ 3 → ((ta j = 0 ∨ ta j = 1 ∨ ta j = 2) ↔
    ¬(j = 0 ∨ j = 1 ∨ j = 2)) by decide) i nz

inductive Key | f | g | t deriving DecidableEq

def Key.exchange (F G T : Exchange X) : Key → Exchange X
  | .f => F
  | .g => G
  | .t => T

def Key.next : Key → Fin 7 → Fin 7
  | .f => fa
  | .g => ga
  | .t => ta

def Key.index : Key → Fin 7
  | .f => 0
  | .g => 1
  | .t => 3

omit [DecidableEq X] in
theorem stopAt (F G T : Exchange X) (q : Key) :
    (q.exchange F G T).stop = slot F G T q.index := by cases q <;> rfl

theorem Triad.step (h : Triad F G T) (q : Key) (i : Fin 7) :
    (q.exchange F G T).go (slot F G T i) = slot F G T (q.next i) := by
  cases q
  · exact h.first _
  · exact h.second _
  · exact h.third _

def Outside (F G T : Exchange X) (x : X) := ∀ i, x ≠ slot F G T i

theorem Triad.invisible (h : Triad F G T) (o : Outside F G T x) (q : Key) :
    x ≠ (q.exchange F G T).stop ∧ Outside F G T ((q.exchange F G T).go x) := by
  refine ⟨by rw [stopAt];exact o _,fun i e => o (q.next i) ?_⟩
  rw [← h.step,← e,Exchange.undo]

theorem Triad.outsideRead (h : Triad F G T) (o : Outside F G T x) :
    read F G T x = 7 := by
  have miss (i j k) : (![slot F G T i,slot F G T j,slot F G T k].contains x) = true := by
    simp [o i,o j,o k]
  have b : clear G T x = true := by unfold clear broken; rw [← h.gt.middle]; exact miss 1 3 5
  have c : clear F T x = true := by unfold clear broken; rw [← h.ft.middle]; exact miss 0 3 4
  have d : clear F G x = true := miss 0 1 2
  rw [read,b,c,d]
  rfl

/-- The three coarse bits need not see extra components. Even when
they miss states, their pair changes still fill the eight words. -/
theorem Triad.changes (h : Triad F G T) (v : BitVec 3) :
    ∃ x y, read F G T x ^^^ read F G T y = v := by
  obtain ⟨i,j,eq⟩ := (show ∀ z : BitVec 3, ∃ i j : Fin 7, code i ^^^ code j = z by decide) v
  exact ⟨slot F G T i,slot F G T j,by rw [h.readout,h.readout,eq]⟩

theorem Triad.exact (h : Triad F G T) :
    (∀ x y, read F G T x = read F G T y → x = y) ↔ Count X 7 := by
  constructor
  · intro inj
    refine ⟨block F G T.stop,h.fg.distinct h.fresh,rfl,fun z => ?_⟩
    by_cases m : z ∈ block F G T.stop
    · exact m
    have out : Outside F G T z := fun i e => m (e.symm ▸ List.get_mem (block F G T.stop) i)
    have bad := inj z (slot F G T 6) (by rw [h.readout,h.outsideRead out];rfl)
    exact False.elim (out 6 bad)
  · intro count r s e
    obtain ⟨i,rfl⟩ := h.exhaust count r
    obtain ⟨j,rfl⟩ := h.exhaust count s
    rw [h.readout,h.readout] at e
    exact h.inj.mpr ((show ∀ i j, code i = code j → i = j by decide) i j e)

theorem Triad.action (h : Triad F G T) (count : Count X 7) (q : Key)
    (allowed : x ≠ (q.exchange F G T).stop) :
    read F G T ((q.exchange F G T).go x) = read F G T x ^^^ code q.index := by
  obtain ⟨i,rfl⟩ := h.exhaust count x
  have ne : i ≠ q.index := fun e => allowed ((h.inj.mpr e).trans (stopAt F G T q).symm)
  rw [h.step,h.readout,h.readout]
  clear allowed
  cases q <;> revert ne <;> revert i <;> decide

/-- The algebra of records is identified by all differences of the
measured reachability flags. No algebra on raw preparations is needed. -/
theorem Triad.spectrum (h : Triad F G T) (count : Count X 7) :
    ∃ A D : Support 3, (∀ z, A z = true ↔ ∃ x, read F G T x = z) ∧
      Complete A D ∧ Chart A D 0#3 ∧ size A = 7 ∧ size D = 8 := by
  let A : Support 3 := fun z => z != 0#3
  let D : Support 3 := fun _ => true
  have obs (z) : A z = true ↔ ∃ x, read F G T x = z := by
    constructor
    · intro hz
      obtain ⟨i,eq⟩ := (show ∀ t : BitVec 3, t != 0#3 → ∃ i, code i = t by decide) z hz
      exact ⟨_,(h.readout i).trans eq⟩
    · rintro ⟨s,rfl⟩
      obtain ⟨i,rfl⟩ := h.exhaust count s
      rw [h.readout]
      exact (show ∀ j, code j != 0#3 by decide) i
  refine ⟨A,D,obs,fun z => ?_,?_,by unfold A; decide,by unfold D; decide⟩
  · obtain ⟨r,s,eq⟩ := h.changes z
    exact ⟨fun _ => ⟨_,_,(obs _).mpr ⟨r,rfl⟩,(obs _).mpr ⟨s,rfl⟩,eq.symm⟩,fun _ => rfl⟩
  · refine ⟨by unfold A; decide,fun z => ?_⟩
    by_cases e : z = 0#3 <;> simp [D,A,e]

#print axioms Triad.criterion
#print axioms Pair.minimum
#print axioms Triad.spectrum

/-- Controls on actual partial XOR tables. The refusal stays fixed in
storage, so it is never used as data for a successful transition. -/
private def jump (n d : Nat) (i : Fin (n+1)) : Fin (n+1) :=
  if i.val+1 = d then i else ⟨(((i.val+1) ^^^ d) - 1) % (n+1),Nat.mod_lt _ (by omega)⟩

private def x1 : Exchange (Fin 15) := ⟨0,jump 14 1,by decide,by decide⟩
private def x2 : Exchange (Fin 15) := ⟨1,jump 14 2,by decide,by decide⟩
private def x4 : Exchange (Fin 15) := ⟨3,jump 14 4,by decide,by decide⟩

private theorem extraPair : Pair x1 x2 := ⟨by decide,by decide,by decide⟩

theorem extra :
    ∃ A B C : Exchange (Fin 15), Triad A B C ∧ ¬ Flips A B C ∧
      (∀ z : BitVec 3, ∃ x y, read A B C x ^^^ read A B C y = z) ∧
      (∃ x y, x ≠ y ∧ Outside A B C x ∧ Outside A B C y ∧ read A B C x = read A B C y) := by
  have t : Triad x1 x2 x4 :=
    ⟨extraPair,⟨by decide,by decide,by decide⟩,⟨by decide,by decide,by decide⟩,
      fun e => (by simp only [broken,List.mem_cons,List.not_mem_nil]; decide : x4.stop ∉ broken x1 x2) (extraPair.risk.mp e)⟩
  refine ⟨_,_,_,t,fun f => ?_,t.changes,7,8,by decide,?_,?_,?_⟩
  · obtain ⟨l,_,len,covers⟩ := t.criterion.mp f
    have bound := Gap.subsetLength (List.nodup_finRange 15)
      (show List.finRange 15 ⊆ l from fun {_} _ => covers _)
    rw [len,List.length_finRange] at bound
    exact (by decide : ¬ 15 ≤ 7) bound
  · unfold Outside; decide
  · unfold Outside; decide
  · rfl

private def a1 : Exchange (Fin 7) := ⟨0,fa,by decide,by decide⟩
private def a2 : Exchange (Fin 7) := ⟨1,ga,by decide,by decide⟩
private def a4 : Exchange (Fin 7) := ⟨3,ta,by decide,by decide⟩

theorem attained : ∃ A B C : Exchange (Fin 7), Triad A B C ∧ Flips A B C ∧ Minimal A B := by
  have p : Pair a1 a2 := ⟨by decide,by decide,by decide⟩
  have t : Triad a1 a2 a4 :=
    ⟨p,⟨by decide,by decide,by decide⟩,⟨by decide,by decide,by decide⟩,
      fun e => (by simp only [broken,List.mem_cons,List.not_mem_nil]; decide : a4.stop ∉ broken a1 a2) (p.risk.mp e)⟩
  have count : Count (Fin 7) 7 :=
    ⟨_, List.nodup_finRange 7,List.length_finRange,List.mem_finRange⟩
  exact ⟨_,_,_,t,t.criterion.mpr count,p.minimum.mpr count⟩

theorem small : ∃ A B : Exchange (Fin 3), Pair A B ∧ ∀ x, Risk A B x := by
  let A : Exchange (Fin 3) := ⟨0,jump 2 1,by decide,by decide⟩
  let B : Exchange (Fin 3) := ⟨1,jump 2 2,by decide,by decide⟩
  have pair : Pair A B := by unfold A B; exact ⟨by decide,by decide,by decide⟩
  have all : ∀ i, i ∈ broken A B := by unfold A B; simp only [broken,List.mem_cons,List.not_mem_nil]; decide
  exact ⟨_,_,pair,fun x => pair.risk.mpr (all x)⟩

#print axioms extra
#print axioms attained
end OperationalNetwork.Refusal
