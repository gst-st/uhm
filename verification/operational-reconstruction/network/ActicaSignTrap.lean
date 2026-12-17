import ActicaSingleRun
set_option autoImplicit false

/-! The even sign changes of three ternary coordinates give twelve
readout classes. Some classes admit a lossless square, yet no single
trajectory can identify the preparation even within a known class. -/
namespace OperationalNetwork.Actica.SingleRun.SignTrap

abbrev F := Fin 3
abbrev V := F × F × F
abbrev K := Bool × Bool
abbrev State := V × K
abbrev Reading := K × F

def neutral : K := (false,false)
def zero : V := (0,0,0)
def join (k l : K) : K := (k.1 ^^ l.1,k.2 ^^ l.2)
def add (v w : V) : V := (v.1+w.1,v.2.1+w.2.1,v.2.2+w.2.2)
def total (v : V) : F := v.1 + v.2.1 + v.2.2
def sign (b : Bool) (i : F) : F := if b then 0-i else i
def act (k : K) (v : V) : V :=
  (sign k.1 v.1,sign k.2 v.2.1,sign (k.1 ^^ k.2) v.2.2)
def mul (x y : State) : State := (add x.1 (act x.2 y.1),join x.2 y.2)

private theorem interchange : ∀ a b c d : F, a+b+(c+d) = a+c+(b+d) := by decide

private theorem totalAdd (v w : V) : total (add v w) = total v + total w := by
  dsimp only [total,add]
  rw [interchange v.1 w.1,interchange]

private theorem addZero (v : V) : add v zero = v := by simp [add,zero]

private theorem actZero (k : K) : act k zero = zero := by
  obtain ⟨p,q⟩ := k
  revert p q
  decide

private theorem actAdd (k : K) (v w : V) :
    act k (add v w) = add (act k v) (act k w) := by
  have h : ∀ p a b, sign p (a+b) = sign p a + sign p b := by decide
  simp only [act,add,h]

private theorem actJoin (k l : K) (v : V) : act (join k l) v = act k (act l v) := by
  have h : ∀ p q a, sign (p ^^ q) a = sign p (sign q a) := by decide
  have swap : ∀ a b c d : Bool, (a ^^ b ^^ (c ^^ d)) = (a ^^ c ^^ (b ^^ d)) := by decide
  dsimp only [act,join]
  rw [swap k.1 l.1,h k.1 l.1,h k.2 l.2,h (k.1 ^^ k.2)]

private theorem selfJoin (k : K) : join k k = neutral :=
  Prod.ext (Bool.xor_self _) (Bool.xor_self _)

private theorem undo (k : K) (v : V) : act k (act k v) = v := by
  rw [← actJoin,selfJoin]
  rfl

def G : Arena State where
  names :=
    let l := List.finRange 3
    l.flatMap fun a => l.flatMap fun b => l.flatMap fun c =>
      [neutral,(true,false),(false,true),(true,true)].map fun k => ((a,b,c),k)
  full := by
    rintro ⟨⟨a,b,c⟩,p,q⟩
    exact List.mem_flatMap.mpr ⟨a,List.mem_finRange _,List.mem_flatMap.mpr
      ⟨b,List.mem_finRange _,List.mem_flatMap.mpr ⟨c,List.mem_finRange _,
        List.mem_map.mpr ⟨(p,q),by cases p <;> cases q <;> decide,rfl⟩⟩⟩⟩
  e := (zero,neutral)
  mul := mul
  left := by
    rintro ⟨v,k⟩
    change (add zero v,join neutral k) = (v,k)
    simp [zero,add,join,neutral]
  right := by
    rintro ⟨v,k⟩
    change (add v (act k zero),join k neutral) = (v,k)
    rw [actZero,addZero]
    simp [join,neutral]
  assoc := by
    have h : ∀ a b c : F, a+b+c = a+(b+c) := by decide
    intro x y z
    dsimp only [mul]
    rw [actJoin,actAdd]
    simp only [add,join,h,Bool.xor_assoc]
  access := by
    rintro ⟨v,k⟩
    let w := act k v
    refine ⟨((0-w.1,0-w.2.1,0-w.2.2),k),?_⟩
    have h : ∀ i : F, 0-i+i = 0 := by decide
    simp only [mul,add,w,h,selfJoin,zero]

