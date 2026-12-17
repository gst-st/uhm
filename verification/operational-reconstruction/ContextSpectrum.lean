import ContextLaw
set_option autoImplicit false
/-! Predict the entire labelled pair partition after appending actual
one-step readings. Only the omissions matter, even if the total
actions resolve them differently. -/
namespace UHM.ContextSpectrum

open MathFoundations.Autogeny.ActionObservation
open OperationalNetwork.ChangeSpectrum OperationalNetwork.ChangeSpectrum.Seven
open UHM.ContextLaw
universe u v w
variable {S : Type u} {A : Type v} {O : Type w} {n k : Nat}
    {m : System S A O Bool} {p : S → BitVec n} {B : Support n} {C : Support k}

-- A tag is a formal even sum relative to the reference site 0.
def supportOf (z : Tag) :=
  let xs := sites.filter fun i => (i &&& z) != 0
  if xs.length % 2 == 1 then 0 :: xs else xs

def four (z : Tag) : Prop :=
  match supportOf z with
  | [i,j,r,s] => i ∈ sites ∧ j ∈ sites ∧ r ∈ sites ∧ s ∈ sites ∧
    i ≠ j ∧ i ≠ r ∧ i ≠ s ∧ j ≠ r ∧ j ≠ s ∧ r ≠ s ∧ z = (i ^^^ j) ^^^ (r ^^^ s)
  | _ => False

private instance (z : Tag) : Decidable (four z) := by
  unfold four
  split <;> infer_instance

private theorem shape4 : ∀ z ∈ pairTests, z ≠ 0 → z ∉ edges → four z := by decide +kernel

def kept (marks : List Tag) (z : Tag) :=
  (supportOf z).all fun i => !marks.contains i

def prediction (s marks : List Tag) := s.filter (kept marks)

/-- The zero tag contributes one in addition to the four-site relations. -/
def outcomes : List (Nat × Nat × Nat) :=
  [(8,8,7),(4,14,1),(3,16,0),(2,19,0),(1,22,0)]

set_option maxRecDepth 4096
set_option maxHeartbeats 8000000

theorem sizeRule : ∀ c ∈ censusData, (c.1.length,c.2) ∈ outcomes := by decide +kernel

-- In the complete chart exactly three complementary triples contain a
-- specified point, and exactly one contains two different points.
def pencil (s : List Tag) := ∀ i ∈ sites, (prediction s [i]).length = 4 ∧
    ∀ j ∈ sites, j ≠ i → (prediction s [i,j]).length = 2

private instance (s : List Tag) : Decidable (pencil s) := by unfold pencil; infer_instance

theorem lines : ∀ c ∈ censusData, c.2.1 = 8 → pencil c.1 := by decide +kernel

variable (P : Panel B) (Q : Panel C) (x : Tag → S) (marks : List Tag) (cmd : Tag → A)

/-- A joint record keeps the original reading and the full post-action
reading for each selected command. This interface permits any reordering
of bits. It only compares differences within each alphabet. -/
def Joint (m : System S A O Bool) (p : S → BitVec n) :=
  ∀ i ∈ sites, ∀ j ∈ sites, ∀ r ∈ sites, ∀ s ∈ sites,
    (Q.record i ^^^ Q.record j = Q.record r ^^^ Q.record s ↔
      (p (x i) ^^^ p (x j) = p (x r) ^^^ p (x s)) ∧
      ∀ a ∈ marks, p (m.step (cmd a) (x i)) ^^^ p (m.step (cmd a) (x j)) =
        p (m.step (cmd a) (x r)) ^^^ p (m.step (cmd a) (x s)))

