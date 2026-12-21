import ActicaMoveFlow
set_option autoImplicit false

/-! Partial final demands under direct exchange. Each move sends one
occupied site to one vacancy. Unspecified sites are free at the end and
there are no intermediate holding constraints. -/
namespace UHM.DirectDemand
open BondTree MoveFlow

variable {V : Type}

def size (vs : List V) (x : Field V) := mass vs (fun _ => true) x
def vacant (x : Field V) : Field V := fun i => !x i
def Disjoint (on off : Field V) := ∀ i, on i = true → off i = false

def Meets (on off x : Field V) :=
  (∀ i, on i = true → x i = true) ∧ (∀ i, off i = true → x i = false)

def Fits (vs : List V) (on off x : Field V) :=
  Disjoint on off ∧ size vs on ≤ size vs x ∧ size vs off ≤ size vs (vacant x)

def distance (vs : List V) (on off x : Field V) :=
  max (mass vs on (vacant x)) (mass vs off x)

@[simp] theorem complement (x : Field V) : vacant (vacant x) = x := by
  funext i
  simp [vacant]

theorem Disjoint.symm {on off : Field V} (h : Disjoint on off) : Disjoint off on := by
  intro i e
  cases t : on i with
  | false => rfl
  | true => exact False.elim (Bool.noConfusion (e.symm.trans (h i t)))

private theorem cons (v : V) (vs : List V) (d x : Field V) :
    mass (v::vs) d x = (d v && x v).toNat + mass vs d x := by
  simp [mass]

private theorem split (vs : List V) (d x : Field V) :
    mass vs d x + mass vs d (vacant x) = size vs d := by
  unfold size
  induction vs with
  | nil => rfl
  | cons i vs ih =>
    have e : vacant x i = !x i := rfl
    rw [cons,cons,cons,e]
    cases d i <;> cases x i <;> simp only [Bool.not_true,Bool.not_false,
      Bool.and_true,Bool.and_false,
      Bool.toNat_true,Bool.toNat_false] <;> omega

private theorem partition (vs : List V) (d x : Field V) :
    mass vs d x + mass vs (vacant d) x = size vs x := by
  have swap (a b : Field V) : mass vs a b = mass vs b a := by
    unfold mass
    apply congrArg List.sum
    apply List.map_congr_left
    intro i _
    rw [Bool.and_comm]
  rw [swap d x,swap (vacant d) x,split]

private theorem positive (vs : List V) (d x : Field V) :
    0 < mass vs d x ↔ ∃ i ∈ vs, d i = true ∧ x i = true := by
  induction vs with
  | nil => simp [mass]
  | cons i vs ih =>
    rw [cons]
    cases e : d i <;> cases t : x i <;> simp [e,t,ih] <;> omega

variable {vs : List V} {on off x : Field V}

theorem reached (all : ∀ i, i ∈ vs) :
    Meets on off x ↔ distance vs on off x = 0 := by
  unfold distance
  constructor
  · rintro ⟨a,b⟩
    have fill : mass vs on (vacant x) = 0 := by
      by_cases p : 0 < mass vs on (vacant x)
      · obtain ⟨i,_,h,e⟩ := (positive _ _ _).mp p
        simp [vacant,a i h] at e
      omega
    have empty : mass vs off x = 0 := by
      by_cases p : 0 < mass vs off x
      · obtain ⟨i,_,h,e⟩ := (positive _ _ _).mp p
        rw [b i h] at e
        contradiction
      omega
    rw [fill,empty]
    rfl
  intro z
  constructor
  · intro i h
    cases e : x i with
    | true => rfl
    | false =>
      have p := (positive vs on (vacant x)).mpr ⟨i,all i,h,by simp [vacant,e]⟩
      omega
  intro i h
  cases e : x i with
  | false => rfl
  | true =>
    have p := (positive vs off x).mpr ⟨i,all i,h,e⟩
    omega

/-- Use a site that needs clearing if possible. Otherwise spare capacity
guarantees an occupied site outside the protected mask. Apply the same
argument to the complemented state to find the receiving site. -/
private theorem pick {d p : Field V} (sep : Disjoint d p)
    (enough : size vs p ≤ size vs x)
    (need : 0 < max (mass vs d x) (mass vs p (vacant x))) :
    ∃ i, x i = true ∧ p i = false ∧ (0 < mass vs d x → d i = true) := by
  by_cases wanting : 0 < mass vs d x
  · obtain ⟨i,_,h,e⟩ := (positive _ _ _).mp wanting
    exact ⟨i,e,sep i h,fun _ => h⟩
  have spare : 0 < mass vs (vacant p) x := by
    have a := split vs p x
    have b := partition vs p x
    omega
  obtain ⟨i,_,h,e⟩ := (positive _ _ _).mp spare
  exact ⟨i,e,by simpa [vacant] using h,fun t => False.elim (wanting t)⟩

variable [DecidableEq V]

def Attain (on off x : Field V) (n : Nat) :=
  ∃ y k, Walk (fun _ _ => True) x y k ∧ Meets on off y ∧ k ≤ n

