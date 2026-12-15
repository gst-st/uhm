import TwoExperiments
set_option autoImplicit false

/-! An arbitrary width panel factors through the six formal differences
from one reference. A kernel is recorded by a list of six-bit words.
The search below starts with zero and tests each remaining relation in
order. A new relation must bring its entire coset with it. -/
namespace OperationalNetwork.ChangeSpectrum.Seven

abbrev Tag := BitVec 6
def sites : List Tag := [0,1,2,4,8,16,32]
def edges : List Tag :=
  sites.flatMap fun a => (sites.filter fun b => a < b).map fun b => a ^^^ b
def allTags := (List.finRange 64).map fun i => @BitVec.ofFin 6 i
def options := allTags.filter fun t => t != 0 && !edges.contains t

def grow (h : List Tag) (x : Tag) := h ++ h.map (· ^^^ x)
def search (h : List Tag) : List Tag → List (List Tag)
  | [] => [h]
  | x :: xs =>
      let tail := search h xs
      if h.contains x then tail
      else if h.all (fun t => (x::xs).contains (t ^^^ x)) then
        search (grow h x) xs ++ tail
      else tail

def kernels := search [0] options

def changes := 0 :: edges
def same (h : List Tag) (x y : Tag) := h.contains (x ^^^ y)
def reps (h : List Tag) := changes.filter fun x =>
  !h.any fun t => x ^^^ t < x && changes.contains (x ^^^ t)
def lane (a : Tag) := sites.filter (· != a)
def enabled (h : List Tag) (a : Tag) :=
  let l := lane a
  let x := l.headD 0
  l.any fun y => y != x && l.all fun u => l.any fun v => same h (x ^^^ y) (u ^^^ v)
def settings (h : List Tag) := sites.filter (enabled h)

def pairTests := allTags.filter fun z => changes.any fun x => changes.contains (x ^^^ z)
def pattern (h : List Tag) := pairTests.filter h.contains
def summary (h : List Tag) := ((reps h).length, (settings h).length)
def spectrum : List (Nat × Nat) := [(8,7), (14,1), (16,0), (19,0), (22,0)]
def atlas := (kernels.map (fun h => (pattern h, summary h))).eraseDups


variable {n : Nat}

structure Linear (n : Nat) where
  f : Tag → BitVec n
  add : ∀ x y, f (x ^^^ y) = f x ^^^ f y

namespace Linear
variable (L : Linear n)

theorem zero : L.f 0 = 0 := by
  have e := L.add 0 0
  rw [BitVec.xor_self, BitVec.xor_self] at e
  exact e

theorem same_iff (x y : Tag) : L.f x = L.f y ↔ L.f (x ^^^ y) = 0 := by
  rw [L.add]
  exact ⟨fun h => by rw [h, BitVec.xor_self]; rfl,
    fun h => (BitVec.xor_left_inj _).mp (h.trans BitVec.xor_self.symm)⟩

def Represents (k : List Tag) := ∀ x, x ∈ k ↔ L.f x = 0

