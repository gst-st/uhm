import Std

/-! Standalone replay of the four population-dependent contrast bounds.
Keep explicit exponent tuples and apply the centred difference twice.
This checks integer coefficients by execution outside the theorem kernel. -/
set_option autoImplicit false
namespace WarpReplay

abbrev Exponent := Nat × Nat × Nat × Nat × Nat
abbrev Poly := Std.HashMap Exponent Int
abbrev Form := Vector Int 5

def plus (a b : Form) := a.zipWith (· + ·) b
def twice (a : Form) := plus a a

def increase (m : Exponent) (i : Nat) : Exponent :=
  let (a,b,c,d,e) := m
  match i with
  | 0 => (a+1,b,c,d,e)
  | 1 => (a,b+1,c,d,e)
  | 2 => (a,b,c+1,d,e)
  | 3 => (a,b,c,d+1,e)
  | _ => (a,b,c,d,e+1)

def mult (p : Poly) (f : Form) : Poly := Id.run do
  let mut out : Poly := {}
  for (k,x) in p do
    for i in [:5] do
      if f[i]! != 0 then
        let e := increase k i
        out := out.insert e (out.getD e 0 + x*f[i]!)
  return out

def sub (p q : Poly) (factor : Int) : Poly := Id.run do
  let mut out := p
  for (e,x) in q do
    out := out.insert e (out.getD e 0 - factor*x)
  return out

def squared (forms : List Form) : Poly :=
  let one : Poly := ({} : Poly).insert (0,0,0,0,0) 1
  (forms ++ forms).foldl mult one

-- Set d=j-i, r=S-i-j, m=min(d,r). Use independent coordinates
-- min(a,m), |a-m|, |d-r|, i, b-a.
structure Cone where
  a : Form
  b : Form
  i : Form
  j : Form
  S : Form

def cone (dLarge aLarge : Bool) : Cone :=
  let a : Form := if aLarge then #v[1,1,0,0,0] else #v[1,0,0,0,0]
  let m : Form := if aLarge then #v[1,0,0,0,0] else #v[1,1,0,0,0]
  let i : Form := #v[0,0,0,1,0]
  let d := if dLarge then plus m #v[0,0,1,0,0] else m
  -- S=2i+d+r=2i+2m+|d-r| on both sides.
  ⟨a, plus a #v[0,0,0,0,1], i, plus i d, plus (twice m) #v[0,0,1,2,0]⟩

def dominates (a b : Form) : Bool :=
  (a.zipWith (· - ·) b).toList.all (· ≥ 0)

def compute (u : Cone) (factor : Int) : Except String Poly := do
  let ⟨a,b,i,j,S⟩ := u
  let s := plus i j
  let T := plus (plus a b) S
  let t2 := plus (plus a b) (twice s)
  unless dominates b a && dominates j i && dominates S s do
    throw "inconsistent spectator cone"
  let denom := fun c => [plus c s, plus c S, plus c i, plus c j]
  let left := squared ([S,t2] ++ denom a ++ denom b)
  let inner := squared ([T,t2,i,j] ++ (denom a).tail ++ (denom b).tail)
  let mut out := sub left inner factor
  for (c,d) in [(a,b),(b,a)] do
    for (k,h) in [(i,j),(j,i)] do
      -- Choose max(S,2k) by checking every ray, independent of cone labels.
      unless dominates S (twice k) || dominates (twice k) S do
        throw "centre changes within cone"
      let peak := if dominates S (twice k) then S else twice k
      -- 2(c+S)(c+k) - (2c+max(S,2k))(c+s).
      let difference := fun p =>
        sub (mult (mult p (twice (plus c S))) (plus c k))
            (mult (mult p (plus (twice c) peak)) (plus c s)) 1
      let base := squared ([T,c,k,plus c h] ++ denom d)
      out := sub out (difference (difference base)) factor
  return out

end WarpReplay

open WarpReplay
def main : IO Unit := do
  let mut counts := #[]
  for dLarge in [true,false] do
    for aLarge in [true,false] do
      let poly ← IO.ofExcept (compute (cone dLarge aLarge) 16)
      let mut positive := 0
      for ((u,v,x,y,z),c) in poly do
        unless u+v+x+y+z == 20 && c ≥ 0 do
          throw (IO.userError "negative or inhomogeneous")
        if c > 0 then positive := positive + 1
      counts := counts.push positive
  unless counts == #[9776,9198,7426,7172] do
    throw (IO.userError "unexpected positive counts")
  let bad ← IO.ofExcept (compute (cone false false) 17)
  unless bad.toList.any (fun kv => kv.2 < 0) do
    throw (IO.userError "negative control failed")
  IO.println s!"{counts} positive coefficients, no negative terms. Multiplier 17 rejected."
