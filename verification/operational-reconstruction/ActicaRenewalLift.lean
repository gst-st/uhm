import ActicaEffectPair

/-! Does the actual reproduction step also transport interactions?
The certificate alone says nothing about this square. Its two sides
are executable on the same Actica table, before and after production.
The acceptance test has no quantifier over desired descendants. -/
set_option autoImplicit false
namespace UHM.ActicaRenewalLift
open ActicaCarrier ActicaEffectPair SelfTrace
open MathFoundations.Autogeny.AutReal2
open ActicaCountermodels (source)
variable {k : Nat} (L : Law k) (F : BitVec k → BitVec k)

abbrev Raw (k : Nat) := Nat × Bool × Label k

def state (x : Raw k) : Raw k := (x.1+1,x.2.1,F x.2.2.1,x.2.2.2)
def code (a : Raw k) : Raw k := (a.1,a.2.1,F a.2.2.1,a.2.2.2)

theorem actual (s : (device L F).Point) :
    state F s.val = (update (device L F).cert s).val :=
  ((device L F).advance s).symm

/-- One positive pulse at each port, starting with positive polarity.
Compare applying the pulse before reproduction with applying its
descendant to the descendant. The old port is not carried as a label. -/
def Test :=
  let V := device L F
  ∀ i x, V.view (update V.cert (V.fire (0,false,i,false) (V.seed (x,false)))) =
    V.view (V.fire (0,false,F i,false) (update V.cert (V.seed (x,false))))

structure Lawful : Prop where
  add : ∀ i x, F (i ^^^ x) = F i ^^^ F x
  phase : ∀ i x, L.f i x = L.f (F i) (F x)

theorem tested : Test L F ↔ Lawful L F := by
  have key : Test L F ↔ ∀ i x,
      (F (i ^^^ x), L.f i x) = (F i ^^^ F x, L.f (F i) (F x)) := by
    unfold Test
    dsimp only
    apply forall_congr'
    intro i
    apply forall_congr'
    intro x
    rw [(device L F).next]
    change _ = L.horizontal.apply (F i,false)
      ((device L F).view (update (device L F).cert ((device L F).seed (x,false)))) ↔ _
    rw [(device L F).next]
    change ((F (i ^^^ x), false ^^ L.f i x ^^ false) =
      (F i ^^^ F x,false ^^ L.f (F i) (F x) ^^ false)) ↔ _
    simp only [Bool.false_xor,Bool.xor_false]
  rw [key]
  exact ⟨fun h => ⟨fun i x => congrArg Prod.fst (h i x),
    fun i x => congrArg Prod.snd (h i x)⟩,fun h i x => Prod.ext (h.add i x) (h.phase i x)⟩

variable {L F}
namespace Lawful
variable (h : Lawful L F)
include h

theorem zero : F 0 = 0 := by simpa using h.add 0 0

theorem actions (a s : Raw k) :
    (source (device L F).actions).act (code F a) (state F s) =
      state F ((source (device L F).actions).act a s) := by
  obtain ⟨n,b,i,u⟩ := a
  obtain ⟨m,c,x,v⟩ := s
  cases b
  · change (m+1+n,c,F i ^^^ F x,u ^^ L.f (F i) (F x) ^^ v) =
      (m+n+1,c,F (i ^^^ x),u ^^ L.f i x ^^ v)
    rw [h.add,h.phase i x,Nat.add_right_comm]
  · change (m+1+n,c,F (F x),v) = (m+n+1,c,F (F x),v)
    rw [Nat.add_right_comm]

/-- A genuine zero-drift endomorphism. No decoding oracle, change of
cost, program outside the common signature or inverse of F. -/
def hom (h : Lawful L F) :
    AutRealHom1 (device L F).plant (device L F).plant where
  fS := state F
  fP := code F
  fR := id
  fO := id
  presValid _ ok := ok
  presAdm _ _ _ ok := ok
  commDesc _ := by
    change ((1,true,F 0,false) : Raw k) = (1,true,0,false)
    rw [h.zero]
  commSem _ := rfl
  commEv a s t hit := by
    have eq := Option.some.inj hit
    subst t
    exact congrArg some (h.actions a s)
  commProd s a r t hit := by
    change (if 0 < r then some ((source (device L F).actions).act a s) else none) = some t at hit
    split at hit
    · rename_i paid
      cases hit
      change (if 0 < r then some ((source (device L F).actions).act (code F a) (state F s))
        else none) = _
      rw [ite_eq_left paid]
      exact congrArg some (h.actions a s)
    · contradiction
  profile := ResourceProfile3.id
  kappaBound _ _ _ _ := Nat.le_refl _
  tauBound _ _ _ _ := Nat.le_refl _
  presGrade _ ok := ok
  baseTierLe := (AutRealHom1.id (device L F).plant).baseTierLe
  driftPos := 0
  driftNeg := 0
  adequacyGuard _ := ⟨fun _ => Iff.rfl,fun _ ok => ok⟩

end Lawful

/-- The cost-preserving lift has prescribed state and code maps.
An arbitrary endomorphism (for instance identity) would not suffice. -/
def Lift (L : Law k) (F : BitVec k → BitVec k) :=
  ∃ H : AutRealHom1 (device L F).plant (device L F).plant,
    H.fS = state F ∧ H.fP = code F ∧ H.totalDrift = 0

theorem lift_iff : Lift L F ↔ Test L F := by
  rw [tested]
  refine ⟨?_,fun h => ⟨h.hom,rfl,rfl,rfl⟩⟩
  rintro ⟨H,s,p,_⟩
  have rule (i x : BitVec k) :
      (F i ^^^ F x,L.f (F i) (F x)) = (F (i ^^^ x),L.f i x) := by
    have e := H.commEv (0,false,i,false) (0,false,x,false)
      ((source (device L F).actions).act (0,false,i,false) (0,false,x,false)) rfl
    rw [s,p] at e
    have pair := congrArg (fun a : Raw k => a.2.2) (Option.some.inj e)
    change (F i ^^^ F x,false ^^ L.f (F i) (F x) ^^ false) =
      (F (i ^^^ x),false ^^ L.f i x ^^ false) at pair
    simpa only [Bool.false_xor,Bool.xor_false] using pair
  exact ⟨fun i x => congrArg Prod.fst (rule i x).symm,fun i x => congrArg Prod.snd (rule i x).symm⟩

end UHM.ActicaRenewalLift
