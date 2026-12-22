import ActicaBondOrbit
import ActicaRooted
import EndogenousCells
import EndogenousLedger
set_option autoImplicit false

/-! Build a return circuit without a circular contact graph. The wire
convention follows a reading backwards through a sweep. Every tree
order works when repeated. The contact inventory and the sweep boundary
are explicit physical hypotheses. -/
namespace UHM.ActicaEndogenous
open BondTree BondOrbit EndogenousTour OperationalNetwork.Bell
open MathFoundations.Metatheory.DualActica13
open UHM.InquirySource UHM.SelfTrace
variable {I : Type} [DecidableEq I]

theorem repeat_eq {X : Type} (F : X → X) (n : Nat) (x : X) :
    Nat.repeat F n x = orbit F n x := by
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg F ih

section Contacts
variable {C : EndogenousCells.Pair → EndogenousCells.Pair}

def touch (C : EndogenousCells.Pair → EndogenousCells.Pair)
    (e : Edge I) (x : Field I) (i : I) : Bool :=
  let y := C (x e.1,x e.2)
  if i = e.1 then y.1 else if i = e.2 then y.2 else x i

def pass (C : EndogenousCells.Pair → EndogenousCells.Pair) (es : List (Edge I)) (x : Field I) :=
  es.foldl (fun y e => touch C e y) x

theorem forced (preserve : ∀ x, EndogenousCells.stock (C x) = EndogenousCells.stock x)
    (separate : C (true,false) ≠ C (false,true)) (active : ∃ x, C x ≠ x)
    (es : List (Edge I)) : pass C es = advance (B := Bool) (wire es) := by
  rw [EndogenousCells.transfer C preserve separate active]
  have eq (x : Field I) : pass Prod.swap es x = sweep es x := by
    induction es generalizing x with
    | nil => rfl
    | cons e es ih => exact ih (exchange e x)
  exact funext fun x => (eq x).trans (funext (reading es x))

theorem passive (es : List (Edge I)) (x : Field I) : pass id es x = x := by
  induction es generalizing x with
  | nil => rfl
  | cons e es ih =>
    have stay : touch id e x = x := by
      funext i
      unfold touch
      simp only [id]
      split <;> try split
      all_goals simp_all only
    exact (ih (touch id e x)).trans stay

end Contacts

variable (vs : List I) (full : ∀ i, i ∈ vs) (nd : vs.Nodup) (es : List (Edge I))
omit [DecidableEq I] in
private theorem extract {a : I} {ys : List I} (hit : a ∈ ys) :
    ∃ zs, ys.Perm (a :: zs) := by
  induction ys with
  | nil => cases hit
  | cons b ys ih =>
    rcases List.mem_cons.mp hit with rfl|later
    · exact ⟨_,List.Perm.refl _⟩
    obtain ⟨zs,p⟩ := ih later
    exact ⟨_,(p.cons b).trans (List.Perm.swap _ _ _)⟩

omit [DecidableEq I] in
/-- Extract a listed set from an arbitrary inventory without choice. -/
private theorem arrange {xs ys : List I} (uniq : xs.Nodup) (incl : xs ⊆ ys) :
    ∃ zs, ys.Perm (xs ++ zs) := by
  induction xs generalizing ys with
  | nil => exact ⟨_,List.Perm.refl _⟩
  | cons a xs ih =>
    obtain ⟨away,nd'⟩ := List.nodup_cons.mp uniq
    obtain ⟨ws,p⟩ := extract (incl (List.mem_cons.mpr (.inl rfl)))
    have rest : xs ⊆ ws := by
      intro b hb
      rcases List.mem_cons.mp (p.mem_iff.mp (incl (List.mem_cons.mpr (.inr hb)))) with rfl|hw
      · exact False.elim (away hb)
      exact hw
    obtain ⟨zs,q⟩ := ih nd' rest
    exact ⟨zs,p.trans (q.cons a)⟩

