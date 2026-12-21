import ActicaControlNetwork
set_option autoImplicit false

/-! A list of at most n readings cannot cover an interior population
layer by inclusion if each reading itself lies on that layer. -/
namespace UHM.TraceCount
open BondTree DirectDemand SingleContact
variable {V : Type} {vs : List V}

private theorem bound {α : Type} {xs ys : List α} (nd : xs.Nodup)
    (sub : ∀ x ∈ xs, x ∈ ys) : xs.length ≤ ys.length := by
  induction xs generalizing ys with
  | nil => simp
  | cons x xs ih =>
    obtain ⟨left,right,rfl⟩ := List.append_of_mem (sub x List.mem_cons_self)
    obtain ⟨fresh,tail⟩ := List.nodup_cons.mp nd
    have le : xs.length ≤ (left ++ right).length := by
      apply ih tail
      intro y hy
      have h := sub y (List.mem_cons_of_mem _ hy)
      have ne : y ≠ x := fun e => fresh (e ▸ hy)
      simpa [ne] using h
    simp only [List.length_append,List.length_cons] at le ⊢
    omega

private theorem counts (vs : List V) (x : Field V) :
    (vs.filter x).length = size vs x ∧
    (vs.filter x).length + (vs.filter (vacant x)).length = vs.length := by
  induction vs with
  | nil => exact ⟨rfl,rfl⟩
  | cons i vs ih =>
    have row : size (i :: vs) x = (x i).toNat + size vs x := by simp [size,mass]
    rw [row]
    have off : vacant x i = !x i := rfl
    cases h : x i <;> simp [off,h] <;> constructor <;> omega

variable [DecidableEq V]

private def moves (x : Field V) (src dst : List V) :=
  src.flatMap fun a => dst.map fun b => exchange (a,b) x

private theorem distinct (x : Field V) {src dst : List V} (ns : src.Nodup) (nt : dst.Nodup)
    (full : ∀ i ∈ src, x i = true) (empty : ∀ i ∈ dst, x i = false) :
    (moves x src dst).Nodup ∧ (moves x src dst).length = src.length * dst.length := by
  induction src with
  | nil => simp [moves]
  | cons a src ih =>
    obtain ⟨fresh,tail⟩ := List.nodup_cons.mp ns
    obtain ⟨unique,len⟩ := ih tail (fun i h => full i (List.mem_cons_of_mem _ h))
    have ha := full a List.mem_cons_self
    rw [moves,List.flatMap_cons,← moves,List.length_append,List.length_map,
      len,List.length_cons,Nat.succ_mul,Nat.add_comm]
    refine ⟨List.nodup_append.mpr ⟨?_,unique,?_⟩,rfl⟩
    · apply List.pairwise_map.mpr
      apply nt.imp_of_mem
      intro b c hb _ ne eq
      have off := empty b hb
      have ba : b ≠ a := by intro h; rw [h,ha] at off; contradiction
      have bad := congrFun eq b
      simp [exchange,ba,ne,ha,off] at bad
    intro y hy z hz eq
    obtain ⟨b,hb,rfl⟩ := List.mem_map.mp hy
    obtain ⟨c,hc,t⟩ := List.mem_flatMap.mp hz
    obtain ⟨d,_,rfl⟩ := List.mem_map.mp t
    have ac : a ≠ c := fun h => fresh (h ▸ hc)
    have bad := congrFun eq a
    simp [exchange,ac,ha,empty b hb,full c (List.mem_cons_of_mem _ hc)] at bad

variable {rows : List (Field V)} {K : Field V → Bool}

/-- Count the original reading and all one-unit relocations. Each
admitted candidate would have to occur as its own supporting row. -/
theorem scarcity (nd : vs.Nodup) (all : ∀ i, i ∈ vs) (x : Field V)
    (member : x ∈ rows) (fixed : ∀ y ∈ rows, size vs y = size vs x)
    (few : rows.length ≤ vs.length) (lower : 2 ≤ size vs x)
    (upper : size vs x + 2 ≤ vs.length)
    (exactK : ∀ z, K z = true ↔ ∃ y ∈ rows, Below z y) : ControlNetwork.Unequal vs K := by
  let src := vs.filter x
  let dst := vs.filter (vacant x)
  have full : ∀ i ∈ src, x i = true := fun _ h => (List.mem_filter.mp h).2
  have empty : ∀ i ∈ dst, x i = false := by
    intro i h
    simpa [vacant] using (List.mem_filter.mp h).2
  let trials := x :: moves x src dst
  have same (z : Field V) (hz : z ∈ trials) : size vs z = size vs x := by
    rcases List.mem_cons.mp hz with rfl|h
    · rfl
    obtain ⟨a,_,u⟩ := List.mem_flatMap.mp h
    obtain ⟨b,_,rfl⟩ := List.mem_map.mp u
    exact (mass_exchange_iff nd (a,b) ⟨all a,all b⟩ _ x).mpr (.inl rfl)
  cases h : trials.any (fun z => !K z) with
  | true =>
    obtain ⟨z,hz,no⟩ := List.any_eq_true.mp h
    exact ⟨x,z,(same z hz).symm,(exactK x).mpr ⟨x,member,fun _ p => p⟩,by simpa using no⟩
  | false =>
    exfalso
    have sub : ∀ z ∈ trials, z ∈ rows := by
      intro z hz
      have ok : K z = true := by simpa using List.any_eq_false.mp h z hz
      obtain ⟨y,hy,le⟩ := (exactK z).mp ok
      have eq := (same z hz).trans (fixed y hy).symm
      have rev := ContactIndependence.layer vs all vacant z y eq le
      have e : z = y := by
        funext i
        cases p : z i with
        | true => exact (le i p).symm
        | false => simpa [vacant] using (rev i (by simp [vacant,p]))
      exact e.symm ▸ hy
    obtain ⟨unique,len⟩ := distinct x (nd.filter x) (nd.filter (vacant x)) full empty
    have fresh : x ∉ moves x src dst := by
      intro mem
      obtain ⟨a,ha,u⟩ := List.mem_flatMap.mp mem
      obtain ⟨b,hb,e⟩ := List.mem_map.mp u
      have bad := congrFun e a
      simp [exchange,full a ha,empty b hb] at bad
    have le := bound (List.nodup_cons.mpr ⟨fresh,unique⟩) sub
    rw [List.length_cons,len] at le
    obtain ⟨s,t⟩ := counts vs x
    change src.length = size vs x at s
    change src.length + dst.length = vs.length at t
    change src.length * dst.length + 1 ≤ rows.length at le
    have left := Nat.mul_le_mul_right dst.length (show 2 ≤ src.length by omega)
    have right := Nat.mul_le_mul_left src.length (show 2 ≤ dst.length by omega)
    rw [Nat.two_mul] at left
    rw [Nat.mul_two] at right
    omega

end UHM.TraceCount
