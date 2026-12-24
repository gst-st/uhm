import ActicaAccessDecision
import ObservationDepth
set_option autoImplicit false

/-! Feedback of two action-observation systems. A joint command produces
two local commands from the pre-step state. The panel retains both sets of
tests, even if one is empty. All restrictions on the wiring concern states
reached from the specified preparation. -/
namespace UHM.PredictContact
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X Y A B I J V W C : Type}

variable (L : System X A I V) (R : System Y B J W)
  (d : C → X × Y → A × B) (o : X × Y)

def joint : System (X × Y) C (I ⊕ J) (V ⊕ W) where
  step c x := (L.step (d c x).1 x.1, R.step (d c x).2 x.2)
  read
    | .inl i, x => .inl (L.read i x.1)
    | .inr j, x => .inr (R.read j x.2)

def feedback (f : C → (I → V) → (J → W) → A × B) (c : C) (x : X × Y) :=
  f c (fun i => L.read i x.1) (fun j => R.read j x.2)

def Visited (S : System X A I V) (s x : X) := ∃ p, run S p s = x

private theorem visitStep {S : System X A I V} {s x : X}
    (h : Visited S s x) (a : A) : Visited S s (S.step a x) := by
  obtain ⟨p,rfl⟩ := h
  exact ⟨p ++ [a],append S p [a] s⟩

def Tied (x y : X × Y) := Equivalent L x.1 y.1 ∧ Equivalent R x.2 y.2

/-- The two old local codes determine every future joint reading. -/
def Predicts := ∀ x y, Visited (joint L R d) o x → Visited (joint L R d) o y →
  Tied L R x y → Equivalent (joint L R d) x y

/-- The old codes themselves can be updated unambiguously. -/
def Stable := ∀ x y, Visited (joint L R d) o x → Visited (joint L R d) o y →
  Tied L R x y → ∀ c, Tied L R ((joint L R d).step c x) ((joint L R d).step c y)

/-- A one-step certificate can use a coarser relation than the old ties.
No future words occur in the certificate. -/
theorem criterion : Predicts L R d o ↔ ∃ E : X × Y → X × Y → Prop,
    (∀ x y, Visited (joint L R d) o x → Visited (joint L R d) o y → Tied L R x y → E x y) ∧
    (∀ x y, E x y → ∀ i, (joint L R d).read i x = (joint L R d).read i y) ∧
    (∀ x y, E x y → ∀ c, E ((joint L R d).step c x) ((joint L R d).step c y)) := by
  constructor
  · intro h
    exact ⟨Equivalent (joint L R d),h,fun _ _ e i => e _ (.seed i),
      fun _ _ e => equivalent_step _ e⟩
  rintro ⟨E,base,same,next⟩ x y vx vy tie
  have e := base x y vx vy tie
  clear vx vy tie
  rw [equivalent_iff_all_words]
  intro i w
  induction w generalizing x y with
  | nil => exact same x y e i
  | cons c w ih => exact ih _ _ (next x y e c)

theorem sufficient (h : Stable L R d o) : Predicts L R d o := by
  apply (criterion L R d o).mpr
  refine ⟨fun x y => Visited (joint L R d) o x ∧ Visited (joint L R d) o y ∧ Tied L R x y,
    fun _ _ vx vy t => ⟨vx,vy,t⟩,?_,?_⟩
  · rintro x y ⟨_,_,a,b⟩ (i|j)
    · exact congrArg Sum.inl (a _ (.seed i))
    exact congrArg Sum.inr (b _ (.seed j))
  rintro x y ⟨vx,vy,t⟩ c
  exact ⟨visitStep vx c,visitStep vy c,h x y vx vy t c⟩

theorem feedbackStable (f : C → (I → V) → (J → W) → A × B) :
    Stable L R (feedback L R f) o := by
  rintro x y _ _ ⟨a,b⟩ c
  have eq : feedback L R f c x = feedback L R f c y := by
    unfold feedback
    exact congr (congrArg (f c) (funext fun i => a _ (.seed i))) (funext fun j => b _ (.seed j))
  unfold Tied
  simp only [joint,eq]
  exact ⟨equivalent_step _ a _,equivalent_step _ b _⟩

