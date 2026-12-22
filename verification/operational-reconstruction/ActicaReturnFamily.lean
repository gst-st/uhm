import ActicaReturnControls
set_option autoImplicit false

/-! Every positive period beyond the first occurs on a finite source.
One contact table, with the two roles interchanged, realizes both
a prescribed long period and the earliest possible response return. -/
namespace UHM.ActicaReturnFamily
open OperationalNetwork.Actica.Autonomy
open ActicaReturnControls ContactTransport Recipe ContactScale
open ActicaOrbit ActicaContactFormation OrbitImage EncounterRecurrence

variable {n : Nat} [NeZero n]

def mark (n : Nat) [NeZero n] (i : Int) : Fin n :=
  ⟨(i % n).toNat,by
    have pos : 0 < n := Nat.pos_of_ne_zero (NeZero.ne n)
    have lt := Int.emod_lt_of_pos i (show 0 < (n : Int) by omega)
    omega⟩

private theorem read (i : Int) : ((mark n i).val : Int) = i % n :=
  Int.toNat_of_nonneg (Int.emod_nonneg i (by exact_mod_cast NeZero.ne n))

private theorem repr (x : Fin n) : mark n x.val = x := by
  apply Fin.ext
  have e := read (n := n) x.val
  rw [Int.emod_eq_of_lt (by omega) (by omega)] at e
  omega

def reflect (s x : Fin n) := mark n ((s.val : Int) + s.val - x.val)
def expand (s x : Fin n) := reflect x s

private theorem mirror (s x : Int) :
    reflect (mark n s) (mark n x) = mark n (s+s-x) := by
  apply Fin.ext
  have e : ((reflect (mark n s) (mark n x)).val : Int) = (mark n (s+s-x)).val := by
    unfold reflect
    rw [read,read,read,read]
    conv => rhs; rw [Int.sub_emod,Int.add_emod]
    conv => lhs; rw [Int.sub_emod,Int.emod_emod]
  omega

private theorem scale (s x : Int) :
    expand (mark n s) (mark n x) = mark n (x+x-s) := mirror x s

theorem involution (s x : Fin n) : reflect s (reflect s x) = x := by
  rw [← repr s, ← repr x,mirror,mirror,show ∀ u v : Int, u+u-(u+u-v)=v by omega]

theorem rightOnto (k : Nat) (half : k+k=n+1) (s : Fin n) :
    Function.Surjective (expand s) := by
  intro y
  let z : Int := (y.val : Int) + s.val
  refine ⟨mark n ((k : Int)*z),?_⟩
  have eq : (k : Int)*z+k*z-s.val = (y.val : Int) + n*z := by
    rw [← Int.add_mul,show (k : Int)+k=(n : Int)+1 by omega,Int.add_mul,Int.one_mul]
    unfold z
    omega
  conv => lhs; arg 1; rw [← repr s]
  rw [scale,eq]
  apply Fin.ext
  change ((↑y.val + ↑n*z) % (n : Int)).toNat = y.val
  rw [Int.add_mul_emod_self_left]
  exact congrArg Fin.val (repr y)

theorem laws (k : Nat) (half : k+k=n+1) :
    Law (@reflect n _) ∧ Law (@expand n _) := by
  constructor
  · refine ⟨fun s y => ⟨reflect s y,involution s y⟩,
      fun s => Function.LeftInverse.injective (involution s),(overlap _).mpr ?_⟩
    intro a b x
    rw [← repr a,← repr b,← repr x,mirror,mirror,mirror,mirror,mirror]
    exact congrArg (mark n) (by omega)
  · refine ⟨rightOnto k half,fun s =>
      (invertible (cyclicOfOnto (List.finRange n) List.mem_finRange (rightOnto k half s))).1,
      (overlap _).mpr ?_⟩
    intro a b x
    rw [← repr a,← repr b,← repr x,scale,scale,scale,scale,scale]
    exact congrArg (mark n) (by omega)


private theorem start (size : 2 < n) : mark n 0 ≠ mark n 1 := by
  intro eq
  have u := read (n := n) 0
  have v := read (n := n) 1
  rw [Int.emod_eq_of_lt (by decide) (by omega)] at u v
  rw [eq] at u
  omega

private theorem production (L : Fin n → Fin n → Fin n)
    (step : ∀ x y, L x y = reflect x y ∨ L y x = reflect x y) :
    Origin L (mark n 0) (mark n 1) := by
  let seeds := pair (mark n 0) (mark n 1)
  let P := fun i : Nat => ∃ r : Recipe Bool, r.make L seeds = mark n i
  have next (i : Nat) (u : P i) (v : P (i+1)) : P (i+2) := by
    obtain ⟨p,hp⟩ := u
    obtain ⟨q,hq⟩ := v
    have e : reflect (mark n ↑(i+1 : Nat)) (mark n i) = mark n ↑(i+2 : Nat) := by
      rw [mirror]; exact congrArg (mark n) (by omega)
    rcases step (q.make L seeds) (p.make L seeds) with h|h
    · exact ⟨.join q p,h.trans (by rw [hq,hp]; exact e)⟩
    · exact ⟨.join p q,h.trans (by rw [hq,hp]; exact e)⟩
  have every (i : Nat) : P i ∧ P (i+1) := by
    induction i with
    | zero => exact ⟨⟨.leaf false,rfl⟩,⟨.leaf true,rfl⟩⟩
    | succ i ih => exact ⟨ih.2,next i ih.1 ih.2⟩
  intro x
  obtain ⟨p,h⟩ := (every x.val).1
  exact ⟨p,congrArg L ((repr x).symm.trans h.symm)⟩

