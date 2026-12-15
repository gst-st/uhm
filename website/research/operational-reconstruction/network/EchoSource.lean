import CommonTurn
set_option autoImplicit false

/-! There are two distinct operations. Combining drive instructions adds
their responses. Routing a signal through successive devices composes
their maps. An independent address-copy test constrains a double pass.
No angle, axes, skew product or dimension is part of these data. -/
namespace OperationalNetwork.EchoSource
open WordResponse

abbrev Drive (A I : Type) := List A → (I → Int) → I → Int
abbrev ones (I : Type) : I → Int := fun _ => 1

structure Bench {A I : Type} (D : Drive A I) where
  port : I
  word : ∀ x y v i, D (x ++ y) v i = D x v i + D y v i
  add : ∀ x (v w : I → Int) i, D x (fun j => v j + w j) i = D x v i + D x w i
  copy : ∀ x (v : I → Int) i, D x (D x (fun _ => v i)) port = D x (D x v) i
  ceiling : ∃ b, ∀ x, D x (D x (ones I)) port ≤ b

/-- A reversed circuit is a separate primitive operation on devices.
The law is reversal of order, not the existence of an inverse map.
Only the odd part is required to be available as a word. -/
structure Wiring {A I : Type} (D : Drive A I) (R : Type) where
  run : R → (I → Int) → I → Int
  link : R → R → R
  back : R → R
  input : List A → R
  emit : R → List A
  wire : ∀ a b v, run (link a b) v = run a (run b v)
  reverse : ∀ a b v, run (back (link a b)) v = run (back b) (run (back a) v)
  twice : ∀ a v, run (back (back a)) v = run a v
  forward : ∀ x v, run (input x) v = D x v
  odd : ∀ x v i, run (back (input x)) v i = -D x v i
  replay : ∀ a v i, D (emit a) v i = run a v i - run (back a) v i

variable {A I R : Type} {D : Drive A I}

def Bench.q (B : Bench D) (x : List A) := -D x (D x (ones I)) B.port
def Wiring.turn (W : Wiring D R) (x y : List A) := W.emit (W.link (W.input x) (W.input y))

theorem integerScale (f : Int → Int) (add : ∀ a b, f (a+b) = f a + f b)
    (n : Int) : f n = n * f 1 := by
  have zero : f 0 = 0 := by
    have e := add 0 0
    rw [Int.add_zero] at e
    omega
  have nat (m : Nat) : f m = (m : Int) * f 1 := by
    induction m with
    | zero => rw [Int.natCast_zero,zero,Int.zero_mul]
    | succ m ih => rw [Int.natCast_succ,add,ih,Int.add_mul,Int.one_mul]
  cases n with
  | ofNat n => exact nat n
  | negSucc n =>
    have eq := add (-((n+1 : Nat) : Int)) (n+1 : Nat)
    rw [Int.add_left_neg,zero,nat] at eq
    change f (-((n+1 : Nat) : Int)) = -((n+1 : Nat) : Int) * f 1
    rw [Int.neg_mul]
    omega

theorem scaled (f : (I → Int) → Int)
    (add : ∀ v w, f (fun j => v j + w j) = f v + f w) (v : I → Int) (n : Int) :
    f (fun j => n * v j) = n * f v := by
  have h (a b : Int) : f (fun j => (a+b) * v j) =
      f (fun j => a * v j) + f (fun j => b * v j) := by
    simp only [Int.add_mul,add]
  simpa only [Int.one_mul] using integerScale (fun m => f (fun j => m * v j)) h n

theorem Bench.scale (B : Bench D) (x : List A) (n : Int) (v : I → Int) (i : I) :
    D x (fun j => n * v j) i = n * D x v i :=
  scaled (fun s => D x s i) (fun r s => B.add x r s i) v n

theorem Bench.negative (B : Bench D) (x : List A) (v : I → Int) (i : I) :
    D x (fun j => -v j) i = -D x v i := by
  simpa only [Int.neg_mul,Int.one_mul] using B.scale x (-1) v i

theorem Bench.sub (B : Bench D) (x : List A) (v w : I → Int) (i : I) :
    D x (fun j => v j - w j) i = D x v i - D x w i := by
  simp only [Int.sub_eq_add_neg]
  rw [B.add,B.negative]

