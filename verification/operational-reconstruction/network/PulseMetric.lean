import Std
set_option autoImplicit false

/-! Counting single-site pulses determines a metric on the Boolean cube.
Distances to the empty state and the singletons then read out every bit. -/
namespace UHM.PulseMetric
variable {I : Type}

def weight (vs : List I) (x : I → Bool) :=
  (vs.map fun i => (x i).toNat).sum

def dist (vs : List I) (x y : I → Bool) :=
  weight vs (fun i => x i ^^ y i)

def zero : I → Bool := fun _ => false

theorem dist_zero (vs : List I) (x : I → Bool) : dist vs x zero = weight vs x := by
  simp only [dist,zero,Bool.xor_false]

private theorem weight_zero (vs : List I) : weight vs zero = 0 := by
  induction vs with
  | nil => rfl
  | cons i vs ih => exact (Nat.zero_add (weight vs zero)).trans ih

private theorem support (vs : List I) (x : I → Bool) :
    weight vs x = (vs.filter x).length := by
  induction vs with
  | nil => rfl
  | cons i vs ih =>
    change (x i).toNat + weight vs x = _
    rw [ih,List.filter_cons]
    cases x i <;> simp [Nat.add_comm]

private theorem congr_weight {vs : List I} {x y : I → Bool}
    (same : ∀ j, j ∈ vs → x j = y j) : weight vs x = weight vs y :=
  congrArg List.sum (List.map_congr_left fun j hj => congrArg Bool.toNat (same j hj))

private theorem extract {vs : List I} {i : I} (mem : i ∈ vs) :
    ∃ rest, vs.Perm (i :: rest) := by
  obtain ⟨s,t,rfl⟩ := List.mem_iff_append.mp mem
  exact ⟨s ++ t,(List.perm_cons_append_cons i (List.Perm.refl (s ++ t))).symm⟩

private theorem split_weight {vs rest : List I} {i : I} (p : vs.Perm (i :: rest))
    (x : I → Bool) : weight vs x = (x i).toNat + weight rest x := by
  change weight vs x = weight (i :: rest) x
  rw [support,support]
  exact (p.filter x).length_eq

/-- If all other sites are fixed, radial invariance is conservation on the pair. -/
theorem difference (vs : List I) (full : ∀ i, i ∈ vs) (nd : vs.Nodup)
    {x y : I → Bool} {i j : I} (ne : i ≠ j)
    (away : ∀ k, k ≠ i → k ≠ j → y k = x k)
    : weight vs y + ((x i).toNat + (x j).toNat) =
      weight vs x + ((y i).toNat + (y j).toNat) := by
  obtain ⟨rest,p⟩ := extract (full i)
  obtain ⟨off,tail⟩ := List.nodup_cons.mp (p.nodup nd)
  obtain ⟨others,q⟩ := extract ((List.mem_cons.mp (p.subset (full j))).resolve_left ne.symm)
  have absent := (List.nodup_cons.mp (q.nodup tail)).1
  have same : weight others y = weight others x := by
    apply congr_weight
    intro k hk
    exact away k (fun e => off (q.symm.subset (List.mem_cons.mpr (.inr (e ▸ hk)))))
      (fun e => absent (e ▸ hk))
  rw [split_weight p,split_weight p,split_weight q,split_weight q,same]
  omega

theorem pair (vs : List I) (full : ∀ i, i ∈ vs) (nd : vs.Nodup)
    {x y : I → Bool} {i j : I} (ne : i ≠ j)
    (away : ∀ k, k ≠ i → k ≠ j → y k = x k)
    (radial : dist vs y zero = dist vs x zero) :
    (y i).toNat + (y j).toNat = (x i).toNat + (x j).toNat := by
  rw [dist_zero,dist_zero] at radial
  have eq := difference vs full nd ne away
  omega

/-- The sole active site can be read constructively from any state of weight one. -/
def readProbe (vs : List I) (x : I → Bool) (one : weight vs x = 1) : I :=
  (vs.filter x).head (List.ne_nil_of_length_pos (by rw [← support,one]; decide))

