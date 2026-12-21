import ActicaMotionLaw
import ActicaContactIndependence
set_option autoImplicit false

/-! Retaining a meaning while passing it to a separate receiver. The parent
may change its encoding. The same word must work on every member of each
parent class with the exterior in one fixed initial state. -/
namespace UHM.RetainedCopy
open BondTree SingleContact MotionLaw ContactIndependence

variable {V A : Type}

/-- The parent, receiver and remaining sites form the full finite domain. -/
structure Partition (parent receiver rest : List V) : Prop where
  nodup : (parent ++ receiver ++ rest).Nodup
  full : ∀ i, i ∈ parent ++ receiver ++ rest

abbrev Code := Bool → List Bool → Prop

def Ready (parent : List V) (C : Code) (blank : Field V) (b : Bool) (x : Field V) :=
  C b (parent.map x) ∧ ∀ i, i ∉ parent → x i = blank i

/-- Both meanings occur. The receiver may use any two disjoint classes,
including the fibres of an arbitrary decoder. Correctness then also forces
the parent classes to be disjoint on realizable words. -/
structure Copies (parent receiver : List V) (C D : Code)
    (blank : Field V) (G : Field V → Field V) : Prop where
  inhabited : ∀ b, ∃ x : Field V, C b (parent.map x)
  separate : ∀ s, D false s → D true s → False
  correct : ∀ b x, Ready parent C blank b x →
    C b (parent.map (G x)) ∧ D b (receiver.map (G x))

def distance (vs : List V) (x y : Field V) :=
  (vs.map fun i => (x i != y i).toNat).sum

private theorem distance_append (vs ws : List V) (x y : Field V) :
    distance (vs ++ ws) x y = distance vs x y + distance ws x y := by
  simp [distance,List.sum_append]

private theorem distance_zero (vs : List V) (x y : Field V) :
    distance vs x y = 0 ↔ vs.map x = vs.map y := by
  induction vs with
  | nil => simp [distance]
  | cons i vs ih =>
    have row : distance (i::vs) x y = (x i != y i).toNat + distance vs x y := by
      simp [distance]
    cases a : x i <;> cases b : y i <;> simp [row,a,b,ih]

variable {P R E : List V} {C D : Code} {blank : Field V} {G : Field V → Field V}

section Preparation
variable [DecidableEq V]

private def prepare (P : List V) (blank x : Field V) : Field V :=
  fun i => if i ∈ P then x i else blank i

private theorem ready {b : Bool} {x : Field V} (h : C b (P.map x)) :
    Ready P C blank b (prepare P blank x) := by
  have same : P.map (prepare P blank x) = P.map x :=
    List.map_congr_left fun i hi => by simp [prepare,hi]
  exact ⟨by rw [same]; exact h,fun i hi => by simp [prepare,hi]⟩

private theorem prepared_distance (part : Partition P R E) (blank x y : Field V) :
    distance (P ++ R ++ E) (prepare P blank x) (prepare P blank y) = distance P x y := by
  have out : distance (R ++ E) (prepare P blank x) (prepare P blank y) = 0 := by
    apply (distance_zero _ _ _).mpr
    apply List.map_congr_left
    intro i hi
    have nd := part.nodup
    rw [List.append_assoc] at nd
    have miss : i ∉ P := fun h => (List.nodup_append.mp nd).2.2 i h i hi rfl
    simp [prepare,miss]
  rw [List.append_assoc,distance_append,out,Nat.add_zero]
  apply congrArg List.sum
  exact List.map_congr_left fun i hi => by simp [prepare,hi]

/-- Whenever the parent words get strictly closer, use them as the next
preparations. Each trial starts afresh with the same exterior. Descent
avoids any decision procedure for the semantic classes. -/
theorem retained_distance (part : Partition P R E) (copy : Copies P R C D blank G) :
    ∃ x y, Ready P C blank false x ∧ Ready P C blank true y ∧
      distance (P ++ R ++ E) x y ≤ distance P (G x) (G y) ∧
      0 < distance R (G x) (G y) := by
  obtain ⟨x,cx⟩ := copy.inhabited false
  obtain ⟨y,cy⟩ := copy.inhabited true
  generalize eq : distance P x y = n
  induction n using Nat.strongRecOn generalizing x y with
  | ind n ih =>
    let u := prepare P blank x
    let v := prepare P blank y
    have hu : Ready P C blank false u := ready cx
    have hv : Ready P C blank true v := ready cy
    have start : distance (P ++ R ++ E) u v = n :=
      (prepared_distance part blank x y).trans eq
    obtain ⟨cu,du⟩ := copy.correct _ _ hu
    obtain ⟨cv,dv⟩ := copy.correct _ _ hv
    by_cases closer : distance P (G u) (G v) < n
    · exact ih _ closer _ cu _ cv rfl
    refine ⟨u,v,hu,hv,by rw [start]; exact Nat.le_of_not_lt closer,Nat.pos_of_ne_zero ?_⟩
    intro zero
    rw [(distance_zero _ _ _).mp zero] at du
    exact copy.separate _ du dv