/-- Every possible relation has been included or is still in the queue. -/
private theorem find (xs : List Tag) (h : List Tag) (z : (0 : Tag) ∈ h)
    (yes : ∀ t ∈ h, L.f t = 0) (all : ∀ t, L.f t = 0 → t ∈ h ∨ t ∈ xs)
    (sum : ∀ u ∈ h, ∀ v ∈ h, u ^^^ v ∈ h) :
    ∃ k ∈ search h xs, L.Represents k := by
  induction xs generalizing h with
  | nil =>
    exact ⟨h, List.mem_singleton.mpr rfl,
      fun t => ⟨yes t, fun ht => (all t ht).resolve_right (List.not_mem_nil (a:=t))⟩⟩
  | cons x xs ih =>
    have skip (back : L.f x = 0 → x ∈ h) : ∃ k ∈ search h xs, L.Represents k := by
      apply ih h z yes _ sum
      intro t ht
      rcases all t ht with e | e
      · exact .inl e
      rcases List.mem_cons.mp e with rfl | e
      · exact .inl (back ht)
      exact .inr e
    rw [search]
    by_cases seen : h.contains x = true
    · rw [ite_eq_left seen]
      exact skip (fun _ => List.contains_iff_mem.mp seen)
    rw [ite_eq_right seen]
    by_cases hx : L.f x = 0
    · have ok : h.all (fun t => (x :: xs).contains (t ^^^ x)) = true := by
        apply List.all_eq_true.mpr
        intro t ht
        apply List.contains_iff_mem.mpr
        refine (all _ (by rw [L.add, yes _ ht, hx, BitVec.xor_self]; rfl)).resolve_left ?_
        intro ht'
        have inH := sum t ht _ ht'
        rw [← BitVec.xor_assoc, BitVec.xor_self, BitVec.zero_xor] at inH
        exact seen (List.contains_iff_mem.mpr inH)
      rw [ite_eq_left ok]
      have ing {v} (hv : v ∈ h) : v ^^^ x ∈ grow h x :=
        List.mem_append.mpr (.inr (List.mem_map.mpr ⟨_, hv, rfl⟩))
      have old {v} (hv : v ∈ h) : v ∈ grow h x := List.mem_append.mpr (.inl hv)
      have stable : ∀ u ∈ grow h x, ∀ v ∈ grow h x, u ^^^ v ∈ grow h x := by
        intro u hu v hv
        simp only [grow, List.mem_append, List.mem_map] at hu hv
        rcases hu with hu|⟨u,hu,rfl⟩ <;> rcases hv with hv|⟨v,hv,rfl⟩
        · exact old (sum u hu v hv)
        · rw [← BitVec.xor_assoc]; exact ing (sum u hu v hv)
        · rw [BitVec.xor_assoc, BitVec.xor_comm x, ← BitVec.xor_assoc]
          exact ing (sum u hu v hv)
        · rw [BitVec.xor_comm v, ← BitVec.xor_assoc, BitVec.xor_assoc u x,
            BitVec.xor_self, BitVec.xor_zero]
          exact old (sum u hu v hv)
      have complete : ∀ t, L.f t = 0 → t ∈ grow h x ∨ t ∈ xs := by
        intro t ht
        rcases all t ht with e | e
        · exact .inl (old e)
        rcases List.mem_cons.mp e with rfl|e
        · exact .inl (by simpa using ing z)
        exact .inr e
      have good : ∀ t ∈ grow h x, L.f t = 0 := by
        intro t ht
        simp only [grow,List.mem_append,List.mem_map] at ht
        rcases ht with e|⟨u,hu,rfl⟩
        · exact yes t e
        rw [L.add, yes _ hu, hx, BitVec.xor_self]; rfl
      obtain ⟨k,hk,p⟩ := ih _ (old z) good complete stable
      exact ⟨k,List.mem_append.mpr (.inl hk),p⟩
    · obtain ⟨k,hk,p⟩ := skip (fun e => False.elim (hx e))
      refine ⟨k,?_,p⟩
      split
      · exact List.mem_append.mpr (.inr hk)
      exact hk

def Separates : Prop := ∀ a ∈ sites, ∀ b ∈ sites, L.f a = L.f b → a = b

theorem enumerate (sep : L.Separates) : ∃ k ∈ kernels, L.Represents k := by
  apply L.find options [0] (by simp)
  · simpa using L.zero
  · intro x hx
    by_cases e : x = 0
    · exact .inl (List.mem_singleton.mpr e)
    refine .inr (List.mem_filter.mpr ⟨List.mem_map.mpr ⟨x.toFin,List.mem_finRange _,rfl⟩,?_⟩)
    have nx : x ∉ edges := by
      intro h
      obtain ⟨a,ha,h⟩ := List.mem_flatMap.mp h
      obtain ⟨b,hb,rfl⟩ := List.mem_map.mp h
      obtain ⟨inB,lt⟩ := List.mem_filter.mp hb
      have eq := sep a ha b inB ((L.same_iff _ _).mpr hx)
      exact (Nat.ne_of_lt (show a.toNat < b.toNat from of_decide_eq_true lt))
        (congrArg BitVec.toNat eq)
    have nz : x ≠ 0#6 := e
    simp [nz, nx]
  · simp