include full nd in
theorem tourOfTransitive (start : I) (trans : Transitive es) :
    Tour (wire es) vs.length := by
  let T := wire es
  have reach (i j : I) : ∃ n, orbit T n i = j := by
    obtain ⟨n,e⟩ := trans i j
    exact ⟨n,(repeat_eq T n i).symm.trans e⟩
  have within (i : I) (p : Nat) (pos : 0 < p) (back : orbit T p i = i) (j : I) :
      ∃ k < p, orbit T k i = j := by
    obtain ⟨n,e⟩ := reach i j
    have add (m : Nat) : orbit T (p*m) i = i := by
      induction m with
      | zero => rfl
      | succ m ih => rw [Nat.mul_succ,← EffectRetention.plus,ih,back]
    refine ⟨n%p,Nat.mod_lt _ pos,?_⟩
    have f := congrArg (orbit T (n%p)) (add (n/p))
    rw [EffectRetention.plus,Nat.add_comm,Nat.mod_add_div] at f
    exact f.symm.trans e
  have lower (i : I) (p : Nat) (pos : 0 < p) (back : orbit T p i = i) : vs.length ≤ p := by
    let row := (List.range p).map fun k => orbit T k i
    have incl : vs ⊆ row := by
      intro j _
      obtain ⟨k,lt,h⟩ := within i p pos back j
      exact List.mem_map.mpr ⟨k,List.mem_range.mpr lt,h⟩
    obtain ⟨zs,eq⟩ := arrange nd incl
    have sz := eq.length_eq
    simp only [row,List.length_map,List.length_range,List.length_append] at sz
    omega
  have back (i : I) : orbit T vs.length i = i := by
    obtain ⟨s,p,pos,le,same⟩ := PersistentCuts.collision vs (fun k => full (orbit T k i))
    have loop : orbit T p i = i := by
      clear le
      induction s with
      | zero => rw [Nat.zero_add] at same; exact same.symm
      | succ s ih =>
        rw [Nat.succ_add] at same
        exact ih (injective es same)
    rwa [show vs.length = p from Nat.le_antisymm (lower i p pos loop) (by omega)]
  have pos := List.length_pos_of_mem (full start)
  exact ⟨pos,back,fun i k p lt h => Nat.not_le_of_lt lt (lower i k p h),
    fun i => within i _ pos (back i)⟩

include full nd in
theorem tree (start : I) (acyclic : Acyclic es) (conn : Connected es) :
    Tour (wire es) vs.length :=
  tourOfTransitive vs full nd es start ((criterion es vs full).mp
    (fun x => (BondActivation.forced es x acyclic conn).mpr))

def charge (vs : List I) := mass vs (fun _ => true)

include full nd in
theorem conserved (x : Field I) : charge vs (sweep es x) = charge vs x :=
  mass_sweep nd (fun _ _ => ⟨full _,full _⟩) (fun _ _ => rfl) x

include nd in
theorem measured (i : I) (t : Tour (wire es) vs.length) (x : Field I) :
    EndogenousStock.count (wire es) i vs.length x = charge vs x := by
  obtain ⟨zs,perm⟩ := arrange nd (ys := EndogenousStock.route (wire es) i vs.length)
    (fun {_} _ => EndogenousStock.visits t i _)
  have len := perm.length_eq
  simp only [EndogenousStock.route,List.length_map,List.length_range,List.length_append] at len
  have e : zs = [] := List.eq_nil_of_length_eq_zero (by omega)
  rw [e,List.append_nil] at perm
  rw [EndogenousStock.readStock]
  simpa only [charge,mass,Bool.true_and] using (perm.map fun a => (x a).toNat).sum_nat

include full nd in
theorem onTree (i : I) (a : Acyclic es) (c : Connected es) {k : Nat} (le : k ≤ vs.length)
    (m : Nat) :
    EndogenousClock.Internal (EndogenousStock.move (tree vs full nd es i a c) i k) m ↔
      m+1 ∣ vs.length / Nat.gcd vs.length k :=
  EndogenousStock.clock (tree vs full nd es i a c) i le m

open EndogenousTurn
def respond (es : List (Edge I)) (i : I) :=
  drive (sweep es) (sweep es.reverse) (sensor i)

theorem transport : sweep es = advance (B := Bool) (wire es) :=
  funext fun x => funext (reading es x)

include full nd in
theorem sameStock (i : I) (x : Field I) : charge vs (respond es i x) = charge vs x := by
  unfold respond drive go
  split
  · exact conserved vs full nd es x
  · exact conserved vs full nd es.reverse x

include full nd in
/-- No state-dependent clock is supplied. One occupied and one vacant
site suffice for the controlling port itself to settle into a two-cycle. -/
theorem alternates (i : I) (a : Acyclic es) (c : Connected es)
    (x : Field I) (mixed : ∃ u v, x u ≠ x v) :
    let y := orbit (respond es i) (vs.length-2) x
    respond es i (respond es i y) = y ∧ respond es i y i ≠ y i := by
  have t := tree vs full nd es i a c
  obtain ⟨u,v,ne⟩ := mixed
  have diff : ∃ w, x w ≠ x i := by
    by_cases e : x u = x i
    · exact ⟨v,fun f => ne (e.trans f.symm)⟩
    · exact ⟨u,e⟩
  obtain ⟨w,h⟩ := diff
  obtain ⟨j,lt,e⟩ := t.covers i w
  have lap : orbit (sweep es) vs.length x = x := by rw [transport]; exact t.cycle x
  apply settle (sweep es) (sweep es.reverse) (sensor i) (reverse_sweep es)
    (sweep_reverse es) lap lt
  rw [transport,← EndogenousPhase.run_eq,sample,e]
  exact h

