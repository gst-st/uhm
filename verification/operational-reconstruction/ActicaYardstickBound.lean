import ActicaYardstickOrder
import ObservationDepth
set_option autoImplicit false

/-! Make a failed implication into a Boolean reading of a synchronized
pair. Any diagonal pair has the permanently false reading. This permits
reuse of the deletion theorem while retaining the direction of loss. -/
namespace UHM.YardstickOrder
open MathFoundations.Autogeny.ActionObservation

universe s a i
variable {X : Type s} {A : Type a} {I : Type i} (S : System X A I Bool)

def monitor : System (X × X) A I Bool where
  step b p := (S.step b p.1,S.step b p.2)
  read j p := S.read j p.2 && !(S.read j p.1)

theorem together (w : List A) (u v : X) :
    run (monitor S) w (u,v) = (run S w u,run S w v) := by
  induction w generalizing u v with
  | nil => rfl
  | cons b w ih => exact ih _ _

theorem violation (u v : X) (w : List A) (j : I) :
    ObservationDepth.Split (monitor S) j w (u,v) (u,u) ↔ Loss S u v w j := by
  rw [ObservationDepth.Split,together,together,Loss]
  change (S.read j (run S w v) && !(S.read j (run S w u))) ≠
    (S.read j (run S w u) && !(S.read j (run S w u))) ↔ _
  cases S.read j (run S w u) <;> cases S.read j (run S w v) <;> decide

theorem agreement (n : Nat) (u v : X) :
    ObservationDepth.Same (monitor S) n (u,v) (u,u) ↔ Stage S n u v := by
  rw [bounded]
  constructor
  · intro h w le j yes
    cases no : S.read j (run S w u) with
    | true => rfl
    | false => exact False.elim (((violation S u v w j).mpr ⟨yes,no⟩) (h j w le))
  intro h j w le
  apply Decidable.byContradiction
  intro diff
  obtain ⟨yes,no⟩ := (violation S u v w j).mp diff
  exact Bool.false_ne_true (no.symm.trans (h w le j yes))

/-- Two *positions* from the list, in either order. No equality test
on X and no promise of distinct representatives are needed. -/
private def ordered : List X → List (X × X)
  | [] => []
  | x::xs => (xs.map fun y => (x,y)) ++ (xs.map fun y => (y,x)) ++ ordered xs

private theorem size (xs : List X) :
    (ordered xs).length = xs.length * (xs.length-1) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [ordered,List.length_append,List.length_append,List.length_map,List.length_map,ih,
      List.length_cons,Nat.add_sub_cancel,Nat.succ_mul,Nat.mul_sub,Nat.mul_one]
    have enough : xs.length ≤ xs.length * xs.length := by
      cases xs with
      | nil => exact Nat.le_refl 0
      | cons => exact Nat.le_mul_of_pos_right _ (Nat.succ_pos _)
    omega

private theorem listed {xs : List X} {u v : X} (l : u ∈ xs) (r : v ∈ xs) :
    u = v ∨ (u,v) ∈ ordered xs := by
  induction xs with
  | nil => contradiction
  | cons x xs ih =>
    rw [ordered,List.mem_append,List.mem_append]
    rcases List.mem_cons.mp l with rfl|ml <;> rcases List.mem_cons.mp r with rfl|mr
    · exact .inl rfl
    · exact .inr (.inl (.inl (List.mem_map.mpr ⟨_,mr,rfl⟩)))
    · exact .inr (.inl (.inr (List.mem_map.mpr ⟨_,ml,rfl⟩)))
    exact (ih ml mr).imp_right Or.inr

/-- A cover by predictive representatives suffices. The underlying
state space itself can be infinite. -/
def Covers (xs : List X) := ∀ u, ∃ x ∈ xs, Equivalent S u x

private def row (p : X × X) (j : I) (w : List A) :=
  (monitor S).read j (run (monitor S) w p)

