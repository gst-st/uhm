import ActicaErasure
set_option autoImplicit false

/-! A finite packing argument inside the centre. Distinct commands
are placed into disjoint slots without selecting a basis of the centre. -/
namespace OperationalNetwork.Actica.Cycles
variable {A : Type} [DecidableEq A] {G : Arena A} {a b x y : A} {n : Nat}
local infixl:70 " ◇ " => G.mul

private theorem support (l : List A) (P : A → Prop) [DecidablePred P] :
    ∃ s : List A, s.Nodup ∧ ∀ x, x ∈ s ↔ x ∈ l ∧ P x := by
  induction l with
  | nil => exact ⟨[],.nil,by simp⟩
  | cons a l ih =>
    obtain ⟨s,nd,mem⟩ := ih
    by_cases h : P a ∧ a ∉ s
    · refine ⟨a::s,List.nodup_cons.mpr ⟨h.2,nd⟩,?_⟩
      intro x
      rw [List.mem_cons,List.mem_cons,mem]
      by_cases e : x = a
      · simp [e,h.1]
      simp [e]
    refine ⟨s,nd,?_⟩
    intro x
    rw [List.mem_cons]
    refine ⟨fun e => ⟨.inr ((mem _).mp e).1,((mem _).mp e).2⟩,?_⟩
    rintro ⟨rfl|old,p⟩
    · exact Decidable.byContradiction fun k => h ⟨p,k⟩
    exact (mem _).mpr ⟨old,p⟩

/-- A total relation on a finite set with disjoint images is onto.
No choice of a representative is needed for the relation. -/
private theorem pack {P : A → Prop} [DecidablePred P]
    (G : Arena A) (R : A → A → Prop)
    (existsSlot : ∀ x, P x → ∃ y, P y ∧ R x y)
    (disjoint : ∀ x y z, R x z → R y z → x = y) (t : A) (ht : P t) :
    ∃ z, R z t := by
  obtain ⟨s,nd,ok⟩ := support G.names P
  have build (l : List A) (once : l.Nodup) (sub : l ⊆ s) :
      ∃ m : List A, m.Nodup ∧ m.length = l.length ∧ m ⊆ s ∧
        ∀ z ∈ m, ∃ x ∈ l, R x z := by
    induction l with
    | nil => exact ⟨[],.nil,rfl,List.nil_subset _,by simp⟩
    | cons x l ih =>
      obtain ⟨miss,tail⟩ := List.nodup_cons.mp once
      obtain ⟨atX,res⟩ := List.cons_subset.mp sub
      obtain ⟨z,p,h⟩ := existsSlot x ((ok _).mp atX).2
      obtain ⟨m,u,v,w,hit⟩ := ih tail res
      have fresh : z ∉ m := by
        intro e
        obtain ⟨y,hy,r⟩ := hit _ e
        exact miss ((disjoint x y z h r).symm ▸ hy)
      refine ⟨z::m,List.nodup_cons.mpr ⟨fresh,u⟩,by simp [v],
        List.cons_subset.mpr ⟨(ok _).mpr ⟨G.full _,p⟩,w⟩,?_⟩
      intro a ha
      rcases List.mem_cons.mp ha with rfl|prev
      · exact ⟨x,List.mem_cons_self,h⟩
      obtain ⟨b,bm,hb⟩ := hit _ prev
      exact ⟨b,List.mem_cons_of_mem _ bm,hb⟩
  obtain ⟨m,once,num,sub,hit⟩ := build s nd (fun _ e => e)
  by_cases yes : t ∈ m
  · obtain ⟨x,_,h⟩ := hit _ yes
    exact ⟨x,h⟩
  have h := ChangeSpectrum.Gap.subsetLength (List.nodup_cons.mpr ⟨yes,once⟩)
    (List.cons_subset.mpr ⟨(ok _).mpr ⟨G.full _,ht⟩,sub⟩)
  rw [List.length_cons,num] at h
  exact False.elim (Nat.not_succ_le_self _ h)

private instance decQuiet (G : Arena A) (x : A) : Decidable (Quiet G x) :=
  decidable_of_iff ((G.names.all fun y => decide (G.mul x y = G.mul y x)) = true)
    (by simp only [List.all_eq_true,decide_eq_true_iff]
        exact ⟨fun h y => h y (G.full _),fun h y _ => h y⟩)

private def root (G : Arena A) (n : Nat) (v : A) :=
  (G.names.find? (fun x => decide (Quiet G x ∧ rep G x n = v))).getD G.e