/-- The receiver contributes its entire separation on top of the
retained distance, regardless of the final state of the other sites. -/
theorem expansion (part : Partition P R E) (copy : Copies P R C D blank G) :
    ∃ x y, Ready P C blank false x ∧ Ready P C blank true y ∧
      distance (P ++ R ++ E) x y < distance (P ++ R ++ E) (G x) (G y) := by
  obtain ⟨x,y,hx,hy,kept,diff⟩ := retained_distance part copy
  refine ⟨x,y,hx,hy,?_⟩
  rw [distance_append _ _ (G x),distance_append P R (G x)]
  omega

end Preparation

variable {vs : List V} {F : A → Field V → Field V} {w : List A}

/-- No step in this prefix increased distance on this pair of runs. -/
def NoGrowth (vs : List V) (F : A → Field V → Field V) (x y : Field V) : List A → Prop
  | [] => True
  | a :: tail => distance vs (F a x) (F a y) ≤ distance vs x y ∧
    NoGrowth vs F (F a x) (F a y) tail

structure FirstExpansion (vs : List V) (F : A → Field V → Field V)
    (x y : Field V) (w before : List A) (a : A) (after : List A) : Prop where
  split : w = before ++ a :: after
  prior : NoGrowth vs F x y before
  grows : distance vs (play F x before) (play F y before) <
    distance vs (F a (play F x before)) (F a (play F y before))

theorem first_expansion {x y : Field V}
    (h : distance vs x y < distance vs (play F x w) (play F y w)) :
    ∃ before a after, FirstExpansion vs F x y w before a after := by
  induction w generalizing x y with
  | nil => exact False.elim (Nat.lt_irrefl _ h)
  | cons a w ih =>
    by_cases grow : distance vs x y < distance vs (F a x) (F a y)
    · exact ⟨[],a,w,rfl,True.intro,grow⟩
    have le := Nat.le_of_not_lt grow
    obtain ⟨u,b,v,split,prior,grows⟩ :=
      ih (x := F a x) (y := F a y) (Nat.lt_of_le_of_lt le h)
    exact ⟨a::u,b,v,congrArg (a :: ·) split,⟨le,prior⟩,grows⟩

theorem FirstExpansion.mem {x y : Field V} {u v : List A} {a : A}
    (first : FirstExpansion vs F x y w u a v) : a ∈ w := by
  rw [first.split]
  exact List.mem_append.mpr (.inr List.mem_cons_self)

private def common (x y : Field V) : Field V := fun i => x i && y i

private theorem balance (vs : List V) (x y : Field V) :
    distance vs x y + 2 * mass vs (fun _ => true) (common x y) =
      mass vs (fun _ => true) x + mass vs (fun _ => true) y := by
  unfold distance mass common
  induction vs with
  | nil => rfl
  | cons i vs ih =>
    cases a : x i <;> cases b : y i <;> simp [a,b] at ih ⊢ <;> omega

private theorem heavier {x y : Field V}
    (h : mass vs (fun _ => true) y < mass vs (fun _ => true) x) :
    ∃ i, x i = true ∧ y i = false := by
  induction vs with
  | nil => exact False.elim (Nat.lt_irrefl _ h)
  | cons i vs ih =>
    have row (z : Field V) : mass (i::vs) (fun _ => true) z =
        (z i).toNat + mass vs (fun _ => true) z := by simp [mass]
    rw [row,row] at h
    cases a : x i <;> cases b : y i
    · exact ih (by simp [a,b] at h; omega)
    · exact ih (by simp [a,b] at h; omega)
    · exact ⟨i,a,b⟩
    exact ih (by simp [a,b] at h; omega)

/-- An adjacent test turns one input on and some output off. -/
def FallingEdge (G : Field V → Field V) :=
  ∃ u v i j, u i = false ∧ v i = true ∧ (∀ k, k ≠ i → u k = v k) ∧
    G u j = true ∧ G v j = false

