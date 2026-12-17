import ContrastSelection
set_option autoImplicit false

/-! An intrinsic minimality principle: keep a subexperiment together with
ALL commands that can stay at some point of it. A pair must be sensitive
to order at one preparation and insensitive at another. No preferred
pair, prescribed size or linear representation enters the definition. -/
namespace UHM.ActionAtoms
open UHM.EndogenousActions UHM.DefectSelection
open OperationalNetwork.Refusal
open UHM.CompletedCycles (complete commute)
open UHM.ActicaSelection UHM.ContrastSelection
open MathFoundations.Metatheory.DualActica13

variable {X : Type} {m : X → X → X} {V : X → Prop}

/-- A command is internal if it has an unchanged input in V. -/
def Internal (m : X → X → X) (V : X → Prop) (p : X) :=
  ∃ x, V x ∧ m p x = x

def Closed (m : X → X → X) (V : X → Prop) :=
  ∀ p, Internal m V p → ∀ x, V x → V (m p x)

def Varies (m : X → X → X) (V : X → Prop) :=
  ∃ p q, p ≠ q ∧ Internal m V p ∧ Internal m V q ∧
    (∃ x, V x ∧ conflict m p q x) ∧ ∃ y, V y ∧ ¬ conflict m p q y

def Atom (m : X → X → X) :=
  Varies m (fun _ => True) ∧ ∀ W, Closed m W → Varies m W → ∀ x, W x

variable [DecidableEq X] {C : X → Exchange X} {i j k : X}

/-- The block of a varying pair and a safe point is invariant under
every command stopped anywhere in it. Transport the entire block
through the command, including the temporarily missing origin. -/
theorem internalBlock (ps : ∀ i j, i ≠ j → Pair (C i) (C j))
    (act : ∀ p, (C p).go = m p) (t : Triad (C i) (C j) (C k)) :
    Closed m (· ∈ block (C i) (C j) (C k).stop) := by
  let W := block (C i) (C j) (C k).stop
  let H : Option X → Prop := fun x => ∀ z, x = some z → z ∈ W
  intro p owner
  obtain ⟨a,ha,fix⟩ := owner
  rw [← act] at fix
  obtain rfl := ((C p).fixed _).mp fix
  have inH (x : X) : H (some x) ↔ x ∈ W :=
    ⟨fun h => h x rfl, fun h z e => Option.some.inj e ▸ h⟩
  have base : H none := by intro z bad; cases bad
  have extend (r : X) (s : (C r).stop ∈ W) (g : ∀ x ∈ W, (C r).go x ∈ W)
      (x : Option X) (hx : H x) : H (complete (C r) x) := by
    cases x with
    | none => exact (inH _).mpr s
    | some x =>
      by_cases eq : x = (C r).stop
      · rw [eq,CompletedCycles.stop]; exact base
      rw [CompletedCycles.active eq]
      exact (inH _).mpr (g _ ((inH _).mp hx))
  let P := fun x => H (complete (C p) x)
  have seed : P none := (inH _).mpr ha
  have step (r : X) (s : (C r).stop ∈ W) (g : ∀ x ∈ W, (C r).go x ∈ W)
      (x : Option X) (hx : P x) : P (complete (C r) x) := by
    unfold P
    rw [commute ps]
    exact extend r s g _ hx
  have inv := t.fg.closedBlock t.fresh
  have f := step i (by simp [W,block,broken]) (fun x h => (inv x h).1)
  have g := step j (by simp [W,block,broken]) (fun x h => (inv x h).2)
  have u := step k (by simp [W,block,squareAt]) (by
    intro x hx
    obtain ⟨l,rfl⟩ := List.mem_iff_get.mp hx
    change (C k).go (slot (C i) (C j) (C k) l) ∈ W
    rw [t.third l]
    exact List.get_mem _ _)
  have drop (r : X) (s : ∀ x, P x → P (complete (C r) x))
      (x : X) (hx : P (some x)) : P (some ((C r).go x)) := by
    by_cases eq : x = (C r).stop
    · rw [eq,Exchange.atStop,← eq]; exact hx
    have ok := s _ hx
    rwa [CompletedCycles.active eq] at ok
  have all : ∀ x ∈ W, P (some x) :=
    t.fg.containsBlock (V := fun x => P (some x))
      (fun x hx => ⟨drop i f x hx,drop j g x hx⟩)
      ⟨_,f none seed,Risk.left⟩ (u none seed)
  intro x hx
  rw [← act]
  by_cases eq : x = (C p).stop
  · rw [eq,Exchange.atStop];exact ha
  apply (inH _).mp
  rw [← CompletedCycles.active eq]
  exact all _ hx

