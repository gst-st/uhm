import ActicaReadback
import BellBalance
import BellCycles
set_option autoImplicit false

/-! Realization of a route switch on the observation closure. A slot
represents one recoverable report. Conjugacy to an instant swap is
unnecessary. Each report has its own positive return time. -/
namespace UHM.ActicaBell
open OperationalNetwork Bell WordResponse
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open UHM.ObservableMetric
variable {X A O V B : Type}

structure Bank (s : System X A O V) (n : Nat) where
  entries : List X
  covers : entries.length = n
  separate : entries.Pairwise (fun x y => ¬ Equivalent s x y)

def Sends {s : System X A O V} {m n : Nat} (a : A) (l : Bank s m) (r : Bank s n) :=
  ∀ x ∈ l.entries, ∃ y ∈ r.entries, Equivalent s (s.step a x) y

def Circulates {s : System X A O V} {m : Nat} (a : A) (l : Bank s m) :=
  ∀ x ∈ l.entries, ∃ k, Equivalent s (orbit (s.step a) (k+1) x) x

/-- Both banks must fit the declared capacities. A change of route
cannot hide a lost report in a temporary unobservable state. -/
def Switches (s : System X A O V) (m n : Nat) :=
  ∃ (l : Bank s m) (r : Bank s n) (a : A),
    Sends a l r ∧ Sends a r l ∧ Circulates a l ∧ Circulates a r

theorem sameSize (s : System X A O V) {m n : Nat} (h : Switches s m n) : m = n := by
  obtain ⟨l,r,a,x,y,p,q⟩ := h
  have eq : Equivalence (Equivalent s) :=
    ⟨equivalent_refl s,fun h => equivalent_symm s h,fun h k => equivalent_trans s h k⟩
  have size := recurrentSize (s.step a) (Equivalent s) eq
    (fun _ _ e => equivalent_step s e a) l.entries r.entries l.separate r.separate x y p q
  exact l.covers.symm.trans (size.trans r.covers)

/-- Executable blank register with a reversible lane bit. Indices
refer to slots, not to a Bell setting or to an observed score. -/
def carousel : System (Bool × Nat) Unit Unit Nat where
  step _ x := (!x.1,x.2)
  read _ x := x.2

def slots (i : Bool) : Nat → List (Bool × Nat)
  | 0 => []
  | n+1 => (i,n)::slots i n

theorem occupied (i : Bool) (x : Bool × Nat) (n : Nat) :
    x ∈ slots i n ↔ x.1 = i ∧ x.2 < n := by
  induction n with
  | zero => simp [slots]
  | succ n ih =>
    rw [slots,List.mem_cons,ih]
    obtain ⟨j,k⟩ := x
    simp only [Prod.mk.injEq]
    constructor
    · rintro (⟨rfl,rfl⟩|⟨e,u⟩)
      · exact ⟨rfl,Nat.lt_succ_self _⟩
      exact ⟨e,Nat.lt_succ_of_lt u⟩
    rintro ⟨e,u⟩
    rcases Nat.lt_or_eq_of_le (Nat.le_of_lt_succ u) with lt|eq
    · exact .inr ⟨e,lt⟩
    exact .inl ⟨e,eq⟩

def rack (i : Bool) (n : Nat) : Bank carousel n where
  entries := slots i n
  covers := by induction n <;> simp_all only [slots,List.length_nil,List.length_cons]
  separate := by
    induction n with
    | zero => exact .nil
    | succ n ih =>
      refine .cons (fun x mem same => ?_) ih
      have e : n = x.2 := (equivalent_iff_all_words carousel _ _).mp same () []
      exact Nat.ne_of_lt ((occupied i x n).mp mem).2 e.symm

theorem sends (i : Bool) (n : Nat) : Sends () (rack i n) (rack (!i) n) := by
  intro x hit
  obtain ⟨p,u⟩ := (occupied i x n).mp hit
  exact ⟨(!x.1,x.2),(occupied _ _ _).mpr ⟨congrArg Bool.not p,u⟩,equivalent_refl carousel _⟩

