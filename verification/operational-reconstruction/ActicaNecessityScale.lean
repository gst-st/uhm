import ActicaNecessityRelay
import ActicaAccessProbe
set_option autoImplicit false

/-! An amount is read after an uncontrolled subtraction strictly smaller
than u. Nominally c+u, the resulting signal can occupy (c,c+u]. No unit
or prior finite partition of the physical scale is assumed. -/
namespace UHM.Necessity
open StockScale
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
variable {X A I Y Q : Type} [Zero Q] [Add Q]

def Band (u c z : Q) := ¬ Fits z c ∧ Fits z (c+u)
def Limit (u b : Q) (n : Nat) := Fits (copies u n) b ∧ ¬ Fits (copies u (n+1)) b
def Admits (S : System X A I Y) (o : X) (u b : Q) :=
  ∃ c : List A → Q, (∀ p, Fits (c p + u) b) ∧
    ∃ D, Reliable S o (fun p => Band u (c p)) D

variable (s : Scale Q) {u b c z : Q} {n : Nat}
include s

/-- The half-open endpoint convention follows from the fault set. -/
theorem withdrawal : Band u c z ↔ ∃ r, ¬ Fits u r ∧ c+u = z+r := by
  constructor
  · rintro ⟨strict,r,e⟩
    refine ⟨r,?_,e⟩
    rintro ⟨a,h⟩
    exact strict ⟨a,s.cancel u _ _ (by rw [s.comm u c,e,h,s.comm u a,← s.assoc,s.comm u])⟩
  rintro ⟨r,small,e⟩
  refine ⟨?_,r,e⟩
  rintro ⟨a,rfl⟩
  have f := s.cancel z _ _ ((s.assoc z a u).symm.trans e)
  exact small ⟨a,f.symm.trans (s.comm _ _)⟩

theorem limit (pos : u ≠ 0) (b : Q) : ∃ n, Limit u b n := AccessProbe.boundary s u pos b

theorem high (c : Q) (pos : u ≠ 0) : Band u c (c+u) := by
  apply (withdrawal s).mpr
  refine ⟨0,?_,(s.rightEmpty _).symm⟩
  rintro ⟨r,e⟩
  exact s.positive pos r e.symm

theorem crosses (pos : u ≠ 0) (lim : Limit u b n) (top : Fits (c+u) b) :
    ∃ i, i < n ∧ Band u c (copies u (i+1)) := by
  obtain ⟨i,lo,stop⟩ := AccessProbe.boundary s u pos c
  have le : Fits (copies u (i+1)) (c+u) := by
    rw [copies,s.comm c u]
    exact s.add (s.refl _) lo
  refine ⟨i,?_,stop,le⟩
  apply Nat.lt_of_not_ge
  intro rev
  exact lim.2 (s.trans ((s.copies_order pos _ _).mpr (Nat.succ_le_succ rev)) (s.trans le top))

theorem marks (pos : u ≠ 0) (lim : Limit u b n)
    (f : List A → Q) (top : ∀ p, Fits (f p + u) b) :
    Hits (fun p => Band u (f p)) ((List.range n).map (fun i => copies u (i+1))) := by
  intro p
  obtain ⟨i,lt,h⟩ := crosses s pos lim (top p)
  exact ⟨_,List.mem_map.mpr ⟨i,List.mem_range.mpr lt,rfl⟩,h⟩

theorem disjoint (pos : u ≠ 0) {i j : Nat}
    (a : Band u (copies u i) z) (d : Band u (copies u j) z) : i = j := by
  have rule {k l : Nat} (p : Band u (copies u k) z) (q : Band u (copies u l) z) : l ≤ k := by
    apply Nat.le_of_not_gt
    intro lt
    apply q.1
    apply s.trans p.2
    rw [s.comm]
    exact (s.copies_order pos (k+1) l).mpr lt
  exact Nat.le_antisymm (rule d a) (rule a d)

