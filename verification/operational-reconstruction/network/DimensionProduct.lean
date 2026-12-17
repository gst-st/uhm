import GrowthDimension
import ResponseOrigin
set_option autoImplicit false

/-!
Independent experiments with interleaved commands and a single summed
reading. Each projection preserves the order in its own apparatus.
The product dimension follows from the two observable frames.
-/
namespace OperationalNetwork.DimensionProduct
open WordResponse
open ResponseOrigin
open IntrinsicPorts (run)

variable {A B C X Y : Type} {q : List A → Int} {s : List B → Int}

def left (w : List (A ⊕ B)) := w.filterMap Sum.getLeft?
def right (w : List (A ⊕ B)) := w.filterMap Sum.getRight?

def combine (q : List A → Int) (s : List B → Int) (w : List (A ⊕ B)) :=
  q (left w) + s (right w)

theorem leftAppend (x y : List (A ⊕ B)) : left (x ++ y) = left x ++ left y :=
  List.filterMap_append

theorem rightAppend (x y : List (A ⊕ B)) : right (x ++ y) = right x ++ right y :=
  List.filterMap_append

theorem projectLeft (w : List A) :
    left (B := B) (w.map Sum.inl) = w ∧ right (B := B) (w.map Sum.inl) = [] := by
  induction w with
  | nil => exact ⟨rfl,rfl⟩
  | cons a w ih => exact ⟨congrArg (a :: ·) ih.1,ih.2⟩

theorem projectRight (w : List B) :
    left (A := A) (w.map Sum.inr) = [] ∧ right (A := A) (w.map Sum.inr) = w := by
  induction w with
  | nil => exact ⟨rfl,rfl⟩
  | cons b w ih => exact ⟨ih.1,congrArg (b :: ·) ih.2⟩

theorem correction (q : List A → Int) (s : List B → Int) (x y : List (A ⊕ B)) :
    effect (combine q s) x y = effect q (left x) (left y) + effect s (right x) (right y) := by
  simp only [effect,combine,leftAppend,rightAppend]
  omega

theorem combinePair (h : PairLaw q) (k : PairLaw s) : PairLaw (combine q s) := by
  have add (x y z : List (A ⊕ B)) :
      effect (combine q s) (x ++ y) z = effect (combine q s) x z + effect (combine q s) y z := by
    simp only [correction,leftAppend,rightAppend,h.left,k.left]
    omega
  refine ⟨show q [] + s [] = 0 by rw [h.zero,k.zero,Int.add_zero],fun a b w => ?_⟩
  have e := add [a] w [b]
  simp only [effect,List.cons_append,List.nil_append] at e ⊢
  omega

theorem combineExperiment (h : WordResponse.Experiment q) (k : WordResponse.Experiment s) :
    WordResponse.Experiment (combine q s) := by
  have pair := combinePair h.toPairLaw k.toPairLaw
  refine ⟨pair,?_,?_⟩
  · obtain ⟨i,hi⟩ := h.bounded
    obtain ⟨j,hj⟩ := k.bounded
    exact ⟨i+j,fun w => Int.add_le_add (hi (left w)) (hj (right w))⟩
  intro c
  cases c with
  | inl a =>
    obtain ⟨u,test⟩ := h.cancel a
    refine ⟨u.map Sum.inl,(pair.check _).mpr ?_⟩
    intro x y
    change combine q s (x ++ (a::u).map Sum.inl ++ y) = _
    simp only [combine,leftAppend,rightAppend,(projectLeft _).1,(projectLeft _).2,
      List.append_nil,(h.check _).mp test]
  | inr b =>
    obtain ⟨u,test⟩ := k.cancel b
    refine ⟨u.map Sum.inr,(pair.check _).mpr ?_⟩
    intro x y
    change combine q s (x ++ (b::u).map Sum.inr ++ y) = _
    simp only [combine,leftAppend,rightAppend,(projectRight _).1,(projectRight _).2,
      List.append_nil,(k.check _).mp test]

variable {bs : List (List A)} {cs : List (List B)}

def joinAxes (bs : List (List A)) (cs : List (List B)) : List (List (A ⊕ B)) :=
  bs.map (List.map Sum.inl) ++ cs.map (List.map Sum.inr)

