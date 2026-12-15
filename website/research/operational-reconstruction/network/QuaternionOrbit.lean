import Std
set_option autoImplicit false

/-! Two odd, anticommuting square roots of minus identity on integer
signals. One nonzero signal distinguishes all eight signed actions.
The port is used only to witness that a nonzero signal exists. -/
namespace OperationalNetwork.QuaternionOrbit

def neg {I : Type} (X : (I → Int) → I → Int) := fun v i => -X v i

def orbit {I : Type} (X Y : (I → Int) → I → Int) :=
  [id, neg id, X, neg X, Y, neg Y, X ∘ Y, neg (X ∘ Y)]

variable {I : Type}

private def opp (v : I → Int) := fun i => -v i

private theorem twice (v : I → Int) : opp (opp v) = v := by
  funext i
  exact Int.neg_neg _

private theorem swap {v w : I → Int} : opp v = w ↔ v = opp w := by
  constructor
  · intro e
    rw [← e,twice]
  intro e
  rw [e,twice]

private theorem faithful {F : (I → Int) → I → Int} (sq : ∀ v, F (F v) = opp v)
    {v w : I → Int} (e : F v = F w) : v = w := by
  have h := congrArg F e
  rw [sq,sq,swap,twice] at h
  exact h

private theorem live {F : (I → Int) → I → Int} (odd : ∀ v, F (opp v) = opp (F v))
    (sq : ∀ v, F (F v) = opp v) {v : I → Int} (h : v ≠ opp v) : F v ≠ opp (F v) := by
  intro e
  apply h
  apply faithful sq
  rw [odd]
  exact e

private def Apart (v w : I → Int) := v ≠ w ∧ v ≠ opp w

private theorem displaced {F : (I → Int) → I → Int}
    (odd : ∀ v, F (opp v) = opp (F v)) (sq : ∀ v, F (F v) = opp v)
    {v : I → Int} (h : v ≠ opp v) : Apart v (F v) := by
  have first : v ≠ F v := by
    intro e
    have k := sq v
    rw [← e,← e] at k
    exact h k
  refine ⟨first, fun e => first ?_⟩
  have k := congrArg F e
  rw [odd,sq,twice] at k
  exact k.symm

private theorem signed {a b c d : I → Int}
    (aa : a ≠ opp a) (bb : b ≠ opp b) (cc : c ≠ opp c) (dd : d ≠ opp d)
    (ab : Apart a b) (ac : Apart a c) (ad : Apart a d)
    (bc : Apart b c) (bd : Apart b d) (cd : Apart c d) :
    [a,opp a,b,opp b,c,opp c,d,opp d].Nodup := by
  simp [List.nodup_cons,swap,twice,aa,bb,cc,dd,ab.1,ab.2,ac.1,ac.2,ad.1,ad.2,
    bc.1,bc.2,bd.1,bd.2,cd.1,cd.2]

theorem distinct (o : I) (X Y : (I → Int) → I → Int)
    (hx : ∀ v i, X (fun j => -v j) i = -X v i)
    (hy : ∀ v i, Y (fun j => -v j) i = -Y v i)
    (xx : ∀ v i, X (X v) i = -v i)
    (yy : ∀ v i, Y (Y v) i = -v i)
    (xy : ∀ v i, X (Y v) i = -Y (X v) i) : (orbit X Y).Nodup := by
  have ox (v) : X (opp v) = opp (X v) := funext (hx v)
  have oy (v) : Y (opp v) = opp (Y v) := funext (hy v)
  have sx (v) : X (X v) = opp v := funext (xx v)
  have sy (v) : Y (Y v) = opp v := funext (yy v)
  have yx (v) : Y (X v) = opp (X (Y v)) := swap.mp (funext (xy v)).symm
  have oz (v) : (X ∘ Y) (opp v) = opp ((X ∘ Y) v) := by simp only [Function.comp_apply,oy,ox]
  have sz (v) : (X ∘ Y) ((X ∘ Y) v) = opp v := by
    simp only [Function.comp_apply,yx,ox,sx,sy,twice]
  let v : I → Int := fun _ => 1
  have nz : v ≠ opp v := fun e => (by decide : (1:Int) ≠ -1) (congrFun e o)
  have nx := live ox sx nz
  have ny := live oy sy nz
  have ax := displaced ox sx nz
  have ay := displaced oy sy nz
  have az : Apart v (X (Y v)) := displaced oz sz nz
  have apartXY : Apart (X v) (Y v) := by
    constructor
    · intro e
      have k := congrArg X e
      rw [sx,swap] at k
      exact az.2 k
    intro e
    have k := congrArg X e
    rw [sx,ox,swap,twice] at k
    exact az.1 k
  have apartXZ : Apart (X v) (X (Y v)) := by
    refine ⟨fun e => ay.1 (faithful sx e),fun e => ay.2 (faithful sx ?_)⟩
    rw [ox]
    exact e
  have observed : ((orbit X Y).map (fun op => op v)).Nodup :=
    signed nz nx ny (live ox sx ny) ax ay az apartXY apartXZ (displaced ox sx ny)
  exact (List.pairwise_map.mp observed).imp (fun ne eq => ne (congrFun eq v))

/-- The normal form is (-1)^s X^a Y^b in composition order. -/
structure Code where
  s : Bool
  a : Bool
  b : Bool
  deriving DecidableEq

