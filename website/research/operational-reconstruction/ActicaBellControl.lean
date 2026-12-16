import ActicaBell
set_option autoImplicit false

/-! One source, one fixed dictionary, two reachable preparations.
Only the button sublanguage obeys the response laws separately.
The preparation flip is not silent for compound right-only tests. -/
namespace UHM.ActicaBell.Switch
open OperationalNetwork Bell WordResponse Plane
open MathFoundations.Autogeny.ActionObservation
open MathFoundations.Metatheory.DualActica13
open UHM.ActicaCountermodels UHM.ObservableMetric

abbrev Key := V × V
def pick (i : Bool) (d : Key) : V := if i then d.2 else d.1
def blank : Key := ((0,0),(0,0))
def panel : Table (Bool × Key) where
  idle := (false,blank)
  apply a s := (if a.1 then !s.1 else s.1,add a.2.1 s.2.1,add a.2.2 s.2.2)
  rest s := by simp [blank,add]

def meter (i : Bool) :=
  bench panel (fun a : Key => (false,a)) (fun s => cost (pick s.1 s.2)) (i,blank)

theorem prepare (i : Bool) :
    ((source panel).eval ((source panel).ρ (0,i,blank))).obj (meter false).startAt =
      (meter i).startAt := by cases i <;> rfl

theorem travel (i : Bool) (w : List Key) (s : Key) :
    pick i (run (meter i).system w (0,i,s)).2.2 =
      add (position (w.map (pick i))) (pick i s) := by
  induction w generalizing s with
  | nil => simp [run,position,add]
  | cons a w ih =>
    change pick i (run (meter i).system w (0,i,add a.1 s.1,add a.2 s.2)).2.2 = _
    rw [ih]
    cases i <;> simp [pick,position,add,Int.add_left_comm,Int.add_comm,Int.add_assoc]

theorem mode (i : Bool) (w : List Key) (s : Key) :
    (run (meter i).system w (0,i,s)).2.1 = i := by
  induction w generalizing s with
  | nil => rfl
  | cons a w ih => exact ih (add a.1 s.1,add a.2 s.2)

theorem readEq (i : Bool) : (meter i).read = fun w => reading (w.map (pick i)) := by
  funext w
  change cost (pick (run (meter i).system w (0,i,blank)).2.1 (run (meter i).system w (0,i,blank)).2.2) -
    cost (pick i blank) = cost (position (w.map (pick i)))
  rw [mode,travel]
  have z : pick i blank = (0,0) := by cases i <;> rfl
  rw [z]
  change cost (add _ (0,0)) - 0 = _
  simp [add]

theorem localLaw (i : Bool) : Experiment (meter i).read := by
  rw [readEq]
  refine ⟨⟨rfl,?_⟩,⟨0,fun w => ?_⟩,?_⟩
  · intro a b w
    simpa only [effect,List.map_append,List.map_cons,List.map_nil] using
      experiment.ends (pick i a) (pick i b) (w.map (pick i))
  · exact Int.mul_nonneg (by decide : (0:Int) ≤ 4) (Plane.positive _)
  intro a
  obtain ⟨w,h,g,f⟩ := experiment.cancel (pick i a)
  have k : (w.map (fun v => (v,v))).map (pick i) = w := by
    cases i <;> simp [List.map_map,Function.comp_def,pick]
  refine ⟨w.map (fun v => (v,v)),?_⟩
  simp only [Erases,List.map_append,List.map_cons,List.map_nil,k]
  exact ⟨h,fun b => g (pick i b),fun b => f (pick i b)⟩

def row (i : Bool) : Row Key :=
  ⟨(meter i).read,[(Counter.plus,Counter.plus)],
    fun j => [(Counter.other false j,Counter.other true j)]⟩

theorem fitRow (i : Bool) : (row i).Match (Counter.pr i) := by
  intro j
  cases i <;> cases j <;> decide

/-- Joint outputs indexed by one unbiased bit. The second output
uses both settings. This is not a Bell-local generator. -/
def sample (i j seed : Bool) := (seed,if i && j then !seed else seed)
def mass (i j a b : Bool) : Int :=
  (if sample i j false = (a,b) then 4 else 0) +
  (if sample i j true = (a,b) then 4 else 0)

theorem generated : ∀ i j, (Counter.pr i j).pp = mass i j true true ∧
    (Counter.pr i j).pm = mass i j true false ∧
    (Counter.pr i j).mp = mass i j false true ∧
    (Counter.pr i j).mm = mass i j false false := by decide

theorem broken :
    SatAll13Act (source panel) ∧ SatA5_inj (source panel) ∧
    Fair Counter.pr 8 ∧ NoSignal Counter.pr ∧ score Counter.pr = 4*8 ∧
    (∀ i, Laws (meter i) ∧ (row i).Match (Counter.pr i)) ∧
    (row false).overlap - (row true).overlap = 4*8 ∧
    ¬ Equivalent (right (row false) (row true)) (false,[]) (true,[]) := by
  have c (i) := (row i).calibrate (localLaw i) (Counter.control.1.2 i) (fitRow i)
  refine ⟨allThirteen _,injective _,Counter.control.1,Counter.control.2.1,
    Counter.control.2.2.1,fun i => ⟨fromFloor _ (localLaw i) ?_,fitRow i⟩,by decide,?_⟩
  · rw [readEq]
    exact ⟨[],fun w => Int.mul_nonneg (by decide : (0:Int) ≤ 4) (Plane.positive _)⟩
  rw [diagnostic (c false) (c true)]
  exact Counter.impossible _ _ (localLaw _) (localLaw _) (fitRow _) (fitRow _)

#print axioms prepare
#print axioms generated
#print axioms broken
end UHM.ActicaBell.Switch
