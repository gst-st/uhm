import BellBirth
set_option autoImplicit false

/-! One signed generator. Moving away from zero adds an address,
moving towards zero removes it. After crossing zero the two palettes
exchange roles. The counter is the number of distinct available messages.
No fitted response curve is used to generate a message. -/
namespace OperationalNetwork.Bell.Birth
open WordResponse

def level : List Bool → Int
  | [] => 0
  | s :: w => (if s then 1 else -1) + level w

def reverse (w : List Bool) := w.reverse.map Bool.not

theorem join (v w : List Bool) : level (v ++ w) = level v + level w := by
  induction v with
  | nil => simp [level]
  | cons s v ih => rw [List.cons_append,level,level,ih,Int.add_assoc]

theorem opposite (w : List Bool) : level (reverse w) = -level w := by
  induction w with
  | nil => rfl
  | cons s w ih =>
    have k : reverse (s :: w) = reverse w ++ [!s] := by simp [reverse]
    rw [k,join,ih]
    cases s <;> simp [level] <;> omega

variable (a b : Nat)

def atLevel : Int → List (Report Nat Nat)
  | .ofNat n => board a b n
  | .negSucc n => board b a (n+1)

def messages (w : List Bool) := atLevel a b (level w)
def read (w : List Bool) : Int := (messages a b w).length

/-- The whole menu is restored, including the address of each message. -/
theorem restore (l x r : List Bool) :
    messages a b (l ++ (x ++ reverse x) ++ r) = messages a b (l ++ r) := by
  simp only [messages,join,opposite,Int.add_right_neg,Int.add_zero]

def offset (s : Bool) (n : Nat) : Int := if s then n else -(n:Int)

theorem side (s : Bool) (n : Nat) :
    atLevel a b (offset s n) = board (if s then a else b) (if s then b else a) n := by
  cases s <;> cases n <;> rfl

/-- A step away from zero appends precisely the new contacts. -/
theorem outward (w : List Bool) (s : Bool) (n : Nat) (h : level w = offset s n) :
    messages a b (w ++ [s]) = messages a b w ++
      layer (List.range (if s then a else b)) (List.range (if s then b else a))
        n (List.range n).reverse := by
  have next : level (w ++ [s]) = offset s (n+1) := by
    rw [join,h]
    cases s <;> simp [level,offset] <;> omega
  rw [messages,next,side,push,messages,h,side]

/-- A step towards zero retracts the incident contacts alone. -/
theorem inward (w : List Bool) (s : Bool) (n : Nat) (h : level w = offset s (n+1)) :
    messages a b (w ++ [!s]) = retract n (messages a b w) := by
  have next : level (w ++ [!s]) = offset s n := by
    rw [join,h]
    cases s <;> simp [level,offset] <;> omega
  rw [messages,next,side,messages,h,side,pop]

/-- The running device keeps a signed top and the current list.
It never needs the earlier commands, a predicted count or a rebuilt menu. -/
abbrev State := Int × List (Report Nat Nat)

def step (r : State) (s : Bool) : State :=
  let n := r.1.natAbs
  let l := if r.1 = offset s n then
      r.2 ++ layer (List.range (if s then a else b)) (List.range (if s then b else a))
        n (List.range n).reverse
    else retract (n-1) r.2
  (r.1 + (if s then 1 else -1),l)

theorem update (w : List Bool) (s : Bool) :
    step a b (level w,messages a b w) s = (level (w ++ [s]), messages a b (w ++ [s])) := by
  apply Prod.ext
  · rw [join,level,level,Int.add_zero]
    rfl
  dsimp only [step]
  split
  · rename_i h
    exact (outward a b w s _ h).symm
  · rename_i h
    have oppositeSide : level w = offset (!s) ((level w).natAbs - 1 + 1) := by
      cases s <;> simp [offset] at h ⊢ <;> omega
    have k := inward a b w (!s) _ oppositeSide
    rw [Bool.not_not] at k
    exact k.symm

