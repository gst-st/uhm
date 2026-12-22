import OrbitRigidity
set_option autoImplicit false

namespace UHM.OrbitSupport.Chain
open ContactTransport EncounterRecurrence OperationalNetwork.Actica
variable {X : Type} [DecidableEq X] {L : X → X → X} {a b : X}
variable (h : Chain L a b)

def pair : Mirror X := ⟨L a,L b,h.twice a,h.twice b⟩

theorem launch (n : Nat) : h.pair.Reaches a (h.pair.shift (n : Int) a) := by
  induction n with
  | zero => exact .start
  | succ n ih => exact .right (.left ih)

theorem reachesSecond (xs : List X) (full : ∀ z, z ∈ xs) : h.pair.Reaches a b := by
  have inj : Function.Injective h.pair.step := (h.law.cancel b).comp (h.law.cancel a)
  obtain ⟨n,cycle⟩ := periodic xs full inj a
  have same (m : Nat) : Autonomy.run h.pair.step m a = h.pair.shift (m : Int) a := by
    induction m with
    | zero => rfl
    | succ m ih => rw [Autonomy.append,ih]; rfl
  rw [same] at cycle
  suffices ∀ m : Nat, 0 < m → h.pair.shift (m : Int) a = a → h.pair.Reaches a b from
    this _ (Nat.succ_pos _) cycle
  intro m
  induction m using Nat.strongRecOn with
  | ind m ih =>
    intro pos ret
    let k := m/2
    have reflect (j : Int) : L a (h.pair.shift j a) = h.pair.shift (-j) a := by
      have e := h.pair.reflect j a
      change L a _ = h.pair.shift (-j) (L a a) at e
      rwa [h.center] at e
    have wrap (j : Int) :
        h.pair.shift (j + m) a = h.pair.shift j a := by rw [h.pair.add,ret]
    by_cases even : m = 2*k
    · have close : h.pair.shift (k : Int) a = a := by
        apply Eq.symm
        apply h.onlyCenter
        rw [reflect,← wrap (-(k:Int)),show -(k:Int)+m = k by omega]
      exact ih k (by unfold k; omega) (by omega) close
    · have found : h.pair.shift ((k+1 : Nat) : Int) a = b := by
        apply Eq.symm
        apply h.onlyCenter
        let j : Int := ↑(k+1 : Nat)
        change h.pair.B (h.pair.shift j a) = h.pair.shift j a
        rw [← h.pair.seedB,Mirror.row]
        change h.pair.shift 1 (L a (h.pair.shift j a)) = _
        rw [reflect,← h.pair.add,← wrap (1 + -j)]
        rw [show 1 + -j + m = j by unfold j k; unfold k at even; omega]
      exact Eq.mp (congrArg (h.pair.Reaches a) found) (h.launch (k+1))

/-- Once two neighbours have been reached, transport supplies the
next action and the previous edge accounts for one of the two exits. -/
theorem spans (xs : List X) (full : ∀ z, z ∈ xs) : h.pair.Spans a := by
  let P := h.pair.Reaches a
  have moves {v : X} (p : P v) : ∀ w, P w → P (L v w) := by
    induction p with
    | start => exact fun _ u => .left u
    | @left y _ ih =>
      intro w u
      change P (L (L a y) w)
      have e := h.law.moves a y (L a w)
      rw [h.twice a] at e
      rw [e]
      exact .left (ih _ (.left u))
    | @right y _ ih =>
      intro w u
      change P (L (L b y) w)
      have e := h.law.moves b y (L b w)
      rw [h.twice b] at e
      rw [e]
      exact .right (ih _ (.right u))
  have next {x y : X} (px : P x) (py : P y) (d : Bond L a b x y)
      (z : X) (v : Bond L a b x z) : P z := by
    have e := (h.acts x).keep d
    rw [h.center x] at e
    rcases h.thin _ _ _ _ d e v with u|u|u
    · exact False.elim (h.swaps d u.symm)
    · exact u ▸ py
    · exact u ▸ moves px y py
  intro z
  suffices P z ∧ ∀ t, Bond L a b z t → P t from this.1
  induction h.connected a z with
  | start => exact ⟨.start,next .start (h.reachesSecond xs full) .seed⟩
  | @add u v _ e ih =>
    have hit := ih.2 _ e
    exact ⟨hit,next hit ih.1 (.flip e)⟩

end UHM.OrbitSupport.Chain
