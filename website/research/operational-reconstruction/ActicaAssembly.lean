import ActicaCountermodels
import ActicaWireExperiment
set_option autoImplicit false

/-! The same evaluation action first acquires physical links, then
measures the response table and starts a repeatable inquiry. The input
carries the actual material, the acting object the control state. -/
namespace UHM.ActicaAssembly
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels OperationalNetwork.Actica Wire Autonomy
open OperationalNetwork.Actica.SingleRun.Inquiry.Engine

variable {K P A B : Type} [DecidableEq K] [DecidableEq A] [DecidableEq B]
  (U : Bus P K) (H : Arena A) (f : A → B)

def payload : Stage A B → Site → A
  | .grow z _ _ => z
  | .active _ s => s.payload

def feed : Stage A B → (Site → A) → Stage A B
  | .grow _ c n,z => .grow z c n
  | .active d s,z => .active d {s with payload := z}

omit [DecidableEq A] [DecidableEq B] in
theorem diagonal (s : Stage A B) : feed s (payload s) = s := by
  cases s <;> rfl

def table : Table (Option (Stage A B)) where
  idle := none
  apply
    | none,x => x
    | some _,none => none
    | some a,some z => some (U.next H f (feed a (payload z)))
  rest _ := rfl

local notation "M" => source (table U H f)

def fire (x : Nat × Option (Stage A B)) := ((M).eval ((M).ρ x)).obj x

theorem step (i : Nat) (x : Stage A B) :
    fire U H f (i,some x) = (i+i,some (U.next H f x)) := by
  change (i+i,some (U.next H f (feed x (payload x)))) = _
  rw [diagonal]

theorem simulation (i l : Nat) (s : Stage A B) :
    (run (fire U H f) l (i,some s)).2 = some (run (U.next H f) l s) := by
  induction l generalizing i s with
  | zero => rfl
  | succ l ih => rw [run,step,ih]; rfl

theorem entrance (h : Contrast f) (i : Nat) (z : Site → A) (c : Book) (n : Nat) :
    (∃ j d p, (run (fire U H f) j (i,some (.grow z c n))).2 = some (.active d p))
      ↔ U.Viable H f := by
  simp only [simulation,Option.some.injEq]
  exact U.enterIff H f h z c n

/-- Calibration uses only the work bank. The subject and the other
bank have their original contents on entry into the operating phase. -/
theorem embodied (h : Contrast f) (viable : U.Viable H f) :
    SatAll13Act M ∧ SatA5_inj M ∧
    (∀ i, fire U H f (i,none) = (i+i,none)) ∧
    ∀ i z c n, let atTime := fun l => (run (fire U H f) l (i,some (.grow z c n))).2
      ∃ j d p k, j ≤ U.widthTime + (SingleRun.Inquiry.horizon H + 1) ∧
        atTime j = some (.active d p) ∧ d.G = H ∧ d.read = f ∧ Correct d k ∧
        U.ready p.book ∧ (view p).subject = z 0 ∧ (view p).bank = z 2 ∧
        ∀ l ≥ j + limit d k, ∃ s, atTime l = some s ∧ U.Stream H f k (z 0) d s := by
  refine ⟨allThirteen _,injective _,fun _ => rfl,?_⟩
  intro i z c n
  obtain ⟨j,d,p,k,lt,entry,law,read,ok,links,a,b,stable⟩ := U.fromCold H f h viable z c n
  refine ⟨j,d,p,k,lt,?_,law,read,ok,links,a,b,fun l late => ⟨_,simulation _ _ _ _ _ _,stable l late⟩⟩
  dsimp only at entry ⊢
  rw [simulation,entry]

open SquareMotion

private theorem light : Contrast (fun x : State => x.2) :=
  ⟨(false,0),(false,1),by decide⟩

/-- If no individual link fits a packet, every counter advances.
This describes the entire cold state, including control memory. -/
private theorem shortStep (X : Pair State) (w : Nat) (lt : w < 4)
    (z : Site → State) (c : Book) (n : Nat) :
    (laboratory X w).next G Prod.snd (.grow z c n) =
      .grow z (fun i => c i + 1) n := by
  let L := laboratory X w
  have fail (i : Site) : ¬ trusted L.letters L.G L.port G Prod.snd slots L.width z c i = true := by
    intro success
    have hit := (acceptIff L.G L.port G Prod.snd slots List.mem_finRange light i
      (word L.letters L.width (c i)) z).mp success
    exact (Nat.not_le_of_gt lt) (Nat.le_trans (triangleMinimum X.first X.second i _ hit)
      (wordLength L.letters L.width _))
  have nextBook : learn L.letters L.G L.port G Prod.snd slots L.width z c = fun i => c i + 1 := by
    funext i
    exact ite_eq_right (fail i)
  have no : ¬ Bus.agrees (fun i => c i+1) c = true := fun eq =>
    Nat.succ_ne_self (c 0) (congrFun ((Bus.agreeIff ..).mp eq) 0)
  rw [L.cold G Prod.snd z c n,nextBook,ite_eq_right no]

/-- At every subcritical width even the source's full state agrees,
including all failed attempts and the numeric coordinate. -/
theorem blindSource (X Y : Pair State) (w : Nat) (lt : w < 4)
    (i : Nat) (z : Site → State) (c : Book) (n j : Nat) :
    run (fire (laboratory X w) G Prod.snd) j (i,some (.grow z c n)) =
    run (fire (laboratory Y w) G Prod.snd) j (i,some (.grow z c n)) := by
  induction j generalizing i c with
  | zero => simp only [run]
  | succ j ih =>
    simp only [run,step,shortStep X w lt,shortStep Y w lt]
    exact ih (i+i) (fun a => c a + 1)

def starts (X : Pair State) (w i : Nat) (z : Site → State) (c : Book) (n : Nat) :=
  ∃ j d p, (run (fire (laboratory X w) G Prod.snd) j (i,some (.grow z c n))).2 =
    some (.active d p)

/-- Hold fixed the thirteen conditions, injectivity, contents,
sensor, incidence, assembly policy and all initial data. Only the
order law of the two transmissions changes. -/
theorem separation (w : Nat) (i : Nat) (z : Site → State) (c : Book) (n : Nat) :
    (∀ X : Pair State, let model := source (table (laboratory X w) G Prod.snd)
      SatAll13Act model ∧ SatA5_inj model) ∧
    (starts skew w i z c n ↔ 4 ≤ w) ∧ ¬ starts parallelPair w i z c n := by
  refine ⟨fun _ => ⟨allThirteen _,injective _⟩,?_⟩
  have yes : skew.G.mul skew.a skew.b ≠ skew.G.mul skew.b skew.a := by decide
  have no : parallelPair.G.mul parallelPair.a parallelPair.b =
      parallelPair.G.mul parallelPair.b parallelPair.a := by decide
  unfold starts
  rw [entrance _ _ _ light,entrance _ _ _ light,squareTest,squareTest]
  exact ⟨and_iff_right yes,fun hit => hit.1 no⟩

#print axioms blindSource
#print axioms separation

#print axioms entrance
#print axioms embodied
end UHM.ActicaAssembly