/-- Each local command can be imposed on both compared states by one
common input. The other component need not stay put, and the two commands
need never be independently selectable. -/
def LocalAccess := ∀ x y, Visited (joint L R d) o x → Visited (joint L R d) o y →
  (∀ a, ∃ c, (d c x).1 = a ∧ (d c y).1 = a) ∧
  (∀ b, ∃ c, (d c x).2 = b ∧ (d c y).2 = b)

private theorem recover (S : System Y C J W) (s : Y) (π : Y → X)
    (read : ∀ x y, Equivalent S x y → ∀ i, L.read i (π x) = L.read i (π y))
    (control : ∀ x y, Visited S s x → Visited S s y → ∀ a,
      ∃ c, π (S.step c x) = L.step a (π x) ∧ π (S.step c y) = L.step a (π y))
    (x y : Y) (vx : Visited S s x) (vy : Visited S s y)
    (e : Equivalent S x y) : Equivalent L (π x) (π y) := by
  rw [equivalent_iff_all_words]
  intro i w
  induction w generalizing x y with
  | nil => exact read x y e i
  | cons a w ih =>
    obtain ⟨c,h,k⟩ := control x y vx vy a
    rw [run,run,← h,← k]
    exact ih _ _ (visitStep vx c) (visitStep vy c) (equivalent_step _ e c)

theorem reflects (access : LocalAccess L R d o) (x y : X × Y)
    (vx : Visited (joint L R d) o x) (vy : Visited (joint L R d) o y)
    (e : Equivalent (joint L R d) x y) : Tied L R x y := by
  constructor
  · apply recover L _ o Prod.fst _ _ x y vx vy e
    · intro u v h i
      have t := h _ (.seed (.inl i))
      exact Sum.inl.inj t
    intro u v hu hv a
    obtain ⟨c,h,k⟩ := (access u v hu hv).1 a
    exact ⟨c,congrArg (fun b => L.step b u.1) h,congrArg (fun b => L.step b v.1) k⟩
  apply recover R _ o Prod.snd _ _ x y vx vy e
  · intro u v h j
    have t := h _ (.seed (.inr j))
    exact Sum.inr.inj t
  intro u v hu hv b
  obtain ⟨c,h,k⟩ := (access u v hu hv).2 b
  exact ⟨c,congrArg (fun a => R.step a u.2) h,congrArg (fun a => R.step a v.2) k⟩

theorem accessibleIff (access : LocalAccess L R d o) :
    Predicts L R d o ↔ Stable L R d o :=
  ⟨fun h x y vx vy t c => reflects L R d o access _ _ (visitStep vx c) (visitStep vy c)
    (equivalent_step _ (h x y vx vy t) c),sufficient L R d o⟩

/-- Actual local command words, not arbitrary combinations of preparations. -/
def traces : List C → X × Y → List A × List B
  | [], _ => ([],[])
  | c :: w, x =>
    let t := traces w ((joint L R d).step c x)
    ((d c x).1 :: t.1, (d c x).2 :: t.2)

theorem endpoints (w : List C) :
    run (joint L R d) w o =
      (run L (traces L R d w o).1 o.1,run R (traces L R d w o).2 o.2) := by
  induction w generalizing o with
  | nil => rfl
  | cons c w ih => exact ih _

def code (w : List C) : Reach L o.1 × Reach R o.2 :=
  (atWord L o.1 (traces L R d w o).1,atWord R o.2 (traces L R d w o).2)

theorem codeIff (p q : List C) : code L R d o p = code L R d o q ↔
    Tied L R (run (joint L R d) p o) (run (joint L R d) q o) := by
  rw [endpoints,endpoints]
  exact ⟨fun e => ⟨Quotient.exact (congrArg Prod.fst e),Quotient.exact (congrArg Prod.snd e)⟩,
    fun e => Prod.ext (Quotient.sound e.1) (Quotient.sound e.2)⟩

theorem onlineIff : Stable L R d o ↔ ∀ p q, code L R d o p = code L R d o q →
    ∀ c, code L R d o (p ++ [c]) = code L R d o (q ++ [c]) := by
  constructor
  · intro h p q e c
    rw [codeIff,append,append]
    exact h _ _ ⟨p,rfl⟩ ⟨q,rfl⟩ ((codeIff _ _ _ _ _ _).mp e) c
  rintro h _ _ ⟨p,rfl⟩ ⟨q,rfl⟩ t c
  have e := (codeIff L R d o _ _).mp (h p q ((codeIff L R d o p q).mpr t) c)
  rw [append,append] at e
  exact e

