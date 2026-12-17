import ActicaWireDynamics
set_option autoImplicit false

/-! Calibrate the readout by operations on a disposable work cell.
No pointwise table of f is passed to synthesis. The readings are taken
serially on the same system and the fully decoded table is total. -/
namespace OperationalNetwork.Actica.Wire.Bus
open SingleRun.Inquiry SingleRun.Inquiry.Engine
variable {K P A B : Type} [DecidableEq K] [DecidableEq A] [DecidableEq B]
  (U : Bus P K) (H : Arena A) (f : A → B) (c : Book)

def pulse := through U.G U.port H (word U.letters U.width (c 1))

def prepare : Word A → (Site → A) → Site → A
  | [],z => z
  | a::l,z => prepare l (U.pulse H c a z)

variable (valid : U.ready c)

include valid in
omit [DecidableEq A] in
theorem impact (a : Option A) (z : Site → A) (i : Site) :
    U.pulse H c a z i = if i = 1 then step H a (z i) else z i :=
  isolated U.G U.port H (valid 1) a z i

include valid in
omit [DecidableEq A] in
theorem prepared (l : Word A) (z : Site → A) (i : Site) :
    U.prepare H c l z i = if i = 1 then last H l (z i) else z i := by
  induction l generalizing z with
  | nil => simp [prepare,last]
  | cons a l ih =>
    rw [prepare,ih,U.impact H c valid]
    split <;> rfl

def readAll : (l : List A) → (Site → A) → ((a : A) → a ∈ l → B) × (Site → A)
  | [], z => (fun _ m => False.elim (List.not_mem_nil m),z)
  | a::l, z =>
    let y := U.pulse H c (some a) z
    let b := f (y 1)
    let result := readAll l (U.pulse H c (some (H.rev a)) y)
    (fun x m => if e : x = a then b else result.1 x ((List.mem_cons.mp m).resolve_left e),
      result.2)

include valid in
omit [DecidableEq B] in
theorem calibrated (l : List A) (z : Site → A) (empty : z 1 = H.e) :
    (U.readAll H f c l z).2 = z ∧
    ∀ a m, (U.readAll H f c l z).1 a m = f a := by
  induction l with
  | nil => exact ⟨rfl,fun _ m => False.elim (List.not_mem_nil m)⟩
  | cons a l ih =>
    have back : U.pulse H c (some (H.rev a)) (U.pulse H c (some a) z) = z := by
      funext i
      rw [U.impact H c valid,U.impact H c valid]
      split
      · exact H.cancel a _
      · rfl
    rw [readAll]
    simp only [back,ih.1,true_and]
    intro x m
    split
    next e =>
      rw [U.impact H c valid,e]
      simp [step,empty,H.right]
    exact ih.2 _ _

def train (n : Nat) (z : Site → A) : Option (Circuit A B) × (Site → A) :=
  match Prepare.prepare H with
  | none => (none,z)
  | some l =>
    let data := U.readAll H f c H.names (U.prepare H c l z)
    (compile H (fun a => data.1 a (H.full a)) n,data.2)

include valid in
theorem trained (n : Nat) (z : Site → A) :
    (U.train H f c n z).1 = compile H f n ∧
    (U.train H f c n z).2 0 = z 0 ∧ (U.train H f c n z).2 2 = z 2 := by
  unfold train
  cases result : Prepare.prepare H with
  | none => simp [compile,result]
  | some l =>
    have blank : U.prepare H c l z 1 = H.e := by
      simp [U.prepared H c valid,Prepare.prepared result]
    obtain ⟨back,read⟩ := U.calibrated H f c valid H.names _ blank
    have exactMap : (fun a => (U.readAll H f c H.names (U.prepare H c l z)).1 a (H.full a)) = f :=
      funext fun a => read a _
    dsimp only
    rw [exactMap,back,U.prepared H c valid,U.prepared H c valid]
    exact ⟨rfl,rfl,rfl⟩

#print axioms calibrated
#print axioms trained
end OperationalNetwork.Actica.Wire.Bus