private theorem perm_of_subset {xs ys : List I} (nd : xs.Nodup) (sub : xs ⊆ ys)
    (len : xs.length = ys.length) : xs.Perm ys := by
  induction xs generalizing ys with
  | nil =>
    rw [List.length_eq_zero_iff.mp len.symm]
  | cons i xs ih =>
    obtain ⟨off,tail⟩ := List.nodup_cons.mp nd
    obtain ⟨rest,p⟩ := extract (sub List.mem_cons_self)
    have small : xs ⊆ rest := by
      intro j hj
      have mem := p.subset (sub (List.mem_cons_of_mem i hj))
      exact (List.mem_cons.mp mem).resolve_left (fun e => off (e ▸ hj))
    exact (List.Perm.cons i (ih tail small (Nat.succ.inj (len.trans p.length_eq)))).trans p.symm

variable [DecidableEq I]

def flip (i : I) (x : I → Bool) : I → Bool :=
  fun j => if j = i then !(x j) else x j

def walk (w : List I) (x : I → Bool) :=
  w.foldl (fun z i => flip i z) x

/-- Changing one site can save at most one pulse. -/
private theorem step {vs : List I} (nd : vs.Nodup) {i : I} (mem : i ∈ vs)
    (x y : I → Bool) : dist vs x y ≤ dist vs (flip i x) y + 1 := by
  obtain ⟨rest,p⟩ := extract mem
  have off := (List.nodup_cons.mp (p.nodup nd)).1
  have same : dist rest (flip i x) y = dist rest x y := by
    apply congr_weight
    intro j hj
    have ne : j ≠ i := fun e => off (e ▸ hj)
    simp only [flip,ite_eq_right ne]
  unfold dist at *
  rw [split_weight p,split_weight p,same]
  have := Bool.toNat_le (x i ^^ y i)
  omega

/-- A word with repetitions can only take longer than its net changes. -/
theorem lower (vs : List I) (full : ∀ i, i ∈ vs) (nd : vs.Nodup)
    (w : List I) (x : I → Bool) : dist vs x (walk w x) ≤ w.length := by
  induction w generalizing x with
  | nil =>
    change dist vs x x ≤ 0
    simp only [dist,Bool.xor_self]
    exact Nat.le_of_eq (weight_zero vs)
  | cons i w ih =>
    exact Nat.le_trans (step nd (full i) x (walk w (flip i x))) (Nat.add_le_add_right (ih _) 1)

theorem walk_nodup (w : List I) (nd : w.Nodup) (x : I → Bool) (i : I) :
    walk w x i = (x i ^^ decide (i ∈ w)) := by
  induction w generalizing x with
  | nil => simp [walk]
  | cons j w ih =>
    obtain ⟨off,tail⟩ := List.nodup_cons.mp nd
    change walk w (flip j x) i = _
    rw [ih tail]
    by_cases eq : i = j
    · subst j
      simp [off,flip]
    · simp [eq,flip]

/-- Pulse exactly the sites where the endpoints disagree, in list order. -/
theorem upper (vs : List I) (full : ∀ i, i ∈ vs) (nd : vs.Nodup)
    (x y : I → Bool) : ∃ w, walk w x = y ∧ w.length = dist vs x y := by
  let mismatch := fun i => x i ^^ y i
  refine ⟨vs.filter mismatch,?_,(support vs mismatch).symm⟩
  funext i
  rw [walk_nodup _ (List.Pairwise.filter mismatch nd)]
  simp only [List.mem_filter,full,true_and,Bool.decide_coe,mismatch]
  cases x i <;> cases y i <;> rfl

def probe (i : I) : I → Bool := fun j => decide (j = i)

theorem probe_injective : Function.Injective (probe (I := I)) := by
  intro i j h
  exact of_decide_eq_true ((congrFun h i).symm.trans (by simp [probe]))

/-- A single extra distance, together with the radius, measures the bit at i. -/
theorem dist_probe (vs : List I) (full : ∀ i, i ∈ vs) (nd : vs.Nodup)
    (x : I → Bool) (i : I) :
    dist vs x (probe i) + 2 * (x i).toNat = weight vs x + 1 := by
  obtain ⟨rest,p⟩ := extract (full i)
  have off := (List.nodup_cons.mp (p.nodup nd)).1
  have same : dist rest x (probe i) = weight rest x := by
    apply congr_weight
    intro j hj
    have ne : j ≠ i := fun e => off (e ▸ hj)
    simp [probe,ne]
  unfold dist at *
  rw [split_weight p,split_weight p,same]
  cases x i <;> simp [probe] <;> omega

