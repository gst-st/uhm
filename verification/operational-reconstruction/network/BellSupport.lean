import BellRouting
import SevenGap
set_option autoImplicit false

/-! Test every subprogram obtained by retaining named occurrences.
A report survives iff all of its required occurrences are retained.
Its support is unrestricted. Integer coefficients below can be signed
during inversion. Only nonnegative inventories realize actual reports. -/
namespace OperationalNetwork.Bell.Support
open WordResponse
variable {I A : Type} {q : List A → Int}

abbrev Mask (I : Type) := I → Bool
abbrev Plan (I A : Type) := List (I × List A)
abbrev Bill (I : Type) := List (List I × Int)

def run (f : Mask I) : Plan I A → List A
  | [] => []
  | (i,x) :: rest => if f i then x ++ run f rest else run f rest

def mass (f : Mask I) : Bill I → Int
  | [] => 0
  | (s,w) :: rest => (if s.all f then w else 0) + mass f rest

def Positive (c : Bill I) := ∀ s w, (s,w) ∈ c → 0 ≤ w

def Exact (q : List A → Int) (l : Plan I A) (c : Bill I) :=
  ∀ f, mass f c = q (run f l)

def links (q : List A → Int) (i : I) (x : List A) : Plan I A → Bill I
  | [] => []
  | (j,y) :: rest => ([i,j],effect q x y) :: links q i x rest

def expansion (q : List A → Int) : Plan I A → Bill I
  | [] => []
  | (i,x) :: rest => ([i],q x) :: (links q i x rest ++ expansion q rest)

private theorem join (f : Mask I) (l r : Bill I) :
    mass f (l ++ r) = mass f l + mass f r := by
  induction l with
  | nil => simp [mass]
  | cons a l ih => obtain ⟨s,w⟩ := a; rw [List.cons_append,mass,mass,ih,Int.add_assoc]

private theorem row (h : Routing q) (f : Mask I) (i : I) (x : List A) (l : Plan I A) :
    mass f (links q i x l) = if f i then effect q x (run f l) else 0 := by
  induction l with
  | nil => simp [mass,links,run,effect,h.blank]
  | cons p l ih =>
    obtain ⟨j,y⟩ := p
    cases a : f i <;> cases b : f j <;>
      simp [mass,links,run,ih,a,b,h.experiment.right]

theorem reconstruct (h : Routing q) (l : Plan I A) : Exact q l (expansion q l) := by
  intro f
  induction l with
  | nil => simp [expansion,mass,run,h.blank]
  | cons p l ih =>
    obtain ⟨i,x⟩ := p
    rw [expansion,mass,join,ih,row h,run]
    cases e : f i <;> simp [e,effect] <;> omega

def Active (allowed : List A → Prop) (l : Plan I A) :=
  ∀ i x, (i,x) ∈ l → allowed x

theorem supplies (h : Routing q) {allowed : List A → Prop}
    (compatible : ∀ x y, allowed x → allowed y → 0 ≤ effect q x y)
    {l : Plan I A} (ok : Active allowed l) : Positive (expansion q l) := by
  intro s w
  induction l with
  | nil => intro hl; exact False.elim (List.not_mem_nil hl)
  | cons p l ih =>
    obtain ⟨i,x⟩ := p
    have first := ok i x (.head _)
    have rest : Active allowed l := fun j y v => ok j y (List.mem_cons_of_mem _ v)
    intro entry
    rcases List.mem_cons.mp entry with u|v
    · rw [show w = q x from congrArg Prod.snd u]; exact h.count x
    rcases List.mem_append.mp v with u|v
    · clear ih ok entry v
      induction l with
      | nil => exact False.elim (List.not_mem_nil u)
      | cons a l ih =>
        obtain ⟨j,y⟩ := a
        rcases List.mem_cons.mp u with eq|m
        · have e : w = effect q x y := congrArg Prod.snd eq
          rw [e]; exact compatible x y first (rest _ _ (.head _))
        exact ih (fun k z m => rest k z (List.mem_cons_of_mem _ m)) m
    exact ih rest v