theorem predictsIff : Predicts L R d o ↔ ∀ p q, code L R d o p = code L R d o q →
    atWord (joint L R d) o p = atWord (joint L R d) o q := by
  constructor
  · exact fun h p q e => Quotient.sound (h _ _ ⟨p,rfl⟩ ⟨q,rfl⟩ ((codeIff _ _ _ _ _ _).mp e))
  rintro h _ _ ⟨p,rfl⟩ ⟨q,rfl⟩ t
  exact Quotient.exact (h p q ((codeIff _ _ _ _ _ _).mpr t))

section Bound
variable {K : Type} (S : System X C I V) (s : X) (key : List C → K)
  (same : ∀ p q, key p = key q → atWord S s p = atWord S s q)

private theorem suffix (p q w : List C) (e : atWord S s p = atWord S s q) :
    atWord S s (p ++ w) = atWord S s (q ++ w) := by
  induction w generalizing p q with
  | nil => simpa only [List.append_nil] using e
  | cons c w ih =>
    rw [show p ++ c :: w = (p ++ [c]) ++ w by simp,
      show q ++ c :: w = (q ++ [c]) ++ w by simp]
    exact ih _ _ (congrArg (push S s c) e)

include same in
private theorem bound (slots : List K) (all : ∀ p, key p ∈ slots) (w : List C) :
    ∃ v, v.length < slots.length ∧ atWord S s v = atWord S s w := by
  generalize h : w.length = n
  induction n using Nat.strongRecOn generalizing w with
  | ind n ih =>
    rcases Nat.lt_or_ge w.length slots.length with lt|long
    · exact ⟨w,lt,rfl⟩
    obtain ⟨u,v,t,rfl,pos,_,e⟩ := AccessProfile.cut key slots all w long
    have lt : (u ++ t).length < n := by
      simp only [List.length_append] at h ⊢
      omega
    obtain ⟨r,b,a⟩ := ih _ lt _ rfl
    rw [← List.append_assoc]
    exact ⟨r,b,a.trans (suffix S s u (u ++ v) t (same _ _ e))⟩
end Bound

variable (xs : List (Reach L o.1)) (ys : List (Reach R o.2))
  (left : ∀ p, atWord L o.1 p ∈ xs) (right : ∀ q, atWord R o.2 q ∈ ys)

include left right in
private theorem grid :
    ∃ cells : List (Reach L o.1 × Reach R o.2), cells.length = xs.length * ys.length ∧
      ∀ p, code L R d o p ∈ cells := by
  refine ⟨xs.flatMap fun x => ys.map fun y => (x,y),?_,
    fun _ => List.mem_flatMap.mpr ⟨_,left _,List.mem_map.mpr ⟨_,right _,rfl⟩⟩⟩
  clear left
  induction xs with
  | nil => simp
  | cons x xs ih =>
    simp only [List.flatMap_cons,List.length_append,List.length_map,
      List.length_cons,ih,Nat.succ_mul,Nat.add_comm ys.length]

include left right in
/-- All external alphabets, with no equality tests on the local classes. -/
theorem short (h : Predicts L R d o) (w : List C) :
    ∃ v, v.length < xs.length * ys.length ∧
      atWord (joint L R d) o v = atWord (joint L R d) o w := by
  obtain ⟨cells,len,all⟩ := grid L R d o xs ys left right
  rw [← len]
  exact bound _ _ _ ((predictsIff L R d o).mp h) cells all w

include left right in
/-- The product bounds any separated family, even with infinitely
many joint commands or a wiring that probes hidden state but predicts. -/
theorem width (h : Predicts L R d o) (ps : List (List C))
    (apart : (ps.map (atWord (joint L R d) o)).Nodup) :
    ps.length ≤ xs.length * ys.length := by
  obtain ⟨cells,len,all⟩ := grid L R d o xs ys left right
  have unique : (ps.map (code L R d o)).Nodup := by
    simp only [List.Nodup,List.pairwise_map] at apart ⊢
    exact apart.imp fun n e => n ((predictsIff L R d o).mp h _ _ e)
  have sub : ps.map (code L R d o) ⊆ cells := by
    intro y m
    obtain ⟨p,_,rfl⟩ := List.mem_map.mp m
    exact all p
  simpa only [List.length_map,len] using ObservationDepth.lengthBound unique sub

