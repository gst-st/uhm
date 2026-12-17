import InquiryIsotropy
import InquirySix
import InquiryWindows
set_option autoImplicit false

/-! A fixed five-site word on the weight-two layer. Adjoining a true
bit gives a balanced six-site row. Complementary balanced rows decode
to the same row, so the extra position is a coordinate of the proof.
Every four-site middle contact acts by exchanging two coordinates. -/
namespace OperationalNetwork.Inquiry.Lift
open Branching
variable {F : State 5 → State 5}

private theorem split_weight {n : Nat} (x : State (n+1)) :
    weight x = weight (x ∘ Fin.succ) + (x 0).toNat := by
  unfold weight support
  rw [List.finRange_succ,List.filter_cons,List.filter_map]
  cases x 0 <;> simp

/-- Apply the middle contact on the four sites other than i. -/
def H (i : Fin 5) (x : State 5) : State 5 := fun j =>
  if j = i then x i else if weight x = 2 + (x i).toNat then !x j else x j

theorem placement (i : Fin 5) (site : Fin 4 → Fin 5)
    (layout : Permutes (Fin.cases i site : Fin 5 → Fin 5)) (x : State 5) :
    H i x i = x i ∧ H i x ∘ site = middle (x ∘ site) := by
  have count := split_weight (x ∘ (Fin.cases i site : Fin 5 → Fin 5))
  rw [weight_reindex layout] at count
  change weight x = weight (x ∘ site) + (x i).toNat at count
  have balanced : weight x = 2 + (x i).toNat ↔ 2 * weight (x ∘ site) = 4 := by
    constructor <;> intro h <;> omega
  refine ⟨by simp [H],?_⟩
  funext j
  have away : site j ≠ i := fun eq => Fin.succ_ne_zero j (layout.1 j.succ 0 eq)
  rw [Function.comp_apply,H,ite_eq_right away,middle]
  by_cases fires : weight x = 2 + (x i).toNat
  · rw [ite_eq_left fires,ite_eq_left (balanced.mp fires)]
    rfl
  rw [ite_eq_right fires,ite_eq_right (fun h => fires (balanced.mpr h))]
  rfl

/-- A word may contain arbitrary passive reindexings, contacts at any
omission, and any finite composition of these operations. -/
inductive Word : (State 5 → State 5) → Prop
  | passive (p : Fin 5 → Fin 5) (perm : Permutes p) : Word (fun x => x ∘ p)
  | contact (i : Fin 5) : Word (H i)
  | comp {f g} (outer : Word g) (inner : Word f) : Word (g ∘ f)

theorem Word.of_placement (i : Fin 5) (site : Fin 4 → Fin 5)
    (layout : Permutes (Fin.cases i site : Fin 5 → Fin 5))
    (outside : ∀ x, F x i = x i) (inside : ∀ x, F x ∘ site = middle (x ∘ site)) :
    Word F := by
  have eq : F = H i := by
    funext x j
    obtain ⟨k,rfl⟩ := layout.2 j
    obtain ⟨fixed,hit⟩ := placement i site layout x
    cases k using Fin.cases with
    | zero => exact (outside x).trans fixed.symm
    | succ k => exact congrFun ((inside x).trans hit.symm) k
  rw [eq]
  exact .contact i

def extend (x : State 5) : State 6 := Fin.cases true x
def read (y : State 6) : State 5 := fun i => y i.succ ^^ !y 0

theorem recover (x : State 5) : read (extend x) = x := by
  funext i
  exact Bool.xor_false _

theorem balance (x : State 5) (two : weight x = 2) : weight (extend x) = 3 := by
  rw [split_weight]
  change weight x + 1 = 3
  rw [two]

theorem decode (y : State 6) (three : weight y = 3) : weight (read y) = 2 := by
  have count := split_weight y
  cases e : y 0 with
  | false =>
    have eq : read y = invert (y ∘ Fin.succ) := by funext i; simp [read,e,invert]
    rw [eq]
    rw [e,Bool.toNat_false] at count
    have total := weight_invert (y ∘ Fin.succ)
    omega
  | true =>
    have eq : read y = y ∘ Fin.succ := by funext i; simp [read,e]
    rw [eq]
    rw [e,Bool.toNat_true] at count
    omega

