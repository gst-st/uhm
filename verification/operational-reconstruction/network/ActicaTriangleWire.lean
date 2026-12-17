import ActicaSignal
import ActicaResolutionCases
set_option autoImplicit false

/-! A contact acts equally at the two ends of an edge. Alternating
two edges twice cancels at their outer ends. At their common vertex
the order of the two involutions determines whether a signal remains. -/
namespace OperationalNetwork.Actica.Wire

variable {K : Type}

/-- A port names the omitted vertex and chooses a generator. -/
def triangle (G : Arena K) (a b : K) (p : Fin 3 × Bool) (i : Fin 3) :=
  if i = p.1 then G.e else cond p.2 b a

def triangleWord (i : Fin 3) : List (Fin 3 × Bool) :=
  [(i+1,false),(i+2,true),(i+1,false),(i+2,true)]

private theorem vertices : ∀ i : Fin 3, i = 0 ∨ i = 1 ∨ i = 2 := by decide

variable (G : Arena K)
local infixl:70 " ◇ " => G.mul

private def Balanced (a b : K) (v : Fin 3 → K) :=
  v 0 ◇ v 1 ◇ v 2 = G.e ∧ ∀ q i, cond q b a ◇ v i = v i ◇ cond q b a

variable {G} {a b : K}

/-- For nonidentity generators every raw contact reaches exactly two vertices. -/
theorem triangleSupport (ha : a ≠ G.e) (hb : b ≠ G.e) (p : Fin 3 × Bool) (i : Fin 3) :
    triangle G a b p i ≠ G.e ↔ i ≠ p.1 := by
  have live : cond p.2 b a ≠ G.e := by cases p.2 <;> assumption
  unfold triangle
  split <;> simp [*, -cond_eq_ite]

private theorem balanced (ha : a ◇ a = G.e) (hb : b ◇ b = G.e)
    (comm : a ◇ b = b ◇ a) (w : List (Fin 3 × Bool)) :
    Balanced G a b (pattern G (triangle G a b) w) := by
  unfold pattern
  refine List.foldlRecOn (motive := Balanced G a b) w _ ?_ ?_
  · simp [Balanced,origin,G.left,G.right]
  rintro v ⟨prod,cv⟩ ⟨k,q⟩ _
  have sq : cond q b a ◇ cond q b a = G.e := by cases q <;> assumption
  have pair (y : K) (i : Fin 3) : y ◇ cond q b a ◇ (v i ◇ cond q b a) = y ◇ v i := by
    rw [G.assoc,← G.assoc (cond q b a),cv,G.assoc,sq,G.right]
  constructor
  · rcases vertices k with rfl | rfl | rfl <;> simp [send,triangle,G.right,-cond_eq_ite]
    · rw [← G.assoc (v 0),pair,prod]
    · rw [G.assoc (v 0),cv,← G.assoc (v 0),pair,prod]
    · rw [pair,prod]
  intro r i
  have cr : cond r b a ◇ cond q b a = cond q b a ◇ cond r b a := by
    cases r <;> cases q
    · rfl
    · exact comm
    · exact comm.symm
    · rfl
  simp only [send,triangle]
  split
  · simpa only [G.right] using cv r i
  rw [← G.assoc,cv,G.assoc,cr,← G.assoc]

/-- For commuting involutions, the product stays at the identity
for every finite word, with no bound on the number of contacts. -/
theorem triangleProduct (ha : a ◇ a = G.e) (hb : b ◇ b = G.e)
    (comm : a ◇ b = b ◇ a) (w : List (Fin 3 × Bool)) :
    let v := pattern G (triangle G a b) w
    v 0 ◇ v 1 ◇ v 2 = G.e :=
  (balanced ha hb comm w).1

theorem triangleBlocked (ha : a ◇ a = G.e) (hb : b ◇ b = G.e)
    (comm : a ◇ b = b ◇ a) (i : Fin 3) (w : List (Fin 3 × Bool)) :
    ¬ Selects G (triangle G a b) i w := by
  intro h
  have prod := triangleProduct ha hb comm w
  dsimp only at prod
  have other : ∀ i : Fin 3, i+1 ≠ i ∧ i+2 ≠ i := by decide
  apply (other i).1
  apply (h (i+1)).mp
  intro h1
  apply (other i).2
  apply (h (i+2)).mp
  intro h2
  apply (h i).mpr rfl
  rcases vertices i with rfl | rfl | rfl <;>
    erw [h1,h2] at prod <;> simpa only [G.left,G.right] using prod

/-- The common vertex receives the commutator. Each other vertex
receives the same involution twice. -/
theorem trianglePattern (ha : a ◇ a = G.e) (hb : b ◇ b = G.e) (i j : Fin 3) :
    pattern G (triangle G a b) (triangleWord i) j =
      if j = i then a ◇ b ◇ a ◇ b else G.e := by
  have cover : ∀ i j : Fin 3, j = i ↔ (j ≠ i+1 ∧ j ≠ i+2) := by decide
  simp only [triangleWord,pattern,List.foldl_cons,List.foldl_nil,send,origin,triangle,cover i j]
  clear cover
  split <;> split <;> simp [*,G.left,G.right]

theorem triangleFour (ha : a ◇ a = G.e) (hb : b ◇ b = G.e)
    (ne : a ◇ b ≠ b ◇ a) (i : Fin 3) :
    (triangleWord i).length ≤ 4 ∧ Selects G (triangle G a b) i (triangleWord i) := by
  have live : a ◇ b ◇ a ◇ b ≠ G.e := by
    intro h
    apply ne
    have e := congrArg (fun x => x ◇ b ◇ a) h
    rwa [G.assoc _ b b,hb,G.right,G.assoc _ a a,ha,G.right,G.left] at e
  refine ⟨Nat.le_refl 4,?_⟩
  intro j
  rw [trianglePattern ha hb]
  split <;> simp [*]

