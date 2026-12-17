import ActicaEmergence
set_option autoImplicit false

/-! Choosing the same line at different starts. Even if each profile
has trivial stabilizer, transport between two epochs can move a line. -/
namespace OperationalNetwork.Actica.Temporal
open Autonomy Wire
variable {I X : Type}

structure Match (h k : I → Nat) where
  toLine : I → I
  back : I → I
  undo : ∀ i, back (toLine i) = i
  redo : ∀ i, toLine (back i) = i
  value : ∀ i, k (toLine i) = h i

namespace Match
variable {h k l : I → Nat}

def refl (h : I → Nat) : Match h h := ⟨id,id,fun _ => rfl,fun _ => rfl,fun _ => rfl⟩

def flip (u : Match h k) : Match k h :=
  ⟨u.back,u.toLine,u.redo,u.undo,fun i => by rw [← u.value,u.redo]⟩

def thenDo (u : Match h k) (v : Match k l) : Match h l where
  toLine i := v.toLine (u.toLine i)
  back i := u.back (v.back i)
  undo i := by rw [v.undo,u.undo]
  redo i := by rw [u.redo,v.redo]
  value i := by rw [v.value,u.value]

end Match

/-- A partial selector as a single-valued relation, allowing
abstention outside the renamings of the admissible inputs. -/
def Rule (p : (I → Nat) → I → Prop) :=
  (∀ h i j, p h i → p h j → i = j) ∧
  ∀ h k (u : Match h k) i, p h i → p k (u.toLine i)

def Consistent (F : X → I → Nat) (ok : X → Prop) (i : I) :=
  ∀ x y, ok x → ok y → ∀ u : Match (F x) (F y), u.toLine i = i

theorem epochIff (F : X → I → Nat) (ok : X → Prop) (i : I) :
    (∃ p, Rule p ∧ ∀ x, ok x → p (F x) i) ↔ Consistent F ok i := by
  constructor
  · rintro ⟨p,⟨single,map⟩,hit⟩ x y a b u
    exact single _ _ _ (map _ _ u _ (hit x a)) (hit y b)
  intro agree
  let p := fun h j => ∃ x, ok x ∧ ∃ u : Match (F x) h, u.toLine i = j
  refine ⟨p,⟨?_,?_⟩,fun x a => ⟨x,a,Match.refl _,rfl⟩⟩
  · rintro h _ _ ⟨x,a,u,rfl⟩ ⟨y,b,v,rfl⟩
    have e : v.back (u.toLine i) = i := agree x y a b (u.thenDo v.flip)
    exact (v.redo _).symm.trans (congrArg v.toLine e)
  · rintro h k v _ ⟨x,a,u,rfl⟩
    exact ⟨x,a,u.thenDo v,rfl⟩

def ringTag (n : Nat) (x i : Ring) :=
  code ((beacon advance id).trace x i) n

private def opposite (x : Ring) : Ring := 0 - x

private theorem twiceOpp : ∀ x, opposite (opposite x) = x := by decide
private theorem halfTurn : ∀ x, run advance 5 x = opposite x := by decide
private theorem naturalTurn : ∀ x, advance (opposite x) = opposite (advance x) := by decide

private theorem reflected (x : Ring) (n : Nat) :
    run advance n (opposite x) = opposite (run advance n x) := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih => exact (congrArg (run advance n) (naturalTurn x)).trans (ih _)

def halfMatch (x : Ring) (n : Nat) : Match (ringTag n x) (ringTag n (run advance 5 x)) where
  toLine := opposite
  back := opposite
  undo := twiceOpp
  redo := twiceOpp
  value i := by
    rw [halfTurn]
    have eq : (beacon advance id).trace (opposite x) (opposite i) =
        (beacon advance id).trace x i := by
      funext j
      simp only [Opening.trace,beacon,id,reflected]
      have inject (a b : Ring) : opposite a = opposite b ↔ a = b :=
        ⟨fun h => by simpa only [twiceOpp] using congrArg opposite h,congrArg _⟩
      simp only [inject]
    unfold ringTag
    rw [eq]

private theorem zeroLine (x : Ring) (h : x ≠ 0) :
    ringTag 11 x 0 = ringTag 11 1 0 := by
  have nonzero : ∀ a : Ring, a ≠ 0 → advance a ≠ 0 := by decide
  have avoids (y : Ring) (e : y ≠ 0) (n : Nat) : run advance n y ≠ 0 := by
    induction n generalizing y with
    | zero => exact e
    | succ n ih => exact ih _ (nonzero y e)
  have eq : (beacon advance id).trace x 0 = (beacon advance id).trace 1 0 := by
    funext n
    simp only [Opening.trace,beacon,id,decide_eq_false (avoids x h n),
      decide_eq_false (avoids 1 (by decide) n)]
  unfold ringTag
  rw [eq]

theorem onlyIdle (i : Ring) : Consistent (ringTag 11) (fun x => x ≠ 0) i ↔ i = 0 := by
  constructor
  · intro agree
    have h : opposite i = i := agree 1 (run advance 5 1) (by decide) (by decide) (halfMatch 1 11)
    exact (by decide : ∀ a : Ring, opposite a = a → a = 0) i h
  rintro rfl x y a b u
  have d : Distinct (ringTag 11 y) := by
    have c := ((beacon advance id).exactAt y addition.names addition.full id).mpr
      ((illuminated id y b).mpr (fun _ _ eq => eq))
    simp only [Opening.faithful] at c
    exact c
  exact d 0 _ ((u.value 0).trans ((zeroLine x a).trans (zeroLine y b).symm))

/-- The very same group cannot provide both functions in these
interfaces, regardless of the width of the signal packet. -/
theorem incompatible [DecidableEq X] (p : Pair X) (x : X)
    (order : (beaconOf p.G).Different x id) (i : Site) (w : List Letter) :
    ¬ Selects p.G p.contact i w :=
  triangleBlocked p.first p.second (abelian p.G x order p.a p.b) i w

#print axioms epochIff
#print axioms onlyIdle
#print axioms incompatible
end OperationalNetwork.Actica.Temporal
