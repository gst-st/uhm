import Std

/-! Independent coefficient calculation for the scale-free collision bound.
Use explicit exponent tuples and the original difference of fractions.
This program checks the polynomial step outside the theorem kernel. -/
set_option autoImplicit false
namespace ContrastReplay

abbrev Exponent := Nat × Nat × Nat × Nat × Nat
abbrev Poly := Std.HashMap Exponent Int
abbrev Form := Vector Int 5

def term (p : Poly) (k : Exponent) (x : Int) : Poly :=
  p.insert k (p.getD k 0 + x)

def plus (a b : Form) := a.zipWith (·+·) b

def increase (m : Exponent) (i : Nat) : Exponent :=
  let (a,b,c,d,e) := m
  match i with
  | 0 => (a+1,b,c,d,e)
  | 1 => (a,b+1,c,d,e)
  | 2 => (a,b,c+1,d,e)
  | 3 => (a,b,c,d+1,e)
  | _ => (a,b,c,d,e+1)

def mult (p : Poly) (f : Form) : Poly := Id.run do
  let mut t : Poly := {}
  for (k,x) in p do
    for i in [:5] do
      if f[i]! != 0 then t := term t (increase k i) (x*f[i]!)
  return t

def sub (p q : Poly) (c : Int) : Poly := Id.run do
  let mut out := p
  for (k,x) in q do
    out := term out k (-c*x)
  return out

def squared (forms : List Form) : Poly :=
  let one : Poly := term {} (0,0,0,0,0) 1
  (forms ++ forms).foldl mult one

-- a, b-a, i, j-i, S-i-j, in that order.
def a : Form := #v[1,0,0,0,0]
def b : Form := #v[1,1,0,0,0]
def i : Form := #v[0,0,1,0,0]
def j : Form := #v[0,0,1,1,0]
def s := plus i j
def rest : Form := #v[0,0,2,1,1]
def twice := plus (plus a b) (plus s s)

def denom (c : Form) : List Form :=
  [plus c s, plus c rest, plus c i, plus c j]

def cross (c d k h : Form) : Poly :=
  -- 2(c+S)(c+k) - (2c+S)(c+s). Unlike the generator there
  -- is no expansion by the two components of this numerator.
  let f := fun p => sub (mult (mult p (plus (plus c rest) (plus c rest))) (plus c k))
                       (mult (mult p (plus (plus c c) rest)) (plus c s)) 1
  f (f (squared ([c,k,plus c h] ++ denom d)))

def compute (factor : Int) : Poly := Id.run do
  let left := squared ([twice] ++ denom a ++ denom b)
  let inner := squared ([twice,i,j] ++ (denom a).tail ++ (denom b).tail)
  let mut out := sub left inner factor
  for (c,d) in [(a,b),(b,a)] do
    for (k,h) in [(i,j),(j,i)] do
      out := sub out (cross c d k h) factor
  return out

def volume (n : Nat) : Rat :=
  let gap : Rat := 141/50000
  21*(1-(1-gap)^n)^2 - 210*(4*(n:Rat)*(n-1:Nat)*gap^2)^2

end ContrastReplay

open ContrastReplay
def main : IO Unit := do
  let mut positive := 0
  for ((u,v,x,y,z),c) in compute 16 do
    unless u+v+x+y+z == 18 && c ≥ 0 do throw (IO.userError "negative or inhomogeneous")
    if c > 0 then positive := positive + 1
  unless positive > 0 && (compute 17).toList.any (fun kv => kv.2 < 0) do
    throw (IO.userError "negative control failed")
  unless volume 5 > 4/1000 && volume 6 > 57/10000 &&
         (141/50000:Rat)^2/32 < (4994368923149319267/10^22:Rat)^2 do
    throw (IO.userError "insufficient margin")
  IO.println s!"{positive} positive coefficients, no negative terms. Volume and gain margins hold."
