import ActicaReceiverControl
import ActicaReceiverBuild
import ActicaReceiverLedger
set_option autoImplicit false

/-! Independent control has a cost in predictive distinctions.
The counting argument concerns observable futures of one source,
not a count of internal sites, and does not assume finite state. -/
namespace UHM.ReceiverFactors
open MathFoundations.Autogeny.ActionObservation MathFoundations.Autogeny.ActionReflection
open StockScale Necessity NecessityReturn DivisionProbe
variable {X A I Y Q : Type} [Zero Q] [Add Q] {G : Q → Prop} {a b : Q} {n : Nat}
    {S : System X A (Bool × I) Y} {o : X}

omit [Zero Q] [Add Q] in
theorem price (h : Local S o) (size : Size S o n)
    {xs : List (Reach (view S false) o)} {ys : List (Reach (view S true) o)}
    (l : xs.Nodup) (r : ys.Nodup) : xs.length * ys.length ≤ n := by
  obtain ⟨slots,rfl,cover⟩ := size
  let grid := xs.flatMap fun x => ys.map (Prod.mk x)
  have distinct : grid.Nodup := by
    apply List.pairwise_flatMap.mpr
    constructor
    · intro x _
      apply List.pairwise_map.mpr
      exact r.imp fun ne e => ne (congrArg Prod.snd e)
    apply l.imp
    intro x y ne i u j v e
    obtain ⟨_,_,rfl⟩ := List.mem_map.mp u
    obtain ⟨_,_,rfl⟩ := List.mem_map.mp v
    exact ne (congrArg Prod.fst e)
  have sub : grid ⊆ slots.map (parts S o) := by
    intro z _
    obtain ⟨x,e⟩ := onto S o h z
    have m : x ∈ slots := Quotient.inductionOn x cover
    exact List.mem_map.mpr ⟨x,m,e⟩
  have len : grid.length = xs.length * ys.length := by
    unfold grid
    clear distinct sub grid l
    induction xs with
    | nil => simp
    | cons _ xs ih =>
      rw [List.flatMap_cons,List.length_append,List.length_map,ih,List.length_cons,Nat.succ_mul,Nat.add_comm]
  simpa only [len,List.length_map] using ObservationDepth.lengthBound distinct sub

/-- In particular two independent binary futures cost at least four
positions. The spare boundary position, when available, counts once. -/
theorem required (s : Scale Q) (pa : a ≠ 0) (lim : Levels a b n)
    (cs : List A) (menu : ∀ i, i ∈ cs) (h : Local S o)
    (transfer : DivisionContact.Transfer S o (Probe G) a b)
    {xs : List (Reach (view S false) o)} {ys : List (Reach (view S true) o)}
    (l : xs.Nodup) (r : ys.Nodup) :
    xs.length * ys.length ≤ n ∨ (Receiver.Extra G a ∧ xs.length * ys.length ≤ n+1) := by
  rcases (Receiver.bound s pa lim cs menu transfer).2.2.2 with small|⟨e,plus⟩
  · exact .inl (price h small l r)
  exact .inr ⟨e,price h plus l r⟩

end UHM.ReceiverFactors