theorem run (w : List Bool) :
    w.foldl (step a b) (0,[]) = (level w,messages a b w) := by
  suffices all : ∀ (l r : List Bool),
      r.foldl (step a b) (level l,messages a b l) =
        (level (l ++ r),messages a b (l ++ r)) from all [] w
  intro l r
  induction r generalizing l with
  | nil => simp
  | cons s r ih =>
    rw [List.foldl_cons,update,ih,List.append_assoc,List.singleton_append]

private theorem properties (n k : Nat) :
    (board a b n).Nodup ∧ (Fits (board a b n) k ↔ (board a b n).length ≤ k) := by
  have nd (i : Nat) : (List.range i).Nodup := by
    apply List.pairwise_iff_getElem.mpr
    intro j l hj hl lt
    rw [List.getElem_range,List.getElem_range]
    exact Nat.ne_of_lt lt
  refine ⟨distinct (nd a) (nd b) (List.pairwise_reverse.mpr ((nd n).imp (fun h => Ne.symm h))),?_⟩
  rw [budget,← Int.ofNat_le (m := (board a b n).length),board,size]
  simp only [List.length_reverse,List.length_range]

/-- Every word, including a mixed history, offers exactly as many
distinguishable reports as the smallest correct register has slots. -/
theorem capacity (w : List Bool) (k : Nat) :
    (messages a b w).Nodup ∧ (Fits (messages a b w) k ↔ read a b w ≤ k) := by
  rw [read,Int.ofNat_le]
  unfold messages
  cases level w with
  | ofNat n => exact properties a b n k
  | negSucc n => exact properties b a (n+1) k

private theorem count (n : Nat) :
    2*((board a b n).length:Int) =
    (n:Int)*n*((a:Int)+b) + (n:Int)*((a:Int)-b) := by
  rw [board,size,List.length_reverse,List.length_range,List.length_range,List.length_range,
    Int.mul_add,← Int.mul_assoc 2 (Capacity.pairs n),Capacity.triangular]
  simp only [Int.mul_sub,Int.mul_one,Int.sub_mul,Int.mul_add]
  omega

/-- Signed response derived by counting contacts on the two sides. -/
theorem response (w : List Bool) :
    2*read a b w = level w * level w * ((a:Int)+b) + level w * ((a:Int)-b) := by
  unfold read messages
  cases level w with
  | ofNat n => exact count a b n
  | negSucc n =>
    rw [atLevel,count,show Int.negSucc n = -((↑(n+1 : Nat)) : Int) from rfl,
      Int.neg_mul,Int.mul_neg,Int.neg_neg,Int.neg_mul,Int.add_comm (b:Int),Int.mul_sub,
      Int.mul_sub]
    omega

theorem calibration : read a b [true] = a ∧ read a b [false] = b := by
  have p := response a b [true]
  have q := response a b [false]
  rw [show level [true] = 1 from rfl,Int.one_mul,Int.one_mul,Int.one_mul] at p
  rw [show level [false] = -1 from rfl,Int.neg_one_mul,Int.neg_neg,Int.one_mul,
    Int.neg_one_mul] at q
  constructor <;> omega

theorem switch (x : List Bool) : Hidden (read a b) x (reverse x) := by
  intro l r
  have plus := response a b (l ++ x ++ r)
  have minus := response a b (l ++ reverse x ++ r)
  have base := response a b (l ++ r)
  have up := response a b x
  have down := response a b (reverse x)
  simp only [join,opposite,Int.add_mul,Int.mul_add,Int.neg_mul,Int.mul_neg,Int.neg_neg]
    at plus minus base up down
  have blank : read a b [] = 0 := rfl
  omega

theorem routing : Routing (read a b) := by
  refine ⟨⟨rfl,fun _ => Int.natCast_nonneg _⟩,fun x => ⟨reverse x,?_,switch a b x⟩⟩
  intro l r
  rw [read,restore]
  rfl

#print axioms restore
#print axioms outward
#print axioms inward
#print axioms run
#print axioms capacity
#print axioms response
#print axioms calibration
#print axioms switch
#print axioms routing
end OperationalNetwork.Bell.Birth