private theorem distinct (proj : State → F) {f : F → List State}
    (tag : ∀ i x, x ∈ f i → proj x = i) (unique : ∀ i, (f i).Nodup) :
    ((List.finRange 3).flatMap f).Nodup := by
  refine List.pairwise_flatMap.mpr ⟨fun i _ => unique i,(List.nodup_finRange _).imp ?_⟩
  intro i j ne x hx y hy eq
  exact ne ((tag i x hx).symm.trans ((congrArg proj eq).trans (tag j y hy)))

theorem size : G.names.length = 108 ∧ G.names.Nodup := by
  refine ⟨by decide,?_⟩
  dsimp only [G]
  apply distinct (fun x => x.1.1)
  · simp only [List.mem_flatMap,List.mem_map]
    rintro _ _ ⟨_,_,_,_,_,_,rfl⟩
    rfl
  intro a
  apply distinct (fun x => x.1.2.1)
  · simp only [List.mem_flatMap,List.mem_map]
    rintro _ _ ⟨_,_,_,_,rfl⟩
    rfl
  intro b
  apply distinct (fun x => x.1.2.2)
  · simp only [List.mem_map]
    rintro _ _ ⟨_,_,rfl⟩
    rfl
  intro c
  exact List.pairwise_map.mpr ((by decide :
    [neutral,(true,false),(false,true),(true,true)].Nodup).imp
      (fun ne eq => ne (congrArg Prod.snd eq)))

def read (x : State) : Reading := (x.2,total (act x.2 x.1))
def square (x : State) := G.mul x x

private theorem translated (a x : State) :
    read (G.mul a x) = (join a.2 x.2,total (act (join a.2 x.2) a.1) + (read x).2) := by
  have commute : join a.2 x.2 = join x.2 a.2 := Prod.ext (Bool.xor_comm _ _) (Bool.xor_comm _ _)
  dsimp only [G,mul,read]
  rw [actAdd,totalAdd,commute,actJoin,actJoin,undo]

theorem stable : Stable G read := by
  intro a x y eq
  have k : x.2 = y.2 := congrArg Prod.fst eq
  rw [translated,translated,k,eq]

theorem base (x : State) : read x = read G.e ↔ x.2 = neutral ∧ total x.1 = 0 := by
  change (x.2,total (act x.2 x.1)) = (neutral,(0 : F)) ↔ _
  rw [Prod.mk.injEq]
  exact ⟨fun ⟨k,h⟩ => ⟨k,by rw [k] at h; exact h⟩,fun ⟨k,h⟩ => ⟨k,by rw [k]; exact h⟩⟩

/-- Each of the twelve readings admits exactly two independent
ternary coordinates. The prescribed total fixes the third. -/
theorem fibre (b : Reading) : ∃ f : F × F → State, Function.Injective f ∧
    ∀ x, read x = b ↔ ∃ p, f p = x := by
  let f := fun p : F × F => (act b.1 (p.1,p.2,b.2-(p.1+p.2)),b.1)
  refine ⟨f,?_,?_⟩
  · intro p q eq
    have h := congrArg (fun x : State => act b.1 x.1) eq
    dsimp only [f] at h
    rw [undo,undo] at h
    exact Prod.ext (Prod.mk.inj h).1 (Prod.mk.inj (Prod.mk.inj h).2).1
  intro x
  constructor
  · rintro rfl
    have last : ∀ i j : F, i+j-i = j := by decide
    refine ⟨((act x.2 x.1).1,(act x.2 x.1).2.1),?_⟩
    dsimp only [f,read,total]
    rw [last,undo]
  rintro ⟨p,rfl⟩
  have sum : ∀ i j : F, i+(j-i) = j := by decide
  dsimp only [read,f]
  rw [undo]
  exact Prod.ext rfl (sum _ _)