variable {S : System X A I Y} {o : X}

theorem separated (pos : u ≠ 0) (lim : Limit u b n) (h : Admits S o u b)
    (ps : List (List A)) (nd : (ps.map (atWord S o)).Nodup) : ps.length ≤ n := by
  obtain ⟨f,top,_,r⟩ := h
  simpa only [List.length_map,List.length_range] using r.width (marks s pos lim f top) ps nd

theorem required (pos : u ≠ 0) (lim : Limit u b n) (h : Admits S o u b)
    (cs : List A) (menu : ∀ a, a ∈ cs) : Size S o n := by
  obtain ⟨f,top,_,r⟩ := h
  simpa only [List.length_map,List.length_range] using r.size (marks s pos lim f top) cs menu

/-- Every occupied physical value determines a unique class. A
realization can send the whole next band, with no hidden branch. -/
theorem implement (pos : u ≠ 0) (room : Fits (copies u n) b)
    (index : Reach S o → Nat) (bound : ∀ k, index k < n) (inj : Function.Injective index) :
    Admits S o u b := by
  let f := fun p => copies u (index (atWord S o p))
  let R := fun p => Band u (f p)
  have agree {p q} (ov : Touch R p q) : atWord S o p = atWord S o q := by
    obtain ⟨_,a,d⟩ := ov
    exact inj (disjoint s pos a d)
  refine ⟨f,?_,(feasible S o R).mpr ⟨fun p => ⟨_,high s (f p) pos⟩,?_,?_⟩⟩
  · intro p
    rw [s.comm]
    exact s.trans ((s.copies_order pos (_+1) n).mpr (bound (atWord S o p))) room
  · intro p q t i
    exact ((AccessProfile.same _ _ _ _).mp (agree t)) _ (.seed i)
  rintro z ⟨p,r⟩ a
  refine ⟨f (p++[a])+u,fun q k => ?_⟩
  have e : atWord S o (q++[a]) = atWord S o (p++[a]) :=
    congrArg (push S o a) (agree (p:=q) (q:=p) ⟨z,k,r⟩)
  change Band u (copies u (index (atWord S o (q++[a])))) _
  rw [e]
  exact high s _ pos

omit s in
theorem numbering [DecidableEq Y]
    (cs : List A) (menu : ∀ a, a ∈ cs) (is : List I) (tests : ∀ i, i ∈ is)
    (size : Size S o n) : ∃ f : Reach S o → Nat, (∀ x, f x < n) ∧ Function.Injective f := by
  obtain ⟨xs,rfl,h⟩ := size
  letI := AccessDecision.equality S o xs h cs menu is tests
  have idx (x : Reach S o) : xs.idxOf x < xs.length :=
    List.idxOf_lt_length_of_mem (Quotient.inductionOn x h)
  refine ⟨fun x => xs.idxOf x,idx,?_⟩
  intro x y e
  have a := List.getElem_idxOf (idx x)
  rw [← a]
  change xs.idxOf x = xs.idxOf y at e
  simp only [e,List.getElem_idxOf]

theorem sufficient [DecidableEq Y] (pos : u ≠ 0) (room : Fits (copies u n) b)
    (cs : List A) (menu : ∀ a, a ∈ cs) (is : List I) (tests : ∀ i, i ∈ is)
    (size : Size S o n) : Admits S o u b := by
  obtain ⟨f,lt,inj⟩ := numbering cs menu is tests size
  exact implement s pos room f lt inj

theorem capacity [DecidableEq Y] (pos : u ≠ 0) (lim : Limit u b n)
    (cs : List A) (menu : ∀ a, a ∈ cs) (is : List I) (tests : ∀ i, i ∈ is) :
    Admits S o u b ↔ Size S o n :=
  ⟨fun h => required s pos lim h cs menu,sufficient s pos lim.1 cs menu is tests⟩

end UHM.Necessity