theorem active (c : Census X) (d : Direct m) (h : Checks m) (varies : Varies m V) :
    Active m := by
  obtain ⟨p,q,ne,⟨x,_,ix⟩,⟨y,_,iy⟩,_⟩ := varies
  intro r
  by_cases u : m r x = x
  · have e := onlyIdle c d h ix u
    exact ⟨y,fun v => ne (e.trans (onlyIdle c d h v iy))⟩
  exact ⟨x,u⟩

/-- Every closed subexperiment witnessing variation contains one
with exactly seven classes, even when the ambient system is larger. -/
theorem extract (c : Census X) (d : Direct m) (h : Checks m)
    (cl : Closed m V) (varies : Varies m V) :
    ∃ l : List X, l.Nodup ∧ l.length = 7 ∧ (∀ x ∈ l, V x) ∧
      Closed m (· ∈ l) ∧ Varies m (· ∈ l) := by
  have live := active c d h varies
  let A := exchange c d h live
  have ps := pairs c d h live
  obtain ⟨p,q,ne,hp,hq,⟨x,hx,bad⟩,⟨y,hy,ok⟩⟩ := varies
  have pq : Pair (A p) (A q) := ps _ _ ne
  obtain ⟨k,hk⟩ : ∃ k, (A k).stop = y := cover c d h live y
  have safe : ¬ Risk (A p) (A q) (A k).stop := by
    rw [hk]
    exact fun hit => ok ((defect pq y).mpr hit)
  have tri : Triad (A p) (A q) (A k) :=
    ⟨pq,ps _ _ (fun e => safe (by rw [← e]; exact .left)),
      ps _ _ (fun e => safe (by rw [← e]; exact .right)),safe⟩
  let l := block (A p) (A q) (A k).stop
  have vp : (A p).stop ∈ l := by simp [l,block,broken]
  have vq : (A q).stop ∈ l := by simp [l,block,broken]
  have vk : (A k).stop ∈ l := by simp [l,block,squareAt]
  exact ⟨l,pq.distinct safe,rfl,
    pq.containsBlock (fun u hu => ⟨cl p hp u hu,cl q hq u hu⟩)
      ⟨x,hx,(defect pq x).mp bad⟩ (hk.symm ▸ hy : V (A k).stop),
    internalBlock (C := A) ps (fun _ => rfl) tri,
    p,q,ne,⟨_,vp,(A p).atStop⟩,⟨_,vq,(A q).atStop⟩,
    ⟨_,vp,(defect pq _).mpr .left⟩,⟨_,vk,fun e => safe ((defect pq _).mp e)⟩⟩

theorem minimal (c : Census X) (d : Direct m) (h : Checks m) :
    Atom m ↔ Count X 7 := by
  constructor
  · rintro ⟨v,least⟩
    obtain ⟨l,nd,len,_,cl,w⟩ := extract c d h (fun _ _ _ _ => trivial) v
    exact ⟨l,nd,len,least _ cl w⟩
  intro count
  have live := oddActive c d h count (by decide) (by decide)
  let A := exchange c d h live
  constructor
  · obtain ⟨p,q,ne,⟨x,hx⟩,meet⟩ := (seven c d h).mpr count
    obtain ⟨y,hy,_⟩ := meet p q ne
    exact ⟨p,q,ne,⟨_,trivial,(A p).atStop⟩,⟨_,trivial,(A q).atStop⟩,
      ⟨y,trivial,hy⟩,⟨x,trivial,hx⟩⟩
  · intro W closed varied
    obtain ⟨p,q,ne,hp,hq,⟨x,hx,bad⟩,⟨y,hy,ok⟩⟩ := varied
    have pq : Pair (A p) (A q) := pairs c d h live p q ne
    exact (pq.minimum.mpr count).2 W
      (fun u hu => ⟨closed p hp u hu,closed q hq u hu⟩)
      ⟨⟨x,hx,(defect pq x).mp bad⟩,⟨y,hy,fun e => ok ((defect pq y).mpr e)⟩⟩

theorem selection {S : Actica13Sig} {O : Type} {r : O → S.C.Obj → Bool}
    (B : Sector S r X) (h : SatAll13Act S) (c : Census X) (conn : Accessible B)
    (req : Requests B) (sep : Resolves B.op) :
    (Atom B.op ↔ Overlap B) ∧ (Atom B.op ↔ Count X 7) := by
  have a := minimal c (direct B h conn req) (checks sep)
  exact ⟨a.trans (ContrastSelection.branch B h c conn req sep).symm,a⟩

open Lean Elab Command in
run_cmd
  for decl in [``internalBlock, ``active, ``extract, ``minimal, ``selection] do
    for ax in ← collectAxioms decl do
      unless [`propext, ``Quot.sound].contains ax do
        throwError "{decl} depends on {ax}"

#print axioms extract
#print axioms selection
end UHM.ActionAtoms