theorem capacity (xs : List X) (cover : Covers S xs) :
    ObservationDepth.Capacity (monitor S) (xs.length * (xs.length-1) + 1) := by
  let rows := (fun (_ : I) (_ : List A) => false) :: (ordered xs).map (row S)
  have member (p : X × X) : row S p ∈ rows := by
    rcases p with ⟨u,v⟩
    obtain ⟨x,l,a⟩ := cover u
    obtain ⟨y,r,b⟩ := cover v
    have eq : row S (u,v) = row S (x,y) := by
      funext j w
      rw [row,row,together,together]
      simp only [monitor,(equivalent_iff_all_words S _ _).mp a j w,
        (equivalent_iff_all_words S _ _).mp b j w]
    rw [eq]
    rcases listed l r with e|m
    · subst y
      apply List.mem_cons.mpr
      left
      funext j w
      rw [row,together]
      change (S.read j (run S w x) && !(S.read j (run S w x))) = false
      cases S.read j (run S w x) <;> rfl
    exact List.mem_cons_of_mem _ (List.mem_map.mpr ⟨_,m,rfl⟩)
  intro ps apart
  have distinct : (ps.map (row S)).Nodup := by
    rw [List.Nodup,List.pairwise_map]
    exact apart.imp (by
      rintro _ _ ⟨j,w,ne⟩ eq
      exact ne (congrFun (congrFun eq j) w))
  have sub : ps.map (row S) ⊆ rows := by
    intro r m
    obtain ⟨p,_,rfl⟩ := List.mem_map.mp m
    exact member p
  simpa only [rows,List.length_cons,List.length_map,size] using
    ObservationDepth.lengthBound distinct sub

def depth (n : Nat) := n * (n-1) - 1

theorem shorten (xs : List X) (cover : Covers S xs) {u v : X} {w : List A} {j : I}
    (h : Loss S u v w j) :
    ∃ t, t.Sublist w ∧ t.length < xs.length * (xs.length-1) ∧ Loss S u v t j := by
  obtain ⟨t,sub,le,diff⟩ := ObservationDepth.shorten (capacity S xs cover)
    ((violation S u v w j).mpr h)
  exact ⟨t,sub,Nat.le_of_succ_le_succ le,(violation S u v t j).mp diff⟩

theorem finiteTest (xs : List X) (cover : Covers S xs) (u v : X) :
    Stage S (depth xs.length) u v ↔ Keeps S u v := by
  refine ⟨fun ok => (noLoss S u v).mpr ?_,fun h => h.stage _⟩
  rintro ⟨w,j,loss⟩
  obtain ⟨t,_,lt,yes,no⟩ := shorten S xs cover loss
  exact Bool.false_ne_true (no.symm.trans
    ((bounded S _ _ _).mp ok t (Nat.le_sub_one_of_lt lt) j yes))

theorem finiteStates (xs : List X) (all : ∀ x, x ∈ xs) (u v : X) :
    Stage S (depth xs.length) u v ↔ Keeps S u v :=
  finiteTest S xs (fun x => ⟨x,all x,equivalent_refl S x⟩) u v

section Search
variable (questions : List I) (actions : List A)

/-- A returned word really loses the given positive answer, even if
some actions or questions were omitted from the search. -/
def search (n : Nat) (u v : X) :=
  ObservationDepth.search (monitor S) questions actions n (u,v) (u,u)

theorem searchSound {n : Nat} {u v : X} {j : I} {w : List A}
    (found : search S questions actions n u v = some (j,w)) :
    w.length ≤ n ∧ Loss S u v w j := by
  obtain ⟨le,h⟩ := ObservationDepth.searchSound (monitor S) questions actions found
  exact ⟨le,(violation S _ _ _ _).mp h⟩

variable (hq : ∀ j, j ∈ questions) (ha : ∀ b, b ∈ actions)
include hq ha

theorem searchNone (n : Nat) (u v : X) :
    search S questions actions n u v = none ↔ Stage S n u v :=
  (ObservationDepth.searchNone (monitor S) questions actions hq ha).trans (agreement S n u v)