theorem length (bs : List (List A)) (cs : List (List B)) :
    (joinAxes bs cs).length = bs.length + cs.length := by
  simp only [joinAxes,List.length_append,List.length_map]

private theorem liftAxes {t : List C → Int} {vs : List (List C)}
    (f : List A → List C) (keep : ∀ u v, effect t (f u) (f v) = effect q u v)
    (axes : Axes q bs) (rest : Axes t vs)
    (orth : ∀ u v, v ∈ vs → effect t (f u) v = 0) :
    Axes t (bs.map f ++ vs) := by
  induction bs with
  | nil => exact rest
  | cons b bs ih =>
    obtain ⟨pos,free,tail⟩ := axes
    refine ⟨by unfold sq; rw [keep]; exact pos,?_,ih tail⟩
    intro v mem
    rcases List.mem_append.mp mem with hit|other
    · obtain ⟨u,e,rfl⟩ := List.mem_map.mp hit
      rw [keep,free _ e]
    exact orth _ _ other

theorem combineFrame (h : PairLaw q) (k : PairLaw s) (f : Frame q bs) (g : Frame s cs) :
    Frame (combine q s) (joinAxes bs cs) := by
  have l (x : List (A ⊕ B)) (u : List A) :
      effect (combine q s) x (u.map Sum.inl) = effect q (left x) u := by
    rw [correction,(projectLeft _).1,(projectLeft _).2,k.emptyRight,Int.add_zero]
  have r (x : List (A ⊕ B)) (u : List B) :
      effect (combine q s) x (u.map Sum.inr) = effect s (right x) u := by
    rw [correction,(projectRight _).1,(projectRight _).2,h.emptyRight,Int.zero_add]
  constructor
  · apply liftAxes _ _ f.axes
    · rw [← List.append_nil (cs.map (List.map Sum.inr))]
      apply liftAxes _ _ g.axes
      · exact True.intro
      · intro _ _ e; cases e
      intro u v
      rw [r,(projectRight _).2]
    · intro u v mem
      obtain ⟨b,_,rfl⟩ := List.mem_map.mp mem
      rw [r,(projectLeft _).2,k.emptyLeft]
    intro u v
    rw [l,(projectLeft _).1]
  intro x y same z
  have le : Agree q bs (left x) (left y) := by
    intro u hit
    rw [← l,← l]
    exact same _ (List.mem_append_left _ (List.mem_map_of_mem hit))
  have re : Agree s cs (right x) (right y) := by
    intro v hit
    rw [← r,← r]
    exact same _ (List.mem_append_right _ (List.mem_map_of_mem hit))
  simp only [combine,leftAppend,rightAppend,f.separates _ _ le,g.separates _ _ re]

def commands (as : List A) (bs : List B) : List (A ⊕ B) := as.map Sum.inl ++ bs.map Sum.inr

theorem full {as : List A} {bs : List B} (ha : ∀ a, a ∈ as) (hb : ∀ b, b ∈ bs) :
    ∀ c, c ∈ commands as bs := by
  rintro (a|b)
  · exact List.mem_append_left _ (List.mem_map_of_mem (ha a))
  exact List.mem_append_right _ (List.mem_map_of_mem (hb b))

/-- The input exponents may be determined with different notions of
radius. The interleaved instrument has their sum for both. -/
theorem dimensionAdd {d e : Nat} {as : List A} {ts : List B}
    (h : WordResponse.Experiment q) (k : WordResponse.Experiment s)
    (ha : ∀ a, a ∈ as) (hb : ∀ b, b ∈ ts)
    (u : Growth q steps d ∨ Growth q (ball q) d)
    (v : Growth s steps e ∨ Growth s (ball s) e) :
    Growth (combine q s) steps (d+e) ∧ Growth (combine q s) (ball (combine q s)) (d+e) := by
  obtain ⟨xs,f,_,_,_,uniq⟩ := h.dimension as ha
  obtain ⟨ys,g,_,_,_,only⟩ := k.dimension ts hb
  rw [uniq d u,only e v,← length xs ys]
  exact (combineFrame h.toPairLaw k.toPairLaw f g).growth (combineExperiment h k)
    (commands as ts) (full ha hb)

def operate (p : A → X → X) (u : B → Y → Y) : A ⊕ B → X × Y → X × Y
  | .inl a, xy => (p a xy.1,xy.2)
  | .inr b, xy => (xy.1,u b xy.2)

