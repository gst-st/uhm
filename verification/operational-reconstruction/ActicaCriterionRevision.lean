import ActicaCriterionTest
import ActicaCriterionClock
set_option autoImplicit false

namespace UHM.Criterion

def same (r s : Book) := ∀ u v, atLeast r u v ↔ atLeast s u v

def bit : Book → Bool
  | [] => false
  | (x,y)::t => up x y t

theorem extent {r s : Book} (a : valid r) (b : valid s)
    (sub : covers s r) : r.length ≤ s.length := by
  cases r with
  | nil => exact Nat.zero_le _
  | cons e t =>
    have sz : e.1+e.2 = t.length := a.1
    obtain ⟨u,mem,l,k⟩ := sub e List.mem_cons_self
    have := earlier b _ mem
    rw [List.length_cons]
    omega

/-- A complete comparison profile determines the latest record. -/
theorem peak {r s : Book} (a : valid r) (b : valid s) (h : same r s) :
    r.length = s.length ∧ r.head? = s.head? := by
  obtain ⟨f,g⟩ := (order_compression _ _).mp h
  have size := Nat.le_antisymm (extent a b f) (extent b a g)
  refine ⟨size,?_⟩
  cases r with
  | nil =>
    have e : s = [] := List.eq_nil_of_length_eq_zero size.symm
    rw [e]
  | cons e t =>
    cases s with
    | nil => contradiction
    | cons d u =>
      have x : e.1+e.2 = t.length := a.1
      have y : d.1+d.2 = u.length := b.1
      rw [List.length_cons,List.length_cons] at size
      obtain ⟨z,mem,l,k⟩ := f e List.mem_cons_self
      rcases List.mem_cons.mp mem with eq|inside
      · subst z
        have eq : e = d := Prod.ext (by omega) (by omega)
        exact congrArg some eq
      have := earlier b.2 z inside
      exact False.elim (by omega)

theorem prepend {r s : Book} (h : same r s) (e : Nat × Nat) : same (e::r) (e::s) := by
  obtain ⟨a,b⟩ := (order_compression _ _).mp h
  have grow {t u : Book} (sub : covers t u) : covers (e::t) (e::u) := by
    intro f mem
    rcases List.mem_cons.mp mem with rfl|tail
    · exact ⟨_,List.mem_cons_self,Nat.le_refl _,Nat.le_refl _⟩
    obtain ⟨w,inside,l,k⟩ := sub f tail
    exact ⟨w,List.mem_cons_of_mem _ inside,l,k⟩
  exact (order_compression _ _).mpr ⟨grow a,grow b⟩

def predictivelySame (r s : Book) := same r s ∧ bit r = bit s

theorem advance_same {r s : Book} (a : valid r) (b : valid s)
    (h : predictivelySame r s) : predictivelySame (step r) (step s) := by
  obtain ⟨size,headEq⟩ := peak a b h.1
  cases r with
  | nil =>
    have e : s = [] := List.eq_nil_of_length_eq_zero size.symm
    rw [e]
    exact ⟨fun _ _ => Iff.rfl,rfl⟩
  | cons e t =>
    cases s with
    | nil => contradiction
    | cons d u =>
      have eq := Option.some.inj headEq
      subst d
      rcases e with ⟨x,y⟩
      have sig : up x y t = up x y u := h.2
      have l := Nat.succ.inj size
      rw [step,step,residue,residue,sig,l]
      exact ⟨prepend h.1 _,rfl⟩

theorem preserves {r : Book} (ok : valid r) : valid (step r) := by
  obtain ⟨a,le,e⟩ := supply ok
  rw [e]
  exact (novel ok le).1

theorem predicts {r s : Book} (a : valid r) (b : valid s)
    (h : predictivelySame r s) (n : Nat) :
    same (Nat.repeat step n r) (Nat.repeat step n s) := by
  have run (t : Book) (ok : valid t) (k : Nat) : valid (Nat.repeat step k t) := by
    induction k with
    | zero => exact ok
    | succ k ih => exact preserves ih
  suffices all : predictivelySame (Nat.repeat step n r) (Nat.repeat step n s) from all.1
  induction n with
  | zero => exact h
  | succ n ih => exact advance_same (run r a n) (run s b n) ih

/-- Necessity, even for predicting one more comparison profile. -/
theorem necessary {r s : Book} (a : valid r) (b : valid s)
    (h : same r s) (f : same (step r) (step s)) : bit r = bit s := by
  obtain ⟨size,headEq⟩ := peak a b h
  have ne := (peak (preserves a) (preserves b) f).2
  cases r with
  | nil =>
    have e : s = [] := List.eq_nil_of_length_eq_zero size.symm
    rw [e]
  | cons e t =>
    cases s with
    | nil => contradiction
    | cons d u =>
      have eq := Option.some.inj headEq
      subst d
      rcases e with ⟨x,y⟩
      have raw (z : Book) :
          (step ((x,y)::z)).head? = some (record (z.length+1) (residue x y z)) := rfl
      rw [raw t,raw u] at ne
      have bound (z : Book) (ok : valid ((x,y)::z)) : residue x y z ≤ z.length+1 := by
        have sz : x+y = z.length := ok.1
        rw [residue,rise]
        split
        · rename_i cond
          have := of_decide_eq_true (Bool.and_eq_true_iff.mp cond).1
          omega
        omega
      rw [measured (bound _ a),measured (bound _ b)] at ne
      have count : residue x y t = residue x y u := congrArg Prod.snd (Option.some.inj ne)
      change up x y t = up x y u
      unfold residue at count
      rw [rise] at count
      cases l : up x y t <;> cases k : up x y u <;> first | rfl |
        (simp only [l,k,Bool.false_eq_true,ite_false,ite_true] at count; omega)

theorem matched :
    let r : Book := [(2,1),(2,0),(0,1),(0,0)]
    let s : Book := [(2,1),(1,1),(1,0),(0,0)]
    valid r ∧ valid s ∧ time r = time s ∧ same r s ∧ bit r ≠ bit s ∧
      can (step r) 1 3 ∧ ¬ can (step s) 1 3 ∧ ¬ same (step r) (step s) := by
  intro r s
  have a : valid r := by simp [r,valid]
  have b : valid s := by simp [s,valid]
  have h : same r s := by
    have l := (joint_max (r:=r) (x:=2) (y:=1) (by simp [r])).mpr List.mem_cons_self
    have k := (joint_max (r:=s) (x:=2) (y:=1) (by simp [s])).mpr List.mem_cons_self
    exact (same_order _ _).mpr (fun p q => (l p q).trans (k p q).symm)
  have diff : bit r ≠ bit s := Ne.symm Bool.false_ne_true
  refine ⟨a,b,rfl,h,diff,⟨(1,3),List.mem_cons_self,Nat.le_refl _,Nat.le_refl _⟩,?_,
    fun e => diff (necessary a b h e)⟩
  change ¬ can [(4,0),(2,1),(1,1),(1,0),(0,0)] 1 3
  simp [can]

end UHM.Criterion