include left right in
/-- An executable cover by genuine joint histories. The list can
contain aliases. No equality on readings or quotient classes is used. -/
theorem cover (h : Predicts L R d o) (cs : List C) (menu : ∀ c, c ∈ cs) :
    ∀ w, atWord (joint L R d) o w ∈
      (AccessDecision.words cs (xs.length * ys.length)).map (atWord (joint L R d) o) := by
  intro w
  obtain ⟨v,lt,e⟩ := short L R d o xs ys left right h w
  exact List.mem_map.mpr ⟨v,(AccessDecision.listed cs menu _ v).mpr lt,e⟩

/-- Finite collection in Prop. An unused cell can be padded with the
empty history. This does not assert that all cells occur. -/
private theorem pack {K : Type} (key : List C → K) (cells : List K) (ps : List (List C))
    (all : ∀ p ∈ ps, key p ∈ cells) : ∃ qs : List (List C), qs.length = cells.length ∧
      ∀ p ∈ ps, ∃ q ∈ qs, key q = key p := by
  induction cells generalizing ps with
  | nil => exact ⟨[],rfl,fun p m => False.elim (List.not_mem_nil (all p m))⟩
  | cons k cells ih =>
    have split : ∃ q, ∃ ts : List (List C), (∀ t ∈ ts, key t ∈ cells) ∧
        ∀ p ∈ ps, (key p = k ∧ key q = k) ∨ p ∈ ts := by
      induction ps with
      | nil => exact ⟨[],[],by simp⟩
      | cons p ps step =>
        obtain ⟨q,ts,inside,rest⟩ := step (fun u m => all _ (List.mem_cons_of_mem _ m))
        rcases List.mem_cons.mp (all p List.mem_cons_self) with e|m
        · refine ⟨p,ts,inside,fun u hu => ?_⟩
          rcases List.mem_cons.mp hu with rfl|a
          · exact .inl ⟨e,e⟩
          exact (rest _ a).imp_left fun b => ⟨b.1,e⟩
        refine ⟨q,p::ts,?_,?_⟩
        · intro u hu
          rcases List.mem_cons.mp hu with rfl|a
          · exact m
          exact inside _ a
        intro u hu
        rcases List.mem_cons.mp hu with rfl|a
        · exact .inr List.mem_cons_self
        exact (rest _ a).imp_right (List.mem_cons_of_mem _)
    obtain ⟨q,ts,inside,partition⟩ := split
    obtain ⟨qs,size,rep⟩ := ih ts inside
    refine ⟨q::qs,congrArg Nat.succ size,fun p hp => ?_⟩
    rcases partition p hp with ⟨a,b⟩|m
    · exact ⟨q,List.mem_cons_self,b.trans a.symm⟩
    obtain ⟨t,ht,eq⟩ := rep p m
    exact ⟨t,List.mem_cons_of_mem _ ht,eq⟩

include left right in
theorem productCover (h : Predicts L R d o) (cs : List C) (menu : ∀ c, c ∈ cs) :
    ∃ slots : List (Reach (joint L R d) o), slots.length = xs.length * ys.length ∧
      ∀ w, atWord (joint L R d) o w ∈ slots := by
  obtain ⟨cells,len,all⟩ := grid L R d o xs ys left right
  obtain ⟨qs,size,rep⟩ := pack (code L R d o) cells (AccessDecision.words cs (xs.length * ys.length))
    (fun p _ => all p)
  refine ⟨qs.map (atWord (joint L R d) o),by rw [List.length_map,size,len],fun w => ?_⟩
  obtain ⟨v,lt,e⟩ := short L R d o xs ys left right h w
  obtain ⟨q,m,eq⟩ := rep v ((AccessDecision.listed cs menu _ v).mpr lt)
  exact List.mem_map.mpr ⟨q,m,((predictsIff L R d o).mp h q v eq).trans e⟩

include left right in
theorem feedbackCover (f : C → (I → V) → (J → W) → A × B)
    (cs : List C) (menu : ∀ c, c ∈ cs) :
    ∃ slots : List (Reach (joint L R (feedback L R f)) o),
      slots.length = xs.length * ys.length ∧
      ∀ w, atWord (joint L R (feedback L R f)) o w ∈ slots :=
  productCover L R _ o xs ys left right
    (sufficient L R _ o (feedbackStable L R o f)) cs menu

section Limits
/-- A blind oscillator and a two-bit register. The local command
`none` publishes the scratch bit. Only the first bit is read. -/
def oscillator : System Bool Unit Unit Bool := ⟨fun _ b => !b,fun _ _ => false⟩