private theorem appendEq {a b : BitVec k} {c d : BitVec n} :
    a ++ c = b ++ d ↔ a = b ∧ c = d := by
  constructor
  · intro e
    have left := congrArg (fun t : BitVec (k+n) => t.extractLsb' n k) e
    have right := congrArg (fun t : BitVec (k+n) => t.extractLsb' 0 n) e
    rw [BitVec.extractLsb'_append_eq_left,BitVec.extractLsb'_append_eq_left] at left
    rw [BitVec.extractLsb'_append_eq_right,BitVec.extractLsb'_append_eq_right] at right
    exact ⟨left,right⟩
  · rintro ⟨rfl,rfl⟩
    rfl

/-- Extend a labelled panel by any additional vector of readings.
Labels, including the reference, are retained. -/
private theorem appendPanel (g : Tag → BitVec n) :
    ∃ D : Support (k+n), ∃ R : Panel D, ∀ i ∈ sites, R.record i = Q.record i ++ g i := by
  let v (t : Tag) := g 0 ^^^ g t
  let G := extend (v 1) (v 2) (v 4) (v 8) (v 16) (v 32)
  have back : ∀ i ∈ sites, g 0 ^^^ G.f i = g i := by
    intro i hi
    simp [sites] at hi
    rcases hi with rfl|rfl|rfl|rfl|rfl|rfl|rfl
    · change g 0 ^^^ G.f 0 = g 0
      rw [G.zero,show (0 : BitVec n) = 0#n from rfl,BitVec.xor_zero]
    · change g 0 ^^^ (v 1 ^^^ 0#n ^^^ 0#n ^^^ 0#n ^^^ 0#n ^^^ 0#n) = g 1
      simp [v,← BitVec.xor_assoc]
    · change g 0 ^^^ (0#n ^^^ v 2 ^^^ 0#n ^^^ 0#n ^^^ 0#n ^^^ 0#n) = g 2
      simp [v,← BitVec.xor_assoc]
    · change g 0 ^^^ (0#n ^^^ 0#n ^^^ v 4 ^^^ 0#n ^^^ 0#n ^^^ 0#n) = g 4
      simp [v,← BitVec.xor_assoc]
    · change g 0 ^^^ (0#n ^^^ 0#n ^^^ 0#n ^^^ v 8 ^^^ 0#n ^^^ 0#n) = g 8
      simp [v,← BitVec.xor_assoc]
    · change g 0 ^^^ (0#n ^^^ 0#n ^^^ 0#n ^^^ 0#n ^^^ v 16 ^^^ 0#n) = g 16
      simp [v,← BitVec.xor_assoc]
    · change g 0 ^^^ (0#n ^^^ 0#n ^^^ 0#n ^^^ 0#n ^^^ 0#n ^^^ v 32) = g 32
      simp [v,← BitVec.xor_assoc]
  let L : Linear (k+n) := {
    f := fun i => Q.L.f i ++ G.f i
    add := fun i j => by rw [Q.L.add,G.add,BitVec.xor_append] }
  let origin := Q.origin ++ g 0
  let D : Support (k+n) := fun z => sites.any fun i => z == origin ^^^ L.f i
  have sep : L.Separates := fun i hi j hj e => Q.sep i hi j hj (appendEq.mp e).1
  have image : ∀ z, D z = true ↔ ∃ i ∈ sites, z = origin ^^^ L.f i := by
    intro z
    simp only [D,List.any_eq_true,beq_iff_eq]
  refine ⟨D,⟨origin,L,sep,image⟩,fun i hi => ?_⟩
  change (Q.origin ++ g 0) ^^^ (Q.L.f i ++ G.f i) = _
  rw [BitVec.xor_append,back i hi]
  rfl

theorem jointExists (m : System S A O Bool) (p : S → BitVec n)
    (xs : ∀ i ∈ sites, p (x i) = P.record i) :
    ∃ l, ∃ D : Support l, ∃ R : Panel D, Joint R x marks cmd m p := by
  induction marks with
  | nil =>
    refine ⟨n,B,P,?_⟩
    intro i hi j hj r hr s hs
    simp [xs i hi,xs j hj,xs r hr,xs s hs]
  | cons a rest ih =>
    obtain ⟨l,D,R,joint⟩ := ih
    obtain ⟨E,V,read⟩ := appendPanel R (fun i => p (m.step (cmd a) (x i)))
    refine ⟨l+n,E,V,?_⟩
    intro i hi j hj r hr s hs
    rw [read i hi,read j hj,read r hr,read s hs,BitVec.xor_append,BitVec.xor_append,
      appendEq,joint i hi j hj r hr s hs]
    simp only [List.forall_mem_cons,and_assoc]
    exact and_congr_right (fun _ => and_comm)

private theorem noEdge {z : Tag} (hz : z ∈ edges) : P.L.f z ≠ 0 := by
  obtain ⟨i,hi,h⟩ := List.mem_flatMap.mp hz
  obtain ⟨j,hj,rfl⟩ := List.mem_map.mp h
  obtain ⟨hj,lt⟩ := List.mem_filter.mp hj
  intro zero
  have eq := P.sep i hi j hj ((P.L.same_iff _ _).mpr zero)
  subst j
  simp at lt

theorem predict (h : ActicaLimits.Panel m p B)
    (xs : ∀ i ∈ sites, p (x i) = P.record i)
    (sub : marks ⊆ sites)
    (test : ∀ i ∈ marks, ActicaLimits.Trial m p (P.record i) (cmd i))
    (read : Joint Q x marks cmd m p) :
    signature Q.L = prediction (signature P.L) marks := by
  unfold signature prediction
  rw [List.filter_filter]
  apply List.filter_congr
  intro z hz
  apply Bool.eq_iff_iff.mpr
  simp only [Bool.and_eq_true,beq_iff_eq]
  by_cases zero : z = 0
  · subst z
    exact ⟨fun _ => ⟨by rfl,P.L.zero⟩,fun _ => Q.L.zero⟩
  by_cases edge : z ∈ edges
  · exact ⟨fun bad => False.elim (noEdge Q edge bad),fun bad => False.elim (noEdge P edge bad.2)⟩
  have valid := shape4 z hz zero edge
  unfold four at valid
  split at valid
  next i j r s supp =>
    obtain ⟨hi,hj,hr,hs,ij,ir,is',jr,js,rs,ez⟩ := valid
    have inj {u v} (hu : u ∈ sites) (hv : v ∈ sites) (e : P.record u = P.record v) : u = v :=
      P.sep _ hu _ hv ((BitVec.xor_right_inj P.origin).mp e)
    have ne {u v} (hu : u ∈ sites) (hv : v ∈ sites) (uv : u ≠ v) : p (x u) ≠ p (x v) := by
      rw [xs u hu,xs v hv]
      exact fun bad => uv (inj hu hv bad)
    have q := read i hi j hj r hr s hs
    rw [Q.pair,Q.pair,Q.L.same_iff,← ez] at q
    have e : p (x i) ^^^ p (x j) = p (x r) ^^^ p (x s) ↔ P.L.f z = 0 := by
      rw [xs i hi,xs j hj,xs r hr,xs s hs,P.pair,P.pair,P.L.same_iff,← ez]
    have keep : kept marks z = true ↔ i ∉ marks ∧ j ∉ marks ∧ r ∉ marks ∧ s ∉ marks := by
      simp [kept,supp]
    rw [and_comm,q,← e,keep]
    apply and_congr_right
    intro eq
    have iff (a) (ha : a ∈ marks) := collisionAfter h (test a ha)
      (ne hi hj ij) (ne hi hr ir) (ne hi hs is') (ne hj hr jr) (ne hj hs js) (ne hr hs rs) eq
    constructor
    · intro keptAll
      exact ⟨fun a => ((iff i a).mp (keptAll i a)).1 (xs _ hi),
        fun a => ((iff j a).mp (keptAll j a)).2.1 (xs _ hj),
        fun a => ((iff r a).mp (keptAll r a)).2.2.1 (xs _ hr),
        fun a => ((iff s a).mp (keptAll s a)).2.2.2 (xs _ hs)⟩
    · rintro ⟨mi,mj,mr,ms⟩ a ha
      apply (iff a ha).mpr
      rw [xs i hi,xs j hj,xs r hr,xs s hs]
      exact ⟨fun h => mi (inj hi (sub ha) h ▸ ha),fun h => mj (inj hj (sub ha) h ▸ ha),
        fun h => mr (inj hr (sub ha) h ▸ ha),fun h => ms (inj hs (sub ha) h ▸ ha)⟩
  next => contradiction

theorem forecast (h : ActicaLimits.Panel m p B)
    (xs : ∀ i ∈ sites, p (x i) = P.record i)
    (sub : marks ⊆ sites)
    (test : ∀ i ∈ marks, ActicaLimits.Trial m p (P.record i) (cmd i))
    (read : Joint Q x marks cmd m p) :
    ∃ es, Exclusions C es ∧
      ((prediction (signature P.L) marks).length,size (reports C),es.length) ∈ outcomes := by
  obtain ⟨k,_,rep⟩ := Q.L.enumerate Q.sep
  have ex : Exclusions C _ := Q.exclusions rep
  have entry := classify Q (complete C) ex
  rw [tabulated] at entry
  rw [← predict P Q x marks cmd h xs sub test read]
  exact ⟨_,ex,sizeRule _ entry⟩

private theorem shorter (s : List Tag) {a b : List Tag} (h : a ⊆ b) :
    (prediction s b).length ≤ (prediction s a).length := by
  have sub (z) (hb : kept b z = true) : kept a z = true := by
    simp [kept] at hb ⊢
    exact fun i hi ha => hb i hi (h ha)
  have both : prediction s b = (prediction s a).filter (kept b) := by
    unfold prediction
    rw [List.filter_filter]
    apply List.filter_congr
    intro z _
    exact Bool.eq_iff_iff.mpr (by rw [Bool.and_eq_true]; exact ⟨fun e => ⟨e,sub z e⟩,And.left⟩)
  rw [both]
  exact List.length_filter_le _ _

private theorem neverThree {s : List Tag} (len : s.length = 8) (pen : pencil s)
    (sub : marks ⊆ sites) : (prediction s marks).length ≠ 3 := by
  cases marks with
  | nil =>
    have e : prediction s [] = s := by simp [prediction,kept]
    rw [e,len]
    decide
  | cons i rest =>
    have hi : i ∈ sites := sub (show i ∈ i :: rest from List.mem_cons_self)
    by_cases more : rest.any (· != i) = true
    · obtain ⟨j,hj,diff⟩ := List.any_eq_true.mp more
      have pair : [i,j] ⊆ i :: rest := by
        intro z hz
        simp at hz
        rcases hz with rfl|rfl
        · exact List.mem_cons_self
        · exact List.mem_cons_of_mem _ hj
      have le := shorter s pair
      rw [(pen i hi).2 j (sub (List.mem_cons_of_mem _ hj)) (by simpa using diff)] at le
      omega
    · have same : i :: rest ⊆ [i] := by
        intro z hz
        rcases List.mem_cons.mp hz with rfl|hz
        · exact List.mem_cons_self
        by_cases eq : z = i
        · simp [eq]
        exact False.elim (more (List.any_eq_true.mpr ⟨_,hz,by simp [eq]⟩))
      have le := shorter s same
      rw [(pen i hi).1] at le
      omega

/-- A falsifier. Sixteen is realizable on seven sites in general but
cannot arise from this experiment, regardless of the excluded replies. -/
theorem noSixteen (h : ActicaLimits.Panel m p B)
    (xs : ∀ i ∈ sites, p (x i) = P.record i)
    (sub : marks ⊆ sites)
    (test : ∀ i ∈ marks, ActicaLimits.Trial m p (P.record i) (cmd i))
    (read : Joint Q x marks cmd m p)
    (full : size (reports B) = 8) : size (reports C) ≠ 16 := by
  obtain ⟨k,_,rep⟩ := P.L.enumerate P.sep
  have ex : Exclusions B _ := P.exclusions rep
  have entry := classify P (complete B) ex
  rw [tabulated,full] at entry
  have len := sizeRule _ entry
  simp [outcomes] at len
  have pen := lines _ entry rfl
  intro bad
  obtain ⟨es,_,eq⟩ := forecast P Q x marks cmd h xs sub test read
  rw [bad] at eq
  simp [outcomes] at eq
  exact neverThree marks len.1 pen sub eq.1

/-- The two-reading prediction, including existence of an actual packed
panel and the impossibility of any active row on that panel. -/
theorem twoReadings (h : ActicaLimits.Panel m p B)
    (xs : ∀ i ∈ sites, p (x i) = P.record i)
    {a b : Tag} (ha : a ∈ sites) (hb : b ∈ sites) (ne : b ≠ a)
    (test : ∀ i ∈ [a,b], ActicaLimits.Trial m p (P.record i) (cmd i))
    (full : size (reports B) = 8) :
    (∃ l, ∃ D : Support l, ∃ R : Panel D, Joint R x [a,b] cmd m p) ∧
    (∀ l, ∀ D : Support l, ∀ R : Panel D, Joint R x [a,b] cmd m p →
      size (reports D) = 19 ∧ ∀ z, D z = true → ∀ r, ¬ Row D z r) := by
  refine ⟨jointExists P x [a,b] cmd m p xs,?_⟩
  intro l D R read
  obtain ⟨_,_,rep⟩ := P.L.enumerate P.sep
  have ex : Exclusions B _ := P.exclusions rep
  have entry := classify P (complete B) ex
  rw [tabulated,full] at entry
  have len := ((lines _ entry rfl) a ha).2 b hb ne
  have sub : [a,b] ⊆ sites := by
    intro z hz
    simp at hz
    rcases hz with rfl|rfl <;> assumption
  obtain ⟨es,ok,res⟩ := forecast P R x [a,b] cmd h xs sub test read
  rw [len] at res
  simp [outcomes] at res
  refine ⟨res.1,?_⟩
  intro z hz r row
  have hit : z ∈ es := (ok.2 z).mpr ⟨hz,_,row⟩
  rw [res.2] at hit
  exact List.not_mem_nil hit

open Lean Elab Command in
run_cmd
  for decl in [``sizeRule, ``lines, ``forecast, ``noSixteen, ``twoReadings] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms forecast
#print axioms noSixteen
#print axioms twoReadings
end UHM.ContextSpectrum
