import ActicaPredictCover
import ActicaPredictEntry
set_option autoImplicit false

/-! A receiver has access to the current physical carrier only. It may
be nondeterministic. All allowed outcomes of an intervention must work,
and the absence of any outcome is a failed test. No horizon is specified. -/
namespace UHM.Necessity
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X A I Y Z : Type}

structure Device (Z A I Y : Type) where
  read : I → Z → Y → Prop
  next : A → Z → Z → Prop

variable (S : System X A I Y) (o : X) (R : List A → Z → Prop)

structure Reliable (D : Device Z A I Y) : Prop where
  present : ∀ p, ∃ z, R p z
  answer : ∀ p z, R p z → ∀ i,
    (∃ y, D.read i z y) ∧ ∀ y, D.read i z y → S.read i (run S p o) = y
  act : ∀ p z, R p z → ∀ a,
    (∃ t, D.next a z t) ∧ ∀ t, D.next a z t → R (p++[a]) t

def Touch (p q : List A) := ∃ z, R p z ∧ R q z
def Hits (marks : List Z) := ∀ p, ∃ z ∈ marks, R p z
def Size (n : Nat) := ∃ xs : List (Reach S o), xs.length = n ∧ AccessProfile.Covers S o xs

variable {S o R} {D : Device Z A I Y} {p q : List A}

theorem Reliable.advance (h : Reliable S o R D) (u : Touch R p q) (a : A) :
    Touch R (p++[a]) (q++[a]) := by
  obtain ⟨z,m,k⟩ := u
  obtain ⟨⟨t,e⟩,f⟩ := h.act p z m a
  exact ⟨t,f t e,(h.act q z k a).2 t e⟩

theorem Reliable.travel (h : Reliable S o R D) (u : Touch R p q) (w : List A) :
    Touch R (p++w) (q++w) := by
  induction w generalizing p q with
  | nil => simpa only [List.append_nil] using u
  | cons a w ih =>
    simpa only [List.append_assoc,List.cons_append,List.nil_append] using ih (h.advance u a)

theorem Reliable.same (h : Reliable S o R D) (u : Touch R p q) :
    atWord S o p = atWord S o q := by
  rw [AccessProfile.same,equivalent_iff_all_words]
  intro i w
  obtain ⟨z,m,k⟩ := h.travel u w
  obtain ⟨⟨y,a⟩,f⟩ := h.answer _ z m i
  rw [← append,← append]
  exact (f y a).trans ((h.answer _ z k i).2 y a).symm

/-- Exact local test for a specified family of physical uncertainty sets.
Pairwise overlap of the possible successors need not provide a single
successor compatible with *all* histories sharing this carrier. -/
theorem feasible (S : System X A I Y) (o : X) (R : List A → Z → Prop) :
    (∃ D, Reliable S o R D) ↔
      (∀ p, ∃ z, R p z) ∧
      (∀ p q, Touch R p q → ∀ i, S.read i (run S p o) = S.read i (run S q o)) ∧
      ∀ z, (∃ p, R p z) → ∀ a, ∃ t, ∀ q, R q z → R (q++[a]) t := by
  constructor
  · rintro ⟨D,h⟩
    refine ⟨h.present,fun p q e i => ((AccessProfile.same _ _ _ _).mp (h.same e)) _ (.seed i),?_⟩
    rintro z ⟨p,m⟩ a
    obtain ⟨t,k⟩ := (h.act _ _ m a).1
    exact ⟨t,fun q r => (h.act q z r a).2 _ k⟩
  rintro ⟨present,read,next⟩
  let D : Device Z A I Y :=
    ⟨fun i z y => ∃ p, R p z ∧ S.read i (run S p o) = y,
     fun a z t => ∀ q, R q z → R (q++[a]) t⟩
  refine ⟨D,present,?_,fun p z m a => ⟨next z ⟨p,m⟩ a,fun _ k => k p m⟩⟩
  intro p z m i
  refine ⟨⟨_,p,m,rfl⟩,?_⟩
  rintro _ ⟨q,u,rfl⟩
  exact read p q ⟨z,m,u⟩ i

/-- One inhabited carrier defines a singleton predicate on the quotient.
Unused marks define the empty predicate. No history selection is needed. -/
def label (S : System X A I Y) (o : X) (R : List A → Z → Prop)
    (z : Z) (k : Reach S o) := ∃ p, R p z ∧ atWord S o p = k

def row (S : System X A I Y) (o : X) (p : List A) (k : Reach S o) := atWord S o p = k

theorem apart (S : System X A I Y) (o : X) (p q : List A) (e : row S o p = row S o q) :
    atWord S o p = atWord S o q := by
  change row S o p (atWord S o q)
  rw [e]
  rfl

variable {marks : List Z}

theorem Reliable.labels (h : Reliable S o R D) (hit : Hits R marks) (p : List A) :
    row S o p ∈ marks.map (label S o R) := by
  obtain ⟨z,m,a⟩ := hit p
  refine List.mem_map.mpr ⟨z,m,?_⟩
  funext k
  apply propext
  exact ⟨fun ⟨q,b,e⟩ => (h.same (p:=p) (q:=q) ⟨z,a,b⟩).trans e,fun e => ⟨p,a,e⟩⟩

theorem Reliable.width (h : Reliable S o R D) (hit : Hits R marks) (ps : List (List A))
    (nd : (ps.map (atWord S o)).Nodup) : ps.length ≤ marks.length := by
  simpa only [List.length_map] using PredictCover.width S o (row S o) (apart S o)
    _ (h.labels hit) ps nd

theorem Reliable.size (h : Reliable S o R D) (hit : Hits R marks) (cs : List A)
    (menu : ∀ a, a ∈ cs) : Size S o marks.length := by
  unfold Size
  simpa only [List.length_map] using PredictCover.list S o (row S o) (apart S o)
    _ (h.labels hit) cs menu

end UHM.Necessity
