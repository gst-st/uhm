import ActicaAccessReserve
set_option autoImplicit false

/-! Least simultaneous advance for integer-valued transfers. The
reference recursion is executable. It uses no candidate budget cap. -/
namespace UHM.AccessMinimum
open StockPool StockScale StockReturn AccessLoop MathFoundations.Autogeny.ActionObservation
open MathFoundations.Autogeny.ActionReflection
variable {X : Type} {d : Nat} (P : Trial X Nat d) (actions : List X)

def peak (f : X → Nat) : List X → Nat
  | [] => 0
  | a::t => max (f a) (peak f t)

theorem peakIff (f : X → Nat) (b : Nat) :
    peak f actions ≤ b ↔ ∀ a ∈ actions, f a ≤ b := by
  induction actions with
  | nil => simp [peak]
  | cons a t ih =>
    rw [peak,Nat.max_le,ih]
    constructor
    · rintro ⟨l,r⟩ x m
      rcases List.mem_cons.mp m with rfl|h
      · exact l
      exact r _ h
    exact fun h => ⟨h _ (.head _),fun _ m => h _ (.tail _ m)⟩

/-- Pay the current draw in full. Only the next reserve can be
covered by the receipt of this action. -/
def need : Nat → X → Fin d → Nat
  | 0, _, _ => 0
  | n+1, x, i => peak (fun a => debit P a x i +
      (need n (P.act a x) i - credit P a x i)) actions

def remainder (x a : X) (B : Fin d → Nat) (i : Fin d) :=
  B i + credit P a x i - debit P a x i

theorem fits (u v : Nat) : Fits u v ↔ u ≤ v := by
  constructor
  · rintro ⟨r,rfl⟩
    exact Nat.le_add_right _ _
  exact fun le => ⟨v-u,by omega⟩

theorem next (x : X) (B : Fin d → Nat) (n : Nat) : Short P x (n+1) B ↔
    ∀ a, (∀ i, debit P a x i ≤ B i) ∧ Short P (P.act a x) n (remainder P x a B) := by
  constructor
  · intro h a
    have draw (i) : debit P a x i ≤ B i := by
      have now : 0 + debit P a x i ≤ B i + 0 := (fits _ _).mp (h [] (Nat.zero_lt_succ _) a i)
      omega
    refine ⟨draw,?_⟩
    intro w len b i
    have e := (fits _ _).mp (h (a::w) (Nat.succ_lt_succ len) b i)
    rw [fits]
    have paid := draw i
    simp only [spent,made,tally,run,lab,remainder] at e ⊢
    omega
  intro h w len b i
  rw [fits]
  cases w with
  | nil =>
    change 0 + debit P b x i ≤ B i + 0
    simpa using (h b).1 i
  | cons a w =>
    have e := (fits _ _).mp ((h a).2 w (Nat.lt_of_succ_lt_succ len) b i)
    have paid := (h a).1 i
    simp only [spent,made,tally,run,lab,remainder] at e ⊢
    omega

theorem horizon (all : ∀ a, a ∈ actions) (x : X) (B : Fin d → Nat) (n : Nat) :
    Short P x n B ↔ ∀ i, need P actions n x i ≤ B i := by
  induction n generalizing x B with
  | zero =>
    exact ⟨fun _ _ => Nat.zero_le _,fun _ _ h => False.elim (Nat.not_lt_zero _ h)⟩
  | succ n ih =>
    rw [next]
    constructor
    · intro h i
      rw [need,peakIff]
      intro a _
      have draw := (h a).1 i
      have later := (ih _ _).mp (h a).2 i
      unfold remainder at later
      omega
    intro bound a
    have e (i) := (peakIff actions (fun a => debit P a x i +
      (need P actions n (P.act a x) i - credit P a x i)) (B i)).mp (bound i) a (all a)
    refine ⟨fun i => Nat.le_trans (Nat.le_add_right _ _) (e i),(ih _ _).mpr ?_⟩
    intro i
    have f := e i
    unfold remainder
    omega

theorem minimum (s : Scale Nat) (all : ∀ a, a ∈ actions) (o : X)
    (xs : List (Reach (panel P) o)) (cover : AccessProfile.Covers (panel P) o xs)
    (B : Fin d → Nat) :
    Solvent P o B ↔ Circuits P o xs.length ∧ ∀ i, need P actions xs.length o i ≤ B i := by
  rw [criterion P o s xs cover B,horizon P actions all]

end UHM.AccessMinimum