theorem weight_probe (vs : List I) (full : ∀ i, i ∈ vs) (nd : vs.Nodup) (i : I) :
    weight vs (probe i) = 1 := by
  have h := dist_probe vs full nd zero i
  rw [weight_zero] at h
  simpa [dist,zero] using h

theorem readProbe_exact (vs : List I) (full : ∀ i, i ∈ vs)
    (x : I → Bool) (one : weight vs x = 1) : x = probe (readProbe vs x one) := by
  obtain ⟨i,h⟩ := List.length_eq_one_iff.mp ((support vs x).symm.trans one)
  have mem : readProbe vs x one ∈ vs.filter x := List.head_mem _
  rw [h,List.mem_singleton] at mem
  rw [mem]
  funext j
  apply Bool.eq_iff_iff.mpr
  rw [probe,decide_eq_true_eq,← List.mem_singleton (a := j),← h,List.mem_filter]
  simp only [full,true_and]

/-- Every isometry fixing zero acts by a permutation of sites. The image of each
singleton determines that site's destination on every input. -/
theorem rigidity (vs : List I) (full : ∀ i, i ∈ vs) (nd : vs.Nodup)
    (F : (I → Bool) → I → Bool) (fixes : F zero = zero)
    (iso : ∀ x y, dist vs (F x) (F y) = dist vs x y) :
    ∃ p : I → I, Function.Injective p ∧ Function.Surjective p ∧
      (∀ i, F (probe i) = probe (p i)) ∧ ∀ x i, F x (p i) = x i := by
  have radial (x : I → Bool) : weight vs (F x) = weight vs x := by
    simpa only [fixes,dist_zero] using iso x zero
  have one (i : I) := (radial (probe i)).trans (weight_probe vs full nd i)
  let p := fun i => readProbe vs (F (probe i)) (one i)
  have seen (i : I) : F (probe i) = probe (p i) := readProbe_exact vs full _ (one i)
  have move (x : I → Bool) (i : I) : F x (p i) = x i := by
    have src := dist_probe vs full nd x i
    have dst := dist_probe vs full nd (F x) (p i)
    rw [← seen,iso,radial] at dst
    have eq : (F x (p i)).toNat = (x i).toNat := by omega
    apply Bool.eq_iff_iff.mpr
    rw [← Bool.toNat_eq_one,eq,Bool.toNat_eq_one]
  have inj : Function.Injective p := by
    intro i j e
    have eq := move (probe i) j
    rw [← e,move] at eq
    exact (of_decide_eq_true (eq.symm.trans (by simp [probe]))).symm
  refine ⟨p,inj,?_,seen,move⟩
  have mapped : (vs.map p).Nodup :=
    List.Pairwise.map p (fun _ _ ne e => ne (inj e)) nd
  have perm := perm_of_subset mapped (ys := vs) (fun {i} _ => full i) (List.length_map p)
  intro j
  obtain ⟨i,_,eq⟩ := List.mem_map.mp (perm.symm.subset (full j))
  exact ⟨i,eq⟩

/-- Two origin-preserving isometries agreeing on all singleton probes coincide. -/
theorem determined (vs : List I) (full : ∀ i, i ∈ vs) (nd : vs.Nodup)
    {F G : (I → Bool) → I → Bool} (fixF : F zero = zero) (fixG : G zero = zero)
    (isoF : ∀ x y, dist vs (F x) (F y) = dist vs x y)
    (isoG : ∀ x y, dist vs (G x) (G y) = dist vs x y)
    (same : ∀ i, F (probe i) = G (probe i)) : F = G := by
  obtain ⟨p,_,onto,seenF,moveF⟩ := rigidity vs full nd F fixF isoF
  obtain ⟨q,_,_,seenG,moveG⟩ := rigidity vs full nd G fixG isoG
  funext x j
  obtain ⟨i,rfl⟩ := onto j
  have eq : p i = q i := probe_injective ((seenF i).symm.trans ((same i).trans (seenG i)))
  rw [moveF,eq,moveG]

#print axioms lower
#print axioms upper
#print axioms pair
#print axioms dist_probe
#print axioms readProbe_exact
#print axioms rigidity
#print axioms determined
end UHM.PulseMetric