/-- For each axis, the sum of the unaltered and the complementary
sign readings is twice the coordinate on that axis. -/
private theorem totals (v : V) :
    total v + total (act (false,true) v) = v.1 + v.1 ∧
    total v + total (act (true,false) v) = v.2.1 + v.2.1 ∧
    total v + total (act (true,true) v) = v.2.2 + v.2.2 := by
  obtain ⟨a,b,c⟩ := v
  revert a b c
  decide

private theorem recover (v w : V) (h : ∀ k, total (act k v) = total (act k w)) : v = w := by
  have twice : ∀ a b : F, a+a = b+b → a = b := by decide
  obtain ⟨a,b,c⟩ := totals v
  rw [show total v = total w from h neutral,h,(totals w).1] at a
  rw [show total v = total w from h neutral,h,(totals w).2.1] at b
  rw [show total v = total w from h neutral,h,(totals w).2.2] at c
  exact Prod.ext (twice _ _ a.symm) (Prod.ext (twice _ _ b.symm) (twice _ _ c.symm))

private theorem onSigns (x : State) (k : K) :
    (read (G.mul x (zero,k))).2 = total (act k (act x.2 x.1)) := by
  dsimp only [G,mul,read]
  rw [actZero,addZero,← actJoin]
  exact congrArg (fun j => total (act j x.1)) (Prod.ext (Bool.xor_comm _ _) (Bool.xor_comm _ _))

theorem fresh (x y : State) : Trial.separate G read x y = none ↔ x = y := by
  rw [Trial.noneIff,← Trial.complete]
  refine ⟨?_,fun e => by subst y; exact (Feedback.equivalence Trial.eqv).refl _⟩
  intro h
  have k : x.2 = y.2 := congrArg Prod.fst (Trial.now (Feedback.forget h))
  have v : act x.2 x.1 = act y.2 y.1 := by
    apply recover
    intro j
    rw [← onSigns,← onSigns]
    exact congrArg Prod.snd (Trial.now (h _))
  rw [k] at v
  exact Prod.ext ((undo y.2 x.1).symm.trans ((congrArg (act y.2) v).trans (undo _ _))) k

theorem order : Trial.Detects G read :=
  ⟨(zero,(true,false)),((1,0,0),neutral),G.e,by decide⟩

/-- With trivial signs, squaring doubles the vector, and doubling
again gives the original vector in characteristic three. -/
private theorem double (u : State) (h : u.2 = neutral) :
    square u = (add u.1 u.1,neutral) := by
  change (add u.1 (act u.2 u.1),join u.2 u.2) = _
  rw [selfJoin,h]
  rfl

private theorem back (u : State) (h : u.2 = neutral) : square (square u) = u := by
  have twice : ∀ a : F, a+a+(a+a) = a := by decide
  rw [double u h,double _ rfl]
  exact Prod.ext (Prod.ext (twice _) (Prod.ext (twice _) (twice _))) h.symm

theorem carried (u : State) (h : u.2 = neutral) :
    read (square u) = (neutral,(read u).2 + (read u).2) := by
  rw [double u h]
  dsimp only [read]
  rw [h]
  exact Prod.ext rfl (totalAdd u.1 u.1)

theorem good (u : State) (h : u.2 = neutral) : ∀ x y, read x = read u → read y = read u →
    square x = square y → x = y := by
  intro x y hx hy same
  have kx : x.2 = u.2 := congrArg Prod.fst hx
  have ky : y.2 = u.2 := congrArg Prod.fst hy
  exact (back x (kx.trans h)).symm.trans ((congrArg square same).trans (back y (ky.trans h)))

/-- Every state in the destination class lifts back to the given
class, with squaring itself serving as the inverse. -/
theorem onto (u : State) (h : u.2 = neutral) (y : State) (eq : read y = read (square u)) :
    read (square y) = read u ∧ square (square y) = y := by
  have k : (square u).2 = neutral := by rw [double u h]
  have ky : y.2 = (square u).2 := congrArg Prod.fst eq
  refine ⟨?_,back y (ky.trans k)⟩
  rw [carried y (ky.trans k),eq,← carried _ k,back u h]