private def wire (p : Fin 5 → Fin 5) : Fin 6 → Fin 6 := Fin.cases 0 (fun i => (p i).succ)

private theorem wiring (p : Fin 5 → Fin 5) (perm : Permutes p) : Permutes (wire p) := by
  constructor
  · intro i j eq
    cases i using Fin.cases <;> cases j using Fin.cases
    · rfl
    · exact False.elim (Fin.succ_ne_zero _ eq.symm)
    · exact False.elim (Fin.succ_ne_zero _ eq)
    exact Fin.succ_inj.mpr (perm.1 _ _ (Fin.succ_inj.mp eq))
  intro i
  cases i using Fin.cases with
  | zero => exact ⟨0,rfl⟩
  | succ i =>
    obtain ⟨j,rfl⟩ := perm.2 i
    exact ⟨j.succ,rfl⟩

def swap (i : Fin 5) : Fin 6 → Fin 6 :=
  Fin.cases i.succ (fun j => if j = i then 0 else j.succ)

private theorem exchange (i : Fin 5) : Permutes (swap i) := by
  have twice (j : Fin 6) : swap i (swap i j) = j := by
    cases j using Fin.cases with
    | zero => simp [swap]
    | succ j => by_cases h : j = i <;> simp [swap,h]
  exact ⟨fun a b eq => (twice a).symm.trans ((congrArg _ eq).trans (twice b)),
    fun j => ⟨swap i j,twice j⟩⟩

/-- The omitted site keeps its bit. All four others flip precisely
when the exchanged coordinates disagree. -/
theorem contact (i : Fin 5) (y : State 6) (three : weight y = 3) :
    H i (read y) = read (y ∘ swap i) := by
  funext j
  rw [H,decode y three]
  by_cases same : j = i
  · subst j
    simp only [read,swap,Function.comp_apply,Fin.cases_zero,Fin.cases_succ,ite_true]
    cases y 0 <;> cases y i.succ <;> rfl
  rw [ite_eq_right same]
  have bits : ∀ a b c : Bool,
      (if 2 = 2 + (b ^^ !a).toNat then !(c ^^ !a) else c ^^ !a) = (c ^^ !b) := by decide
  refine (bits (y 0) (y i.succ) (y j.succ)).trans ?_
  simp [read,swap,same]

/-- One permutation of six positions works simultaneously on all
balanced representatives, including both choices of polarity. -/
theorem lift (w : Word F) :
    ∃ p : Fin 6 → Fin 6, Permutes p ∧ ∀ y, weight y = 3 → F (read y) = read (y ∘ p) := by
  induction w with
  | passive p perm => exact ⟨wire p,wiring p perm,fun _ _ => rfl⟩
  | contact i => exact ⟨swap i,exchange i,contact i⟩
  | comp _ _ outer inner =>
    obtain ⟨p,hp,a⟩ := inner
    obtain ⟨q,hq,b⟩ := outer
    refine ⟨p ∘ q,⟨fun i j eq => hq.1 _ _ (hp.1 _ _ eq),?_⟩,?_⟩
    · intro j
      obtain ⟨k,rfl⟩ := hp.2 j
      obtain ⟨i,rfl⟩ := hq.2 k
      exact ⟨i,rfl⟩
    intro y three
    rw [Function.comp_apply,a y three,b _ ((weight_reindex hp y).trans three)]
    rfl

private theorem next {A : Type} (f : A → A) (n : Nat) (x : A) :
    Nat.repeat f (n+1) x = Nat.repeat f n (f x) := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg f ih

