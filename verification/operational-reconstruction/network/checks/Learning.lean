import ActicaInductionRevision
set_option autoImplicit false

/-! Input consists of the contact table, the source and observed
replies. The transition has no access to the hidden response table.
The ordinary and crossed starts use the first observation as anchor. -/
open UHM.ContactTransport UHM.SelfExperiment UHM.ContactLearning

private def trace (L : Nat → Nat → Nat) (m a b r u v i j x y z : Nat) : String := Id.run do
  let c := setting L (r,a,b) 1
  let p := store L (r,b) a c i
  let q := store L (b,r) u v j
  let err := residual L q (r,a) y z (i+j)
  let mut row := #[c, effect L q y]
  for k in [:m+1] do
    let pair := trial L p q a u k
    row := row ++ #[run L p a k,run L q u k,pair.1,pair.2]
  for t in [:m] do
    let start := (UHM.ContactLearning.read L p t).2.2
    row := row ++ #[start,effect L q t,effect L err t,corrected L q err t]
  row := row ++ #[effect L p (effect L p x),corrected L q err y]
  return String.intercalate " " (row.toList.map toString)

def main : IO Unit := do
  let input ← IO.getStdin
  repeat
    let line ← input.getLine
    if line.isEmpty then break
    let some (m::a::b::r::u::v::i::j::x::y::z::rest) :=
      (line.trimAscii.toString.splitOn " ").mapM String.toNat?
      | throw (IO.userError "invalid trial")
    unless m > 0 && rest.length == m*m && (rest ++ [a,b,r,u,v,x,y,z]).all (· < m) do
      throw (IO.userError "out of range")
    let table := rest.toArray
    IO.println (trace (fun l t => table[l*m+t]!) m a b r u v i j x y z)