theorem runProduct (p : A → X → X) (u : B → Y → Y) (w : List (A ⊕ B)) (x : X) (y : Y) :
    run (operate p u) w (x,y) = (run p (left w) x,run u (right w) y) := by
  induction w generalizing x y with
  | nil => rfl
  | cons c w ih =>
    cases c with
    | inl a => exact ih (p a x) y
    | inr b => exact ih x (u b y)

theorem productChannel (p : A → X → X) (u : B → Y → Y) (r : X → Int) (t : Y → Int)
    (x : X) (y : Y) :
    channel (operate p u) (fun xy => r xy.1 + t xy.2) (x,y) =
      combine (channel p r x) (channel u t y) := by
  funext w
  simp only [channel,combine,runProduct]
  omega

/-- The following explicit realizations have a stronger return property
than the observable criterion. Each command has a one-command inverse
on the entire hidden state space. -/
structure Instrument where
  State : Type
  Action : Type
  step : Action → State → State
  origin : State
  read : State → Int
  labels : List Action
  complete : ∀ a, a ∈ labels
  undo : ∀ a, ∃ b, ∀ x, step b (step a x) = x
  valid : WordResponse.Experiment (channel step read origin)
  basis : List (List Action)
  frame : Frame (channel step read origin) basis

def product (l r : Instrument) : Instrument where
  State := l.State × r.State
  Action := l.Action ⊕ r.Action
  step := operate l.step r.step
  origin := (l.origin,r.origin)
  read := fun z => l.read z.1 + r.read z.2
  labels := commands l.labels r.labels
  complete := full l.complete r.complete
  undo := by
    rintro (a|b)
    · obtain ⟨c,e⟩ := l.undo a
      exact ⟨.inl c,fun xy => by simp only [operate,e]⟩
    obtain ⟨c,e⟩ := r.undo b
    exact ⟨.inr c,fun xy => by simp only [operate,e]⟩
  valid := by
    rw [productChannel]
    exact combineExperiment l.valid r.valid
  basis := joinAxes l.basis r.basis
  frame := by
    rw [productChannel]
    exact combineFrame l.valid.toPairLaw r.valid.toPairLaw l.frame r.frame

def point : Instrument where
  State := Unit
  Action := Empty
  step := fun _ x => x
  origin := ()
  read := fun _ => 0
  labels := []
  complete := fun e => nomatch e
  undo := fun e => nomatch e
  valid := ⟨⟨rfl,fun e => nomatch e⟩,⟨0,fun _ => Int.le_refl _⟩,fun e => nomatch e⟩
  basis := []
  frame := ⟨True.intro,fun _ _ _ _ => rfl⟩

open ResponseOrigin.Control (shift square reversible valid squareIncrement)

theorem lineFrame : Frame (channel shift square 0) [[true]] := by
  refine ⟨⟨by decide,(fun _ e => by cases e),True.intro⟩,?_⟩
  intro x y eq z
  have same := eq [true] (.head _)
  have value (w : List Bool) :
      channel shift square 0 (w ++ [true]) - channel shift square 0 w =
        2 * run shift w 0 + 1 := by
    rw [← increment,squareIncrement]
    rfl
  unfold effect at same
  rw [value,value] at same
  have e : run shift x 0 = run shift y 0 := by omega
  rw [channel,channel,follow,follow,e]

def line : Instrument where
  State := Int
  Action := Bool
  step := shift
  origin := 0
  read := square
  labels := [true,false]
  complete := fun a => by cases a <;> decide
  undo := fun a => ⟨!a,reversible a⟩
  valid := valid
  basis := [[true]]
  frame := lineFrame

def lattice : Nat → Instrument
  | 0 => point
  | d+1 => product (lattice d) line

theorem size (d : Nat) : (lattice d).basis.length = d ∧ (lattice d).labels.length = 2*d := by
  induction d with
  | zero => exact ⟨rfl,rfl⟩
  | succ d ih =>
    change (joinAxes (lattice d).basis line.basis).length = _ ∧
      (commands (lattice d).labels line.labels).length = _
    rw [length,commands,List.length_append,List.length_map,List.length_map,ih.1,ih.2,Nat.mul_succ]
    exact ⟨rfl,rfl⟩