def FallingEdgeOn (K : Field V → Bool) (G : Field V → Field V) :=
  ∃ u v i j, K u = true ∧ K v = true ∧ u i = false ∧ v i = true ∧
    (∀ k, k ≠ i → u k = v k) ∧ G u j = true ∧ G v j = false

def PreservesOn (vs : List V) (K : Field V → Bool) (G : Field V → Field V) :=
  ∀ x, K x = true → mass vs (fun _ => true) (G x) = mass vs (fun _ => true) x

variable {K : Field V → Bool}

theorem FallingEdgeOn.falling (h : FallingEdgeOn K G) : FallingEdge G := by
  obtain ⟨u,v,i,j,_,_,test⟩ := h
  exact ⟨u,v,i,j,test⟩

variable [DecidableEq V]

theorem FallingEdge.not_monotone (edge : FallingEdge G) : ¬ SingleContact.Monotone G := by
  obtain ⟨u,v,i,j,_,on,same,lit,dark⟩ := edge
  intro mono
  have le : Below u v := by
    intro k hit
    by_cases eq : k = i
    · exact eq.symm ▸ on
    exact (same k eq).symm.trans hit
  exact Bool.false_ne_true (dark.symm.trans (mono u v le j lit))

/-- Raise the differing sites one by one until the chosen output falls. -/
private theorem interpolate {x y : Field V} {j : V} (le : Below x y)
    (valid : ∀ z, Below z y → K z = true)
    (agree : ∀ i, i ∉ vs → x i = y i) (lit : G x j = true) (dark : G y j = false) :
    FallingEdgeOn K G := by
  induction vs generalizing x with
  | nil =>
    have eq : x = y := funext fun i => agree i (by simp)
    rw [eq,dark] at lit
    contradiction
  | cons i vs ih =>
    by_cases eq : x i = y i
    · apply ih le _ lit
      intro k miss
      by_cases ki : k = i
      · exact ki.symm ▸ eq
      exact agree k (by simp [ki,miss])
    have rise : x i = false ∧ y i = true := by
      have h := le i
      cases a : x i <;> cases b : y i <;> simp [a,b] at h eq ⊢
    let z : Field V := fun k => if k = i then y i else x k
    have zy : Below z y := by
      intro k
      by_cases ki : k = i
      · simp [z,ki]
      simpa [z,ki] using le k
    cases bit : G z j with
    | false =>
      exact ⟨x,z,i,j,valid x le,valid z zy,rise.1,by simp [z,rise.2],
        fun k h => by simp [z,h],lit,bit⟩
    | true =>
      apply ih zy _ bit
      intro k miss
      by_cases ki : k = i
      · simp [z,ki]
      simp [z,ki,agree k (by simp [ki,miss])]

/-- The outputs share fewer occupied sites than the image of the common
input. A site missing from one output therefore falls along an increasing
path to that input. Downward closure keeps every test on this path valid. -/
theorem context_of_expansion_on {x y : Field V} (all : ∀ i, i ∈ vs)
    (down : ∀ u v, Below u v → K v = true → K u = true)
    (charge : PreservesOn vs K G) (okx : K x = true) (oky : K y = true)
    (grow : distance vs x y < distance vs (G x) (G y)) : FallingEdgeOn K G := by
  have left : Below (common x y) x := fun _ h => (Bool.and_eq_true_iff.mp h).1
  have right : Below (common x y) y := fun _ h => (Bool.and_eq_true_iff.mp h).2
  have h₀ := balance vs x y
  have h₁ := balance vs (G x) (G y)
  rw [charge x okx,charge y oky] at h₁
  have less : mass vs (fun _ => true) (common (G x) (G y)) <
      mass vs (fun _ => true) (G (common x y)) := by
    rw [charge _ (down _ _ left okx)]
    omega
  obtain ⟨i,lit,miss⟩ := heavier less
  have agree (z : Field V) (k : V) (h : k ∉ vs) : common x y k = z k :=
    False.elim (h (all k))
  cases a : G x i with
  | false => exact interpolate left (fun z h => down z x h okx) (agree x) lit a
  | true =>
    have dark : G y i = false := by simpa [common,a] using miss
    exact interpolate right (fun z h => down z y h oky) (agree y) lit dark