variable (nd : vs.Nodup) (all : ∀ i, i ∈ vs)
include nd all

private theorem conserved {a b : V} (ha : x a = true) (hb : x b = false) :
    size vs (exchange (a,b) x) = size vs x ∧
      size vs (vacant (exchange (a,b) x)) = size vs (vacant x) := by
  have e : size vs (exchange (a,b) x) = size vs x :=
    Nat.add_right_cancel (move_mass nd all ha hb (fun _ => true))
  have u := split vs (fun _ => true) x
  have v := split vs (fun _ => true) (exchange (a,b) x)
  unfold size at *
  exact ⟨e,by omega⟩

private theorem improve (fits : Fits vs on off x) (need : 0 < distance vs on off x) :
    ∃ a b, x a = true ∧ x b = false ∧
      distance vs on off (exchange (a,b) x) + 1 = distance vs on off x := by
  obtain ⟨sep,units,holes⟩ := fits
  unfold distance at *
  obtain ⟨a,ha,pa,aa⟩ := pick sep.symm units (by rw [Nat.max_comm]; exact need)
  obtain ⟨b,hb,pb,bb⟩ := pick sep holes (by rw [complement]; exact need)
  have eb : x b = false := by simpa [vacant] using hb
  refine ⟨a,b,ha,eb,?_⟩
  have m := move_mass nd all ha eb on
  have n := move_mass nd all ha eb off
  have old := split vs on x
  have new := split vs on (exchange (a,b) x)
  rw [pa] at m
  rw [pb] at n
  have clearOff : mass vs off (exchange (a,b) x) = mass vs off x - 1 := by
    clear bb
    by_cases u : 0 < mass vs off x
    · rw [aa u] at n
      clear aa
      simp only [Bool.toNat_false,Bool.toNat_true] at n
      omega
    clear aa
    simp only [Bool.toNat_false] at n
    omega
  clear aa
  have fillOn : mass vs on (vacant (exchange (a,b) x)) = mass vs on (vacant x) - 1 := by
    by_cases v : 0 < mass vs on (vacant x)
    · rw [bb v] at m
      clear bb
      simp only [Bool.toNat_false,Bool.toNat_true] at m
      omega
    clear bb
    simp only [Bool.toNat_false] at m
    omega
  clear bb
  rw [fillOn,clearOff]
  omega

theorem optimal (fits : Fits vs on off x) :
    ∃ y, Walk (fun _ _ => True) x y (distance vs on off x) ∧ Meets on off y := by
  generalize e : distance vs on off x = n
  induction n generalizing x with
  | zero => exact ⟨x,.stay _,(reached all).mpr e⟩
  | succ n ih =>
    obtain ⟨a,b,ha,hb,drop⟩ := improve nd all fits (e.symm ▸ Nat.succ_pos n)
    obtain ⟨eq,eq'⟩ := conserved nd all ha hb
    have next : Fits vs on off (exchange (a,b) x) :=
      ⟨fits.1,eq.symm ▸ fits.2.1,eq'.symm ▸ fits.2.2⟩
    obtain ⟨y,w,h⟩ := ih next (Nat.succ.inj (drop.trans e))
    exact ⟨y,.step trivial ha hb w,h⟩

theorem lower {R : V → V → Prop} {y : Field V} {n : Nat}
    (walk : Walk R x y n) (h : Meets on off y) :
    Fits vs on off x ∧ distance vs on off x ≤ n := by
  induction walk with
  | stay z =>
    have zero := (reached all).mp h
    refine ⟨⟨?_,?_,?_⟩,Nat.le_of_eq zero⟩
    · intro i e
      cases t : off i with
      | false => rfl
      | true => exact False.elim (Bool.noConfusion ((h.1 i e).symm.trans (h.2 i t)))
    · have a := split vs on z
      have b := partition vs on z
      unfold distance at zero
      omega
    · have a := split vs off z
      have b := partition vs off (vacant z)
      unfold distance at zero
      omega
  | @step x y a b n _ ha hb _ ih =>
    obtain ⟨⟨sep,p,q⟩,d⟩ := ih h
    obtain ⟨eq,eq'⟩ := conserved nd all ha hb
    rw [eq] at p
    rw [eq'] at q
    refine ⟨⟨sep,p,q⟩,?_⟩
    have m := move_mass nd all ha hb on
    have n' := move_mass nd all ha hb off
    have old := split vs on x
    have new := split vs on (exchange (a,b) x)
    unfold distance at d ⊢
    have le (v : Bool) : v.toNat ≤ 1 := by cases v <;> decide
    have u := le (on b)
    have v := le (off a)
    omega

theorem criterion (on off x : Field V) (n : Nat) :
    Attain on off x n ↔ Fits vs on off x ∧ distance vs on off x ≤ n := by
  constructor
  · rintro ⟨_,_,w,h,le⟩
    obtain ⟨f,d⟩ := lower nd all w h
    exact ⟨f,Nat.le_trans d le⟩
  rintro ⟨f,d⟩
  obtain ⟨y,w,h⟩ := optimal nd all f
  exact ⟨y,_,w,h,d⟩

end UHM.DirectDemand
