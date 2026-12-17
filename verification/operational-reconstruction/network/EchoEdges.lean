import EchoRouting
set_option autoImplicit false

/-! Only cross-port tests are imposed. The diagonal of the even part
is inferred along actual routes, with no common gain as a premise. -/
namespace OperationalNetwork.EchoSource.Menu
open WordResponse
variable {A I : Type} [DecidableEq I] {M : Menu A I}

def Local (M : Menu A I) :=
  ∀ a i j, i ≠ j → M.run a (pulse i) j + M.run (M.back a) (pulse i) j = 0

inductive Path (M : Menu A I) (o : I) : I → Prop where
  | start : M.Path o o
  | step {i j : I} {a : A} : M.Path o i → M.Hits a i j → M.Path o j

def weight (M : Menu A I) (a : A) (i : I) :=
  M.run a (pulse i) i + M.run (M.back a) (pulse i) i

theorem Local.diagonal (h : M.Local) (ports : List I) (full : ∀ j, j ∈ ports)
    (a : A) (v : I → Int) (j : I) :
    M.run a v j + M.run (M.back a) v j = M.weight a j * v j := by
  apply pulseExt ports full (fun w => M.run a w j + M.run (M.back a) w j)
    (fun w => M.weight a j * w j) _ _ _ v
  · intro x y
    rw [M.add,M.add]
    omega
  · exact fun _ _ => Int.mul_add _ _ _
  intro i
  by_cases e : i = j
  · subst i
    rw [show pulse j j = 1 by simp [pulse],Int.mul_one]
    rfl
  rw [h a i j e,show pulse i j = 0 from ite_eq_right (Ne.symm e),Int.mul_zero]

/-- Compare the two local tests on ab and a* b. Their sum transports
the diagonal weight. No transpose law is used in this step. -/
theorem Local.transport (h : M.Local) (ports : List I) (full : ∀ j, j ∈ ports)
    (a b : A) (i j : I) (hit : M.Hits b i j) : M.weight a j = M.weight a i := by
  by_cases e : i = j
  · rw [e]
  have u := h (M.link a b) i j e
  have w := h (M.link (M.back a) b) i j e
  rw [M.reverse,M.wire,M.wire] at u
  rw [M.reverse,M.twice,M.wire,M.wire] at w
  have atJ := h.diagonal ports full a (M.run b (pulse i)) j
  let f := fun r : Int => M.run (M.back b) (fun t => r * pulse i t) j
  have atI := integerScale f (by intro n m; simp only [f,Int.add_mul,M.add]) (M.weight a i)
  have s : (fun t => M.weight a i * pulse i t) =
      fun t => M.run a (pulse i) t + M.run (M.back a) (pulse i) t := by
    funext t
    rw [h.diagonal ports full]
    by_cases eq : t = i
    · rw [eq]
    rw [show pulse i t = 0 from ite_eq_right eq,Int.mul_zero,Int.mul_zero]
  have opp : f 1 = -M.run b (pulse i) j := by
    simp only [f,Int.one_mul]
    change M.run (M.back b) (pulse i) j = _
    have := h b i j e
    omega
  rw [opp] at atI
  unfold f at atI
  rw [s,M.add,Int.mul_neg] at atI
  have eq : (M.weight a j - M.weight a i) * M.run b (pulse i) j = 0 := by
    rw [Int.sub_mul]
    omega
  exact Int.sub_eq_zero.mp ((Int.mul_eq_zero.mp eq).resolve_right hit)

theorem Local.along (h : M.Local) (ports : List I) (full : ∀ j, j ∈ ports)
    (a : A) {o i : I} (p : M.Path o i) : M.weight a i = M.weight a o := by
  induction p with
  | start => rfl
  | step _ hit ih => exact (h.transport ports full a _ _ _ hit).trans ih

theorem addressIff (M : Menu A I) (ports : List I) (full : ∀ j, j ∈ ports)
    (o : I) (connected : ∀ i, M.Path o i) : M.Unaddressed o ↔ M.Local := by
  constructor
  · intro u a i j ne
    rw [← u a (pulse i) j,show pulse i j = 0 from ite_eq_right (Ne.symm ne)]
    have zero (b : A) : M.run b (fun _ => 0) o = 0 := by
      have e := M.add b (fun _ => 0) (fun _ => 0) o
      simp only [Int.add_zero] at e
      omega
    rw [zero,zero,Int.add_zero]
  intro h a v i
  rw [h.diagonal ports full,h.diagonal ports full,h.along ports full a (connected i)]

/-- A connected instrument with only off-diagonal cancellation tests. -/
structure Connected (M : Menu A I) where
  ports : List I
  full : ∀ i, i ∈ ports
  port : I
  reached : ∀ i, M.Path port i
  reciprocal : M.Reciprocal
  cancel : M.Local

