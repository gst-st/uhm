import WordResponse
import ResponseOrder
set_option autoImplicit false

/-! Signed weights stand for repetitions and erasing words. The
quadratic form is computed from separate one- and two-word experiments,
including the repetition of one word. It is then realized by a physical
word. This distinguishes positivity of the paired response from positivity
of the original one-way readings. -/
namespace OperationalNetwork.WordResponse
open ResponseOrder
variable {A H : Type} {q : List A → Int}

def sq (q : List A → Int) (x : List A) := effect q x x

theorem Experiment.plus (h : Experiment q) (x y : List A) :
    sq q (x ++ y) = sq q x + sq q y + 2 * effect q x y := by
  unfold sq
  rw [h.left,h.right,h.right,h.symm y x]
  omega

theorem Experiment.copies (h : Experiment q) (x : List A) (n : Nat) :
    ∃ u, ∀ z, effect q u z = (n : Int) * effect q x z := by
  induction n with
  | zero => exact ⟨[],fun z => by simp [effect,h.zero]⟩
  | succ n ih =>
    obtain ⟨u,ok⟩ := ih
    refine ⟨u ++ x,fun z => ?_⟩
    rw [h.left,ok,Int.natCast_succ,Int.add_mul,Int.one_mul]

theorem Experiment.signed (h : Experiment q) (x : List A) (n : Int) :
    ∃ u, ∀ z, effect q u z = n * effect q x z := by
  cases n with
  | ofNat n => exact h.copies x n
  | negSucc n =>
    obtain ⟨v,ok⟩ := h.copies x (n+1)
    obtain ⟨u,inv⟩ := h.inverse v
    have p : Undo q v u := inv
    refine ⟨u,fun z => ?_⟩
    rw [p.first h.toPairLaw,ok,show Int.negSucc n = -((↑(n+1 : Nat)) : Int) from rfl,Int.neg_mul]

theorem Experiment.normMul (h : Experiment q) {u x : List A} {n : Int}
    (row : ∀ z, effect q u z = n * effect q x z) :
    sq q u = sq q x * n * n := by
  unfold sq
  rw [row,h.symm x u,row]
  ac_rfl

/-- This table is directly measurable by repeating the whole word. -/
def paired (q : List A → Int) (v : H → List A) (s : List H) := sq q (s.flatMap v)

theorem Experiment.singleton (h : Experiment q) (v : H → List A) (a : H) :
    single (paired q v) a = sq q (v a) := by
  simp [single,paired,sq,effect,h.zero]

theorem Experiment.two (h : Experiment q) (v : H → List A) (a b : H) :
    pair (paired q v) a b = 2 * effect q (v a) (v b) := by
  have nil : sq q [] = 0 := by simp [sq,effect,h.zero]
  simp only [pair,second,paired,List.flatMap_cons,List.flatMap_nil,List.append_nil,nil,h.plus]
  omega

theorem Experiment.stable (h : Experiment q) (v : H → List A) (a b : H) (s : List H) :
    second (paired q v) a b s = 2 * effect q (v a) (v b) := by
  simp only [second,paired,List.flatMap_cons,h.plus,h.right]
  omega

theorem Experiment.noThird (h : Experiment q) (v : H → List A) (menu : List H) :
    NoThird menu (paired q v) :=
  fun a b _ _ _ => by rw [third,h.stable,h.stable,Int.sub_self]

theorem Experiment.realize (h : Experiment q) (v : H → List A) (w : H → Int) (s : List H) :
    ∃ u, (∀ z, effect q u z = (s.map (fun a => effect q (v a) z * w a)).sum) ∧
          sq q u = form (paired q v) w s := by
  induction s with
  | nil => exact ⟨[],by simp [effect,sq,form,pairSum,h.zero]⟩
  | cons a s ih =>
    obtain ⟨u,row,energy⟩ := ih
    obtain ⟨t,mul⟩ := h.signed (v a) (w a)
    refine ⟨t ++ u,?_,?_⟩
    · intro z
      rw [h.left,mul,row,List.map_cons,List.sum_cons,Int.mul_comm (w a)]
    have step : form (paired q v) w (a :: s) = single (paired q v) a * w a * w a +
        (s.map (fun b => pair (paired q v) a b * w a * w b)).sum + form (paired q v) w s := by
      simp only [form,pairSum,List.map_cons,List.sum_cons]
      omega
    have dist (l : List H) :
        2 * (w a * (l.map (fun b => effect q (v b) (v a) * w b)).sum) =
          (l.map (fun b => pair (paired q v) a b * w a * w b)).sum := by
      induction l with
      | nil => simp
      | cons b l k =>
        rw [List.map_cons,List.sum_cons,List.map_cons,List.sum_cons,Int.mul_add,Int.mul_add,k,
            h.two,h.symm (v b) (v a)]
        congr 1
        ac_rfl
    rw [step,h.singleton,h.plus,h.normMul mul,energy,mul,h.symm (v a) u,row,dist]
    omega

theorem Experiment.joint (h : Experiment q) (v : H → List A) (menu : List H) :
    GramPositive menu (paired q v) := by
  intro s _ w
  obtain ⟨u,_,eq⟩ := h.realize v w s
  rw [← eq]
  exact h.positive _

/-- For a balanced instrument on each generator, the same Gram test
also holds for the unpaired readings. -/
theorem Experiment.balanced (h : Experiment q) (v : H → List A)
    (sym : ∀ a, ∃ u, Undo q (v a) u ∧ q u = q (v a)) (menu : List H) :
    GramPositive menu (fun s => q (s.flatMap v)) := by
  intro s ok w
  have eq (l : List H) : form (paired q v) w l =
      2 * form (fun s => q (s.flatMap v)) w l := by
    have pairs (a : H) (t : List H) :
        (t.map (fun b => pair (paired q v) a b * w a * w b)).sum =
        2 * (t.map (fun b => pair (fun s => q (s.flatMap v)) a b * w a * w b)).sum := by
      induction t with
      | nil => simp
      | cons b t ih =>
        rw [List.map_cons,List.sum_cons,List.map_cons,List.sum_cons,ih,Int.mul_add,h.two]
        have ep : pair (fun s => q (s.flatMap v)) a b = effect q (v a) (v b) := by
          simp [pair,second,effect,h.zero]
        simp only [ep,Int.mul_assoc]
    induction l with
    | nil => simp [form,pairSum]
    | cons a l ih =>
      obtain ⟨u,p,e⟩ := sym a
      have one : single (paired q v) a = 2 * single (fun s => q (s.flatMap v)) a := by
        rw [h.singleton,sq,h.diagonal p,e]
        simp only [single,List.flatMap_cons,List.flatMap_nil,List.append_nil,h.zero]
        omega
      simp only [form,pairSum,List.map_cons,List.sum_cons,one,pairs] at ih ⊢
      simp only [Int.mul_assoc] at ih ⊢
      omega
  have lo := h.joint v menu s ok w
  rw [eq] at lo
  omega

#print axioms Experiment.joint
#print axioms Experiment.balanced
end OperationalNetwork.WordResponse
