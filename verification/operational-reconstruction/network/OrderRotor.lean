import OrderPhase
set_option autoImplicit false

/-! Sharp period cost for two permutations of every odd carrier.
The raw order record is not retained. Depth counts complete rounds. -/
namespace UHM.OrderRotor
open OperationalNetwork.Bell OrderFeedback OrderPhase

abbrev Site (k : Nat) := Fin (2*k+1)
variable {k : Nat}

def add (x : Site k) (d : Nat) : Site k :=
  ⟨(x.val+d) % (2*k+1), Nat.mod_lt _ (Nat.zero_lt_succ _)⟩

theorem plus (x : Site k) (d e : Nat) : add (add x d) e = add x (d+e) := by
  apply Fin.ext
  simp only [add,Nat.mod_add_mod,Nat.add_assoc]

theorem small (v : Nat) (h : v < 2*(2*k+1)) :
    v % (2*k+1) = if v < 2*k+1 then v else v-(2*k+1) := by
  split
  · exact Nat.mod_eq_of_lt (by omega)
  · rw [Nat.mod_eq_sub_mod (by omega),Nat.mod_eq_of_lt (by omega)]

def double (x : Site k) : Site k := add x x.val
def half (x : Site k) : Site k :=
  ⟨if x.val % 2 = 0 then x.val/2 else (x.val+(2*k+1))/2,by split <;> omega⟩

theorem inverse (x : Site k) : half (double x) = x ∧ double (half x) = x := by
  constructor <;> apply Fin.ext <;> simp only [double,half,add]
  · let u := (x.val+x.val) % (2*k+1)
    change (if u % 2 = 0 then u/2 else (u+(2*k+1))/2) = x.val
    have h := small (k := k) (x.val+x.val) (by omega)
    unfold u
    split <;> split at h <;> omega
  · rw [small _ (by split <;> omega)]
    split <;> split <;> omega

def second (x : Site k) := add (half x) 1
def pair (k : Nat) := order (double (k := k)) second

theorem permutation : Function.Injective (double (k := k)) ∧ Function.Injective (second (k := k)) := by
  constructor
  · intro x y e
    exact (inverse x).1.symm.trans ((congrArg half e).trans (inverse y).1)
  · intro x y e
    have h : half x = half y := by
      apply Fin.ext
      have p := congrArg Fin.val e
      simp only [second,add] at p
      rw [small _ (by omega),small _ (by omega)] at p
      split at p <;> split at p <;> omega
    exact (inverse x).2.symm.trans ((congrArg double h).trans (inverse y).2)

theorem orders (r : Bool) (x : Site k) : pair k r x = add x (if r then 2 else 1) := by
  cases r with
  | false =>
    change add (half (double x)) 1 = add x 1
    rw [(inverse x).1]
  | true =>
    change double (add (half x) 1) = add x 2
    have e (y : Site k) : double (add y 1) = add (double y) 2 := by
      apply Fin.ext
      simp only [double,add,Nat.mod_add_mod,Nat.add_mod_mod]
      rw [show y.val+1+(y.val+1) = y.val+y.val+2 by omega]
    rw [e,(inverse x).2]

/-- No return walk of positive length less than k+1. A successful
d-periodic schedule would give just such a walk on the merged image. -/
theorem necessary {I : Type} (F : I × Site k → I × Site k)
    (step : ∀ s, ∃ b, (F s).2 = pair k b s.2)
    (s : I × Site k) (d : Nat) (pos : 0 < d) (returns : (orbit F d s).1 = s.1)
    {n : Nat} (ok : Exact F Prod.fst n) : k+1 ≤ d := by
  have span (j : Nat) (u : I × Site k) :
      ∃ w, j ≤ w ∧ w ≤ 2*j ∧ (orbit F j u).2 = add u.2 w := by
    induction j with
    | zero =>
      refine ⟨0,Nat.le_refl 0,Nat.le_refl 0,?_⟩
      exact Fin.ext (Nat.mod_eq_of_lt u.2.isLt).symm
    | succ j ih =>
      obtain ⟨w,l,h,e⟩ := ih
      obtain ⟨b,a⟩ := step (orbit F j u)
      refine ⟨w+(if b then 2 else 1),by split <;> omega,by split <;> omega,?_⟩
      rw [orbit,a,orders,e,plus]
  have e := (ok _ _).mpr returns
  rw [EffectRetention.plus,Nat.add_comm,← EffectRetention.plus] at e
  obtain ⟨w,l,h,r⟩ := span d (orbit F n s)
  rw [e] at r
  apply Nat.le_of_not_gt
  intro lt
  have v := congrArg Fin.val r
  simp only [add] at v
  rw [small _ (by omega)] at v
  split at v <;> omega

def resting (i : Clock k) : Site k := ⟨2*(k-i.val),by omega⟩
def target (s : Clock k × Site k) := decide (s.2 = resting s.1)
abbrev plant (k : Nat) := branch k (pair k)

theorem track : Viable (plant k) target := by
  rintro ⟨i,x⟩ h
  have e : x = resting i := of_decide_eq_true h
  subst x
  refine ⟨decide (i.val ≠ 0),decide_eq_true ?_⟩
  change pair k _ (resting i) = resting (tick i)
  rw [orders]
  apply Fin.ext
  simp only [add,resting,tick,top,decide_eq_true_eq]
  by_cases z : i.val = 0
  · simp only [z,ne_eq,not_true_eq_false,ite_false,ite_true,Nat.sub_zero,Nat.sub_self,
      Nat.mul_zero,Nat.mod_self]
  · rw [ite_eq_left z,ite_eq_right z]
    simp only
    exact (Nat.mod_eq_of_lt (by omega)).trans (by omega)

