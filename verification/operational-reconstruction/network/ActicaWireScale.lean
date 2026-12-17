import ActicaSignal
import ActicaTriangle
set_option autoImplicit false

/-! Contacts are subsets of recipients. A letter sends one arbitrary
action to every recipient in the contact. Repeated commutators can
shrink its support while preserving a live action at the target. -/
namespace OperationalNetwork.Actica.Wire
variable {K P I : Type}

def wiring (G : Arena K) (C : P → I → Bool) (p : P × K) (i : I) :=
  if C p.1 i then p.2 else G.e

def Covered (C : P → I → Bool) := ∀ i, ∃ p, C p i = true

def Separated (C : P → I → Bool) := ∀ i j, i = j ∨ ∃ p, C p i ≠ C p j

def comm [DecidableEq K] (G : Arena K) (x y : K) :=
  G.mul (G.mul (G.mul x y) (G.rev x)) (G.rev y)

/-- A nonempty family of nonidentity actions can survive one more
commutator, with the second action chosen from the current first. -/
structure Persistent [DecidableEq K] (G : Arena K) (live : K → Prop) : Prop where
  seed : ∃ x, live x
  active : ∀ x, live x → x ≠ G.e
  next : ∀ x, live x → ∃ y, live (comm G x y)

theorem separatedIff [DecidableEq I] (C : P → I → Bool) :
    Separated C ↔ ∀ i j, i ≠ j → ∃ p, C p i ≠ C p j := by
  constructor
  · exact fun sep i j ne => (sep i j).resolve_left ne
  intro h i j
  by_cases e : i = j
  · exact .inl e
  exact .inr (h i j e)

section
variable (G : Arena K) (port : P → I → K)

private theorem foldPattern (w : List P) (v : I → K) (i : I) :
    w.foldl (fun v p => send G port p v) v i = G.mul (v i) (pattern G port w i) := by
  induction w generalizing v with
  | nil => exact (G.right (v i)).symm
  | cons p w ih =>
    unfold pattern
    rw [List.foldl_cons, List.foldl_cons, ih, ih (send G port p (origin G))]
    simp [send,origin,G.left,G.assoc]

theorem patternAppend (w u : List P) (i : I) :
    pattern G port (w ++ u) i = G.mul (pattern G port w i) (pattern G port u i) := by
  unfold pattern
  rw [List.foldl_append]
  exact foldPattern G port u _ i

theorem patternCons (p : P) (w : List P) (i : I) :
    pattern G port (p :: w) i = G.mul (port p i) (pattern G port w i) := by
  have h := patternAppend G port [p] w i
  simpa [pattern,origin,send,G.left] using h
end

variable {G : Arena K} {C : P → I → Bool}

private theorem signatures (G : Arena K) (C : P → I → Bool) (w : List (P × K)) (i j : I) :
    (pattern G (wiring G C) w i = G.e ∨ ∃ p, C p i = true) ∧
    (pattern G (wiring G C) w i = pattern G (wiring G C) w j ∨ ∃ p, C p i ≠ C p j) := by
  induction w with
  | nil => exact ⟨.inl rfl,.inl rfl⟩
  | cons a w ih =>
    rw [patternCons,patternCons]
    constructor
    · rcases ih.1 with e|hit
      · by_cases h : C a.1 i = true
        · exact .inr ⟨_,h⟩
        exact .inl (by simp [wiring,h,e,G.left])
      exact .inr hit
    rcases ih.2 with e|diff
    · by_cases h : C a.1 i = C a.1 j
      · exact .inl (by rw [e]; simp [wiring,h])
      exact .inr ⟨_,h⟩
    exact .inr diff

/-- A successful word witnesses coverage. It cannot distinguish two
recipients with identical contact signatures. -/
theorem wiringNecessary (full : Full G (wiring G C)) : Covered C ∧ Separated C := by
  constructor
  · intro i
    obtain ⟨w,h⟩ := full i
    exact (signatures G C w i i).1.resolve_left ((h i).mpr rfl)
  intro i j
  obtain ⟨w,h⟩ := full i
  rcases (signatures G C w i j).2 with eq|diff
  · exact .inl ((h j).mp (eq ▸ (h i).mpr rfl)).symm
  exact .inr diff

variable [DecidableEq K]

def reverseWord (G : Arena K) (w : List (P × K)) :=
  w.reverse.map fun p => (p.1,G.rev p.2)

theorem patternReverse (G : Arena K) (C : P → I → Bool) (w : List (P × K)) (i : I) :
    pattern G (wiring G C) (reverseWord G w) i = G.rev (pattern G (wiring G C) w i) := by
  have one : G.e = G.rev G.e := G.unique (G.left G.e)
  induction w with
  | nil => exact one
  | cons p w ih =>
    have letter : wiring G C (p.1,G.rev p.2) i = G.rev (wiring G C p i) := by
      simp only [wiring]
      split
      · rfl
      exact one
    have eq : reverseWord G (p::w) = reverseWord G w ++ [(p.1,G.rev p.2)] := by
      simp [reverseWord]
    rw [eq,patternAppend,ih,patternCons,letter,patternCons,G.backward]
    exact congrArg (G.mul _) (G.right _)

def commWord (G : Arena K) (w u : List (P × K)) :=
  w ++ u ++ reverseWord G w ++ reverseWord G u

theorem patternComm (G : Arena K) (C : P → I → Bool) (w u : List (P × K)) (i : I) :
    pattern G (wiring G C) (commWord G w u) i =
      comm G (pattern G (wiring G C) w i) (pattern G (wiring G C) u i) := by
  simp only [commWord,patternAppend,patternReverse,comm]

