import InquiryMedium
import InquiryAlphabet
set_option autoImplicit false

/-! Recognize the entire local experiment directly on a finite table.
This also covers alphabets that do not generate separate pure exchanges.
Require all 32 local preparations. A missing pattern cannot count as a pass.
The chosen experiment is specified, its sites and words are searched. -/
namespace OperationalNetwork.Inquiry.Discovery
open Cuts CarrierLoop Medium
variable {X A B V : Type}

def put [DecidableEq V] (p : Sites V) (f : Row → Row) (u : V → Bool) (i : V) :=
  let z := f (row p u)
  if i = p.a then z.1 else if i = p.b then z.2.1 else if i = p.c then z.2.2.1
  else if i = p.d then z.2.2.2.1 else if i = p.e then z.2.2.2.2 else u i

theorem put_row [DecidableEq V] (p : Sites V) (f : Row → Row) (u : V → Bool) :
    row p (put p f u) = f (row p u) := by
  have nd := p.separate
  simp [List.nodup_cons] at nd
  simp [row,put,Ne.symm nd.1.1,Ne.symm nd.1.2.1,Ne.symm nd.1.2.2.1,
    Ne.symm nd.1.2.2.2,Ne.symm nd.2.1.1,Ne.symm nd.2.1.2.1,Ne.symm nd.2.1.2.2,
    Ne.symm nd.2.2.1.1,Ne.symm nd.2.2.1.2,Ne.symm nd.2.2.2]

theorem put_out [DecidableEq V] (p : Sites V) (f : Row → Row) :
    Preserves p (put p f) := by
  intro u i miss
  simp [names5] at miss
  simp [put,miss]

variable (s : Survey X A) (op : B → X → X)
theorem exact_effect (p : Sites s.Port) (f : Row → Row) (w : List B) :
    Access.realizes s op (put p f) w ↔ Acts s op p w f := by
  constructor
  · intro h x
    rw [h,put_row]
    exact ⟨rfl,put_out p f _⟩
  intro h x
  have agree := (h x).1.trans (put_row p f (s.code x)).symm
  funext i
  rcases Decidable.em (i ∈ names5 p) with hit|miss
  · simp only [names5,List.mem_cons,List.not_mem_nil,or_false] at hit
    simp only [row,Prod.mk.injEq] at agree
    rcases hit with rfl|rfl|rfl|rfl|rfl
    · exact agree.1
    · exact agree.2.1
    · exact agree.2.2.1
    · exact agree.2.2.2.1
    · exact agree.2.2.2.2
  exact ((h x).2 i miss).trans (put_out p f _ i miss).symm

def exposed (p : Sites s.Port) := rows.all fun z => s.points.any fun x => row p (s.code x) == z

theorem exposed_iff (p : Sites s.Port) :
    exposed s p = true ↔ ∀ z, ∃ x, row p (s.code x) = z := by
  simp only [exposed,List.all_eq_true,List.any_eq_true,beq_iff_eq,s.allPoints,true_and,covers,
    forall_const]

def placements : List (Sites s.Port) :=
  let xs := s.ports.eraseDups
  xs.flatMap fun a => xs.flatMap fun b => xs.flatMap fun c => xs.flatMap fun d =>
    xs.filterMap fun e => if nd : [a,b,c,d,e].Nodup then some ⟨a,b,c,d,e,nd⟩ else none

theorem complete (p : Sites s.Port) : p ∈ placements s := by
  have hit (i : s.Port) : i ∈ s.ports.eraseDups := List.mem_eraseDups.mpr (List.mem_attach _ _)
  obtain ⟨a,b,c,d,e,nd⟩ := p
  simp only [placements,List.mem_flatMap,List.mem_filterMap]
  exact ⟨a, hit _, b, hit _, c, hit _, d, hit _, e, hit _, dite_eq_left nd⟩

variable [DecidableEq X] (letters : List B)

abbrev Witness (V B : Type) := Sites V × List B × List B
def candidate (p : Sites s.Port) : Option (Witness s.Port B) := do
  guard (exposed s p)
  let u ← Access.plan s op letters (put p step)
  let v ← Access.plan s op letters (put p rotate)
  return (p,u,v)

def discover := (placements s).findSome? (candidate s op letters)
def Works (p : Sites s.Port) (u v : List B) :=
  (∀ z, ∃ x, row p (s.code x) = z) ∧ Acts s op p u step ∧ Acts s op p v rotate