theorem distinct {as : List A} {ts : List B} (h : as.Nodup) (k : ts.Nodup) :
    (commands as ts).Nodup := by
  apply List.nodup_append.mpr
  refine ⟨List.pairwise_map.mpr (List.Pairwise.imp (fun ne eq => ne (Sum.inl.inj eq)) h),
    List.pairwise_map.mpr (List.Pairwise.imp (fun ne eq => ne (Sum.inr.inj eq)) k),?_⟩
  intro x hx y hy
  obtain ⟨a,_,rfl⟩ := List.mem_map.mp hx
  obtain ⟨b,_,rfl⟩ := List.mem_map.mp hy
  exact Sum.inl_ne_inr

theorem noDuplicates (d : Nat) : (lattice d).labels.Nodup := by
  induction d with
  | zero => exact List.Pairwise.nil
  | succ d ih => exact distinct ih (by decide : [true,false].Nodup)

def Dimension (q : List A → Int) (d : Nat) :=
  WordResponse.Experiment q ∧ Growth q steps d ∧ Growth q (ball q) d ∧
    ∀ n, Growth q steps n ∨ Growth q (ball q) n → n = d

theorem Instrument.dimension (l : Instrument) :
    Dimension (channel l.step l.read l.origin) l.basis.length := by
  obtain ⟨time,space⟩ := l.frame.growth l.valid l.labels l.complete
  refine ⟨l.valid,time,space,?_⟩
  rintro n (t|s)
  · exact t.unique time
  exact s.unique space

/-- Executable witnesses including the zero-dimensional case. -/
theorem everyDimension (d : Nat) :
    let l := lattice d
    l.labels.length = 2*d ∧ l.labels.Nodup ∧ (∀ a, a ∈ l.labels) ∧
    (∀ a, ∃ b, ∀ x, l.step b (l.step a x) = x) ∧
    Returns l.step l.read l.origin ∧ Ordered l.step l.read l.origin ∧
    Closed l.step l.read l.origin ∧ Storage l.step l.read l.origin ∧
    Dimension (channel l.step l.read l.origin) d := by
  intro l
  obtain ⟨ret,order,closed,stock⟩ := experimentIff.mp l.valid
  refine ⟨(size d).2,noDuplicates d,l.complete,l.undo,ret,order,closed,stock,?_⟩
  have e : l.basis.length = d := (size d).1
  rw [← e]
  exact l.dimension

def silent (r : Instrument) : Instrument where
  State := r.State
  Action := r.Action
  step := r.step
  origin := r.origin
  read := fun _ => 0
  labels := r.labels
  complete := r.complete
  undo := r.undo
  valid := ⟨⟨rfl,fun _ _ _ => rfl⟩,⟨0,fun _ => Int.le_refl _⟩,
    fun _ => ⟨[],rfl,fun _ => rfl,fun _ => rfl⟩⟩
  basis := []
  frame := ⟨True.intro,fun _ _ _ _ => rfl⟩

/-- The commands, carriers, initial states and returns coincide. Both
instruments satisfy all the response laws. Measuring one subsystem
instead of both can remove any number of observable dimensions. -/
theorem sameDynamics (d e : Nat) :
    let l := lattice d
    let r := lattice e
    let p := operate l.step r.step
    let o := (l.origin,r.origin)
    Dimension (channel p (fun z => l.read z.1 + r.read z.2) o) (d+e) ∧
    Dimension (channel p (fun z => l.read z.1) o) d := by
  intro l r p o
  have dl : l.basis.length = d := (size d).1
  have dr : r.basis.length = e := (size e).1
  constructor
  · have sz : (product l r).basis.length = d+e := by
      rw [← dl,← dr]
      exact length _ _
    exact sz ▸ (product l r).dimension
  have sz : (product l (silent r)).basis.length = d := by
    rw [← dl]
    exact length l.basis []
  have h := (product l (silent r)).dimension
  rw [sz] at h
  change Dimension (channel p (fun z => l.read z.1 + 0) o) d at h
  simpa only [Int.add_zero] using h

#print axioms combineExperiment
#print axioms combineFrame
#print axioms dimensionAdd
#print axioms productChannel
#print axioms everyDimension
#print axioms sameDynamics
end OperationalNetwork.DimensionProduct
