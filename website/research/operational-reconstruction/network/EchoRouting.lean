import EchoReadout
set_option autoImplicit false

/-! A local criterion with no return measurement. Send one unit pulse
from one port and retain only which other ports can receive it. -/
namespace OperationalNetwork.EchoSource.Menu
open WordResponse QuaternionOrbit
variable {A I : Type} {M : Menu A I} {a b : A}

private theorem support (f : I → Int) (l : List I)
    (h : (l.map (fun i => (f i)^2)).sum = 1) :
    ∃ j, f j ≠ 0 ∧ ∀ k ∈ l, k ≠ j → f k = 0 := by
  induction l with
  | nil => simp at h
  | cons i l ih =>
    simp only [List.map_cons,List.sum_cons] at h
    by_cases e : f i = 0
    · rw [e] at h
      obtain ⟨j,hit,only⟩ := ih (by omega)
      refine ⟨j,hit,fun k mem ne => ?_⟩
      rcases List.mem_cons.mp mem with rfl|other
      · exact e
      exact only k other ne
    refine ⟨i,e,fun k mem ne => ?_⟩
    have bound := (sumBound f l).2 k ((List.mem_cons.mp mem).resolve_left ne)
    have sq : ∀ x : Int, x ≠ 0 → 1 ≤ x^2 := by
      intro x pos
      have nn := Int.sq_nonneg x
      have nz : x^2 ≠ 0 := by
        rw [Int.pow_succ,Int.pow_succ,Int.pow_zero,Int.one_mul]
        exact fun eq => (Int.mul_eq_zero.mp eq).elim pos pos
      omega
    by_cases z : f k = 0
    · exact z
    have := sq _ z
    have := sq _ e
    omega

variable [DecidableEq I]

def Hits (M : Menu A I) (a : A) (i j : I) := M.run a (pulse i) j ≠ 0

def Fork (M : Menu A I) (i : I) (a b : A) :=
  ∃ j k, j ≠ i ∧ k ≠ i ∧ j ≠ k ∧ M.Hits a i j ∧ M.Hits b i k

theorem Axis.noLoop (s : M.Source) (x : M.Axis a) (i : I) : M.run a (pulse i) i = 0 := by
  have e := x.flip (pulse i) i
  rw [s.reciprocal] at e
  omega

theorem Axis.route (s : M.Source) (x : M.Axis a) (i : I) :
    ∃ j, j ≠ i ∧ M.Hits a i j ∧ ∀ k, k ≠ j → M.run a (pulse i) k = 0 := by
  have unit (v : I → Int) : M.run (M.back a) (M.run a v) = v := by
    funext k
    rw [x.flip,x.square,Int.neg_neg]
  obtain ⟨j,hit,only⟩ := support _ _ (s.unitColumn a unit i)
  exact ⟨j,fun e => hit (e.symm ▸ x.noLoop s i),hit,fun k => only k (covered _ k (s.full k))⟩

theorem Classified.depart (d : M.Classified) {i j : I} (ne : j ≠ i) (h : M.Hits a i j) :
    M.Axis a := by
  have off : pulse i j = 0 := ite_eq_right ne
  rcases d a with ⟨z,_⟩|⟨pos,_⟩|⟨neg,_⟩|x
  · exact False.elim (h (z _ _))
  · exact False.elim (h (by rw [pos,off]))
  · exact False.elim (h (by rw [neg,off,Int.neg_zero]))
  exact x

theorem Fork.generate (s : M.Source) (d : M.Classified) {i : I} (f : M.Fork i a b) :
    M.Axis a ∧ M.Axis b ∧ M.Axis (M.link a b) ∧ M.Apart a b := by
  obtain ⟨j,k,ji,ki,jk,h,g⟩ := f
  have x := d.depart ji h
  have y := d.depart ki g
  refine ⟨x,y,?_⟩
  rcases d.pair s.port x y with para|done
  · obtain ⟨u,_,_,only⟩ := x.route s i
    have eq : j = u := Decidable.byContradiction fun ne => h (only _ ne)
    have silent := only k (show k ≠ u by rw [← eq]; exact Ne.symm jk)
    apply False.elim
    apply g
    rcases para with pos|neg
    · rw [pos,silent]
    rw [neg,silent,Int.neg_zero]
  exact done

private theorem distinctPorts (s : M.Source) (x : M.Axis a) (y : M.Axis b)
    (i : I) (off : M.run a (M.run b (pulse i)) i = 0) {j k : I}
    (h : M.Hits a i j) (g : M.Hits b i k) : j ≠ k := by
  intro e
  subst k
  obtain ⟨u,_,_,only⟩ := y.route s i
  have eq : j = u := Decidable.byContradiction fun ne => g (only _ ne)
  let n := M.run b (pulse i) j
  have one : M.run b (pulse i) = fun t => n * pulse j t := by
    funext t
    by_cases same : t = j
    · subst t
      simp [pulse,n]
    rw [only t (by rw [← eq]; exact same),show pulse j t = 0 from ite_eq_right same,Int.mul_zero]
  let f := fun r : Int => M.run a (fun t => r * pulse j t) i
  have scale := integerScale f (by
    intro r t
    simp only [f,Int.add_mul,M.add]) n
  have atOne : f 1 = -M.run a (pulse i) j := by
    simp only [f,Int.one_mul]
    rw [← s.reciprocal a i j,x.flip]
  rw [one] at off
  change f n = 0 at off
  rw [scale,atOne] at off
  rcases Int.mul_eq_zero.mp off with z|z
  · exact g z
  exact h (by omega)