private theorem known (q : Quiet G x) (n : Nat) :
    Quiet G (root G n (rep G x n)) ∧ rep G (root G n (rep G x n)) n = rep G x n := by
  unfold root
  cases eq : G.names.find? (fun t => decide (Quiet G t ∧ rep G t n = rep G x n)) with
  | none => exact False.elim (List.find?_eq_none.mp eq x (G.full _) (decide_eq_true ⟨q,rfl⟩))
  | some v =>
    have good := List.find?_some eq
    exact of_decide_eq_true good

variable (h : Fragile G) (ne : G.mul a b ≠ G.mul b a) (p : Period G (delta G a b) n)
include h ne p

omit ne in
private theorem samePower (comm : x ◇ y = y ◇ x) (eq : rep G x n = rep G y n) :
    ∃ i, i < n ∧ x = rep G (delta G a b) i ◇ y := by
  have pass : x ◇ G.rev y = G.rev y ◇ x := by
    apply G.sameLeft (a := y)
    rw [← G.assoc,← comm,G.assoc,G.redo,G.right,G.restore]
  have trivial : rep G (x ◇ G.rev y) n = G.e := by
    rw [joint pass,reverse,eq,G.redo]
  obtain ⟨i,lt,e⟩ := kernel h p trivial
  exact ⟨i,lt,by rw [e,G.assoc,G.undo,G.right]⟩

omit ne p in
private theorem shift (a b : A) (i : Nat) (q : Quiet G x) :
    (rep G a i ◇ x) ◇ b = b ◇ (rep G a i ◇ x) ◇ rep G (delta G a b) i := by
  rw [G.assoc,q b,← G.assoc,move h a b i,G.assoc,quiet (central h a b) i x]
  simp only [G.assoc]

/-- For fixed noncommuting a,b, all central targets are n-th powers
of elements of the form a^i w, w central. Here n is the period of
the order difference between a and b. -/
theorem cover (t : A) (qt : Quiet G t) :
    ∃ i w, Quiet G w ∧ rep G (rep G a i ◇ w) n = t := by
  let c := delta G a b
  let R := fun z v => ∃ i w, i < n ∧ Quiet G w ∧ w = root G n (rep G z n) ∧
    z = rep G c i ◇ w ∧ rep G (rep G a i ◇ w) n = v
  have slot (z : A) (q : Quiet G z) : ∃ v, Quiet G v ∧ R z v := by
    obtain ⟨qw,eq⟩ := known q n
    obtain ⟨i,l,d⟩ := samePower h p (q _) eq.symm
    exact ⟨_,high h ne p _,i,_,l,qw,rfl,d,rfl⟩
  have apart (x y z : A) (r : R x z) (s : R y z) : x = y := by
    obtain ⟨i,w,li,qw,cw,rx,ex⟩ := r
    obtain ⟨j,v,lj,qv,cv,ry,ey⟩ := s
    have comm : (rep G a i ◇ w) ◇ (rep G a j ◇ v) =
        (rep G a j ◇ v) ◇ (rep G a i ◇ w) := by
      rw [G.assoc,qw _,← G.assoc,← G.assoc,← add,Nat.add_comm,add,G.assoc _ v w,qv w]
      rw [G.assoc, G.assoc, qv (rep G a i ◇ w),G.assoc]
    obtain ⟨k,_,d⟩ := samePower h p comm (ex.trans ey.symm)
    have step := shift h a b i qw
    have ck := quiet (central h a b) k
    rw [d,G.assoc,shift h a b j qv,← G.assoc b (rep G (delta G a b) k),← ck b] at step
    simp only [G.assoc] at step
    have same : j = i := p.unique j i lj li
      (G.sameLeft (G.sameLeft (G.sameLeft (G.sameLeft step))))
    subst j
    have eq : rep G w n = rep G v n := by
      rw [joint (qw _).symm] at ex
      rw [joint (qv _).symm] at ey
      exact G.sameLeft (ex.trans ey.symm)
    have key : rep G x n = rep G y n := by
      rw [rx,ry,joint (qw _).symm,joint (qv _).symm,eq]
    rw [rx,ry,cw,cv,key]
  obtain ⟨_,i,w,_,q,_,_,out⟩ := pack G R slot apart t qt
  exact ⟨i,w,q,out⟩

#print axioms cover
end OperationalNetwork.Actica.Cycles