private theorem commLeft (G : Arena K) (y : K) : comm G G.e y = G.e := by
  rw [comm,G.left,← G.unique (G.left G.e),G.right,G.redo]

private theorem commRight (G : Arena K) (x : K) : comm G x G.e = G.e := by
  rw [comm,G.right,G.redo,← G.unique (G.left G.e),G.right]

/-- A distinguishing contact may have the wrong orientation. In
that case start with a contact at i and cancel its effect at j. -/
theorem twoSite (G : Arena K) (cover : Covered C) (i j : I)
    (diff : ∃ q, C q i ≠ C q j) (y : K) :
    ∃ u, pattern G (wiring G C) u i = y ∧ pattern G (wiring G C) u j = G.e := by
  obtain ⟨q,d⟩ := diff
  by_cases qi : C q i = true
  · have qj : C q j ≠ true := fun h => d (qi.trans h.symm)
    exact ⟨[(q,y)],by simp [pattern,send,origin,wiring,qi,G.left],
      by simp [pattern,send,origin,wiring,qj,G.left]⟩
  obtain ⟨p,pi⟩ := cover i
  by_cases pj : C p j = true
  · have qj : C q j = true := by
      cases h : C q j with
      | true => rfl
      | false => exact False.elim (d (by simpa [h] using qi))
    exact ⟨[(p,y),(q,G.rev y)],by simp [pattern,send,origin,wiring,pi,qi,G.left,G.right],
      by simp [pattern,send,origin,wiring,pj,qj,G.left,G.redo]⟩
  exact ⟨[(p,y)],by simp [pattern,send,origin,wiring,pi,G.left],
    by simp [pattern,send,origin,wiring,pj,G.left]⟩

variable {live : K → Prop}

/-- After processing a finite list, the target is live and every
other recipient on that list is silent. Repetitions are harmless. -/
theorem isolate (keep : Persistent G live) (cover : Covered C) (sep : Separated C)
    (i : I) (sites : List I) :
    ∃ w, live (pattern G (wiring G C) w i) ∧
      ∀ j ∈ sites, j ≠ i → pattern G (wiring G C) w j = G.e := by
  induction sites with
  | nil =>
    obtain ⟨x,hx⟩ := keep.seed
    obtain ⟨p,hp⟩ := cover i
    exact ⟨[(p,x)],by simpa [pattern,send,origin,wiring,hp,G.left] using hx,by simp⟩
  | cons j sites ih =>
    obtain ⟨w,hw,off⟩ := ih
    rcases sep i j with rfl | diff
    · refine ⟨w,hw,?_⟩
      intro k m ne
      exact off k ((List.mem_cons.mp m).resolve_left ne) ne
    obtain ⟨y,hy⟩ := keep.next _ hw
    obtain ⟨u,ui,uj⟩ := twoSite G cover i j diff y
    refine ⟨commWord G w u,?_,?_⟩
    · rwa [patternComm,ui]
    intro k m ne
    rw [patternComm]
    rcases List.mem_cons.mp m with rfl | later
    · rw [uj,commRight]
    rw [off k later ne,commLeft]

/-- Exact criterion for any finite set of recipients. Neither the
number of available contacts nor the overlap of their supports is bounded. -/
theorem scaleIff (keep : Persistent G live) (C : P → I → Bool)
    (sites : List I) (all : ∀ i, i ∈ sites) :
    Full G (wiring G C) ↔ Covered C ∧ Separated C := by
  refine ⟨wiringNecessary,?_⟩
  rintro ⟨cover,sep⟩ i
  obtain ⟨w,hw,off⟩ := isolate keep cover sep i sites
  refine ⟨w,?_⟩
  intro j
  constructor
  · intro active
    rcases sep j i with e|⟨p,d⟩
    · exact e
    exact False.elim (active (off j (all j) (fun e => d (by rw [e]))))
  rintro rfl
  exact keep.active _ hw

theorem scaleDistinctIff [DecidableEq I] (keep : Persistent G live) (C : P → I → Bool)
    (sites : List I) (all : ∀ i, i ∈ sites) :
    Full G (wiring G C) ↔
      (∀ i, ∃ p, C p i = true) ∧ (∀ i j, i ≠ j → ∃ p, C p i ≠ C p j) := by
  rw [scaleIff keep C sites all,separatedIff]
  exact Iff.rfl

def rotation (x : Triangle.A) := x = (false,1) ∨ x = (false,2)

/-- The two nontrivial rotations alternate under commutation with
the fixed reflection through vertex zero. -/
theorem s3Flip :
    comm Triangle.G (false,1) (true,0) = (false,2) ∧
    comm Triangle.G (false,2) (true,0) = (false,1) := by decide

theorem s3Persistent : Persistent Triangle.G rotation where
  seed := ⟨(false,1),.inl rfl⟩
  active := by
    rintro x (rfl|rfl) <;> decide
  next := by
    rintro x (rfl|rfl)
    · exact ⟨(true,0),.inr s3Flip.1⟩
    · exact ⟨(true,0),.inl s3Flip.2⟩

theorem s3ScaleIff (C : P → I → Bool) (sites : List I) (all : ∀ i, i ∈ sites) :
    Full Triangle.G (wiring Triangle.G C) ↔ Covered C ∧ Separated C :=
  scaleIff s3Persistent C sites all

#print axioms separatedIff
#print axioms patternAppend
#print axioms patternCons
#print axioms wiringNecessary
#print axioms patternReverse
#print axioms patternComm
#print axioms twoSite
#print axioms isolate
#print axioms scaleIff
#print axioms scaleDistinctIff
#print axioms s3Flip
#print axioms s3Persistent
#print axioms s3ScaleIff

end OperationalNetwork.Actica.Wire
