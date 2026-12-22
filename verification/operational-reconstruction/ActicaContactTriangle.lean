import ActicaContactSweep
import ActicaArrivalTrial
set_option autoImplicit false

/-! No target labels in preparation. An independent circuit and return
predict the exact ambiguity of the acquired readout. -/
namespace UHM.ContactTrace.Ring
open ActicaReturnFamily Arrival
variable {n : Nat} [NeZero n] {X : Type}

theorem residue (u v : Int) :
    mark n u = mark n v ↔ (u-v) % (n : Int) = 0 := by
  constructor
  · intro h
    have val (i : Int) : ((mark n i).val : Int) = i % n :=
      Int.toNat_of_nonneg (Int.emod_nonneg i (by exact_mod_cast NeZero.ne n))
    have e := (val u).symm.trans ((congrArg (fun i : Fin n => (i.val : Int)) h).trans (val v))
    rw [Int.sub_emod,e,Int.sub_self,Int.zero_emod]
  · intro h
    apply Fin.ext
    apply congrArg Int.toNat
    calc
      u % (n : Int) = ((u-v)+v) % n := by rw [Int.sub_add_cancel]
      _ = v % n := by rw [Int.add_emod,h,Int.zero_add,Int.emod_emod]

def packet (n : Nat) [NeZero n] (T : X → X → Int) (b c : X) (phase : Int) (x : X) :=
  mark n (phase + T x b - T x c)

theorem calibrated (k : Nat) (half : k+k=n+1) (T : X → X → Int) (x y z : X) (phase : Int)
    (s : Device (Fin n)) (ds : List Pause) (budget : n ≤ 2*(ds.length+1))
    (later other : List Pause) (d e : Pause) :
    let a := mark n 0
    let r := packet n T y z phase
    let u := run reflect (sensor n) a (start reflect a (mark n 1) (r x) s) ds
    test reflect (sensor n) a (idle reflect (run reflect (sensor n) a u later) d) (r x) =
      test reflect (sensor n) a (idle reflect (run reflect (sensor n) a u other) e) (r y) ↔
      (circuit T x y z - loop T x z) % (n : Int) = 0 := by
  refine (restored k half (packet n T y z phase x) s ds budget later other d e
    (packet n T y z phase y)).trans ?_
  obtain ⟨c,p⟩ := predict T x y z
  rw [← p,← c]
  unfold packet
  rw [residue]
  unfold contrast
  rw [show phase + T x y - T x z - (phase + T y y - T y z) =
    T x y - T y y - (T x z - T y z) by omega]

/-- Both challenges were dark. After acquisition, merging the two
taps with OR would hide the restored distinction. -/
theorem swapPorts (s : Device (Fin 7)) (d e : Pause) :
    let r := packet 7 (Triangle.travel false) 1 2 2
    let t := start reflect (mark 7 0) (mark 7 1) (r 0) s
    let u := run reflect (sensor 7) (mark 7 0) t [d,e]
    let check := test reflect (sensor 7) (mark 7 0)
    check t (r 0) = (false,false) ∧ check t (r 1) = (false,false) ∧
    check u (r 0) = (false,true) ∧ check u (r 1) = (true,false) := by
  let r := packet 7 (Triangle.travel false) 1 2 2
  have law := (laws (n := 7) 4 rfl).1
  have h := beginAt law (mark 7 0) (mark 7 1) (r 0) (involution _) (involution _) s
  have g := ((h.step (a := mark 7 0) (sensor 7) law d).step
    (a := mark 7 0) (sensor 7) law e)
  dsimp only
  unfold run
  rw [List.foldl_cons,List.foldl_cons,List.foldl_nil,h.transfer (sensor 7) law,
    h.transfer (sensor 7) law,g.transfer (sensor 7) law,g.transfer (sensor 7) law]
  decide

end UHM.ContactTrace.Ring
