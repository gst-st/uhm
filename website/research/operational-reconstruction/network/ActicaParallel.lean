import ActicaWitness
import ActicaLocal
import ActicaQuestions
set_option autoImplicit false

/-!
Keep the noncommuting action and allow one independent binary move.
Every stable binary question together recovers exactly the port. A
different stable loss retains information the whole binary family misses.
-/
namespace OperationalNetwork.Actica.Parallel
open EchoGroup (A one ix iy)
open EchoSource (pulse)

abbrev State := A × Bool
abbrev Port := Fin 4 × Bool

def H : Arena State where
  names := Witness.G.names.map (fun a => (a,false)) ++ Witness.G.names.map (fun a => (a,true))
  full := by
    rintro ⟨a,b⟩
    cases b
    · exact List.mem_append_left _ (List.mem_map_of_mem (Witness.G.full a))
    exact List.mem_append_right _ (List.mem_map_of_mem (Witness.G.full a))
  e := (Witness.G.e,false)
  mul a b := (Witness.G.mul a.1 b.1,a.2 ^^ b.2)
  left x := Prod.ext (Witness.G.left x.1) (Bool.false_xor x.2)
  right x := Prod.ext (Witness.G.right x.1) (Bool.xor_false x.2)
  assoc x y z := Prod.ext (Witness.G.assoc x.1 y.1 z.1) (Bool.xor_assoc x.2 y.2 z.2)
  access := by
    rintro ⟨x,b⟩
    obtain ⟨y,e⟩ := Witness.G.access x
    exact ⟨(y,b),Prod.ext e (Bool.xor_self b)⟩

def port (x : State) : Port := (x.1.2,x.2)
def j : State := (Witness.j,false)
def extra : State := (one,true)
def first : State := (ix,false)
def second : State := (iy,false)

def V : View H Port where
  atPort := port
  onto i := ⟨((false,i.1),i.2),rfl⟩
  stable a x y eq := Prod.ext (Witness.V.stable a.1 x.1 y.1 (congrArg Prod.fst eq))
    (congrArg (fun b => a.2 ^^ b) (congrArg (fun z : Port => z.2) eq))
  twice a x := Prod.ext (Witness.V.twice a.1 x.1)
    ((show ∀ b c : Bool, (b ^^ (b ^^ c)) = c by decide) a.2 x.2)
  hidden := ⟨j,by decide,rfl⟩
  visible := ⟨extra,by decide⟩

def P : Pairing V where
  j := j
  hidden := rfl
  live := by decide
  only := by
    rintro ⟨x,b⟩ h
    have hg : Inside Witness.G Witness.V x := congrArg Prod.fst h
    have e : b = false := congrArg Prod.snd h
    subst b
    rcases Witness.fibre.2.2 _ hg with rfl|rfl
    · exact .inl rfl
    exact .inr rfl

theorem noncommuting : H.mul first second ≠ H.mul second first := by decide

/-- Even the pulse operators genuinely fail to commute. Equality
of one entire impulse column would already identify the two products. -/
theorem pulseOrder (F : Pairing.Frame V) (i : Port) :
    (P.menu F).run first ((P.menu F).run second (pulse i)) ≠
      (P.menu F).run second ((P.menu F).run first (pulse i)) := by
  intro eq
  rw [← (P.menu F).wire,← (P.menu F).wire] at eq
  exact noncommuting (P.faithful F _ _ i (congrFun eq))

theorem extraSquare : ¬ Inside H V extra ∧ H.mul extra extra = H.e :=
  ⟨(by decide : port extra ≠ port H.e),rfl⟩

private def low (i : Fin 4) := decide (i = 1 ∨ i = 3)
private def high (i : Fin 4) := decide (i = 2 ∨ i = 3)

/-- Two separate bit queries read the four quaternion ports. The
third reads the independent move. The converse applies to every
stable Boolean function, without enumerating functions. -/
theorem binary (x y : State) :
    port x = port y ↔ ∀ f : State → Bool,
      (∀ a u v, f u = f v → f (H.mul a u) = f (H.mul a v)) → f x = f y := by
  constructor
  · intro eq f stable
    have hide : f j = f H.e := Arena.Question.twice (G := H) stable first H.e
    rcases (P.fibre x y).mp eq with same|flip
    · rw [same]
    have h := stable x j H.e hide
    rw [H.right] at h
    rw [flip]
    exact h.symm
  intro all
  have a := all (fun u => low u.1.2) (fun t u v =>
    (show ∀ i k l : Fin 4, low k = low l → low (i ^^^ k) = low (i ^^^ l) by decide)
      t.1.2 u.1.2 v.1.2)
  have b := all (fun u => high u.1.2) (fun t u v =>
    (show ∀ i k l : Fin 4, high k = high l → high (i ^^^ k) = high (i ^^^ l) by decide)
      t.1.2 u.1.2 v.1.2)
  have bit := all Prod.snd (fun t _ _ eq => congrArg (fun b => t.2 ^^ b) eq)
  exact Prod.ext ((show ∀ i k : Fin 4, low i = low k → high i = high k → i = k by decide)
    x.1.2 y.1.2 a b) bit

/-- Discarding the independent bit retains the central sign. -/
theorem forgetExtra : Loss H (fun x y => x.1 = y.1) where
  refl _ := rfl
  symm := Eq.symm
  trans := Eq.trans
  step a _ _ eq := congrArg (Witness.G.mul a.1) eq
  merges := ⟨extra,H.e,by decide,rfl⟩

theorem notFinest : ¬ Finest H V := by
  intro fine
  exact Witness.fibre.2.1 (fine _ forgetExtra j H.e P.hidden)

/-- The extra move changes ports and reverses itself. Its two pulse
coefficients therefore reinforce each other in every frame. -/
theorem pulseFailure (F : Pairing.Frame V) :
    (P.menu F).run extra (pulse (port H.e)) (port extra) +
      (P.menu F).run (H.rev extra) (pulse (port H.e)) (port extra) ≠ 0 := by
  have inside : Inside H V (F.rep (port H.e)) := F.sectionAt _
  have hit : (P.menu F).run extra (pulse (port H.e)) (port extra) ≠ 0 :=
    (P.hits F extra (port H.e) (port extra)).mpr (inside.shift extra)
  rw [← H.unique extraSquare.2]
  omega

theorem notLocal (F : Pairing.Frame V) : ¬ (P.menu F).Local := by
  intro localTest
  exact pulseFailure F (localTest extra (port H.e) (port extra) (fun e => extraSquare.1 e.symm))

#print axioms pulseOrder
#print axioms noncommuting
#print axioms extraSquare
#print axioms binary
#print axioms forgetExtra
#print axioms notFinest
#print axioms pulseFailure
#print axioms notLocal
end OperationalNetwork.Actica.Parallel
