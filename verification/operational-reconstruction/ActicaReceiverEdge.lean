import ActicaReceiverSmall
import ActicaDivisionCycle
import ActicaStockFraction
set_option autoImplicit false

/-! An isolated transfer size, followed by an entire upper ray.
The lower preparation can emit only the boundary signal. The upper
one approaches that boundary from above without attaining it. -/
namespace UHM.ReceiverEdge
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.ActionReflection (atWord)
open StockScale Necessity NecessityReturn DivisionRule DivisionAccess
open DivisionContact DivisionProbe DivisionBatch

def one : Fraction := 1
def two := one + one
def four := two + two
def G (d : Fraction) := d = one ∨ Fits two d

private abbrev s := fractionScale
private theorem first : one ≠ 0 := fractionOne_ne_zero
private theorem second : two ≠ 0 := s.positive first one
private theorem boundary : Fits one two := s.left _ _
private theorem room : Fits two four := s.left _ _

private theorem single {d : Fraction} (h : G d) : Generated G d :=
  ⟨[d],fun _ m => (List.mem_singleton.mp m).symm ▸ h,
    by rw [List.sum_cons,List.sum_nil,s.rightEmpty]⟩

private theorem minimum {d : Fraction} (h : G d) : Fits one d := by
  rcases h with rfl|v
  · exact s.refl _
  exact s.trans boundary v

/-- Adding two allowed transfers always lands on the upper ray.
A word using only allowed transfers cannot fill the gap. -/
theorem generated (z : Fraction) : Generated G z ↔ z = 0 ∨ G z := by
  constructor
  · rintro ⟨w,h,rfl⟩
    cases w with
    | nil => exact .inl rfl
    | cons d w =>
      have dpos := h d (.head _)
      cases w with
      | nil => exact .inr (by rw [List.sum_cons,List.sum_nil,s.rightEmpty]; exact dpos)
      | cons e w =>
        have epos := h e (.tail _ (.head _))
        rw [List.sum_cons,List.sum_cons]
        exact .inr (.inr (s.add (minimum dpos) (s.trans (minimum epos) (s.left _ _))))
  rintro (rfl|h)
  · exact ⟨[],fun _ h => False.elim (List.not_mem_nil h),rfl⟩
  exact single h

theorem missing : ¬ Replicates G four := by
  obtain ⟨f,pos,start,_⟩ := descendingFamily
  have e : f 0 + f 0 = one := start
  intro all
  have h := all (f 0) (pos 0) (by rw [e]; exact s.trans boundary room)
  have gen := ((oneWay _ _ s _ _).mp h).2
  have fit := minimum (((generated _).mp gen).resolve_left (pos 0))
  exact greater s (x:=f 0) (pos 0) (by rw [e]; exact fit)

private theorem splitAt {c : Fraction} (h : G c) : Reach G false (c+c) c c :=
  realize _ _ _ s rfl (single h)

theorem lowerIff (z : Fraction) : Probe G one z ↔ z = two := by
  have lo : Generated G one := single (.inl rfl)
  refine ⟨(ReceiverSmall.threshold s lo).mpr ?_ z,fun e => e.symm ▸ ReceiverSmall.calibrated s lo⟩
  intro y gen fit
  rcases (generated _).mp gen with h|h|h
  · exact .inl h
  · exact .inr (.inl h)
  exact .inr (.inr (s.antisymm fit h))

/-- The larger side can itself be sent. It is not necessary to be
able to send the complementary smaller side. -/
theorem upper : Probe G two = Band two two := by
  rw [agreement s (splitAt (c:=two) (.inr (s.refl _)))]
  apply records s (consistent s) (isolate s (pooled s)) second
  apply (oneDirection s).mpr
  intro z r total win
  have inside : Band two two z := (division s).mpr ⟨r,total.symm,win⟩
  exact .inr (single (.inr ((s.compare two z).resolve_right inside.1)))

theorem approaching {e : Fraction} (pos : e ≠ 0) (cap : Fits e two) :
    Probe G two (two+e) := by
  rw [upper]
  exact ⟨greater s pos,s.add (s.refl _) cap⟩

theorem levels : Levels two four 1 :=
  ⟨s.refl _,greater s (x:=four) (s.positive second two)⟩

abbrev S := DivisionCycle.lab 2 1
abbrev o := DivisionCycle.start 2

def center (b : Bool) := if b then two else one
def code (p : List Unit) := center (S.read () (run S p o))

/-- Only the observed amount enters. Every amount of the other
phase is a permitted output, including arbitrarily small gains. -/
def device : Device Fraction Unit Unit Bool where
  read _ z b := Probe G (center b) z
  next _ z t := ∃ b, Probe G (center b) z ∧ Probe G (center (!b)) t

private theorem apart {z : Fraction} (a : Probe G one z) (b : Probe G two z) : False := by
  rw [upper,(lowerIff z).mp a] at b
  exact b.1 (s.refl _)