def register : System (Bool × Bool) (Option Bool) Unit Bool where
  step
    | none, x => (x.2,x.2)
    | some b, x => (x.1,b)
  read _ x := x.1

def tap (publish c : Bool) (x : Bool × Bool × Bool) : Unit × Option Bool :=
  ((),if publish && c then none else some x.1)

/-- Copying the hidden phase into scratch can break the old update
while leaving the predictions correct. Giving access to publication
makes the very same hidden copy observable two commands later. -/
theorem hiddenTap :
    Predicts oscillator register (tap false) (false,false,false) ∧
    ¬ Stable oscillator register (tap false) (false,false,false) ∧
    ¬ Predicts oscillator register (tap true) (false,false,false) := by
  let start := (false,false,false)
  have tied (b : Bool) : Tied oscillator register start
      (run (joint oscillator register (tap b)) [false] start) := by
    constructor
    · rw [equivalent_iff_all_words]
      exact fun _ _ => rfl
    cases b <;> exact equivalent_refl _ _
  refine ⟨?_,?_,?_⟩
  · apply (criterion _ _ _ _).mpr
    refine ⟨fun x y => x.2.1 = y.2.1,fun _ _ _ _ t => t.2 _ (.seed ()),?_,fun _ _ e _ => e⟩
    rintro x y e (i|j)
    · rfl
    exact congrArg Sum.inr e
  · intro h
    have next := h _ _ ⟨[],rfl⟩ ⟨[false],rfl⟩ (tied false) false
    exact Bool.false_ne_true ((equivalent_iff_all_words _ _ _).mp next.2 () [none])
  intro h
  have eq := h _ _ ⟨[],rfl⟩ ⟨[false],rfl⟩ (tied true)
  have bad := (equivalent_iff_all_words _ _ _).mp eq (.inr ()) [false,true]
  cases bad

def latch : System Bool Unit Unit Bool := ⟨fun _ _ => true,fun _ b => b⟩
def idle : System Unit Unit Unit Unit := ⟨fun _ x => x,fun _ x => x⟩

def switched (P : Prop) :=
  joint latch idle (feedback latch idle (fun (_ : PLift P) _ _ => ((),())))

/-- The local lists have sizes two and one. For an arbitrary command
type even this public wiring need not have a constructively available
list of reachable classes. Such a list would decide inhabitation. -/
theorem enumerationIff (P : Prop) :
    (∃ slots : List (Reach (switched P) (false,())),
      ∀ w, atWord (switched P) (false,()) w ∈ slots) ↔ P ∨ ¬P := by
  constructor
  · rintro ⟨slots,all⟩
    rcases Decidable.em (∃ x ∈ slots, see (switched P) (false,()) (.inl ()) x = .inl true)
      with ⟨x,_,on⟩|off
    · left
      revert on
      refine Quotient.inductionOn x fun w e => ?_
      cases w with
      | nil => cases e
      | cons c _ => exact c.down
    exact .inr fun p => off ⟨_,all [⟨p⟩],rfl⟩
  intro h
  have menu : ∃ cs : List (PLift P), ∀ c, c ∈ cs := by
    rcases h with p|np
    · exact ⟨[⟨p⟩],fun ⟨_⟩ => List.mem_cons_self⟩
    exact ⟨[],fun c => False.elim (np c.down)⟩
  obtain ⟨cs,full⟩ := menu
  have l : ∀ p, atWord latch false p ∈ [atWord latch false [],atWord latch false [()]] := by
    intro p
    cases p with
    | nil => exact List.mem_cons_self
    | cons a p =>
      have stays : run latch p true = true := by
        induction p with
        | nil => rfl
        | cons _ _ ih => exact ih
      apply List.mem_cons_of_mem
      rw [List.mem_singleton]
      apply Quotient.sound
      change Equivalent latch (run latch p true) true
      rw [stays]
      exact equivalent_refl _ _
  have r : ∀ q, atWord idle () q ∈ [atWord idle () []] := by
    intro q
    rw [List.mem_singleton]
    apply Quotient.sound
    exact equivalent_refl _ _
  obtain ⟨slots,_,all⟩ := feedbackCover latch idle (false,()) _ _ l r
    (fun (_ : PLift P) _ _ => ((),())) cs full
  exact ⟨slots,all⟩
end Limits
end UHM.PredictContact