theorem period (w : Word F) :
    ∃ n : Nat, 0 < n ∧ n ≤ 6 ∧ ∀ x, weight x = 2 → Nat.repeat F n x = x := by
  obtain ⟨p,perm,step⟩ := lift w
  obtain ⟨n,pos,le,back⟩ := Six.order p perm
  have run (y : State 6) (three : weight y = 3) (k : Nat) :
      Nat.repeat F k (read y) = read (y ∘ Nat.repeat p k) := by
    induction k generalizing y with
    | zero => rfl
    | succ k ih =>
      rw [next,step y three,ih _ ((weight_reindex perm y).trans three)]
      rfl
  refine ⟨n,pos,le,fun x two => ?_⟩
  have eq := run (extend x) (balance x two) n
  rw [recover,show Nat.repeat p n = id from funext back,Function.comp_id,recover] at eq
  exact eq

private def cube : (n : Nat) → List (State n)
  | 0 => [fun _ => false]
  | n+1 => (cube n).map (fun x => Fin.cases false x) ++
      (cube n).map (fun x => Fin.cases true x)

private theorem full {n : Nat} (x : State n) : x ∈ cube n := by
  induction n with
  | zero =>
    have eq : x = fun _ => false := funext fun i => Fin.elim0 i
    exact List.mem_singleton.mpr eq
  | succ n ih =>
    have eq : Fin.cases (x 0) (x ∘ Fin.succ) = x := by
      funext i
      cases i using Fin.cases <;> rfl
    rw [cube,List.mem_append]
    cases e : x 0 <;> rw [e] at eq
    · exact .inl (List.mem_map.mpr ⟨_,ih _,eq⟩)
    exact .inr (List.mem_map.mpr ⟨_,ih _,eq⟩)

def rows := (cube 5).filter fun x => weight x == 2

theorem mem_rows (x : State 5) : x ∈ rows ↔ weight x = 2 := by
  simp [rows,full]

theorem census : rows.Nodup ∧ rows.length = 10 := by
  letI : DecidableEq (State 5) := fun x y =>
    if h : ∀ i, x i = y i then isTrue (funext h) else isFalse (fun eq => h (congrFun eq))
  decide

/-- Each step towards a target removes one step from the path back.
If the path is empty, wrap around using the known return. -/
private theorem backtrack {x : State 5} {n : Nat} (pos : 0 < n)
    (back : Nat.repeat F n x = x) (k : Nat) :
    ∃ j, j < n ∧ Nat.repeat F j (Nat.repeat F k x) = x := by
  induction k with
  | zero => exact ⟨0,pos,rfl⟩
  | succ k ih =>
    obtain ⟨j,lt,hit⟩ := ih
    rw [Nat.repeat.eq_2 F x k]
    cases j with
    | zero =>
      change Nat.repeat F k x = x at hit
      refine ⟨n-1,by omega,?_⟩
      rw [hit,← next,Nat.sub_add_cancel pos,back]
    | succ j => exact ⟨j,by omega,(next F j _).symm.trans hit⟩

/-- The time to reach the target may depend on the input. Even so,
all successful inputs must occur in one orbit of at most six rows. -/
theorem no_target (w : Word F) (t : State 5) :
    ¬ ∀ x, weight x = 2 → ∃ k, Nat.repeat F k x = t := by
  intro hits
  obtain ⟨n,pos,le,back⟩ := period w
  let orbit := (List.range n).map fun j => Nat.repeat F j t
  have sub : rows ⊆ orbit := by
    intro x hx
    have two := (mem_rows x).mp hx
    obtain ⟨k,rfl⟩ := hits x two
    obtain ⟨j,lt,hit⟩ := backtrack pos (back x two) k
    exact List.mem_map.mpr ⟨j,List.mem_range.mpr lt,hit⟩
  have bound := Windows.bound rows orbit [id] census.1 (by
    intro f hf
    rw [List.mem_singleton.mp hf]
    exact fun _ _ h => h) (fun _ hx => ⟨id,List.mem_cons_self,sub hx⟩)
  simp only [census.2,List.length_singleton,Nat.one_mul,orbit,List.length_map,
    List.length_range] at bound
  omega

#print axioms placement
#print axioms Word.of_placement
#print axioms recover
#print axioms balance
#print axioms decode
#print axioms contact
#print axioms lift
#print axioms period
#print axioms mem_rows
#print axioms census
#print axioms no_target
end OperationalNetwork.Inquiry.Lift