theorem spins (i : Bool) (n : Nat) : Circulates () (rack i n) := by
  intro x _
  refine ⟨1,?_⟩
  have same : orbit (carousel.step ()) 2 x = x := by simp [orbit,carousel]
  rw [same]
  exact equivalent_refl carousel _

theorem working (n : Nat) : Switches carousel n n :=
  ⟨rack false n,rack true n,(),sends false n,sends true n,spins false n,spins true n⟩

/-- Two copies, four tagged alternatives. Each integer indexes a
possible distinct report. Only one of the copies is read per report. -/
def together (c : List A → Nat) (l x u r : List A) :=
  c (l ++ x ++ r) + c [] + (c (l ++ u ++ r) + c [])
def apart (c : List A → Nat) (l x u r : List A) :=
  c (l ++ r) + c x + (c (l ++ r) + c u)

def volume (c : List A → Nat) (w : List A) := (c w : Int)

def Transfer {Y P : Type} (s : System X Y O P) (c : List A → Nat) :=
  ∀ x, ∃ u, Undo (volume c) x u ∧
    ∀ l r, Switches s (together c l x u r) (apart c l x u r)

theorem routed {Y P : Type} {s : System X Y O P} {c : List A → Nat}
    (blank : c [] = 0) (k : Transfer s c) : Routing (volume c) := by
  refine ⟨⟨by simp [volume,blank],fun _ => Int.natCast_nonneg _⟩,fun x => ?_⟩
  obtain ⟨u,d,e⟩ := k x
  refine ⟨u,d,fun l r => ?_⟩
  have eq := sameSize _ (e l r)
  unfold together apart at eq
  unfold volume
  omega

theorem realizes {c : List A → Nat} (k : Routing (volume c)) : Transfer carousel c := by
  intro x
  obtain ⟨u,d,e⟩ := k.port x
  refine ⟨u,d,fun l r => ?_⟩
  have eq : together c l x u r = apart c l x u r := by
    have h := e l r
    unfold volume at h
    unfold together apart
    omega
  rw [eq]
  exact working _

/-- Distinguishable replies offered by the current state. The register
counts the entries of this menu. The menu itself is a specified
physical observation channel of the source. -/
def offers (S : Actica13Sig) (key : A → S.C.Obj) (menu : S.C.Obj → List B)
    (o : S.C.Obj) (w : List A) :=
  (menu (run (actual S key (fun x => (menu x).length) o).system w o)).length

theorem necessity {Y P : Type} (S : Actica13Sig) (ok : SatA4 S)
    (key : A → S.C.Obj) (menu : S.C.Obj → List B) (o : S.C.Obj)
    (empty : menu o = []) (s : System X Y O P)
    (moves : Transfer s (offers S key menu o)) :
    let q := volume (offers S key menu o)
    let l := declared S key (fun x => (menu x).length) o
    let dyn := routed (show offers S key menu o [] = 0 by simp [offers,run,empty]) moves
    l.read = q ∧ Laws l ∧ (∀ w, 0 ≤ sq q w) ∧
    ∀ (a b : Bool → Port q) D, Fair (Port.records dyn a b) D →
      ∀ cell : Cell V, (∀ i, Replay cell (Port.row a b i)
        (Port.records dyn a b i)) ↔
          (Port.events dyn.toInventory
            (a false) (a false)).size = D := by
  have h := routed (by simp [offers,run,empty]) moves
  have e : (declared S key (fun x => (menu x).length) o).read = volume (offers S key menu o) := by
    rw [transfer S ok]
    funext w
    change ((offers S key menu o w : Int) - (menu o).length) = _
    simp [empty,volume]
  refine ⟨e,fromFloor _ (e.symm ▸ h.experiment) ?_,h.sign,
    fun a b _ f c => Port.replayIff h a b f c⟩
  rw [e]
  exact ⟨[],fun u => by rw [h.blank,List.nil_append]; exact h.count u⟩

#print axioms rack
#print axioms sends
#print axioms spins
#print axioms sameSize
#print axioms realizes
#print axioms necessity
end UHM.ActicaBell