end Linear

/-- Package seven distinct measured records in any order, without
imposing linearity on the measurements. Only formal differences extend
linearly, by adding the selected columns. -/
structure Panel (A : Support n) where
  origin : BitVec n
  L : Linear n
  sep : L.Separates
  image : ∀ x, A x = true ↔ ∃ a ∈ sites, x = origin ^^^ L.f a

private def pick (b : Bool) (v : BitVec n) := if b then v else 0
private theorem pickXor (b c : Bool) (v : BitVec n) :
    pick (b ^^ c) v = pick b v ^^^ pick c v := by
  cases b <;> cases c <;> simp [pick]

def extend (a b c d e f : BitVec n) : Linear n where
  f x := pick (x.getLsbD 0) a ^^^ pick (x.getLsbD 1) b ^^^ pick (x.getLsbD 2) c ^^^
    pick (x.getLsbD 3) d ^^^ pick (x.getLsbD 4) e ^^^ pick (x.getLsbD 5) f
  add x y := by
    simp only [BitVec.getLsbD_xor, pickXor]
    ac_rfl

theorem panelExists {A : Support n} (ha : size A = 7) : Nonempty (Panel A) := by
  have len := (census A).trans ha
  generalize rl : roster A = l at len
  obtain ⟨u,a,b,c,d,e,f,rfl⟩ : ∃ u a b c d e f, l = [u,a,b,c,d,e,f] := by
    have uncons {s : List (BitVec n)} {m : Nat} (h : s.length = m+1) :
        ∃ a t, s = a :: t ∧ t.length = m := by
      cases s with
      | nil => exact False.elim (Nat.noConfusion h)
      | cons x t => exact ⟨x,t,rfl,Nat.succ.inj h⟩
    obtain ⟨u,t,rfl,h0⟩ := uncons len
    obtain ⟨a,t,rfl,h1⟩ := uncons h0
    obtain ⟨b,t,rfl,h2⟩ := uncons h1
    obtain ⟨c,t,rfl,h3⟩ := uncons h2
    obtain ⟨d,t,rfl,h4⟩ := uncons h3
    obtain ⟨e,t,rfl,h5⟩ := uncons h4
    obtain ⟨f,rfl⟩ := List.length_eq_one_iff.mp h5
    exact ⟨_,_,_,_,_,_,_,rfl⟩
  let L := extend (u ^^^ a) (u ^^^ b) (u ^^^ c) (u ^^^ d) (u ^^^ e) (u ^^^ f)
  have eq : sites.map (fun t => u ^^^ L.f t) = roster A := by
    rw [rl]
    simp only [sites, List.map_cons, List.map_nil]
    simp [L,extend,pick,BitVec.getLsbD,Nat.testBit, ← BitVec.xor_assoc]
  refine ⟨u,L,?_,?_⟩
  · intro x hx y hy h
    have nod := listedOnce A
    rw [← eq] at nod
    have back {α β : Type} {l : List α} {g : α → β} (nd : (l.map g).Nodup)
        {i j} (hi : i ∈ l) (hj : j ∈ l) (he : g i = g j) : i = j := by
      induction l with
      | nil => simp at hi
      | cons k l ih =>
        obtain ⟨hn,d⟩ := List.nodup_cons.mp nd
        rcases List.mem_cons.mp hi with rfl|h1 <;> rcases List.mem_cons.mp hj with rfl|h2
        · rfl
        · exact False.elim (hn (List.mem_map.mpr ⟨j,h2,he.symm⟩))
        · exact False.elim (hn (List.mem_map.mpr ⟨i,h1,he⟩))
        exact ih d h1 h2
    exact back nod hx hy (congrArg (u ^^^ ·) h)
  · intro x
    rw [← listed_iff, ← eq,List.mem_map]
    exact ⟨fun ⟨i,hi,he⟩ => ⟨i,hi,he.symm⟩, fun ⟨i,hi,he⟩ => ⟨i,hi,he.symm⟩⟩


end OperationalNetwork.ChangeSpectrum.Seven