/-- Losing a row after a deletion can itself be counted on every
subprogram. Iterating this operation tests joint necessity. -/
def lost (g : Mask I) (c : Bill I) := c.filter fun a => !(a.1.all g)

private theorem both (s : List I) (f g : Mask I) :
    s.all (fun i => f i && g i) = (s.all f && s.all g) := by
  induction s with
  | nil => rfl
  | cons a s ih =>
    simp only [List.all_cons,ih]
    cases f a <;> cases g a <;> cases s.all f <;> cases s.all g <;> rfl

theorem difference (c : Bill I) (f g : Mask I) :
    mass f (lost g c) = mass f c - mass (fun i => f i && g i) c := by
  induction c with
  | nil => rfl
  | cons p c ih =>
    obtain ⟨s,w⟩ := p
    unfold lost at *
    rw [List.filter_cons,mass,mass,both]
    cases h : s.all g <;> simp [mass,ih] <;> omega

private theorem safe {c : Bill I} (h : Positive c) (g : Mask I) : Positive (lost g c) :=
  fun _ _ e => h _ _ (List.mem_filter.mp e).1

private theorem nonneg {c : Bill I} (h : Positive c) (f : Mask I) : 0 ≤ mass f c := by
  induction c with
  | nil => exact Int.le_refl _
  | cons p c ih =>
    obtain ⟨s,w⟩ := p
    rw [mass]
    apply Int.add_nonneg _ (ih fun a b m => h a b (List.mem_cons_of_mem _ m))
    split
    · exact h s w (.head _)
    exact Int.le_refl _

theorem criterion (h : Routing q) (allowed : List A → Prop) :
    (∀ l : Plan Nat A, Active allowed l → ∃ c, Positive c ∧ Exact q l c) ↔
    ∀ x y, allowed x → allowed y → 0 ≤ effect q x y := by
  constructor
  · intro all x y a b
    obtain ⟨c,p,e⟩ := all [(0,x),(1,y)] (by
      intro i z m
      simp only [List.mem_cons,List.not_mem_nil,or_false,Prod.mk.injEq] at m
      rcases m with ⟨_,rfl⟩|⟨_,rfl⟩
      · exact a
      exact b)
    have k := nonneg (safe (safe p (fun i => decide (i = 0))) (fun i => decide (i = 1))) (fun _ => true)
    unfold Exact at e
    simp only [difference,e] at k
    simp [run,h.blank,effect] at k ⊢
    omega
  exact fun comp l ok => ⟨_,supplies h comp ok,reconstruct h l⟩

variable [DecidableEq I]
def except (i : I) : Mask I := fun j => decide (j ≠ i)
def retain (i j k : I) (c : Bill I) :=
  lost (except k) (lost (except j) (lost (except i) c))

omit [DecidableEq I] in
private theorem pairOnly (l : Plan I A) (s : List I) (w : Int)
    (h : (s,w) ∈ expansion q l) : s.length ≤ 2 := by
  induction l with
  | nil => exact False.elim (List.not_mem_nil h)
  | cons p l ih =>
    obtain ⟨i,x⟩ := p
    rcases List.mem_cons.mp h with e|t
    · rw [show s = [i] from congrArg Prod.fst e]; exact Nat.le_succ _
    rcases List.mem_append.mp t with a|a
    · clear h t ih
      induction l with
      | nil => exact False.elim (List.not_mem_nil a)
      | cons b l ih =>
        obtain ⟨j,y⟩ := b
        rcases List.mem_cons.mp a with e|t
        · rw [show s = [i,j] from congrArg Prod.fst e]; exact Nat.le_refl _
        exact ih t
    exact ih a

theorem membership (s : List I) (w : Int) (i j k : I) (c : Bill I) :
    (s,w) ∈ retain i j k c ↔ (s,w) ∈ c ∧ i ∈ s ∧ j ∈ s ∧ k ∈ s := by
  have skip (a : I) : s.all (except a) = true ↔ a ∉ s := by
    rw [List.all_eq_true]
    constructor
    · exact fun h e => (of_decide_eq_true (h a e) : a ≠ a) rfl
    intro h b m
    exact decide_eq_true fun e => h (e ▸ m)
  have hit (a : I) : (!s.all (except a)) = true ↔ a ∈ s := by
    by_cases e : a ∈ s
    · have u : s.all (except a) ≠ true := fun v => (skip a).mp v e
      cases v : s.all (except a) <;> simp_all
    rw [(skip a).mpr e]; simp [e]
  simp only [retain,lost,List.mem_filter,hit,and_assoc]