theorem Bench.echo (B : Bench D) (x : List A) (v : I → Int) (i : I) :
    D x (D x v) i = -B.q x * v i := by
  rw [← B.copy]
  have e : (fun _ : I => v i) = (fun j : I => v i * ones I j) := by
    funext j; rw [ones,Int.mul_one]
  rw [e,show D x (fun j => v i * ones I j) =
    (fun j => v i * D x (ones I) j) from funext (B.scale x _ _),B.scale,q,Int.neg_neg,Int.mul_comm]

theorem Bench.empty (B : Bench D) (v : I → Int) (i : I) : D [] v i = 0 := by
  have e := B.word [] [] v i
  rw [List.nil_append] at e
  omega

theorem Bench.expand (B : Bench D) (x y : List A) :
    effect B.q x y = -(D x (D y (ones I)) B.port + D y (D x (ones I)) B.port) := by
  unfold effect q
  rw [B.word,show D (x ++ y) (ones I) = (fun i => D x (ones I) i + D y (ones I) i)
    from funext (B.word _ _ _),B.add,B.add]
  omega

theorem Bench.polar (B : Bench D) (x y : List A) (v : I → Int) (i : I) :
    D x (D y v) i + D y (D x v) i = -effect B.q x y * v i := by
  have e := B.echo (x ++ y) v i
  rw [B.word,show D (x ++ y) v = (fun i => D x v i + D y v i) from funext (B.word _ _ _),
    B.add,B.add,B.echo,B.echo,Int.neg_mul,Int.neg_mul,Int.neg_mul] at e
  rw [effect,Int.neg_mul,Int.sub_mul,Int.sub_mul]
  omega

theorem Bench.pair (B : Bench D) : PairLaw B.q := by
  refine ⟨by rw [q,B.empty,Int.neg_zero],?_⟩
  intro a b w
  have e : effect B.q (a::w) [b] = effect B.q [a] [b] + effect B.q w [b] := by
    change effect B.q ([a] ++ w) [b] = _
    rw [B.expand,B.expand,B.expand,B.word,show D ([a] ++ w) (ones I) =
      (fun i => D [a] (ones I) i + D w (ones I) i) from funext (B.word _ _ _),B.add]
    omega
  simp only [effect,List.cons_append] at e ⊢
  omega

theorem Bench.bounded (B : Bench D) : ∃ b, ∀ x, b ≤ B.q x := by
  obtain ⟨b,p⟩ := B.ceiling
  exact ⟨-b,fun x => Int.neg_le_neg (p x)⟩

theorem Wiring.comm (W : Wiring D R) (B : Bench D) (x y : List A) (v : I → Int) (i : I) :
    D (W.turn x y) v i = D x (D y v) i - D y (D x v) i := by
  rw [turn,W.replay,W.wire,W.reverse,W.forward,W.forward,W.odd,
    show W.run (W.back (W.input x)) v = (fun i => -D x v i) from funext (W.odd x v),
    B.negative,Int.neg_neg]

/-- The physical reversal of a drive supplies its negative twice.
Adding one original copy supplies the negative once. -/
theorem Wiring.cancel (W : Wiring D R) (B : Bench D) (x : List A) :
    ∃ u, ∀ v i, D (x ++ u) v i = 0 := by
  refine ⟨x ++ W.emit (W.back (W.input x)),?_⟩
  intro v i
  rw [B.word,B.word,W.replay,W.twice,W.odd,W.forward]
  omega

theorem Wiring.valid (W : Wiring D R) (B : Bench D) : WordResponse.Experiment B.q := by
  refine ⟨B.pair,B.bounded,?_⟩
  intro a
  obtain ⟨u,zero⟩ := W.cancel B [a]
  have e (v i) : D (a::u) v i = 0 := zero v i
  refine ⟨u,by rw [Bench.q,e,Int.neg_zero],?_,?_⟩
  · intro b
    have eq : D (b::a::u) = D [b] := by
      funext v i
      change D ([b] ++ (a::u)) v i = _
      rw [B.word,e,Int.add_zero]
    rw [Bench.q,Bench.q,eq]
  intro b
  have eq : D ((a::u) ++ [b]) = D [b] := by
    funext v i
    rw [B.word,e,Int.zero_add]
  rw [Bench.q,Bench.q,eq]

#print axioms Bench.echo
#print axioms Wiring.valid
#print axioms Wiring.comm

end OperationalNetwork.EchoSource
