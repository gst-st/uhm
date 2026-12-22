import ActicaTraceShield
import TraceSimple
set_option autoImplicit false

/-! A single nonconstant organization reading on nonzero binary
addresses. The control bit selects a pulse or idle. Unlike the signed
product chart this table fixes the diagonal. -/
namespace UHM.TracePort
open ActicaEffectSource TraceShield TraceSimple SelfTrace
variable {k : Nat} (base : Addr k) (read : Addr k → Bool)
  (D : Addr k → Addr k) (keep : ∀ x, read (D x) = read x)

def port : Cell (Addr k × Bool) Bool where
  table := ⟨(base,false),fun a x => (if a.2 then act a.1 x.1 else x.1,x.2),fun _ => rfl⟩
  move p := (D p.1,p.2)
  org p := read p.1
  keeps p := keep p.1

local notation "L" => port base read D keep

def key (a : Addr k) := (((0,false,a,true) : Nat × Bool × Addr k × Bool),1)

theorem execute (w : List (Addr k)) (x : Addr k) :
    Paid (L).plant ((L).seed (x,false)) (w.map key) ((L).seed (run w x,false)) := by
  induction w generalizing x with
  | nil => exact .nil _
  | cons a w ih =>
    exact .cons (Nat.zero_lt_succ 0) ((L).paid (0,false,a,true) ((L).seed (x,false))).1
      (ih (act a x))

theorem test (varies : ∃ i j, read i ≠ read j) {x y : Addr k} (ne : x ≠ y) :
    ∃ w u v, List.length w ≤ 2 ∧ Paid (L).plant ((L).seed (x,false)) w u ∧
      Paid (L).plant ((L).seed (y,false)) w v ∧ org u ≠ org v := by
  obtain ⟨w,len,diff⟩ := separates read varies ne
  exact ⟨w.map key,_,_,by rw [List.length_map]; exact len,
    execute base read D keep w x,execute base read D keep w y,diff⟩

theorem forced (varies : ∃ i j, read i ≠ read j) (H : Lift (L).cert) :
    Function.Injective D := by
  intro x y same
  by_cases e : x = y
  · exact e
  obtain ⟨w,u,v,_,a,b,diff⟩ := test base read D keep varies e
  exfalso
  apply Lift.ne (H.survives ⟨w,u,v,a,b,diff⟩)
  apply Subtype.ext
  rw [(L).advance,(L).advance]
  change (1,false,D x,false) = (1,false,D y,false)
  rw [same]

end UHM.TracePort