theorem noTriple (h : Routing q) {c : Bill I} {l : Plan I A} (e : Exact q l c)
    {i j k : I} (ij : i ≠ j) (ik : i ≠ k) (jk : j ≠ k) (f : Mask I) :
    mass f (retain i j k c) = 0 := by
  have none : retain i j k (expansion q l) = [] := by
    cases he : retain i j k (expansion q l)
    · rfl
    rename_i a rest
    obtain ⟨s,w⟩ := a
    exfalso
    have mem : (s,w) ∈ retain i j k (expansion q l) := by rw [he]; exact .head _
    obtain ⟨a,b,d,t⟩ := (membership ..).mp mem
    have sub : [i,j,k] ⊆ s := by
      intro x m
      simp only [List.mem_cons,List.not_mem_nil,or_false] at m
      rcases m with rfl|rfl|rfl <;> assumption
    have nd : [i,j,k].Nodup := by simp [ij,ik,jk]
    have p : 3 ≤ s.length := ChangeSpectrum.Gap.subsetLength nd sub
    have v := pairOnly _ _ _ a
    exact (by decide : ¬ 3 ≤ 2) (Nat.le_trans p v)
  have other := reconstruct h l
  unfold Exact at e other
  have same : mass f (retain i j k c) = mass f (retain i j k (expansion q l)) := by
    simp only [retain,difference,e,other]
  rw [same,none]; rfl

omit [DecidableEq I] in
private theorem lower {c : Bill I} (h : Positive c) {s : List I} {w : Int}
    (m : (s,w) ∈ c) : w ≤ mass (fun _ => true) c := by
  induction c with
  | nil => exact False.elim (List.not_mem_nil m)
  | cons p c ih =>
    obtain ⟨t,v⟩ := p
    have tail : Positive c := fun a b k => h a b (List.mem_cons_of_mem _ k)
    have eq : t.all (fun _ => true) = true := List.all_eq_true.mpr fun _ _ => rfl
    rw [mass,eq,ite_eq_left rfl]
    rcases List.mem_cons.mp m with e|r
    · rw [show w = v from congrArg Prod.snd e]
      exact Int.le_add_of_nonneg_right (nonneg tail _)
    exact Int.le_trans (ih tail r) (Int.le_add_of_nonneg_left (h t v (.head _)))

/-- A single positively populated support cannot require three
distinct occurrences, even in the presence of other active commands. -/
theorem limit (h : Routing q) {c : Bill I} {l : Plan I A} (e : Exact q l c)
    (pos : Positive c) {s : List I} {w : Int} (listed : (s,w) ∈ c) (live : 0 < w)
    {i j k : I} (ij : i ≠ j) (ik : i ≠ k) (jk : j ≠ k) (u : i ∈ s) (v : j ∈ s) : k ∉ s := by
  intro t
  have use := lower (safe (safe (safe pos (except i)) (except j)) (except k))
    ((membership ..).mpr ⟨listed,u,v,t⟩)
  rw [show lost (except k) (lost (except j) (lost (except i) c)) = retain i j k c from rfl,
    noTriple h e ij ik jk] at use
  exact Int.not_lt_of_ge use live

theorem undoObstruction (h : Routing q) (allowed : List A → Prop)
    {x u : List A} (p : allowed x) (r : allowed u) (d : Undo q x u) (live : 0 < q x) :
    ¬(∀ l : Plan Nat A, Active allowed l → ∃ c, Positive c ∧ Exact q l c) := by
  intro exactAll
  have k := (criterion h allowed).mp exactAll x u p r
  have s := d [] []
  simp only [List.nil_append,List.append_nil,h.blank] at s
  unfold effect at k
  have t := h.count u
  omega

#print axioms limit
#print axioms noTriple
#print axioms undoObstruction
#print axioms reconstruct
#print axioms criterion
end OperationalNetwork.Bell.Support