def Connected.source (c : M.Connected) : M.Source :=
  ⟨c.ports,c.full,c.port,c.reciprocal,(M.addressIff c.ports c.full c.port c.reached).mpr c.cancel⟩

theorem Path.compress (s : M.Source) (d : M.Classified) {o t : I} (p : M.Path o t) :
    M.Reaches o t := by
  induction p with
  | start => exact .inl rfl
  | @step i j b _ hit ih =>
    by_cases same : i = o
    · subst i
      exact .inr ⟨b,hit⟩
    obtain ⟨a,h⟩ := ih.resolve_left same
    obtain ⟨k,_,_,only⟩ := (d.depart same h).route s o
    have ik : i = k := Decidable.byContradiction fun ne => h (only _ ne)
    let n := M.run a (pulse o) i
    have one : M.run a (pulse o) = fun u => n * pulse i u := by
      funext u
      by_cases eq : u = i
      · subst u
        simp [pulse,n]
      rw [only u (by rw [← ik]; exact eq),show pulse i u = 0 from ite_eq_right eq,Int.mul_zero]
    let f := fun r : Int => M.run b (fun u => r * pulse i u) j
    have scale := integerScale f (by intro r t; simp only [f,Int.add_mul,M.add]) n
    have base : f 1 = M.run b (pulse i) j := by simp only [f,Int.one_mul]
    refine .inr ⟨M.link b a,?_⟩
    unfold Hits
    rw [M.wire,one]
    change f n ≠ 0
    rw [scale,base]
    exact fun z => (Int.mul_eq_zero.mp z).elim h hit

namespace Connected

def branches (c : M.Connected) := ∃ j k, j ≠ c.port ∧ k ≠ c.port ∧ j ≠ k

theorem fork (c : M.Connected) (labels : List A) (full : ∀ a, a ∈ labels) :
    c.branches ↔ ∃ a b, M.Fork c.port a b := by
  constructor
  · rintro ⟨j,k,ji,ki,jk⟩
    have r (t) := (c.reached t).compress c.source (c.source.classify labels full)
    obtain ⟨a,h⟩ := (r j).resolve_left ji
    obtain ⟨b,g⟩ := (r k).resolve_left ki
    exact ⟨a,b,j,k,ji,ki,jk,h,g⟩
  rintro ⟨a,b,j,k,ji,ki,jk,_,_⟩
  exact ⟨j,k,ji,ki,jk⟩

theorem cubic (c : M.Connected) (labels : List A) (full : ∀ a, a ∈ labels) :
    Growth c.source.bench.q steps 3 ↔ c.branches :=
  (c.source.growthIffFork labels full c.port).trans (c.fork labels full).symm

theorem four (c : M.Connected) (labels : List A) (full : ∀ a, a ∈ labels)
    (h : c.branches) :
    ∃ j k l, j ≠ c.port ∧ k ≠ c.port ∧ l ≠ c.port ∧ j ≠ k ∧ j ≠ l ∧ k ≠ l ∧
      ∀ t, t = c.port ∨ t = j ∨ t = k ∨ t = l := by
  obtain ⟨_,_,f⟩ := (c.fork labels full).mp h
  obtain ⟨j,k,l,ji,ki,li,jk,jl,kl,_,_,_,all⟩ := f.component c.source labels full c.port
  exact ⟨j,k,l,ji,ki,li,jk,jl,kl,fun t => (all t).mp
    ((c.reached t).compress c.source (c.source.classify labels full))⟩

theorem shared (c : M.Connected) (labels : List A) (full : ∀ a, a ∈ labels)
    (h : c.branches) {v w : I → Int} {i j : I} (left : 0 < v i) (right : 0 < w j) :
    let q := observe M.drive v i
    let t := observe M.drive w j
    WordResponse.Experiment q ∧ WordResponse.Experiment t ∧ AtScale q t (w j) (v i) ∧ SameGeometry q t ∧
    (∀ x y, (∀ z, q (x ++ z) = q (y ++ z)) ↔ ∀ z, t (x ++ z) = t (y ++ z)) ∧
    Growth q steps 3 ∧ Growth q (ball q) 3 ∧ Growth t steps 3 ∧ Growth t (ball t) 3 := by
  have live := (c.cubic labels full).mpr h
  have p := (M.wiring.detector c.source.bench).mpr
    ((M.wiring.cubicIff c.source.bench labels full).mp live)
  exact c.source.geometry p labels full left right

#print axioms Local.transport
#print axioms addressIff
#print axioms Path.compress
#print axioms cubic
#print axioms four
#print axioms shared
end Connected
end OperationalNetwork.EchoSource.Menu
