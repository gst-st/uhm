import ActicaRepertoireCost
set_option autoImplicit false

/-! A lossless realization at the address interface, for every coherent
table. One new cell holds only the offset within the old fibre. This
does not posit the existence of blank cells in the underlying source. -/
namespace UHM.ActicaRepertoire.Coherent
open LayerRenewal ActicaCarrier
variable {k d n b : Nat} {L : Law k} {F : BitVec k → BitVec k}

def select (F : BitVec k → BitVec k) (x : BitVec k) :=
  (ports k).find? (fun y => decide (F y = F x))

theorem existsRep (F : BitVec k → BitVec k) (x : BitVec k) : (select F x).isSome :=
  List.find?_isSome.mpr ⟨x,cover x,decide_eq_true rfl⟩

def rep (F : BitVec k → BitVec k) (x : BitVec k) := (select F x).get (existsRep F x)

theorem repOk (F : BitVec k → BitVec k) (x : BitVec k) : F (rep F x) = F x :=
  of_decide_eq_true (List.find?_some (l := ports k) (p := fun y => decide (F y = F x))
    (Option.some_get (existsRep F x)).symm)

theorem common {x y : BitVec k} (eq : F x = F y) : rep F x = rep F y := by
  have hit : select F x = select F y := by unfold select; rw [eq]
  exact Option.some.inj ((Option.some_get (existsRep F x)).trans
    (hit.trans (Option.some_get (existsRep F y)).symm))

variable (h : Coherent L F)
include h

theorem offset (x : BitVec k) : rep F x ^^^ x ∈ nulls L := by
  rw [h.null_iff,h.square.add,repOk F x,BitVec.xor_self]
  rfl

def locate (F : BitVec k → BitVec k) (L : Law k) (x : BitVec k) :=
  (List.finRange (nulls L).length).find? fun j => decide ((nulls L).get j = rep F x ^^^ x)

theorem located (x : BitVec k) : (locate F L x).isSome := by
  obtain ⟨i,e⟩ := List.mem_iff_get.mp (h.offset x)
  exact List.find?_isSome.mpr ⟨i,List.mem_finRange i,decide_eq_true e⟩

def tag (h : Coherent L F) (x : BitVec k) : Fin (nulls L).length :=
  (locate F L x).get (h.located x)

theorem decode (x : BitVec k) :
    rep F x ^^^ (nulls L).get (h.tag x) = x := by
  have eq : (nulls L).get (h.tag x) = rep F x ^^^ x :=
    of_decide_eq_true (List.find?_some (l := List.finRange (nulls L).length)
      (p := fun j => decide ((nulls L).get j = rep F x ^^^ x)) (Option.some_get (h.located x)).symm)
  rw [eq,← BitVec.xor_assoc,BitVec.xor_self,BitVec.zero_xor]

def store (h : Coherent L F) : Source F where
  State j := BitVec k × Tape.Word (nulls L).length j
  port _ := Prod.fst
  step _ x := (F x.1,Tape.push (h.tag x.1) x.2)
  next _ _ := rfl
  Command := BitVec k
  fire _ c x := some (c ^^^ x.1,x.2)

theorem access (j : Nat) (a i : BitVec k) : h.store.Can j a i := by
  let g : h.store.Fibre j a → h.store.Fibre j i := fun x => ⟨(i,x.val.2),rfl⟩
  refine ⟨i ^^^ a,g,?_,?_⟩
  · intro x
    have e : x.val.1 = a := x.property
    change some (i ^^^ a ^^^ x.val.1,x.val.2) = some (i,x.val.2)
    rw [e,BitVec.xor_assoc,BitVec.xor_self,BitVec.xor_zero]
  exact fun {x y} eq => Subtype.ext (Prod.ext (x.property.trans y.property.symm)
    (congrArg (fun z => z.val.2) eq))

theorem keeps (j : Nat) : Function.Injective (h.store.step j) := by
  intro x y same
  have addr : F x.1 = F y.1 := congrArg Prod.fst same
  have record : h.tag x.1 :: x.2.val = h.tag y.1 :: y.2.val :=
    congrArg (fun z => z.2.val) same
  obtain ⟨a,b⟩ := List.cons.inj record
  refine Prod.ext ?_ (Subtype.ext b)
  have copy := h.decode x.1
  have sameTag := congrArg (nulls L).get a
  rw [common addr] at copy
  exact copy.symm.trans ((congrArg (fun z => rep F y.1 ^^^ z) sameTag).trans (h.decode _))

theorem capacity (E : Sector L F d) (j : Nat) (i : BitVec k) :
    h.store.Room j i (2^((k-d)*j)) := by
  intro xs nd
  let place : Tape.Word (nulls L).length j → h.store.Fibre j i := fun w => ⟨(i,w),rfl⟩
  have sub : xs ⊆ (Tape.words (nulls L).length j).map place := by
    intro x _
    exact List.mem_map.mpr ⟨x.val.2,Tape.covers _,Subtype.ext (Prod.ext x.property.symm rfl)⟩
  have le := fit nd sub
  rw [List.length_map,Tape.count,h.missing E,← Nat.pow_mul] at le
  exact le

theorem sharp (E : Sector L F d) (pos : 0 < n) :
    h.store.Room n 0 b ↔ 2^((k-d)*n) ≤ b := by
  constructor
  · intro room
    let s : h.store.State 0 := (0,⟨[],rfl⟩)
    exact h.price E _ s pos (fun _ _ => h.keeps _) (fun _ _ _ _ => h.access _ _ _)
      (by rw [Nat.zero_add]; exact room)
  · exact fun le xs nd => Nat.le_trans (h.capacity E n 0 xs nd) le

end UHM.ActicaRepertoire.Coherent