theorem sound (all : ∀ b, b ∈ letters) {p : Sites s.Port} {u v : List B}
    (hit : discover s op letters = some (p,u,v)) :
    Works s op p u v ∧
    (∀ w, Acts s op p w step → u.length ≤ w.length) ∧
    (∀ w, Acts s op p w rotate → v.length ≤ w.length) := by
  obtain ⟨_,q,_,_,yes,_⟩ := List.findSome?_eq_some_iff.mp hit
  unfold candidate at yes
  cases e : exposed s q with
  | false => rw [e] at yes; contradiction
  | true =>
    cases a : Access.plan s op letters (put q step) with
    | none => simp [e,a] at yes
    | some i =>
      cases b : Access.plan s op letters (put q rotate) with
      | none => simp [e,a,b] at yes
      | some j =>
        simp [e,a,b] at yes
        obtain ⟨rfl,rfl,rfl⟩ := yes
        have tick := Access.optimal s op letters _ all a
        have rot := Access.optimal s op letters _ all b
        exact ⟨⟨(exposed_iff _ _).mp e,(exact_effect _ _ _ _ _).mp tick.1,
          (exact_effect _ _ _ _ _).mp rot.1⟩,
          fun w h => tick.2 w ((exact_effect _ _ _ _ _).mpr h),
          fun w h => rot.2 w ((exact_effect _ _ _ _ _).mpr h)⟩

theorem criterion (all : ∀ b, b ∈ letters) :
    (discover s op letters).isSome = true ↔ ∃ p u v, Works s op p u v := by
  constructor
  · rintro h
    obtain ⟨⟨p,u,v⟩,hit⟩ := Option.isSome_iff_exists.mp h
    exact ⟨p,u,v,(sound s op letters all hit).1⟩
  rintro ⟨p,u,v,h,i,j⟩
  cases eq : discover s op letters with
  | some => rfl
  | none =>
    have miss := List.findSome?_eq_none_iff.mp eq p (complete s p)
    have e := (exposed_iff s p).mpr h
    obtain ⟨x,hx⟩ := Option.isSome_iff_exists.mp
      ((Access.plan_iff s op letters _ all).mpr ⟨u,(exact_effect s op p step u).mpr i⟩)
    obtain ⟨y,hy⟩ := Option.isSome_iff_exists.mp
      ((Access.plan_iff s op letters _ all).mpr ⟨v,(exact_effect s op p rotate v).mpr j⟩)
    simp [candidate,e,hx,hy,guard] at miss

open Alphabet
variable {K : Type} (t : Table X K) (base : X) (ok : t.connected? = true)

def execute (b : {a // a ∈ t.executors}) := t.step b.val
private theorem lookup {Y : Type} (f : X → Y) {xs : List X} {x : X} (h : x ∈ xs) :
    (xs.map (fun i => (i,f i))).lookup x = some (f x) := by
  induction xs with
  | nil => cases h
  | cons i xs ih =>
    rw [List.map_cons,List.lookup_cons]
    by_cases eq : x = i
    · simp [eq]
    rw [show (x == i) = false from Bool.eq_false_iff.mpr (fun e => eq (eq_of_beq e))]
    exact ih ((List.mem_cons.mp h).resolve_left eq)

/-- Materialize a matrix before forming the lookup closure. Caching only a
partially applied function can recompute the whole table at every call. -/
private structure Matrix (r : Survey X A) where
  data : List (X × List (X × Nat))
  exactAt : ∀ x y, ((data.lookup x).bind (List.lookup y)) = some (r.d x y)

@[noinline] private def store (r : Survey X A) : Matrix r := by
  let line := fun x => r.points.map (fun y => (y,r.d x y))
  refine ⟨r.points.map fun x => (x,line x),?_⟩
  intro x y
  rw [lookup line (r.allPoints x),Option.bind_some]
  exact lookup (r.d x) (r.allPoints y)

private def Matrix.atPoint {r : Survey X A} (m : Matrix r) (x y : X) :=
  ((m.data.lookup x).bind (List.lookup y)).get (by rw [m.exactAt]; rfl)

private theorem matrix_eq (r : Survey X A) (m : Matrix r) : m.atPoint = r.d :=
  funext fun x => funext fun y => Option.get_of_eq_some _ (m.exactAt x y)

def cached (r : Survey X A) : Survey X A :=
  let m := store r
  { r with
    d := m.atPoint
    zero := by rw [matrix_eq]; exact r.zero
    bound := by rw [matrix_eq]; exact r.bound
    descent := by rw [matrix_eq]; exact r.descent }

theorem cache_exact (r : Survey X A) : cached r = r := by
  unfold cached
  simp only [matrix_eq]

def fromTable := discover (cached (t.survey base ok)) (execute t) t.executors.attach

theorem exact_table :
    (fromTable t base ok).isSome = true ↔
      ∃ p u v, Works (t.survey base ok) (execute t) p u v :=
  by
    unfold fromTable
    rw [cache_exact]
    exact criterion _ _ _ (List.mem_attach _)

#print axioms sound
#print axioms exact_table
end OperationalNetwork.Inquiry.Discovery
