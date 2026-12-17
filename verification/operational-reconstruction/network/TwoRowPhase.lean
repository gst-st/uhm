import TwoExperiments
import PhaseSelection
set_option autoImplicit false
/-! Recover the chart before assuming that the observed changes close.
Only accessible rectangles are tested. The upper bound needs no zero
input or zero output. The calibrated signal test uses zero changes. -/
namespace OperationalNetwork.ChangeSpectrum.Phase
variable {n : Nat} {A D : Support n} {f : Signs n}
variable {x y z w a b m : BitVec n}

/-- The four input addresses and both output addresses are measured
changes. The increment itself must also be measurable. -/
def Available (D : Support n) (p r h : BitVec n) : Prop :=
  D p ∧ D r ∧ D h ∧ D (p ^^^ h) ∧ D (r ^^^ h) ∧ D (p ^^^ r) ∧ D (p ^^^ r ^^^ h)

def Interior (p r h : BitVec n) : Prop :=
  p ≠ 0#n ∧ r ≠ 0#n ∧ h ≠ 0#n ∧ p ^^^ h ≠ 0#n ∧ r ^^^ h ≠ 0#n ∧
    p ^^^ r ≠ 0#n ∧ p ^^^ r ^^^ h ≠ 0#n

def passes (f : Signs n) (p r h : BitVec n) :=
  Visible (f p r) (f (p ^^^ h) (r ^^^ h)) (f p (r ^^^ h)) (f (p ^^^ h) r)

def InteriorTest (D : Support n) (f : Signs n) :=
  ∀ p r h, Available D p r h → Interior p r h → passes f p r h

def AvailableTest (D : Support n) (f : Signs n) :=
  ∀ p r h, Available D p r h → h ≠ 0#n → passes f p r h

def MeasuredSignal (D : Support n) (f : Signs n) :=
  ∃ p q r, D p ∧ D q ∧ D r ∧ D (p ^^^ q) ∧ D (q ^^^ r) ∧ D (p ^^^ q ^^^ r) ∧
    defect (calibrate f) p q r = true

namespace Certificate
abbrev T := BitVec 4
abbrev Rect := T × T × T
abbrev Cell := T × T

-- The rectangle test does not depend on the order within either pair.
private def orient (t : Rect) : Rect :=
  let (p,r,h) := t
  (min p (p ^^^ h), min r (r ^^^ h), h)

-- The seven rectangles used to obtain a defect on a free triple.
private def triple (x y z : T) : List Rect :=
  [(x,y,x ^^^ z), (0,x ^^^ y,z), (0,y ^^^ z,x),
   (x ^^^ y,x ^^^ y,x ^^^ y ^^^ z), (y,y,y ^^^ z), (0,0,x ^^^ y), (0,0,y)]

-- Sum the five reassociations, cancel repeated tests, then translate
-- the first inputs by x+z. All inputs and outputs now avoid zero.
private def tests (x y z w : T) :=
  let raw := (triple x y z ++ triple y z w ++ triple (x ^^^ y) z w ++
    triple x (y ^^^ z) w ++ triple x y (z ^^^ w)).map orient
  (raw.eraseDups.filter (fun t => raw.count t % 2 == 1)).map
    (fun t => (t.1 ^^^ x ^^^ z,t.2))

def rectangles := tests 1 2 4 8
def cells (t : Rect) : List Cell :=
  let (p,r,h) := t
  [(p,r),(p ^^^ h,r ^^^ h),(p,r ^^^ h),(p ^^^ h,r)]

private instance (p r h : T) : Decidable (Interior p r h) := by
  unfold Interior; infer_instance

-- Only the soundness direction is needed. Keep the replay constructive
-- by moving a witnessed occurrence to the front one swap at a time.
private theorem front {a : Cell} {l : List Cell} (mem : a ∈ l) : l.Perm (a :: l.erase a) := by
  induction l with
  | nil => contradiction
  | cons b t ih =>
    by_cases eq : a = b
    · subst b
      rw [List.erase_cons_head]
    · have rest := (List.mem_cons.mp mem).resolve_left eq
      rw [List.erase_cons_tail (by simpa using Ne.symm eq)]
      exact ((ih rest).cons b).trans (List.Perm.swap _ _ _)

