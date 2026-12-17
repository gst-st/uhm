import ActicaEpochSensor
import ActicaRetentionMemory
set_option autoImplicit false

namespace UHM.EpochSweep
open OperationalNetwork.Actica Temporal Epoch Retention Triangle Wire

def verify : IO Unit := do
  let lit := Sensor.Example.contact
  let some (a,b) := Memory.calibrate G lit | throw (IO.userError "no calibration")
  let mut probes := 0
  let mut flows := 0
  let mut clocks := 0
  for z in G.names do
    for x in G.names do
      for y in G.names do
        let (hit,s) := Sensor.scan G lit x y z
        unless s == z && hit == (x != y) do throw (IO.userError "probe or signal")
        probes := probes + 1
      let (bit,s) := Sensor.scan G lit x a z
      let f := Memory.turn G x (Memory.latch G a b bit)
      let mut current := s
      for _ in [:10] do
        let next := f current
        if current == next then throw (IO.userError "motion stopped")
        current := next
      flows := flows + 1
    let d := instrument z
    for i in List.finRange 3 do
      for inv in [false,true] do
        for x in List.finRange 11 do
          let s := d.read ((lamps (fun _ => inv)).trace x i) [true,true,false,false] 3
          unless d.pulse s == (advance (advance x) == 1) do
            throw (IO.userError "wrong local marker")
          clocks := clocks + 1
  IO.println s!"restored probes={probes} continuing trajectories={flows} local starts={clocks}"

#eval verify
end UHM.EpochSweep