theorem spanPath (n j : Nat) (h : j ≤ n) (i : Clock k) (x : Site k)
    (e : add x (n+j) = resting (orbit tick n i)) :
    basin (plant k) target n (i,x) = true := by
  induction n generalizing j i x with
  | zero =>
    have eq : add x (0+j) = x := by
      rw [Nat.eq_zero_of_le_zero h]
      exact Fin.ext (Nat.mod_eq_of_lt x.isLt)
    exact decide_eq_true (eq.symm.trans e)
  | succ n ih =>
    apply (path _ _).mpr
    refine ⟨decide (j ≠ 0),?_⟩
    apply ih (j-1) (by omega)
    rw [orders,plus,shift]
    simp only [decide_eq_true_eq]
    rw [show (if j ≠ 0 then 2 else 1)+(n+(j-1)) = n+1+j by
      cases j with
      | zero => rw [ite_eq_right (fun h => h rfl)]; omega
      | succ t => rw [ite_eq_left (Nat.succ_ne_zero t)]; omega]
    exact e

theorem sufficient (k : Nat) :
    ∃ rule, Exact (loop (plant k) id rule) Prod.fst (2*k) := by
  let xs := (List.finRange (k+1)).flatMap fun i => (List.finRange (2*k+1)).map (fun x => (i,x))
  have cover (s : Clock k × Site k) : s ∈ xs :=
    List.mem_flatMap.mpr ⟨s.1,List.mem_finRange _,List.mem_map.mpr ⟨s.2,List.mem_finRange _,rfl⟩⟩
  have P : Projects (plant k) Prod.fst tick := ⟨fun _ _ => rfl,faithful⟩
  apply (fullRead xs cover P (2*k)).mpr
  refine ⟨target,?_,track,?_⟩
  · intro x y hx hy eq
    exact Prod.ext eq ((of_decide_eq_true hx).trans
      ((congrArg resting eq).trans (of_decide_eq_true hy).symm))
  · rintro ⟨i,x⟩
    let y := resting (orbit tick (2*k) i)
    let j := (y.val+(2*k+1)+1-x.val) % (2*k+1)
    apply spanPath (2*k) j (Nat.le_of_lt_succ (Nat.mod_lt _ (Nat.zero_lt_succ _)))
    apply Fin.ext
    change (x.val+(2*k+j)) % (2*k+1) = y.val
    unfold j
    rw [← Nat.add_assoc x.val,Nat.add_mod_mod,Nat.add_assoc x.val,
      show x.val+(2*k+(y.val+(2*k+1)+1-x.val)) = y.val+(2*k+1)+(2*k+1) by omega,
      Nat.add_mod_right,Nat.add_mod_right,Nat.mod_eq_of_lt y.isLt]

theorem period (i : Clock k) : orbit tick (k+1) i = i := by
  have down (j : Clock k) (t : Nat) (h : t ≤ j.val) :
      (orbit tick t j).val = j.val-t := by
    induction t with
    | zero => rfl
    | succ t ih =>
      rw [orbit,tick,ite_eq_right (by rw [ih (by omega)]; omega)]
      change (orbit tick t j).val - 1 = _
      rw [ih (by omega)]
      omega
  have high : orbit tick (i.val+1) i = top k := by
    rw [orbit,tick,ite_eq_left (by rw [down i _ (Nat.le_refl _)]; omega)]
  rw [show k+1 = (i.val+1)+(k-i.val) by omega,← EffectRetention.plus,high]
  exact Fin.ext ((down (top k) _ (Nat.sub_le _ _)).trans (by simp only [top]; omega))

def f (k : Nat) (bit : Bool) : Site k → Site k := if bit then second else double

theorem common (x y : Site k) : OrderDynamics.law (f k) x = OrderDynamics.law (f k) y := by
  have next (z : Site k) : OrderQuotient.Same (f k) z (add z 1) := by
    let w := add z (2*k)
    have one : add w 1 = z := by
      unfold w
      rw [plus]
      apply Fin.ext
      simp only [add,Nat.add_mod_right,Nat.mod_eq_of_lt z.isLt]
    have h : OrderQuotient.Same (f k) (pair k false w) (pair k true w) := .swap true false w
    rw [orders,orders] at h
    change OrderQuotient.Same (f k) (add w 1) (add w (1+1)) at h
    rw [← plus,one] at h
    exact h
  have all (t : Nat) : OrderQuotient.Same (f k) 0 (add 0 t) := by
    induction t with
    | zero => exact .refl _
    | succ t ih =>
      rw [← plus]
      exact .trans ih (next _)
  have root (z : Site k) : OrderQuotient.Same (f k) 0 z := by
    have e : add (0 : Site k) z.val = z := by
      apply Fin.ext
      change (0+z.val) % (2*k+1) = z.val
      rw [Nat.zero_add,Nat.mod_eq_of_lt z.isLt]
    exact e ▸ all z.val
  exact congrArg (OrderDynamics.mark (f k))
    (OrderQuotient.label_eq.mpr (.trans (.symm (root x)) (root y)))

/-- The phase advance is part of the first named command, whichever
position it occupies. The branch starts at the pre-round reading. -/
theorem internal (b : Bool) (s : Clock k × Site k) :
    plant k b s = order (fun z => (tick z.1,double z.2)) (fun z => (z.1,second z.2)) b s := by
  cases b <;> rfl

theorem returns (rule : Clock k × Site k → Bool) (s : Clock k × Site k) :
    (orbit (loop (plant k) id rule) (k+1) s).1 = s.1 := by
  have h (n : Nat) : (orbit (loop (plant k) id rule) n s).1 = orbit tick n s.1 := by
    induction n with
    | zero => rfl
    | succ n ih => exact congrArg tick ih
  exact (h _).trans (period s.1)

end UHM.OrderRotor
