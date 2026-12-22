import ActicaEffectSource

/-! Sharpness on a single family of strict Actica sources. The clock
coordinate grows unboundedly, but only the residual value is observed.
Production is admissible and executable for every positive supply. -/
set_option autoImplicit false
namespace UHM.ActicaEffectBoundary
open UHM.ActicaEffectSource UHM.ActicaEffect UHM.SelfTrace
open OperationalNetwork.Bell

def counter (f : Nat → Nat) : Cell Nat Unit where
  table := ⟨0,fun a x => x+a,fun _ => rfl⟩
  move := f
  org _ := ()
  keeps _ := rfl

/-- The two seeds still have a different present effect after n calls,
then become exactly the same physical state at the next call. -/
def Lost (f : Nat → Nat) (n : Nat) : Prop :=
  let L := counter f
  let x := orbit (update L.cert) n (L.seed (n+1))
  let y := orbit (update L.cert) n (L.seed 0)
  L.view x = 1 ∧ L.view y = 0 ∧
  profile L.cert L.fire x ≠ profile L.cert L.fire y ∧
  update L.cert x = update L.cert y

theorem loses (f : Nat → Nat) (n : Nat)
    (low : ∀ u ≤ n+1, f u = u-1) : Lost f n := by
  let L := counter f
  have steps (u : Nat) (hu : u ≤ n+1) (i : Nat) :
      L.view (orbit (update L.cert) i (L.seed u)) = u-i := by
    rw [(L.aged _ _).2]
    induction i with
    | zero => rfl
    | succ i ih =>
      rw [orbit,ih]
      exact (low (u-i) (Nat.le_trans (Nat.sub_le _ _) hu)).trans (Nat.sub_sub _ _ _)
  let x := orbit (update L.cert) n (L.seed (n+1))
  let y := orbit (update L.cert) n (L.seed 0)
  have ex : L.view x = 1 := (steps _ (Nat.le_refl _) n).trans (by omega)
  have ey : L.view y = 0 := (steps 0 (Nat.zero_le _) n).trans (by omega)
  refine ⟨ex,ey,fun eq => ?_,Subtype.ext ?_⟩
  · exact Nat.one_ne_zero (ex.symm.trans (((L.future x y).mp eq).trans ey))
  · change (update L.cert x).val = (update L.cert y).val
    have tx : x.val.1 = n := (L.aged _ _).1
    have ty : y.val.1 = n := (L.aged _ _).1
    have px : x.val.2.1 = false := x.property
    have py : y.val.2.1 = false := y.property
    have last : L.move 1 = L.move 0 :=
      (low 1 (by omega)).trans (low 0 (Nat.zero_le _)).symm
    rw [L.advance,L.advance,tx,ty,px,py,ex,ey,last]

def cap (m u : Nat) := min m (u-1)
def wire (m u : Nat) : Fin (m+1) := ⟨cap m u,Nat.lt_succ_of_le (Nat.min_le_left _ _)⟩

theorem sharp (m : Nat) :
    let L := counter (cap m)
    Function.Surjective (wire m) ∧
    Complete L.cert L.fire (fun s => wire m (L.view s)) ∧
    Lost (cap m) m := by
  refine ⟨?_,((counter (cap m)).criterion (wire m)).mpr ?_,loses _ _ ?_⟩
  · intro b
    refine ⟨b.val+1,Fin.ext ?_⟩
    change min m (b.val+1-1) = b.val
    exact Nat.min_eq_right (Nat.le_of_lt_succ b.isLt)
  · exact fun _ _ e => congrArg Fin.val e
  · intro u le
    exact Nat.min_eq_right (by omega)

/-- The same infinite source loses a distinction arbitrarily late.
Every residual value has a predecessor. Surjectivity does not replace
finite capacity, even when the record is a readable part of the state. -/
theorem unbounded :
    let f := fun u : Nat => u-1
    let L := counter f
    Function.Surjective f ∧ Complete L.cert L.fire (fun s => f (L.view s)) ∧
    ∀ n, Lost f n :=
  ⟨fun u => ⟨u+1,rfl⟩, ((counter (fun u => u-1)).criterion _).mpr (fun _ _ e => e),
    fun n => loses _ n (fun _ _ => rfl)⟩