private theorem perm {l r : List Cell} (ok : l.isPerm r = true) : l.Perm r := by
  induction l generalizing r with
  | nil => cases r <;> simp_all [List.isPerm]
  | cons a t ih =>
    rw [List.isPerm,Bool.and_eq_true,List.contains_iff_mem] at ok
    exact ((ih ok.2).cons a).trans (front ok.1).symm

set_option maxRecDepth 4096 in
set_option maxHeartbeats 2000000 in
theorem certificate :
    rectangles.length = 15 ∧
    (∀ t ∈ rectangles, Interior t.1 t.2.1 t.2.2) ∧
    let l := rectangles.flatMap cells
    l.eraseDups.length = 30 ∧ l.isPerm (l.eraseDups ++ l.eraseDups) = true := by decide +kernel

private def parity (f : Signs 4) : List Cell → Bool
  | [] => false
  | (p,r)::l => f p r ^^ parity f l

private theorem same (g : Signs 4) {s t : List Cell} (h : s.Perm t) :
    parity g s = parity g t := by
  induction h with
  | nil => rfl
  | cons a _ ih => cases a; simp only [parity,ih]
  | swap a b l => cases a; cases b; simp only [parity,Bool.xor_left_comm]
  | trans _ _ a b => exact a.trans b

private theorem join (g : Signs 4) (s t : List Cell) :
    parity g (s ++ t) = (parity g s ^^ parity g t) := by
  induction s with
  | nil => simp [parity]
  | cons a _ ih => cases a; simp only [List.cons_append,parity,ih,Bool.xor_assoc]

private def odd : Nat → Bool
  | 0 => false
  | k+1 => !(odd k)

private theorem count (g : Signs 4) (rs : List Rect)
    (pass : ∀ t ∈ rs, passes g t.1 t.2.1 t.2.2) :
    parity g (rs.flatMap cells) = odd rs.length := by
  induction rs with
  | nil => rfl
  | cons t l ih =>
    have one := (visible_iff _ _ _ _).mp (pass t List.mem_cons_self)
    have v : parity g (cells t) = true := by
      simpa only [parity,cells,Bool.xor_false,Bool.xor_assoc] using one
    rw [List.flatMap_cons,join,v,ih (fun t ht => pass t (List.mem_cons_of_mem _ ht)),
      List.length_cons,Bool.true_xor,odd]

/-- No sign table passes the fifteen interior tests. This uses neither
a choice of phases at zero nor any operation at the omitted profile. -/
theorem obstruction (g : Signs 4)
    (pass : ∀ p r h, Interior p r h → passes g p r h) : False := by
  obtain ⟨len,inside,_,check⟩ := certificate
  have yes := count g rectangles (fun t ht => pass _ _ _ (inside t ht))
  rw [len,same g (perm check),join,Bool.xor_self] at yes
  contradiction
end Certificate

private def part (b : Bool) (t : BitVec n) := if b then t else 0#n

private def first (x y : BitVec n) (i : BitVec 4) :=
  part (i.getLsbD 0) x ^^^ part (i.getLsbD 1) y

private def embed (x y z w : BitVec n) (i : BitVec 4) :=
  first x y i ^^^ (part (i.getLsbD 2) z ^^^ part (i.getLsbD 3) w)

private theorem embedAdd (x y z w : BitVec n) (i j : BitVec 4) :
    embed x y z w (i ^^^ j) = embed x y z w i ^^^ embed x y z w j := by
  have mix (a b : Bool) (u : BitVec n) : part (a ^^ b) u = part a u ^^^ part b u := by
    cases a <;> cases b <;> simp [part]
  simp only [embed,first,BitVec.getLsbD_xor,mix]
  ac_rfl

structure Pair (A : Support n) (m x y : BitVec n) : Prop where
  nx : x ≠ 0#n
  ny : y ≠ 0#n
  ne : x ≠ y
  px : Period A m x
  py : Period A m y

