import ActicaControlCycle
import ActicaControlNetwork
import ActicaMotionSource
set_option autoImplicit false

/-! A switch can be read on a fixed-charge sector if one more site is
available as an independent donor. This site is explicitly counted.
The order is fixed before the run and never depends on the state. -/
namespace UHM.ControlStock
open BondTree ContactField SingleContact ControlBit ControlOrder ControlCycle ControlNetwork

variable {V : Type} [DecidableEq V] {K : Field V → Bool} {e : Edge V} {k : V}

def visible (z : Field (Option V)) : Field V := fun i => z (some i)
def load (x : Field V) : Field (Option V)
  | none => true
  | some i => x i

def valid (K : Field V → Bool) (z : Field (Option V)) := K (visible z)
def pair (e : Edge V) : Edge (Option V) := (some e.1,some e.2)
def donor (k : V) : Edge (Option V) := (none,some k)
def tick (K : Field V → Bool) (e : Edge V) (k : V) :=
  round (valid K) (exchange (pair e)) (exchange (donor k))

theorem commute (h : Outside e k) (z : Field (Option V)) :
    exchange (pair e) (exchange (donor k) z) = exchange (donor k) (exchange (pair e) z) := by
  have sep : MoveEffect.Separate (donor k) (pair e) := by
    simp [MoveEffect.Separate,donor,pair,h.1,h.2]
  exact MoveEffect.commute sep z

omit [DecidableEq V] in
theorem view (x : Field V) : visible (load x) = x := rfl

theorem project (e : Edge V) (z : Field (Option V)) :
    visible (exchange (pair e) z) = exchange e (visible z) := by
  funext i
  simp [visible,pair,exchange]

theorem transfer {x : Field V} (off : x k = false) :
    visible (exchange (donor k) (load x)) = toggle x k := by
  funext i
  by_cases b : i = k <;> simp [visible,exchange,donor,load,toggle,b,off]

theorem lift_fork {x : Field V} (h : Fork K e x k) :
    Missing (valid K) (exchange (pair e)) (exchange (donor k)) (load x) := by
  obtain ⟨u,off,ok,go,add,no⟩ := h
  exact ⟨ok,by rw [valid,project,view,go],by rw [valid,transfer off,add],
    by rw [← commute u,valid,project,transfer off,no]⟩

theorem readout {x : Field V} (h : Fork K e x k) :
    let G := tick K e k
    let z := load x
    Third G z ∧ visible (G z) = exchange e x ∧
    visible (G (G z)) = toggle x k ∧
    (G z none = true ∧ G (G z) none = false) ∧
    (G z (some k) = false ∧ G (G z) (some k) = true) := by
  intro G z
  obtain ⟨a,b,_,p⟩ := orbit (exchange_exchange _) (exchange_exchange _) (commute h.1) (lift_fork h)
  have one : G z = exchange (pair e) z := a
  have two : G (G z) = exchange (donor k) z := by rw [one]; exact b
  have off := h.2.1
  refine ⟨p,by rw [one,project]; rfl,by rw [two]; exact transfer off,?_,?_⟩
  · rw [two,one]
    exact ⟨rfl,off⟩
  rw [two,one]
  have u := h.1
  exact ⟨by simp [exchange,pair,u.1,u.2,z,load,off],exchange_right (donor k) z⟩

theorem detect (u : Outside e k) (z : Field (Option V)) (h : Third (tick K e k) z) :
    Barrier K e := by
  obtain ⟨w,_,_,on,no⟩ :=
    (diagnostic (exchange_exchange _) (exchange_exchange _) (commute u) (valid K)).mp ⟨z,h⟩
  rw [← commute u,valid,project] at no
  exact ⟨_,on,no⟩

theorem criterion {vs : List V} {es : List (Edge V)} (nd : vs.Nodup)
    (all : ∀ i, i ∈ vs) (conn : Connected es) (down : Down K)
    (single : ∀ i, K (atom i) = true) :
    Unequal vs K ↔ ∃ e ∈ es, ∃ k, Outside e k ∧ ∃ z, Third (tick K e k) z := by
  constructor
  · intro p
    obtain ⟨g,m,x,i,t⟩ := (ControlNetwork.criterion nd all conn down single).mp p
    exact ⟨g,m,i,t.1,_,(readout t).1⟩
  rintro ⟨g,m,i,u,z,t⟩
  exact (edge nd all conn).mpr ⟨g,m,detect u z t⟩

end UHM.ControlStock