theorem triangleFullIff (ha : a ◇ a = G.e) (hb : b ◇ b = G.e) :
    Full G (triangle G a b) ↔ a ◇ b ≠ b ◇ a := by
  constructor
  · intro full comm
    obtain ⟨w,h⟩ := full 0
    exact triangleBlocked ha hb comm 0 w h
  exact fun ne i => ⟨_,(triangleFour ha hb ne i).2⟩

open SquareMotion in
theorem squareFull :
    let a : State := (true,0)
    let b : State := (true,1)
    a ≠ SquareMotion.G.e ∧ b ≠ SquareMotion.G.e ∧ a ≠ b ∧
    Full SquareMotion.G (triangle SquareMotion.G a b) := by
  refine ⟨by decide,by decide,by decide,?_⟩
  exact (triangleFullIff (by decide) (by decide)).mpr (by decide)

open SquareMotion in
theorem squareBlocked :
    let a : State := (true,0)
    let b : State := (true,2)
    a ≠ SquareMotion.G.e ∧ b ≠ SquareMotion.G.e ∧ a ≠ b ∧
    ∀ i w, ¬ Selects SquareMotion.G (triangle SquareMotion.G a b) i w := by
  refine ⟨by decide,by decide,by decide,?_⟩
  exact triangleBlocked (by decide) (by decide) (by decide)

/-- Keep only the generators on edges incident to this vertex. -/
def triangleHeard (i : Fin 3) (w : List (Fin 3 × Bool)) :=
  (w.filter fun p => decide (i ≠ p.1)).map Prod.snd

/-- With at most three letters, distinct nonidentity involutions can
return only by silence or by repeating the same generator twice. -/
theorem triangleShort (ha : a ◇ a = G.e) (hb : b ◇ b = G.e)
    (la : a ≠ G.e) (lb : b ≠ G.e) (ne : a ≠ b) (i : Fin 3)
    {w : List (Fin 3 × Bool)} (small : w.length < 4) :
    pattern G (triangle G a b) w i = G.e ↔
      triangleHeard i w = [] ∨ triangleHeard i w = [false,false] ∨ triangleHeard i w = [true,true] := by
  have project (v : Fin 3 → K) :
      w.foldl (fun v p => send G (triangle G a b) p v) v i =
      (triangleHeard i w).foldl (fun x q => x ◇ cond q b a) (v i) := by
    clear small
    induction w generalizing v with
    | nil => rfl
    | cons p w ih =>
      rw [List.foldl_cons,ih]
      by_cases h : i = p.1 <;> simp [triangleHeard,send,triangle,h,G.right]
  have len : (triangleHeard i w).length < 4 := by
    unfold triangleHeard
    rw [List.length_map]
    exact Nat.lt_of_le_of_lt (List.length_filter_le _ _) small
  have pair {x y : K} (hx : x ◇ x = G.e) (diff : x ≠ y) : x ◇ y ≠ G.e := by
    intro h
    apply diff
    rw [← G.left y,← hx,G.assoc,h,G.right]
  have sandwich {x y : K} (hx : x ◇ x = G.e) (hy : y ≠ G.e) : x ◇ y ◇ x ≠ G.e := by
    intro h
    apply hy
    have k := congrArg (fun z => x ◇ z ◇ x) h
    rwa [G.assoc x,G.assoc _ x x,hx,G.right,← G.assoc,hx,G.left,G.right,hx] at k
  unfold pattern
  rw [project]
  generalize triangleHeard i w = qs at len ⊢
  match qs with
  | [] => simp [origin]
  | [p] => cases p <;> simp [origin,G.left,la,lb]
  | [p,q] => cases p <;> cases q <;>
      simp [origin,G.left,ha,hb,pair ha ne,pair hb ne.symm]
  | [p,q,r] => cases p <;> cases q <;> cases r <;>
      simp [origin,G.left,ha,hb,la,lb,sandwich ha lb,sandwich hb la,
        G.assoc _ a a,G.assoc _ b b,G.right]
  | _::_::_::_::rs => exact False.elim (Nat.not_lt_of_ge (Nat.le_add_left 4 rs.length) len)

/-- Every shorter word has precisely the same silent vertices as in
the commuting square control. Thus the four contacts are necessary. -/
theorem triangleMinimum (ha : a ◇ a = G.e) (hb : b ◇ b = G.e)
    (i : Fin 3) (w : List (Fin 3 × Bool)) (h : Selects G (triangle G a b) i w) :
    4 ≤ w.length := by
  have nc : a ◇ b ≠ b ◇ a := fun comm => triangleBlocked ha hb comm i w h
  have la : a ≠ G.e := fun e => nc (by rw [e,G.left,G.right])
  have lb : b ≠ G.e := fun e => nc (by rw [e,G.left,G.right])
  have ne : a ≠ b := fun e => nc (by rw [e])
  apply Nat.le_of_not_gt
  intro small
  apply squareBlocked.2.2.2 i w
  intro j
  have control := triangleShort (G := SquareMotion.G) (a := (true,0)) (b := (true,2))
    (by decide) (by decide) (by decide) (by decide) (by decide) j small
  have same := control.trans (triangleShort ha hb la lb ne j small).symm
  exact (not_congr same).trans (h j)

#print axioms triangleSupport
#print axioms triangleProduct
#print axioms triangleBlocked
#print axioms trianglePattern
#print axioms triangleFour
#print axioms triangleFullIff
#print axioms squareFull
#print axioms squareBlocked
#print axioms triangleShort
#print axioms triangleMinimum
end OperationalNetwork.Actica.Wire
