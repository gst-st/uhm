import InquiryRotor
import InquiryLineage
set_option autoImplicit false

/-! A shared clock is not a source of phase alignment. Compute the
whole orbit of words and the price of aligning arbitrary offsets. -/
namespace OperationalNetwork.Inquiry.Collision.Synchrony
open Port Frame

def code (p : Port) (x : Bool) : Raw :=
  unpack (if x then hole p else mark c)

theorem prepared (x : Bool) : code b x = (x,false,true) := by cases x <;> rfl
theorem copied (x : Bool) : code c x = (x,x,!x) := by cases x <;> rfl

def advance (xs : List Raw) := xs.map (run drift)
def wait (xs : List Raw) : Nat → List Raw
  | 0 => xs
  | n+1 => advance (wait xs n)

theorem motion (p : Port) (xs : List Bool) :
    advance (xs.map (code p)) = xs.map (code (turn.atPort p)) := by
  have move : (run drift) ∘ (code p) = code (turn.atPort p) := by
    funext x
    cases x <;> cases p <;> rfl
  rw [advance,List.map_map,move]

theorem clock (xs : List Raw) : advance (advance (advance xs)) = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    change run drift (run drift (run drift x)) :: advance (advance (advance xs)) = x::xs
    rw [reset,ih]

/-- No choice of initial phase is built into the input. A word has a
common preparation time precisely if its initial cells are in the same
phase at all the one bits and the static code at all the zero bits. -/
theorem formation (xs : List Raw) (w : List Bool) :
    (∃ n, wait xs n = w.map (code b)) ↔ ∃ p, xs = w.map (code p) := by
  constructor
  · rintro ⟨n,h⟩
    have reach (p : Port) (e : wait xs n = w.map (code p)) : ∃ j, xs = w.map (code j) := by
      clear h
      induction n generalizing p with
      | zero => exact ⟨p,e⟩
      | succ n ih =>
        refine ih (turn.atPort (turn.atPort p)) ?_
        rw [← motion,← motion,← e,wait,clock]
    exact reach b h
  rintro ⟨p,rfl⟩
  cases p with
  | a => exact ⟨1,motion a w⟩
  | b => exact ⟨0,rfl⟩
  | c => exact ⟨2,by rw [wait,wait,wait,motion,motion]; rfl⟩

theorem orbit (w : List Bool) :
    let q := w.map (code b)
    wait q 1 = w.map (code c) ∧ wait q 3 = q :=
  ⟨motion b w,clock _⟩

/-- A separate interaction can couple a phase to a side register.
All entries denote one vacancy each. The leading phase is preserved. -/
def add (p q : Port) : Port :=
  match p with
  | a => q
  | b => turn.atPort q
  | c => turn.atPort (turn.atPort q)

def sub (p q : Port) : Port :=
  match p with
  | a => q
  | b => turn.atPort (turn.atPort q)
  | c => turn.atPort q

def align (p : Port) (x : List Port × List Port) : List Port × List Port :=
  (x.2.map (add p),x.1.map (sub p))

theorem involution (p : Port) (x : List Port × List Port) :
    align p (align p x) = x := by
  have u : add p ∘ sub p = id := by funext i; cases p <;> cases i <;> rfl
  have v : sub p ∘ add p = id := by funext i; cases p <;> cases i <;> rfl
  simp [align,List.map_map,u,v]

theorem lock (p : Port) (s : List Port) :
    align p (s,List.replicate s.length a) =
      (List.replicate s.length p,s.map (sub p)) := by
  have h : add p a = p := by cases p <;> rfl
  simp [align,h]

/-- All phase lists of length k as actual addresses, without repeats. -/
def patterns (k : Nat) := Lineage.paths (List.replicate k [a,b,c])

theorem enumeration (k : Nat) : (patterns k).Nodup ∧ (patterns k).length = 3^k ∧
    ∀ s : List Port, s ∈ patterns k ↔ s.length = k := by
  refine ⟨Lineage.paths_nodup (fun u hu => ?_),?_,?_⟩
  · rw [(List.mem_replicate.mp hu).2]; decide
  · have h := Lineage.size_replicate 1 k [a,b,c]
    rw [Lineage.size_eq,Nat.one_mul,Nat.one_mul] at h
    rw [patterns,Lineage.paths_length,h]; rfl
  induction k with
  | zero => simp [patterns,Lineage.paths]
  | succ k ih =>
    intro s
    rw [patterns,List.replicate_succ]
    cases s with
    | nil =>
      change [] ∈ ([a,b,c].flatMap fun j => (patterns k).map (List.cons j)) ↔ 0 = k+1
      constructor
      · intro h
        obtain ⟨_,_,mem⟩ := List.mem_flatMap.mp h
        obtain ⟨_,_,e⟩ := List.mem_map.mp mem
        contradiction
      intro h
      contradiction
    | cons q qs =>
      rw [Lineage.mem_paths]
      change q ∈ [a,b,c] ∧ qs ∈ patterns k ↔ _
      rw [ih]
      cases q <;> simp

/-- For a fixed leader and identical remaining visible outputs, every
initial offset list must survive in a different residual state. -/
theorem cost {D : Type} (p : Port) (k : Nat) (emit : List Port → List Port × D)
    (inj : ∀ u ∈ patterns k, ∀ v ∈ patterns k, emit u = emit v → u = v)
    (common : ∀ u ∈ patterns k, (emit u).1 = List.replicate k p) :
    ∃ states : List D, states.Nodup ∧ states.length = 3^k ∧
      ∀ t ∈ states, ∃ u ∈ patterns k, t = (emit u).2 := by
  let d := fun u => (emit u).2
  refine ⟨(patterns k).map d,?_,by rw [List.length_map,(enumeration k).2.1],?_⟩
  · apply List.pairwise_map.mpr
    exact (enumeration k).1.imp_of_mem fun {u v} hu hv ne eq =>
      ne (inj u hu v hv (Prod.ext ((common u hu).trans (common v hv).symm) eq))
  intro t h
  obtain ⟨u,hu,rfl⟩ := List.mem_map.mp h
  exact ⟨u,hu,rfl⟩

#print axioms formation
#print axioms orbit
#print axioms lock
#print axioms involution
#print axioms enumeration
#print axioms cost
end OperationalNetwork.Inquiry.Collision.Synchrony