private theorem complete (L M : Fin n → Fin n → Fin n) (swap : ∀ x y, L x y = M y x)
    (law : Law L) (rev : Law M) (ne : mark n 0 ≠ mark n 1)
    (origin : Origin L (mark n 0) (mark n 1)) :
    Control L (mark n 0) (mark n 1) := by
  have movable : Active L := by
    intro x y
    obtain ⟨s,rfl⟩ := rev.onto x y
    rw [← swap]
    exact .act s .start
  have faith : Function.Injective L := by
    intro x y e
    apply rev.cancel x
    rw [← swap,← swap,e]
  have change : OrderEffect L := by
    refine ⟨mark n 1,mark n 0,fun eq => ne ?_⟩
    have stable : L (mark n 0) (mark n 1) = mark n 1 :=
      faith ((law.unique _ _ _).mp (fun x => congrFun eq.symm x)).symm
    apply rev.cancel (mark n 1)
    rw [← swap,← swap,stable]
    exact (law.honest faith _).symm
  have ret := returns (List.finRange n) List.mem_finRange law
  exact ⟨(base L).1,(base L).2.1,movable,change,law,faith,
    (exactRecord (List.finRange n) List.mem_finRange movable).mpr (output ret),
    ⟨certify L law.consistency⟩,origin,alignOfCenter movable (law.honest faith),ne⟩


theorem partners (k : Nat) (half : k+k=n+1) (size : 2 < n) :
    Control reflect (mark n 0) (mark n 1) ∧ Control expand (mark n 0) (mark n 1) := by
  obtain ⟨f,g⟩ := laws k half
  exact ⟨complete reflect expand (fun _ _ => rfl) f g (start size)
    (production _ (fun _ _ => .inl rfl)),
    complete expand reflect (fun _ _ => rfl) g f (start size)
    (production _ (fun _ _ => .inr rfl))⟩

theorem doubled (j : Nat) :
    run (expand (mark n 0)) j (mark n 1) = mark n ((2^j : Nat) : Int) := by
  induction j with
  | zero => rfl
  | succ j ih =>
    rw [append,ih]
    change expand _ _ = _
    rw [scale,Nat.pow_succ]
    exact congrArg (mark n) (by omega)

/-- Both organizations live on exactly the same finite set, have the
same seeds and use the same function with its inputs interchanged. -/
theorem dual (h : Nat) (large : 2 ≤ h) (count : n+1=2^h) :
    (Control reflect (mark n 0) (mark n 1) ∧ First reflect (mark n 0) (mark n 1) 2) ∧
    (Control expand (mark n 0) (mark n 1) ∧ First expand (mark n 0) (mark n 1) h) := by
  have lower : 2^2 ≤ 2^h := Nat.pow_le_pow_right (by decide) large
  have size : 2 < n := by omega
  have halves : 2^(h-1) + 2^(h-1) = n+1 := by
    rw [count,← Nat.mul_two,← Nat.pow_succ,show (h-1).succ = h by omega]
  obtain ⟨f,g⟩ := partners _ halves size
  refine ⟨⟨f,by decide,congrArg reflect (involution _ _),?_⟩,
    ⟨g,by omega,?_,?_⟩⟩
  · intro t pos lt
    obtain rfl : t = 1 := by omega
    exact ActicaContactScale.firstChange f.law f.origin f.order
  · rw [doubled,← count,Int.natCast_add]
    apply congrArg expand
    apply Fin.ext
    change ((↑n + 1 : Int) % ↑n).toNat = (1 % (n : Int)).toNat
    rw [Int.add_emod_left]
  · intro t pos lt e
    have eq := g.faithful e
    rw [doubled] at eq
    have lo : 2^1 ≤ 2^t := Nat.pow_le_pow_right (by decide) pos
    have next : 2^(t+1) ≤ 2^h := Nat.pow_le_pow_right (by decide) lt
    rw [Nat.pow_succ] at next
    have u := read (n := n) ((2^t : Nat) : Int)
    have v := read (n := n) 1
    rw [eq,Int.emod_eq_of_lt (by omega) (by omega)] at u
    rw [Int.emod_eq_of_lt (by omega) (by omega)] at v
    omega

theorem every (h : Nat) (large : 2 ≤ h) :
    ∃ (n : Nat) (L : Fin n → Fin n → Fin n) (a b : Fin n),
      n+1 = 2^h ∧ Control L a b ∧ First L a b h ∧
      Control (fun s x => L x s) a b ∧ First (fun s x => L x s) a b 2 := by
  have lower : 2^2 ≤ 2^h := Nat.pow_le_pow_right (by decide) large
  let n := 2^h - 1
  have count : n+1 = 2^h := by unfold n; omega
  haveI : NeZero n := ⟨by omega⟩
  obtain ⟨⟨f,u⟩,g,w⟩ := dual h large count
  exact ⟨n,expand,mark n 0,mark n 1,count,g,w,f,u⟩

end UHM.ActicaReturnFamily
