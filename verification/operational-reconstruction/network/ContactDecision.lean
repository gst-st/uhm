import ContactFormation
set_option autoImplicit false

/-! Run both orientations in lockstep. Agreement on a separating list
latches the response. No order, target or time limit is a controller input. -/
namespace UHM.ContactTransport.Decision
variable {X : Type} (L : X → X → X) (xs : List X)

def Separates := ∀ a b, (∀ x ∈ xs, L a x = L b x) → L a = L b

theorem full (h : ∀ x, x ∈ xs) : Separates L xs :=
  fun _ _ eq => funext (fun x => eq x (h x))

abbrev State (X : Type) := (X × X) × (X × X)
def raw (a b : X) (n : Nat) : State X := (line L a b n,line L b a n)
def advance (s : State X) : State X := (renew L s.1,renew L s.2)

variable [DecidableEq X]

def test (s : State X) := xs.all fun x => decide (L s.1.2 x = L s.2.2 x)
def step (s : State X) := if test L xs s then s else advance L s
def run (a b : X) (n : Nat) := Nat.repeat (step L xs) n ((a,b),(b,a))
def read (s : State X) := if test L xs s then some (L s.1.2) else none

theorem adequate (sep : Separates L xs) (s : State X) :
    test L xs s = true ↔ L s.1.2 = L s.2.2 := by
  simp only [test,List.all_eq_true,decide_eq_true_eq]
  exact ⟨sep _ _,fun h x _ => congrFun h x⟩

theorem history (a b : X) (n : Nat) :
    ∃ k, k ≤ n ∧ run L xs a b n = raw L a b k ∧
      (∀ j, j < k → test L xs (raw L a b j) = false) ∧
      (k < n → test L xs (raw L a b k) = true) := by
  induction n with
  | zero => exact ⟨0,Nat.le_refl _,rfl,fun _ h => False.elim (by omega),
                  fun h => False.elim (by omega)⟩
  | succ n ih =>
    obtain ⟨k,le,h,earlier,stop⟩ := ih
    change ∃ i, i ≤ n+1 ∧ step L xs (run L xs a b n) = raw L a b i ∧ _
    rw [h,step]
    cases e : test L xs (raw L a b k) with
    | true => exact ⟨k,by omega,rfl,earlier,fun _ => e⟩
    | false =>
      have same : k = n := by
        apply Decidable.byContradiction
        intro lt
        have t := stop (by omega)
        rw [e] at t
        contradiction
      refine ⟨k+1,by omega,rfl,?_,fun h => False.elim (by omega)⟩
      intro j hj
      by_cases eq : j = k
      · exact eq.symm ▸ e
      · exact earlier j (by omega)

theorem held (s : State X) (W : X → X) (h : read L xs s = some W) :
    ∀ m, Nat.repeat (step L xs) m s = s := by
  have ready : test L xs s = true := by
    unfold read at h
    split at h
    · assumption
    · contradiction
  intro m
  induction m with
  | zero => rfl
  | succ m ih =>
    change step L xs _ = s
    rw [ih,step,ready]
    rfl

variable {L xs} {a b : X} (e : Encounter L a b) (sep : Separates L xs)
include e sep

theorem output (n : Nat) (W : X → X) :
    read L xs (run L xs a b n) = some W ↔ Neutral L a b W ∧
      ∃ k : Nat, k ≤ n ∧ ∀ x, Nat.repeat e.frame.step (2*k+1) x = x := by
  obtain ⟨j,le,h,earlier,stop⟩ := history L xs a b n
  have eq (k : Nat) : test L xs (raw L a b k) = true ↔
      ∀ x, Nat.repeat e.frame.step (2*k+1) x = x :=
    (adequate L xs sep _).trans (e.meet k)
  have value (t : test L xs (raw L a b j) = true) :
      Neutral L a b (L (line L a b j).2) :=
    (e.exhaustive _).mpr ⟨j,rfl,((adequate L xs sep _).mp t).symm⟩
  rw [h,read]
  constructor
  · intro result
    split at result
    · rename_i ok
      exact ⟨Option.some.inj result ▸ value ok,j,le,(eq j).mp ok⟩
    · contradiction
  · rintro ⟨w,k,lk,found⟩
    have ready : test L xs (raw L a b j) = true := by
      by_cases before : k < j
      · have no := earlier k before
        rw [(eq k).mpr found] at no
        contradiction
      by_cases same : k = j
      · exact (eq j).mpr (same ▸ found)
      · exact stop (by omega)
    rw [ite_eq_left ready]
    exact congrArg some (e.only (value ready) w)

theorem eventual (W : X → X) :
    (∃ n, read L xs (run L xs a b n) = some W) ↔ Neutral L a b W := by
  constructor
  · rintro ⟨n,v⟩
    exact ((output e sep n W).mp v).1
  · intro w
    obtain ⟨n,h⟩ := e.exactChoice.mp ⟨W,w⟩
    exact ⟨n,(output e sep n W).mpr ⟨w,n,Nat.le_refl _,h⟩⟩

end UHM.ContactTransport.Decision
