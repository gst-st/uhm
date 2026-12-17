import ActicaChart
set_option autoImplicit false

/-! The six symmetries of a triangle. A reflection and a rotation
distinguish the two orders of execution. -/
namespace OperationalNetwork.Actica.Triangle

abbrev A := Bool × Fin 3

/-- The bit reverses the cyclic order and the offset is the image of vertex zero. -/
def vertex (x : A) (i : Fin 3) := if x.1 then x.2 - i else x.2 + i

def product (x y : A) : A := (x.1 ^^ y.1,vertex x y.2)

theorem compose (x y : A) (i : Fin 3) :
    vertex (product x y) i = vertex x (vertex y i) := by
  obtain ⟨p,j⟩ := x
  obtain ⟨q,k⟩ := y
  revert p j q k i
  decide

theorem faithful (x y : A) (h : ∀ i, vertex x i = vertex y i) : x = y := by
  obtain ⟨p,j⟩ := x
  obtain ⟨q,k⟩ := y
  revert p j q k
  decide

def G : Arena A where
  names := [false,true].flatMap fun p => (List.finRange 3).map (fun i => (p,i))
  full := by
    rintro ⟨p,i⟩
    exact List.mem_flatMap.mpr ⟨p,by cases p <;> decide,
      List.mem_map.mpr ⟨i,List.mem_finRange i,rfl⟩⟩
  e := (false,0)
  mul := product
  left := by rintro ⟨p,i⟩; revert p i; decide
  right := by rintro ⟨p,i⟩; revert p i; decide
  assoc x y z := faithful _ _ (fun i => by simp only [compose])
  access := by
    rintro ⟨p,i⟩
    refine ⟨(p,if p then i else 0 - i),?_⟩
    revert p i
    decide

theorem six : G.names.length = 6 ∧ G.names.Nodup := by decide

theorem order : ∃ a b, G.mul a b ≠ G.mul b a :=
  ⟨(true,0),(false,1),by decide⟩

/-- The chart would send the first generator to an element of order
four. No symmetry of the triangle has that order. -/
theorem absent : ¬ ∃ a b, G.mul a b ≠ G.mul b a ∧
    G.mul (G.mul a b) a = b ∧ G.mul (G.mul b a) b = a := by
  rintro ⟨a,b,ne,aba,bab⟩
  let C := chart ne aba bab
  have fourth (x : A) : G.mul (G.mul x x) (G.mul x x) = G.e → G.mul x x = G.e := by
    obtain ⟨p,i⟩ := x
    revert p i
    decide
  have h := fourth (C.map EchoGroup.ix)
  rw [← C.link] at h
  change G.mul (C.map Witness.j) (C.map Witness.j) = G.e → C.map Witness.j = G.e at h
  have eq := h ((C.link Witness.j Witness.j).symm.trans C.one)
  exact Witness.fibre.2.1 (C.injective (eq.trans C.one.symm))

#print axioms compose
#print axioms faithful
#print axioms G
#print axioms six
#print axioms order
#print axioms absent
end OperationalNetwork.Actica.Triangle