include full nd in
theorem merge (i : I) (a : Acyclic es) (c : Connected es) (large : 2 < vs.length) :
    ∃ x y, x ≠ y ∧ charge vs x = charge vs y ∧ respond es i x = respond es i y := by
  let x : Field I := fun j => decide (j = i)
  have early : wire es (wire es i) ≠ i := (tree vs full nd es i a c).early i 2 (by decide) large
  have yes : sensor i x = true := by simp only [sensor,x,decide_true]
  have no : sensor i (sweep es (sweep es x)) = false := by
    unfold sensor
    rw [reading,reading]
    exact decide_eq_false early
  have lostPair := lost (sweep es) (sweep es.reverse) (sensor i) (reverse_sweep es) yes no
  exact ⟨x,_,lostPair.1,((conserved vs full nd es _).trans (conserved vs full nd es x)).symm,
    lostPair.2.1⟩

/-- A known horizon and the forward count suffice. The counter is not fed
back into the switch. -/
theorem rewind (i : I) (t : Nat) (x : Field I) :
    ∃ count : Fin (t+1),
      EndogenousLedger.undo (sweep es) (sweep es.reverse) t (orbit (respond es i) t x) count = x :=
  ⟨_,EndogenousLedger.reconstruction (sweep es) (sweep es.reverse) (sensor i)
    (reverse_sweep es) (sweep_reverse es) t x⟩

include full nd in
/-- A single stock sector already requires all t+1 record values. -/
theorem sharpRecord (i : I) (a : Acyclic es) (c : Connected es)
    (t : Nat) (enough : 2*t < vs.length) :
    ∃ family : Fin (t+1) → Field I, (∀ j, charge vs (family j) = charge vs (family 0)) ∧
      (∀ j, orbit (respond es i) t (family j) = orbit (respond es i) t (family 0)) ∧
      ∀ {Z : Type} (record : Field I → Z),
        (∀ x y, charge vs x = charge vs y → orbit (respond es i) t x = orbit (respond es i) t y →
          record x = record y → x = y) → Function.Injective (record ∘ family) := by
  have seed : ∃ x, EndogenousLedger.Block (sweep es) (sensor i) t x := by
    rw [transport]
    exact EndogenousLedger.prepare (tree vs full nd es i a c) i enough
  obtain ⟨x,h⟩ := seed
  have inv (m : Nat) : charge vs (orbit (sweep es) m x) = charge vs x := by
    induction m with
    | zero => rfl
    | succ m ih => rw [orbit,conserved vs full nd,ih]
  obtain ⟨same,apart⟩ := EndogenousLedger.lower _ _ _ (reverse_sweep es) h
  refine ⟨fun j => orbit (sweep es) (2*j.val) x,fun j => (inv _).trans (inv _).symm,
    fun j => (same j).trans (same 0).symm,?_⟩
  intro Z record exactRecord u v eq
  exact apart (exactRecord _ _ ((inv _).trans (inv _).symm)
    ((same u).trans (same v).symm) eq)

omit [DecidableEq I] in
/-- The very same update has a strict diagonal realization, not only
an external simulation. Compare with the identity at the same charge. -/
theorem realization [DecidableEq (Field I)] (D : Field I → Field I)
    (inv : ∀ x, charge vs (D x) = charge vs x) (x : Field I) :
    let R := Rooted.rooted D x
    let c := Rooted.certificate D (charge vs) inv
    SatAll13Act R ∧ SatA5_inj R ∧
    ∀ n, (Nat.repeat (update c) n ⟨x,trivial⟩).val = orbit D n x ∧
      Nat.repeat (fun z => R.act z z) n (Loom.loc x) = Loom.loc (orbit D n x) := by
  intro R c
  refine ⟨(Rooted.axioms D x).1,(Rooted.axioms D x).2.1,fun n => ?_⟩
  have e := Rooted.same D x (charge vs) inv n
  exact ⟨e.1.trans (repeat_eq D n x),e.2.trans (congrArg Loom.loc (e.1.trans (repeat_eq D n x)))⟩

end UHM.ActicaEndogenous