private theorem idle : Period A m 0#n := by intro a ha; rwa [BitVec.xor_zero]

private theorem Pair.period (P : Pair A m x y) (i : BitVec 4) :
    Period A m (first x y i) := by
  unfold first part
  split <;> split <;> try simp only [BitVec.xor_zero,BitVec.zero_xor]
  · intro a ha; rw [← BitVec.xor_assoc]; exact P.py _ (P.px _ ha)
  · exact P.px
  · exact P.py
  · exact idle

private theorem hit {r : BitVec n} (t : Period A m r) : member A m r := by
  have e := t 0#n (.inl rfl)
  rwa [BitVec.zero_xor] at e

/-- A difference of completed members is measured even if one member
is the hole. Translate both members off the hole by a common period. -/
private theorem Pair.measured (P : Pair A m x y) (law : Complete A D)
    {u v} (hu : member A m u) (hv : member A m v) : D (u ^^^ v) := by
  have witness : ∃ t, Period A m t ∧ u ≠ t ∧ v ≠ t := by
    by_cases ux : u = x
    · subst u
      by_cases vy : v = y
      · exact ⟨_,idle,P.nx,by rw [vy]; exact P.ny⟩
      exact ⟨_,P.py,P.ne,vy⟩
    by_cases vx : v = x
    · subst v
      by_cases uy : u = y
      · exact ⟨_,idle,by rw [uy]; exact P.ny,P.nx⟩
      exact ⟨_,P.py,uy,P.ne⟩
    exact ⟨_,P.px,ux,vx⟩
  obtain ⟨t,ht,ut,vt⟩ := witness
  have a := (ht _ hu).resolve_left (fun h => ut (BitVec.xor_eq_zero_iff.mp h))
  have b := (ht _ hv).resolve_left (fun h => vt (BitVec.xor_eq_zero_iff.mp h))
  refine (law _).mpr ⟨_,_,a,b,?_⟩
  rw [show u ^^^ t ^^^ m ^^^ (v ^^^ t ^^^ m) =
    u ^^^ v ^^^ (t ^^^ t) ^^^ (m ^^^ m) by ac_rfl]
  simp

private theorem Pair.four (P : Pair A m x y) (law : Complete A D)
    (hz : member A m z) (hw : member A m w) (i : BitVec 4) :
    D (embed x y z w i) := by
  have l : member A m (part (i.getLsbD 2) z) := by
    unfold part; split; exact hz; exact .inl rfl
  have r : member A m (part (i.getLsbD 3) w) := by
    unfold part; split; exact hw; exact .inl rfl
  unfold embed
  rw [← BitVec.xor_assoc,BitVec.xor_comm (first x y i)]
  exact P.measured law (P.period i _ l) r

