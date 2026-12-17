import FiniteEcho
set_option autoImplicit false

/-! A closed family of scalar and skew devices. All comparisons here
are between actions on signals. Different labels may coincide. -/
namespace OperationalNetwork.EchoSource.Menu
variable {A I : Type} {M : Menu A I} {a b c : A}

structure Axis (M : Menu A I) (a : A) : Prop where
  square : ∀ v i, M.run a (M.run a v) i = -v i
  flip : ∀ v i, M.run (M.back a) v i = -M.run a v i

def Classified (M : Menu A I) := ∀ a,
  ((∀ v i, M.run a v i = 0) ∧ (∀ v, M.run (M.back a) v = M.run a v)) ∨
  ((∀ v, M.run a v = v) ∧ (∀ v, M.run (M.back a) v = M.run a v)) ∨
  ((∀ v i, M.run a v i = -v i) ∧ (∀ v, M.run (M.back a) v = M.run a v)) ∨
  Axis M a

def Apart (M : Menu A I) (a b : A) :=
  ∀ v i, M.run a (M.run b v) i = -M.run b (M.run a v) i

def Parallel (M : Menu A I) (a b : A) :=
  (∀ v, M.run a v = M.run b v) ∨ (∀ v i, M.run a v i = -M.run b v i)

theorem sign (M : Menu A I) (a : A) (v : I → Int) (i : I) :
    M.run a (fun j => -v j) i = -M.run a v i := by
  have e := M.add a (fun j => -v j) v i
  have z := M.add a (fun _ => 0) (fun _ => 0) i
  simp only [Int.add_left_neg] at e
  simp only [Int.add_zero] at z
  omega

theorem Axis.backward (x : M.Axis a) (y : M.Axis b) (v : I → Int) :
    M.run (M.back (M.link a b)) v = M.run b (M.run a v) := by
  funext i
  rw [M.reverse,M.wire,y.flip,show M.run (M.back a) v =
    (fun j => -M.run a v j) from funext (x.flip v),M.sign,Int.neg_neg]

theorem Axis.cancel (x : M.Axis a) (y : M.Axis b) (v : I → Int) :
    M.run (M.back (M.link a b)) (M.run (M.link a b) v) = v := by
  funext i
  rw [x.backward y,M.wire,show M.run a (M.run a (M.run b v)) =
    (fun j => -M.run b v j) from funext (x.square _),M.sign,y.square,Int.neg_neg]

theorem Classified.pair (d : M.Classified) (o : I) (x : M.Axis a) (y : M.Axis b) :
    M.Parallel b a ∨ (M.Axis (M.link a b) ∧ M.Apart a b) := by
  rcases d (M.link a b) with ⟨zero,back⟩|⟨pos,_⟩|⟨neg,_⟩|z
  · have e := congrFun (x.cancel y (ones I)) o
    rw [back,zero,ones] at e
    contradiction
  · left
    right
    intro v i
    have e := congrArg (fun w => M.run a w i) (pos v)
    change M.run a (M.run (M.link a b) v) i = M.run a v i at e
    rw [M.wire,x.square] at e
    omega
  · left
    left
    intro v
    funext i
    have e := congrArg (fun w => M.run a w i) (funext (neg v))
    change M.run a (M.run (M.link a b) v) i = M.run a (fun j => -v j) i at e
    rw [M.wire,x.square,M.sign] at e
    omega
  right
  refine ⟨z,?_⟩
  intro v i
  have e := z.flip v i
  rw [x.backward y,M.wire] at e
  omega

theorem Axis.notZero (x : M.Axis a) (o : I) : ¬ ∀ v i, M.run a v i = 0 := by
  intro van
  have e := x.square (ones I) o
  rw [van,ones] at e
  contradiction

theorem Classified.third (d : M.Classified) (o : I) (z : M.Axis (M.link a b))
    (t : M.Axis c) (p : M.Apart a c) (r : M.Apart b c) : M.Parallel c (M.link a b) := by
  rcases d.pair o z t with done|⟨_,anti⟩
  · exact done
  -- Passing c through both factors gives a plus sign. Anticommuting
  -- with the composite would therefore annihilate an invertible product.
  have empty (v : I → Int) (i : I) : M.run (M.link a b) (M.run c v) i = 0 := by
    have e := anti v i
    rw [M.wire,M.wire,show M.run b (M.run c v) =
      (fun j => -M.run c (M.run b v) j) from funext (r v), M.sign,p] at e
    rw [M.wire,show M.run b (M.run c v) =
      (fun j => -M.run c (M.run b v) j) from funext (r v), M.sign,p]
    omega
  apply False.elim
  apply z.notZero o
  intro v i
  have e := empty (M.run c v) i
  rw [show M.run c (M.run c v) = (fun j => -v j) from funext (t.square v),M.sign] at e
  omega

theorem quietIf (M : Menu A I) (a : A) (back : ∀ v, M.run (M.back a) v = M.run a v)
    (v : I → Int) : M.drive [a] v = fun _ => 0 := by
  funext i
  simp only [drive,back,Int.sub_self,Int.add_zero]

theorem Classified.active (d : M.Classified) (B : Bench M.drive)
    (p : 0 < area B.q [a] [b]) : M.Axis a ∧ M.Axis b := by
  have e := (outside M.wiring B [a] [b] p).1
  have notQuiet : ¬ ∀ v i, M.drive (M.wiring.turn [a] [b]) v i = 0 := by
    intro h
    rw [B.twice,Bench.q,h] at e
    contradiction
  have zero (x : List A) (i : I) : M.drive x (fun _ => 0) i = 0 := by
    have eq := M.linear x (fun _ => 0) (fun _ => 0) i
    simp only [Int.add_zero] at eq
    omega
  constructor
  · rcases d a with ⟨_,back⟩|⟨_,back⟩|⟨_,back⟩|x
    all_goals first | exact x | (exfalso; apply notQuiet; intro v i;
                                  simp only [M.wiring.comm B,M.quietIf _ back,zero,Int.sub_self])
  rcases d b with ⟨_,back⟩|⟨_,back⟩|⟨_,back⟩|x
  all_goals first | exact x | (exfalso; apply notQuiet; intro v i;
                                simp only [M.wiring.comm B,M.quietIf _ back,zero,Int.sub_self])

theorem Classified.generate (d : M.Classified) (B : Bench M.drive)
    (p : 0 < area B.q [a] [b]) :
    M.Axis a ∧ M.Axis b ∧ M.Axis (M.link a b) ∧ M.Apart a b := by
  obtain ⟨x,y⟩ := d.active B p
  refine ⟨x,y,?_⟩
  rcases d.pair B.port x y with same|result
  · have e := (outside M.wiring B [a] [b] p).1
    have f (v : I → Int) (i : I) : M.drive (M.wiring.turn [a] [b]) v i = 0 := by
      rw [M.wiring.comm B]
      have ax (w : I → Int) : M.drive [a] w = (fun j => 2 * M.run a w j) := by
        funext j
        simp only [drive,x.flip]
        omega
      have ay (w : I → Int) : M.drive [b] w = (fun j => 2 * M.run b w j) := by
        funext j
        simp only [drive,y.flip]
        omega
      rcases same with pos|neg
      · simp only [ax,ay,pos,Int.sub_self]
      simp only [ax,ay,neg,Int.mul_neg]
      rw [M.sign]
      omega
    rw [B.twice,Bench.q,f] at e
    contradiction
  exact result

#print axioms Classified.generate
#print axioms Classified.third
end OperationalNetwork.EchoSource.Menu