/-- Move one unit between the two flipped axes. For trivial signs
the same displacement as for (false,true) still preserves the sum. -/
private def offset (k : K) : V :=
  if k.1 then if k.2 then (1,2,0) else (1,0,2) else (0,1,2)

private theorem offsetFacts (k : K) : offset k ≠ zero ∧ total (act k (offset k)) = 0 ∧
    (k ≠ neutral → add (offset k) (act k (offset k)) = zero) := by
  obtain ⟨p,q⟩ := k
  revert p q
  decide

private def move (u : State) : State := (add u.1 (offset u.2),u.2)

private theorem partner (u : State) : read (move u) = read u ∧ u ≠ move u := by
  obtain ⟨ne,vanish,_⟩ := offsetFacts u.2
  constructor
  · dsimp only [read,move]
    rw [actAdd,totalAdd,vanish,Fin.add_zero]
  intro eq
  have cancel : ∀ a b : F, a = a+b → b = 0 := by decide
  have hit : u.1 = add u.1 (offset u.2) := congrArg Prod.fst eq
  have tail := congrArg Prod.snd hit
  exact ne (Prod.ext (cancel _ _ (congrArg Prod.fst hit))
    (Prod.ext (cancel _ _ (congrArg Prod.fst tail)) (cancel _ _ (congrArg Prod.snd tail))))

theorem bad (u : State) (h : u.2 ≠ neutral) :
    ∃ y, read y = read u ∧ u ≠ y ∧ square u = square y := by
  refine ⟨move u,(partner u).1,(partner u).2,?_⟩
  have swap (a b c d : V) : add (add a b) (add c d) = add (add a c) (add b d) :=
    Prod.ext (interchange _ _ _ _) (Prod.ext (interchange _ _ _ _) (interchange _ _ _ _))
  dsimp only [square,G,mul,move]
  rw [actAdd,swap,(offsetFacts _).2.2 h,addZero]

/-- Follow the branch selected by the actual reading. A left action
or a square on a trivial-sign class lets us lift the partner from
that branch. On every other square the two states already coincide. -/
theorem collision {C : Type} (p : Plan State Reading C) (u : State) :
    ∃ y, read y = read u ∧ u ≠ y ∧ answer G read p u = answer G read p y := by
  induction p generalizing u with
  | done f =>
    obtain ⟨eq,ne⟩ := partner u
    exact ⟨move u,eq,ne,congrArg f eq.symm⟩
  | query choose next ih =>
    cases c : choose (read u) with
    | some a =>
      obtain ⟨y,eq,ne,same⟩ := ih (read u) (G.mul a u)
      have tied := stable (G.rev a) _ _ eq
      rw [G.cancel] at tied
      refine ⟨G.mul (G.rev a) y,tied,?_,?_⟩
      · intro h
        exact ne ((congrArg (G.mul a) h).trans (G.restore _ _))
      simp only [answer,tied,c,G.restore,same]
    | none =>
      by_cases k : u.2 = neutral
      · obtain ⟨y,eq,ne,same⟩ := ih (read u) (square u)
        obtain ⟨tied,inv⟩ := onto u k y eq
        refine ⟨square y,tied,?_,?_⟩
        · intro h
          exact ne ((congrArg square h).trans inv)
        simp only [answer,tied,c]
        change answer G read (next _) (square u) = answer G read (next _) (square (square y))
        rw [inv,same]
      obtain ⟨y,tied,ne,merged⟩ := bad u k
      refine ⟨y,tied,ne,?_⟩
      unfold square at merged
      simp only [answer,tied,c,merged]

theorem oneRun {C : Type} (p : Plan State Reading C) : ¬ Function.Injective (answer G read p) := by
  obtain ⟨_,_,ne,same⟩ := collision p G.e
  exact fun inj => ne (inj same)

#print axioms G
#print axioms size
#print axioms fibre
#print axioms stable
#print axioms fresh
#print axioms good
#print axioms onto
#print axioms bad
#print axioms collision
#print axioms oneRun
end OperationalNetwork.Actica.SingleRun.SignTrap