theorem searchExact (xs : List X) (cover : Covers S xs) (u v : X) :
    search S questions actions (depth xs.length) u v = none ↔ Keeps S u v :=
  (searchNone S questions actions hq ha _ u v).trans (finiteTest S xs cover u v)

/-- A removed pair has a witness at precisely the new depth. Search
does not need to optimize word length for this conclusion. -/
theorem change {n : Nat} {u v : X} (old : Stage S n u v) :
    ¬ Stage S (n+1) u v ↔ ∃ j w, search S questions actions (n+1) u v = some (j,w) ∧
      w.length = n+1 ∧ Loss S u v w j := by
  constructor
  · intro lost
    cases h : search S questions actions (n+1) u v with
    | none => exact False.elim (lost ((searchNone S _ _ hq ha _ _ _).mp h))
    | some hit =>
      rcases hit with ⟨j,w⟩
      obtain ⟨le,fail⟩ := searchSound S _ _ h
      refine ⟨j,w,rfl,?_,fail⟩
      rcases Nat.eq_or_lt_of_le le with eq|lt
      · exact eq
      have ok := (bounded S _ _ _).mp old w (Nat.le_of_lt_succ lt) j fail.1
      exact False.elim (Bool.false_ne_true (fail.2.symm.trans ok))
  rintro ⟨j,w,h,_,_⟩ ok
  rw [(searchNone S _ _ hq ha _ _ _).mpr ok] at h
  contradiction
end Search

/-- Two states show why the depth for symmetric equivalence alone
cannot be used as the depth for directed preservation. -/
def toggle : System Bool Unit Unit Bool := ⟨fun _ x => !x,fun _ x => x⟩

theorem directed :
    Stage toggle 0 true false ∧ ¬ Stage toggle (depth 2) true false ∧
    search toggle [()] [()] (depth 2) true false = some ((),[()]) := by
  refine ⟨fun _ _ => rfl,?_,rfl⟩
  intro h
  exact Bool.false_ne_true ((bounded toggle _ _ _).mp h [()] (Nat.le_refl 1) () rfl)

def timer : System Nat Unit Unit Bool := ⟨fun _ x => x-1,fun _ x => x == 0⟩

private theorem countdown (w : List Unit) (x : Nat) : run timer w x = x - w.length := by
  induction w generalizing x with
  | nil => rfl
  | cons a w ih =>
    change run timer w (x-1) = _
    rw [ih,List.length_cons,Nat.sub_sub,Nat.add_comm 1]

/-- A pair may survive any prescribed number of revisions and then
lose a positive answer. The opposite comparison remains valid forever. -/
theorem delay (n : Nat) :
    Stage timer n (n+2) (n+1) ∧ ¬ Stage timer (n+1) (n+2) (n+1) ∧
    Keeps timer (n+1) (n+2) := by
  refine ⟨(bounded _ _ _ _).mpr ?_,?_,?_⟩
  · intro w le _ h
    rw [countdown] at h
    have e : n+1-w.length = 0 := beq_iff_eq.mp h
    exact False.elim (Nat.not_succ_le_self _ (Nat.le_trans (Nat.le_of_sub_eq_zero e) le))
  · intro h
    have check := (bounded timer _ _ _).mp h (List.replicate (n+1) ())
      (Nat.le_of_eq (List.length_replicate)) ()
    rw [countdown,countdown,List.length_replicate,Nat.sub_self,
      show n+2-(n+1) = 1 by omega] at check
    exact Bool.false_ne_true (check rfl)
  intro w _ yes
  rw [countdown] at yes ⊢
  have e : n+2-w.length = 0 := beq_iff_eq.mp yes
  have le := Nat.le_trans (Nat.le_succ _) (Nat.le_of_sub_eq_zero e)
  rw [Nat.sub_eq_zero_of_le le]
  rfl

end UHM.YardstickOrder