/- The minimax examples must be genuine certified sources too. A wheel
shows its phase and retains depth privately. The tag can use the latter,
while any two states with the same phase agree in every experiment. -/
open EffectRetention Schedule
abbrev Dial (p : Nat) := { t : Nat // t % p = t }

def mark (p t : Nat) : Dial p := ⟨t % p,Nat.mod_mod _ _⟩

def rotor (p : Nat) : Cell (Dial p) Unit where
  table := ⟨mark p 0,fun _ x => x,fun _ => rfl⟩
  move x := mark p (x.val+1)
  org _ := ()
  keeps _ := rfl

theorem shifted (p t : Nat) : (rotor p).move (mark p t) = mark p (t+1) := by
  apply Subtype.ext
  change (t % p + 1) % p = (t+1) % p
  rw [Nat.add_mod, Nat.mod_mod, ← Nat.add_mod]

def position (p a : Nat) := orbit (update (rotor p).cert) a ((rotor p).seed (mark p 0))

theorem dial (p a : Nat) : (rotor p).view (position p a) = mark p a := by
  induction a with
  | zero => rfl
  | succ a ih =>
    change (rotor p).view (update (rotor p).cert (position p a)) = _
    rw [Cell.next,ih,shifted]

/-- Total on every valid state including after independent interventions.
When depth is out of phase, the visible residue itself represents the phase. -/
def coordinate (p : Nat) (x : (rotor p).Point) :=
  if x.val.1 % p = ((rotor p).view x).val then x.val.1 else ((rotor p).view x).val

theorem coordinateAt (p a : Nat) : coordinate p (position p a) = a := by
  have d : (position p a).val.1 = a := ((rotor p).aged _ _).1
  unfold coordinate
  rw [d,dial]
  exact ite_eq_left rfl

theorem visibleAt (p : Nat) (x : (rotor p).Point) :
    (rotor p).view x = mark p (coordinate p x) := by
  apply Subtype.ext
  change _ = coordinate p x % p
  unfold coordinate
  split
  · exact (by assumption : x.val.1 % p = ((rotor p).view x).val).symm
  · exact ((rotor p).view x).property.symm

variable {M p : Nat} {q : Nat → Fin M}

theorem rotorComplete (h : Transfer Nat.succ (phase p) q) :
    Complete (rotor p).cert (rotor p).fire (fun x => q (coordinate p x)) := by
  intro x y e
  apply ((rotor p).future _ _).mpr
  rw [Cell.next,Cell.next,visibleAt p x,visibleAt p y,shifted,shifted]
  exact Subtype.ext (h.complete _ _ e)

theorem progress (p a k : Nat) :
    orbit (update (rotor p).cert) k (position p a) = position p (a+k) :=
  plus _ _ _ _

theorem faithful (p a : Nat) (q : Nat → Fin M) :
    stream (update (rotor p).cert) (fun x => q (coordinate p x)) (position p a) =
      stream Nat.succ q a := by
  funext k
  simp only [stream]
  rw [progress,coordinateAt,walk]

/-- Only a guarantee over the certified wheels is needed. The strategy
does not observe p or a. Its clock starts at the handoff. -/
def Works (s : Word M → Nat) :=
  ∀ p (q : (rotor p).Point → Fin M) a, M ≤ a →
    Complete (rotor p).cert (rotor p).fire q →
    let L := rotor p
    let x := position p a
    let t := s (stream (update L.cert) q x)
    0 < t ∧ profile L.cert L.fire (orbit (update L.cert) t x) = profile L.cert L.fire x

theorem attained : Works (M := M) plan := by
  intro p c a age h
  obtain ⟨lo,_,ret⟩ := replayFromStream h ((rotor p).seed (mark p 0)) a age
  exact ⟨Nat.lt_of_lt_of_le (c (position p a)).pos lo,ret⟩

theorem wheelTest {s : Word M → Nat} (ok : Works s) : Tested s := by
  rintro p c a h ⟨b,hb⟩
  rw [walk] at hb
  have age : M ≤ a := by omega
  obtain ⟨pos,eq⟩ := ok p _ a age (rotorComplete h)
  have same := ((rotor p).future _ _).mp eq
  rw [faithful] at pos
  rw [faithful,progress,dial,dial] at same
  refine ⟨pos,?_⟩
  rw [walk]
  exact congrArg Subtype.val same

theorem price (hp : 0 < p) (s : Word (p+1) → Nat) (causal : Causal s) (ok : Works s) :
    ∃ (c : (rotor p).Point → Fin (p+1)) (a : Nat), p+1 ≤ a ∧
      Complete (rotor p).cert (rotor p).fire c ∧
      cost (p+1) ≤ s (stream (update (rotor p).cert) c (position p a)) := by
  obtain ⟨c,a,h,⟨b,hb⟩,lo⟩ := Schedule.sharp hp s causal (wheelTest ok)
  rw [walk] at hb
  exact ⟨_,a,by omega,rotorComplete h,by rw [faithful]; exact lo⟩

end UHM.ActicaEffectBoundary