/-- Sign changes arise from moving the second X past the first Y,
then from removing the two possible squares. -/
def Code.mul (p q : Code) : Code :=
  ⟨p.s ^^ q.s ^^ (p.b && q.a) ^^ (p.a && q.a) ^^ (p.b && q.b),
    p.a ^^ q.a, p.b ^^ q.b⟩

def action (X Y : (I → Int) → I → Int) (p : Code) :=
  let op := (if p.a then X else id) ∘ (if p.b then Y else id)
  if p.s then neg op else op

def codes : List Code :=
  [false,true].flatMap fun b =>
    [false,true].flatMap fun a =>
      [false,true].map fun s => ⟨s,a,b⟩

theorem enumerates (X Y : (I → Int) → I → Int) :
    codes.map (action X Y) = orbit X Y := rfl

theorem Code.mem (p : Code) : p ∈ codes := by
  obtain ⟨s,a,b⟩ := p
  cases s <;> cases a <;> cases b <;> decide

def Code.inverse (p : Code) : Code := ⟨p.s ^^ (p.a || p.b),p.a,p.b⟩

theorem Code.cancels (p : Code) :
    p.mul p.inverse = ⟨false,false,false⟩ ∧ p.inverse.mul p = ⟨false,false,false⟩ := by
  obtain ⟨s,a,b⟩ := p
  cases s <;> cases a <;> cases b <;> decide

private theorem neg_apply (F : (I → Int) → I → Int) (v : I → Int) :
    neg F v = opp (F v) := rfl

theorem compose (X Y : (I → Int) → I → Int)
    (hx : ∀ v i, X (fun j => -v j) i = -X v i)
    (hy : ∀ v i, Y (fun j => -v j) i = -Y v i)
    (xx : ∀ v i, X (X v) i = -v i)
    (yy : ∀ v i, Y (Y v) i = -v i)
    (xy : ∀ v i, X (Y v) i = -Y (X v) i) (p q : Code) :
    action X Y p ∘ action X Y q = action X Y (p.mul q) := by
  have ox (v) : X (opp v) = opp (X v) := funext (hx v)
  have oy (v) : Y (opp v) = opp (Y v) := funext (hy v)
  have sx (v) : X (X v) = opp v := funext (xx v)
  have sy (v) : Y (Y v) = opp v := funext (yy v)
  have yx (v) : Y (X v) = opp (X (Y v)) := swap.mp (funext (xy v)).symm
  obtain ⟨s,a,b⟩ := p
  obtain ⟨t,c,d⟩ := q
  funext v
  cases s <;> cases a <;> cases b <;> cases t <;> cases c <;> cases d <;>
    simp [action,Code.mul,neg_apply,ox,oy,sx,sy,yx,twice]

variable (X Y : (I → Int) → I → Int)
    (hx : ∀ v i, X (fun j => -v j) i = -X v i)
    (hy : ∀ v i, Y (fun j => -v j) i = -Y v i)
    (xx : ∀ v i, X (X v) i = -v i)
    (yy : ∀ v i, Y (Y v) i = -v i)
    (xy : ∀ v i, X (Y v) i = -Y (X v) i)

include hx hy xx yy xy

theorem closed
    {F G : (I → Int) → I → Int} (hF : F ∈ orbit X Y) (hG : G ∈ orbit X Y) :
    F ∘ G ∈ orbit X Y := by
  rw [← enumerates] at hF hG ⊢
  obtain ⟨p,_,rfl⟩ := List.mem_map.mp hF
  obtain ⟨q,_,rfl⟩ := List.mem_map.mp hG
  exact List.mem_map.mpr ⟨p.mul q,(p.mul q).mem,(compose X Y hx hy xx yy xy p q).symm⟩

theorem invertible {F : (I → Int) → I → Int} (hF : F ∈ orbit X Y) :
    ∃ G ∈ orbit X Y, F ∘ G = id ∧ G ∘ F = id := by
  rw [← enumerates] at hF ⊢
  obtain ⟨p,_,rfl⟩ := List.mem_map.mp hF
  refine ⟨action X Y p.inverse,List.mem_map.mpr ⟨_,p.inverse.mem,rfl⟩,?_⟩
  rw [compose X Y hx hy xx yy xy,compose X Y hx hy xx yy xy,p.cancels.1,p.cancels.2]
  exact ⟨rfl,rfl⟩

theorem unique (o : I) {p q : Code} (eq : action X Y p = action X Y q) : p = q := by
  have nodup := distinct o X Y hx hy xx yy xy
  rw [← enumerates] at nodup
  have separated : codes.Pairwise (fun a b => action X Y a ≠ action X Y b) :=
    List.pairwise_map.mp nodup
  let R := fun a b => action X Y a = action X Y b → a = b
  have forward : codes.Pairwise R := separated.imp (fun ne e => (ne e).elim)
  have backward : codes.Pairwise (flip R) := separated.imp (fun ne e => (ne e.symm).elim)
  exact forward.forall_of_forall_of_flip (fun _ _ _ => rfl) backward p.mem q.mem eq

#print axioms distinct
#print axioms compose
#print axioms closed
#print axioms invertible
#print axioms unique
end OperationalNetwork.QuaternionOrbit