private theorem Pair.reflect (P : Pair A m x y) (nz : z ∉ plane x y)
    (nw : w ∉ plane x y) (out : w ^^^ z ∉ plane x y) (i : BitVec 4)
    (ne : i ≠ 0#4) : embed x y z w i ≠ 0#n := by
  intro eq
  have h : first x y i ∈ plane x y := by
    unfold first part
    split <;> split <;> simp [plane]
  have e := BitVec.xor_eq_zero_iff.mp eq
  change first x y i = (part (i.getLsbD 2) z ^^^ part (i.getLsbD 3) w) at e
  unfold part at e
  split at e <;> split at e
  · exact out (by rwa [e,BitVec.xor_comm] at h)
  · exact nz (by rwa [e,BitVec.xor_zero] at h)
  · exact nw (by rwa [e,BitVec.zero_xor] at h)
  · rw [BitVec.xor_zero] at e
    have low := BitVec.xor_eq_zero_iff.mp e
    change part (i.getLsbD 0) x = part (i.getLsbD 1) y at low
    unfold part at low
    split at low <;> split at low
    · exact P.ne low
    · exact P.nx low
    · exact P.ny low.symm
    · apply ne
      apply BitVec.eq_of_getLsbD_eq
      intro j lt
      have small : j = 0 ∨ j = 1 ∨ j = 2 ∨ j = 3 := by omega
      rcases small with rfl | rfl | rfl | rfl <;>
        rw [BitVec.getLsbD_zero] <;> exact Bool.eq_false_iff.mpr (by assumption)

/-- Two external cosets would make all four cosets jointly accessible
as changes, even if the fourth were missing from the preparations. -/
theorem Pair.atMostTwo (P : Pair A m x y) (law : Complete A D) (test : InteriorTest D f)
    (hz : member A m z) (hw : member A m w)
    (nz : z ∉ plane x y) (nw : w ∉ plane x y) : w ^^^ z ∈ plane x y := by
  apply Decidable.byContradiction
  intro bad
  let j := embed x y z w
  have add (p r) : j (p ^^^ r) = j p ^^^ j r := embedAdd _ _ _ _ _ _
  have seen (p) : D (j p) := P.four law hz hw p
  have nonzero (p) (ne : p ≠ 0#4) : j p ≠ 0#n := P.reflect nz nw bad p ne
  apply Certificate.obstruction (fun p r => f (j p) (j r))
  intro p r h inside
  have avail : Available D (j p) (j r) (j h) := by
    simp only [Available,← add]
    exact ⟨seen _,seen _,seen _,seen _,seen _,seen _,seen _⟩
  have pos : Interior (j p) (j r) (j h) := by
    obtain ⟨i,k,l,u,v,s,t⟩ := inside
    simp only [Interior,← add]
    exact ⟨nonzero _ i,nonzero _ k,nonzero _ l,nonzero _ u,nonzero _ v,nonzero _ s,nonzero _ t⟩
  simpa only [passes,add] using test _ _ _ avail pos

private theorem Pair.translates (P : Pair A m x y) (mem : z ∈ plane x y) : Period A m z := by
  simp only [plane,List.mem_cons,List.not_mem_nil,or_false] at mem
  rcases mem with rfl | rfl | rfl | rfl
  · exact idle
  · exact P.px
  · exact P.py
  · intro t ht; rw [← BitVec.xor_assoc]; exact P.py _ (P.px _ ht)

theorem Pair.closure (P : Pair A m x y) (law : Complete A D) (test : InteriorTest D f)
    (z) (hz : member A m z) : Period A m z := by
  intro w hw
  by_cases nz : z ∈ plane x y
  · exact P.translates nz _ hw
  by_cases nw : w ∈ plane x y
  · rw [BitVec.xor_comm]; exact P.translates nw _ hz
  exact hit (P.translates (P.atMostTwo law test hz hw nz nw))

private theorem Pair.bound (P : Pair A m x y) (law : Complete A D)
    (test : InteriorTest D f) (chart : Chart A D m) : size D ≤ 8 := by
  rw [← census]
  have inside {u : BitVec n} (h : u ∈ roster D) : member A m u :=
    (chart.2 u).mp ((listed_iff D u).mp h)
  by_cases pushed : (roster D).any (fun i => !(plane x y).contains i) = true
  · obtain ⟨z,hz,nz⟩ := List.any_eq_true.mp pushed
    have sub : roster D ⊆ span x y z := by
      intro w hw
      apply List.mem_append.mpr
      by_cases nw : w ∈ plane x y
      · exact .inl nw
      have pair := P.atMostTwo law test (inside hz) (inside hw) (by simpa using nz) nw
      exact .inr (List.mem_map.mpr ⟨_,pair,by simp [BitVec.xor_assoc]⟩)
    exact Gap.subsetLength (listedOnce D) sub
  have sub : roster D ⊆ plane x y := by
    intro z hz
    apply Decidable.byContradiction
    intro outside
    exact pushed (List.any_eq_true.mpr ⟨_,hz,by simp [outside]⟩)
  exact Nat.le_trans (Gap.subsetLength (listedOnce D) sub) (show 4 ≤ 8 by decide)

variable {R S : Experiment n}

/-- Derive a complete chart from two rows and only the interior tests.
In particular the changes need not be closed at the start. -/
theorem twoRowChart (law : Complete A D) (ha : A a) (hb : A b) (ab : a ≠ b)
    (p : Row A a R) (q : Row A b S) (test : InteriorTest D f) :
    ∃ m, Chart A D m ∧ Predicts R (a ^^^ m) ∧ Predicts S (b ^^^ m) ∧ size D ≤ 8 := by
  obtain ⟨u,nu,pu⟩ := translation p
  obtain ⟨v,nv,pv⟩ := translation q
  have eq := common ha ab p pu nu q pv nv
  have ne : u ≠ v := fun e => ab ((BitVec.xor_left_inj v).mp ((congrArg (a ^^^ ·) e.symm).trans eq))
  have pair : Pair A (a ^^^ u) u v := ⟨nu,nv,ne,periodOf ha p pu rfl,periodOf hb q pv eq⟩
  have chart := exactChart law (absent p pu nu) (pair.closure law test) ha hb ab
  refine ⟨_,chart,?_,?_,pair.bound law test chart⟩
  · rw [← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]; exact pu
  · rw [eq,← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]; exact pv

private theorem available (closed : Closed D) {p r h : BitVec n}
    (hp : D p) (hr : D r) (hh : D h) : Available D p r h :=
  ⟨hp,hr,hh,closed _ _ hp hh,closed _ _ hr hh,
   closed _ _ hp hr,closed _ _ (closed _ _ hp hr) hh⟩

theorem measured_iff (closed : Closed D) : MeasuredSignal D f ↔ Signal D f := by
  constructor
  · rintro ⟨p,q,r,hp,hq,hr,_,_,_,hit⟩
    exact ⟨p,q,r,hp,hq,hr,hit⟩
  · rintro ⟨p,q,r,hp,hq,hr,hit⟩
    exact ⟨p,q,r,hp,hq,hr,closed _ _ hp hq,closed _ _ hq hr,
      closed _ _ (closed _ _ hp hq) hr,hit⟩

/-- Neither the size, nor availability of the other settings, nor
closure under sums is a premise. The calibration using zero changes is
required here. Every intermediate address in the signal is measured. -/
theorem twoRowSelection (law : Complete A D) (ha : A a) (hb : A b) (ab : a ≠ b)
    (p : Row A a R) (q : Row A b S) (test : AvailableTest D f) :
    (MeasuredSignal D f ↔ size A = 7 ∧ size D = 8) ∧
    (¬ MeasuredSignal D f ↔ size A = 3 ∧ size D = 4) := by
  have interior : InteriorTest D f := fun i j k ok pos => test i j k ok pos.2.2.1
  obtain ⟨m,chart,_,_⟩ := twoRowChart law ha hb ab p q interior
  have linkage := chartSize chart
  have closed := chartClosed law chart
  have zero : D 0#n := (law _).mpr ⟨_,_,ha,ha,BitVec.xor_self.symm⟩
  have full : NoDark D f := fun i j k hi hj hk => test i j k (available closed hi hj hk)
  obtain ⟨yes,no⟩ := classify zero closed full
  have low : 3 ≤ size A := by
    obtain ⟨u,v,e,ne⟩ := p.active
    obtain ⟨hu,ua,hv,va⟩ := p.ends e
    have three : [a,u,v].Nodup := by
      simp [Ne.symm ua,Ne.symm va,ne]
    have sub : [a,u,v] ⊆ roster A := by
      intro z hz
      rw [listed_iff]
      simp at hz
      rcases hz with rfl | rfl | rfl <;> assumption
    rw [← census]
    exact Gap.subsetLength three sub
  rw [measured_iff closed,no,yes]
  exact ⟨⟨fun eq => ⟨by omega,eq⟩,And.right⟩,
    ⟨fun _ => ⟨by omega,by omega⟩,fun e => Nat.le_of_eq e.2⟩⟩

#print axioms Certificate.obstruction
#print axioms twoRowChart
#print axioms twoRowSelection
end OperationalNetwork.ChangeSpectrum.Phase