private theorem unique {i j : Bool} {z : Fraction}
    (a : Probe G (center i) z) (b : Probe G (center j) z) : i = j := by
  cases i <;> cases j
  · rfl
  · exact False.elim (apart a b)
  · exact False.elim (apart b a)
  rfl

private theorem present (b : Bool) : ∃ z, Probe G (center b) z := by
  cases b with
  | false => exact ⟨two,(lowerIff _).mpr rfl⟩
  | true => exact ⟨_,approaching second (s.refl _)⟩

private theorem flip (p : List Unit) (u : Unit) :
    code (p++[u]) = center (!(S.read () (run S p o))) := by
  unfold code
  rw [MathFoundations.Autogeny.ActionReflection.append]
  rcases DivisionCycle.orbit 2 1 (by decide) (by decide) p with h|h <;>
    unfold S o <;> rw [h] <;> rfl

theorem reliable : Reliable S o (fun p => Probe G (code p)) device := by
  refine ⟨fun p => present _,?_,?_⟩
  · intro p z h i
    exact ⟨⟨S.read () (run S p o),h⟩,fun b k => unique h k⟩
  intro p z h u
  let b := S.read () (run S p o)
  obtain ⟨t,r⟩ := present (!b)
  refine ⟨⟨t,b,h,r⟩,?_⟩
  rintro y ⟨j,m,n⟩
  have e : b = j := unique h m
  rw [flip]
  change Probe G (center (!b)) y
  rw [e]
  exact n

/-- The same positive increment is used for every delivery of this
batch. Each shot pays it out of the remaining reserve. -/
theorem batch {e : Fraction} (pos : e ≠ 0) (cap : Fits e two)
    (n : Nat) (r : Fraction) (fit : Fits (copies e n) r) :
    Batch device (Probe G two) two r n := by
  induction n generalizing r with
  | zero => exact True.intro
  | succ n ih =>
    obtain ⟨w,rfl⟩ := fit
    have hit := approaching pos cap
    let v := copies e n + w
    have funded : Fits ((two+e)+v) (two+(copies e (n+1)+w)) := by
      rw [copies,s.assoc two e,s.assoc e]
      exact s.refl _
    exact ⟨[()],two+e,v,⟨two+e,v,⟨false,(lowerIff _).mpr rfl,hit⟩,funded,rfl,rfl⟩,
      hit,ih v ⟨w,rfl⟩⟩

theorem reserve (n : Nat) : Batch device (Probe G two) two one n := by
  cases n with
  | zero => exact True.intro
  | succ n =>
    obtain ⟨e,pos,fit⟩ := fractionFine one first (n+1)
    have cap : Fits e two := s.trans (s.left e (copies e n)) (s.trans fit boundary)
    exact batch pos cap _ _ fit

theorem service (p : List Unit) (z : Fraction) (h : Probe G (code p) z) :
    Service device (Probe G (code [])) z := by
  change Service device (Probe G two) z
  refine ⟨one,?_⟩
  unfold code at h
  cases b : S.read () (run S p o) with
  | false =>
    rw [b] at h
    rw [(lowerIff z).mp h]
    exact reserve
  | true =>
    rw [b] at h
    intro n
    induction n with
    | zero => exact True.intro
    | succ n ih => exact ⟨[],z,one,⟨rfl,rfl⟩,h,ih⟩

theorem transfer : Transfer S o (Probe G) two four := by
  refine ⟨code,rfl,?_,device,reliable,service⟩
  intro p
  unfold code
  cases S.read () (run S p o)
  · exact ⟨first,room⟩
  exact ⟨second,s.refl _⟩

/-- No path from a lower reading into the upper output set can
return without amplification, even with a different next relation. -/
theorem gain (D : Device Fraction Unit Unit Bool) {w : List Unit} {z t : Fraction}
    (h : Probe G (code [()]) z) (_path : route D z w t)
    (goal : Probe G (code []) t) : ¬ Fits t z := by
  change Probe G two t at goal
  rw [upper] at goal
  rw [(lowerIff z).mp h]
  exact goal.1

theorem classes : Size S o 2 ∧ ¬ Size S o 1 := by
  obtain ⟨ne,cover⟩ := DivisionCycle.two 2 1 (by decide) (by decide)
  refine ⟨⟨_,rfl,cover⟩,?_⟩
  rintro ⟨xs,len,cov⟩
  obtain ⟨k,rfl⟩ := List.length_eq_one_iff.mp len
  exact ne ((List.mem_singleton.mp (cov [])).trans (List.mem_singleton.mp (cov [()])).symm)

theorem edge : ¬ Replicates G four ∧ Levels two four 1 ∧
    Transfer S o (Probe G) two four ∧ Size S o 2 ∧ ¬ Size S o 1 :=
  ⟨missing,levels,transfer,classes⟩

end UHM.ReceiverEdge