/-- One fork detected using only pulse destinations fixes all four
readings, even on other ports in other connected components. -/
theorem Fork.forecast (s : M.Source) (labels : List A) (full : ∀ a, a ∈ labels)
    {i : I} (f : M.Fork i a b) :
    s.bench.q [a] = 4 ∧ s.bench.q [b] = 4 ∧ s.bench.q [a,b] = 8 ∧
    determinant s.bench.q a b = 64 ∧ s.bench.q (M.wiring.turn [a] [b]) = 64 := by
  obtain ⟨x,y,_,p⟩ := f.generate s (s.classify labels full)
  exact Axis.readout s x y p

theorem Source.routing (s : M.Source) (labels : List A) (full : ∀ a, a ∈ labels)
    (i : I) (a b : A) :
    M.Fork i a b ↔ 0 < determinant s.bench.q a b := by
  constructor
  · intro f
    rw [(f.forecast s labels full).2.2.2.1]
    decide
  intro p
  have live : 0 < area s.bench.q [a] [b] := by
    rw [area,s.bench.twice,s.bench.twice,Int.mul_assoc,Int.mul_left_comm (s.bench.q [a]) 2,
      ← Int.mul_assoc]
    rw [determinant,Int.pow_succ,Int.pow_succ,Int.pow_zero,Int.one_mul] at p
    exact p
  obtain ⟨x,y,z,_⟩ := (s.classify labels full).generate s.bench live
  obtain ⟨j,ji,h,_⟩ := x.route s i
  obtain ⟨k,ki,g,_⟩ := y.route s i
  have off := z.noLoop s i
  rw [M.wire] at off
  exact ⟨j,k,ji,ki,distinctPorts s x y i off h g,h,g⟩

theorem Source.growthIffFork (s : M.Source) (labels : List A) (full : ∀ a, a ∈ labels) (i : I) :
    Growth s.bench.q steps 3 ↔ ∃ a b, M.Fork i a b := by
  simp only [selection s labels full,s.routing labels full]

def Reaches (M : Menu A I) (i t : I) := t = i ∨ ∃ u, M.Hits u i t

/-- Even an unknown number of ports outside the tested component
does not change this bound. Each component has exactly four ports. -/
theorem Fork.component (s : M.Source) (labels : List A) (full : ∀ a, a ∈ labels)
    {o : I} (f : M.Fork o a b) (i : I) :
    ∃ j k l, j ≠ i ∧ k ≠ i ∧ l ≠ i ∧ j ≠ k ∧ j ≠ l ∧ k ≠ l ∧
      M.Hits a i j ∧ M.Hits b i k ∧ M.Hits (M.link a b) i l ∧
      ∀ t, M.Reaches i t ↔ t = i ∨ t = j ∨ t = k ∨ t = l := by
  have d := s.classify labels full
  obtain ⟨x,y,z,p⟩ := f.generate s d
  obtain ⟨j,ji,h,hj⟩ := x.route s i
  obtain ⟨k,ki,g,gk⟩ := y.route s i
  obtain ⟨l,li,r,rl⟩ := z.route s i
  have xy := z.noLoop s i
  rw [M.wire] at xy
  have xz : M.run a (M.run (M.link a b) (pulse i)) i = 0 := by
    rw [M.wire,x.square,y.noLoop s,Int.neg_zero]
  have yz : M.run b (M.run (M.link a b) (pulse i)) i = 0 := by
    rw [M.wire,← Int.neg_neg (M.run b (M.run a (M.run b (pulse i))) i),
      ← p,show M.run b (M.run b (pulse i)) = (fun t => -pulse i t) from funext (y.square _),
      M.sign,Int.neg_neg,x.noLoop s]
  refine ⟨j,k,l,ji,ki,li,distinctPorts s x y i xy h g,distinctPorts s x z i xz h r,
    distinctPorts s y z i yz g r,h,g,r,fun t => ⟨?_,?_⟩⟩
  · rintro (same|⟨u,hit⟩)
    · exact .inl same
    by_cases ti : t = i
    · exact .inl ti
    by_cases tj : t = j
    · exact .inr (.inl tj)
    by_cases tk : t = k
    · exact .inr (.inr (.inl tk))
    by_cases tl : t = l
    · exact .inr (.inr (.inr tl))
    have mem := (d.cover s.port x y z (M.run u)).mpr ⟨⟨u,rfl⟩,fun e => hit (e _ _)⟩
    have zero : pulse i t = 0 := ite_eq_right ti
    have link : M.run a (M.run b (pulse i)) t = 0 := by rw [← M.wire]; exact rl t tl
    simp only [orbit,List.mem_cons,List.not_mem_nil,or_false] at mem
    apply False.elim
    apply hit
    rcases mem with h|h|h|h|h|h|h|h <;>
      simp only [h,neg,id_eq,Function.comp_apply,zero,hj t tj,gk t tk,link,Int.neg_zero]
  rintro (rfl|rfl|rfl|rfl)
  · exact .inl rfl
  · exact .inr ⟨a,h⟩
  · exact .inr ⟨b,g⟩
  exact .inr ⟨_,r⟩

#print axioms Fork.forecast
#print axioms Source.routing
#print axioms Source.growthIffFork
#print axioms Fork.component
end OperationalNetwork.EchoSource.Menu