theorem context_of_expansion {x y : Field V} (all : ∀ i, i ∈ vs)
    (charge : Preserves vs G) (grow : distance vs x y < distance vs (G x) (G y)) :
    FallingEdge G :=
  (context_of_expansion_on (K := fun _ => true) all (fun _ _ _ _ => rfl)
    (fun z _ => charge z) rfl rfl grow).falling

omit [DecidableEq V] in
private theorem play_safe {x : Field V} (safe : ∀ a ∈ w, ∀ z, K z = true → K (F a z) = true)
    (valid : K x = true) : K (play F x w) = true := by
  induction w generalizing x with
  | nil => exact valid
  | cons a w ih =>
    exact ih (fun b hb => safe b (List.mem_cons_of_mem _ hb))
      (safe a List.mem_cons_self x valid)

/-- On a downward-closed domain both adjacent test states are admissible.
The word need only conserve mass and act safely on that domain. -/
theorem first_context_on (part : Partition P R E)
    (down : ∀ u v, Below u v → K v = true → K u = true)
    (valid : ∀ b x, Ready P C blank b x → K x = true)
    (safe : ∀ a ∈ w, ∀ z, K z = true → K (F a z) = true)
    (charge : ∀ a ∈ w, PreservesOn (P ++ R ++ E) K (F a))
    (copy : Copies P R C D blank (fun x => play F x w)) :
    ∃ x y before a after, Ready P C blank false x ∧ Ready P C blank true y ∧
      FirstExpansion (P ++ R ++ E) F x y w before a after ∧ FallingEdgeOn K (F a) := by
  obtain ⟨x,y,hx,hy,grow⟩ := expansion part copy
  obtain ⟨u,a,v,first⟩ := first_expansion (F := F) (w := w) grow
  have prior : ∀ b ∈ u, ∀ z, K z = true → K (F b z) = true := by
    intro b hb
    exact safe b (by rw [first.split]; exact List.mem_append.mpr (.inl hb))
  exact ⟨x,y,u,a,v,hx,hy,first,context_of_expansion_on part.full down (charge a first.mem)
    (play_safe prior (valid _ _ hx)) (play_safe prior (valid _ _ hy)) first.grows⟩

/-- The first expanding occurrence for a pair of valid preparations has
an adjacent order violation. That test may be outside the prepared class.
Conservation is required on the full cube for the actions in the word. -/
theorem first_context (part : Partition P R E)
    (charge : ∀ a ∈ w, Preserves (P ++ R ++ E) (F a))
    (copy : Copies P R C D blank (fun x => play F x w)) :
    ∃ x y before a after, Ready P C blank false x ∧ Ready P C blank true y ∧
      FirstExpansion (P ++ R ++ E) F x y w before a after ∧ FallingEdge (F a) := by
  obtain ⟨x,y,hx,hy,grow⟩ := expansion part copy
  obtain ⟨u,a,v,first⟩ := first_expansion (F := F) (w := w) grow
  exact ⟨x,y,u,a,v,hx,hy,first,context_of_expansion part.full (charge a first.mem) first.grows⟩

/-- The three single-contact laws already imply conservation. -/
theorem no_contact_copy (part : Partition P R E) (laws : ∀ a ∈ w, Laws (F a)) :
    ¬ Copies P R C D blank (fun x => play F x w) := by
  intro copy
  have charge := fun a ha => conserved _ part.nodup part.full _ (laws a ha)
  obtain ⟨_,_,_,a,_,_,_,first,edge⟩ := first_context part charge copy
  exact edge.not_monotone (laws a first.mem).1

/-- The conservative involution from `ContactIndependence.without_order`
retains a one-site parent and writes a two-site receiver, initially 10.
Its two outcomes are 10 and 01. -/
theorem gated_copy :
    Partition [none] [some false,some true] [] ∧
    Copies [none] [some false,some true] (fun b s => s = [b]) (fun b s => s = [!b,b])
      (atom (some false)) gated := by
  refine ⟨⟨by decide,?_⟩,fun b => ⟨fun _ => b,rfl⟩,?_,?_⟩
  · rintro (_|(_|_)) <;> decide
  · rintro s rfl h
    contradiction
  rintro b x ⟨parent,ext⟩
  have p : x none = b := by simpa using parent
  have l : x (some false) = true := by simpa [atom] using ext (some false) (by decide)
  have r : x (some true) = false := by simpa [atom] using ext (some true) (by decide)
  cases b <;> simp [gated,p,exchange,l,r]

end UHM.RetainedCopy
