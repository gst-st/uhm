import OrbitCriterion
set_option autoImplicit false

/-! Derive distinct responses from the action on a single pair.
The forward shift itself has to be a word of the source. -/
namespace UHM.OrbitSupport
open ContactTransport OrbitImage OperationalNetwork.Actica Autonomy EncounterRecurrence
variable {X : Type} {L : X → X → X} {f g : X → X} {a b : X}

inductive Word (L : X → X → X) : (X → X) → Prop
  | empty : Word L id
  | push (s : X) {f : X → X} : Word L f → Word L (L s ∘ f)

namespace Word

theorem join (u : Word L f) (v : Word L g) : Word L (f ∘ g) := by
  induction u with
  | empty => exact v
  | push s _ ih => exact .push s ih

theorem walk {x y : X} (p : Walk L x y) : ∃ u, Word L u ∧ u x = y := by
  induction p with
  | start => exact ⟨_,.empty,rfl⟩
  | act s _ ih =>
    obtain ⟨f,u,rfl⟩ := ih
    exact ⟨_,.push s u,rfl⟩

theorem edge {x y : X} (p : Bond L a b x y) :
    ∃ u, Word L u ∧ ((u a = x ∧ u b = y) ∨ (u b = x ∧ u a = y)) := by
  induction p with
  | seed => exact ⟨_,.empty,.inl ⟨rfl,rfl⟩⟩
  | flip _ ih =>
    obtain ⟨u,w,e⟩ := ih
    exact ⟨u,w,e.symm.imp And.symm And.symm⟩
  | move s _ ih =>
    obtain ⟨u,w,h|h⟩ := ih
    · exact ⟨_,.push s w,.inl ⟨congrArg (L s) h.1,congrArg (L s) h.2⟩⟩
    · exact ⟨_,.push s w,.inr ⟨congrArg (L s) h.1,congrArg (L s) h.2⟩⟩

theorem motion (law : Law L) (u : Word L f) : Motion (Bond L a b) f := by
  induction u with
  | empty => exact ⟨fun _ _ h => h,fun _ _ h => h⟩
  | push s _ ih =>
    exact Motion.comp (f := L s) ⟨law.cancel s,fun _ _ p => p.move s⟩ ih

theorem moves (law : Law L) (u : Word L f) (s x : X) :
    L (f s) (f x) = f (L s x) := by
  induction u with
  | empty => rfl
  | push t _ ih => exact (law.moves _ _ _).trans (congrArg (L t) ih)

end Word

variable [DecidableEq X]

/-- Find a word taking the first end to the second without going
straight back. A second incident edge breaks a reversing choice. -/
theorem forward (law : Law L) (mov : Active L) (clash : OrderEffect L)
    (ne : a ≠ b) (conn : Connected (Bond L a b)) :
    ∃ r, Word L r ∧ r a = b ∧ r b ≠ a := by
  obtain ⟨x,y,bad⟩ := clash
  have third : ∃ c, c ≠ a ∧ c ≠ b := by
    have xy : y ≠ x := fun eq => bad (by rw [eq])
    have two := (law.fresh y x).mp bad
    have z1 : L y x ≠ y := fun e => two.1 (congrArg L e)
    have z2 : L y x ≠ x := fun e => two.2 (congrArg L e)
    by_cases xa : x = a
    · subst x
      by_cases yb : y = b
      · exact ⟨_,z2,yb ▸ z1⟩
      · exact ⟨y,xy,yb⟩
    by_cases xb : x = b
    · subst x
      by_cases ya : y = a
      · exact ⟨_,ya ▸ z1,z2⟩
      · exact ⟨y,ya,xy⟩
    exact ⟨x,xa,xb⟩
  obtain ⟨c,ca,cb⟩ := third
  have rev : Rows L := fun t => ⟨law.cancel t,law.onto t⟩
  obtain ⟨p,q,h,k,d⟩ := minimum rev mov conn ne ca cb a
  have other : ∃ y, Bond L a b a y ∧ y ≠ b := by
    by_cases e : p = b
    · exact ⟨q,k,fun f => d (e.trans f.symm)⟩
    · exact ⟨p,h,e⟩
  obtain ⟨v,e,vb⟩ := other
  obtain ⟨u,w,ab⟩ := Word.walk (mov a b)
  by_cases ba : u b = a
  · have inj := (w.motion (a := a) (b := b) law).cancel
    obtain ⟨g,hg,⟨ga,gb⟩|⟨gb,ga⟩⟩ := Word.edge e
    · refine ⟨_,w.join hg,by simp only [Function.comp_apply,ga,ab],?_⟩
      exact fun r => vb (gb.symm.trans (inj (r.trans ba.symm)))
    · refine ⟨_,w.join (hg.join w),by simp only [Function.comp_apply,ab,gb],?_⟩
      simp only [Function.comp_apply,ba,ga]
      exact fun r => vb (inj (r.trans ba.symm))
  · exact ⟨u,w,ab,ba⟩


structure Tour (L : X → X → X) (a b : X) (r : X → X) : Prop where
  law : Law L
  clash : OrderEffect L
  connected : Connected (Bond L a b)
  thin : Thin (Bond L a b)
  word : Word L r
  first : r a = b
  next : r b ≠ a
  cycles : Cyclic r

namespace Tour

variable {r : X → X} (h : Tour L a b r)
include h
omit [DecidableEq X] in
theorem shift : Motion (Bond L a b) r := h.word.motion h.law

omit [DecidableEq X] in
theorem orbit (x : X) : ∃ i, run r i a = x := by
  have visit (u : X) (p : Path (Bond L a b) a u) :
      ∃ i, run r i a = u := by
    have localStep (i : Nat) : Bond L a b (run r i a) (r (run r i a)) ∧
        r (r (run r i a)) ≠ run r i a := by
      induction i with
      | zero =>
        change Bond L a b a (r a) ∧ r (r a) ≠ a
        rw [h.first]
        exact ⟨.seed,h.next⟩
      | succ i ih =>
        rw [append]
        exact ⟨h.shift.keep ih.1,fun e => ih.2 (h.shift.cancel e)⟩
    induction p with
    | start => exact ⟨0,rfl⟩
    | @add y z _ edge ih =>
      obtain ⟨i,rfl⟩ := ih
      obtain ⟨k,ret⟩ := h.cycles (run r i a)
      have prev : r (run r (i+k) a) = run r i a := by
        rw [append]
        exact (append r k 1 _).symm.trans ret
      obtain ⟨e,d⟩ := localStep (i+k)
      rw [prev] at e d
      rcases h.thin _ _ _ _ e.flip (localStep i).1 edge with bad|eq|eq
      · exact False.elim (d bad.symm)
      · exact ⟨_,eq⟩
      · exact ⟨i+1,(append r i 1 _).trans eq⟩
  exact visit x (h.connected a x)

omit [DecidableEq X] in
theorem along (x y : X) : ∃ i, run r i x = y := by
  obtain ⟨i,hx⟩ := h.orbit x
  obtain ⟨j,hy⟩ := h.orbit y
  obtain ⟨k,ret⟩ := h.cycles a
  have back (n : Nat) : ∃ l, run r l (run r n a) = a := by
    induction n with
    | zero => exact ⟨0,rfl⟩
    | succ n ih =>
      obtain ⟨l,hl⟩ := ih
      refine ⟨l+k,?_⟩
      rw [← append,show n+1+(l+k) = n+l+(k+1) by omega,append,append r n l,hl,ret]
  obtain ⟨l,hl⟩ := back i
  exact ⟨l+j,by rw [← hx,append,hl,hy]⟩

omit [DecidableEq X] in
theorem adjacent (x : X) : Bond L a b x (r x) := by
  obtain ⟨n,rfl⟩ := h.orbit x
  induction n with
  | zero => change Bond L a b a (r a); rw [h.first]; exact .seed
  | succ n ih => rw [append]; exact h.shift.keep ih

omit [DecidableEq X] in
theorem clashShift (s : X) : L s ∘ r ≠ r ∘ L s := by
  intro same
  have all (v : X) : L v = L s := by
    obtain ⟨i,rfl⟩ := h.along s v
    induction i with
    | zero => rfl
    | succ i ih =>
      rw [append]
      funext x
      obtain ⟨z,rfl⟩ := (invertible h.cycles).2 x
      change L (r _) (r z) = L s (r z)
      rw [h.word.moves h.law,ih]
      exact (congrFun same z).symm
  obtain ⟨z,t,bad⟩ := h.clash
  exact bad (by rw [all z,all t])

theorem reverse (s x : X) : r (L s (r x)) = L s x := by
  have act : Motion (Bond L a b) (L s) := ⟨h.law.cancel s,fun _ _ p => p.move s⟩
  have back (y : X) : r (L s (r y)) = L s y := by
    have bad : L s (r y) ≠ r (L s y) := by
      intro eq
      obtain ⟨n,i⟩ := h.along y (L s y)
      have motion : Motion (Bond L a b) (run r n) := by
        clear i
        induction n with
        | zero => exact ⟨fun _ _ e => e,fun _ _ e => e⟩
        | succ k ih => exact ih.comp h.shift
      have turn (k : Nat) (z : X) : run r k (r z) = r (run r k z) := append r k 1 z
      have same := rigid h.thin h.connected Bond.flip act motion (h.adjacent y)
        i.symm (by rw [eq,turn,i])
      exact h.clashShift s (by rw [same]; exact funext (turn n))
    obtain ⟨w,e⟩ := (invertible h.cycles).2 (L s y)
    have edge := h.adjacent w
    rw [e] at edge
    have dis : r (L s y) ≠ w := by
      intro eq
      have ret : r (r (L s y)) = L s y := by rw [eq,e]
      obtain ⟨k,hk⟩ := h.along (L s y) a
      have cycle (n : Nat) : r (r (run r n (L s y))) = run r n (L s y) := by
        induction n with
        | zero => exact ret
        | succ n ih => rw [append]; exact congrArg r ih
      have z := cycle k
      rw [hk,h.first] at z
      exact h.next z
    rcases h.thin _ _ _ _ (act.keep (h.adjacent y)) (h.adjacent (L s y)) edge.flip with p|p|p
    · exact False.elim (bad p)
    · rw [p,e]
    · exact False.elim (dis p)
  exact back x


theorem across (s x : X) (n : Nat) :
    run r n (L s (run r n x)) = L s x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [append]
    change r (run r n (L s (run r n (r x)))) = _
    rw [ih,h.reverse]

theorem square (s x : X) : L s (L s x) = x := by
  obtain ⟨k,p⟩ := h.along x (L s x)
  have inj (n : Nat) : Function.Injective (run r n) := by
    induction n with
    | zero => exact fun _ _ t => t
    | succ n ih => exact ih.comp h.shift.cancel
  have e := h.across s x k
  rw [p] at e
  exact inj k (e.trans p.symm)

theorem double (s : X) (k : Nat) (x : X) :
    L (run r k s) x = run r (k+k) (L s x) := by
  have give (v : X) : L (r v) x = r (r (L v x)) := by
    obtain ⟨y,rfl⟩ := (invertible h.cycles).2 x
    rw [h.word.moves h.law,h.reverse]
  induction k with
  | zero => rfl
  | succ k ih =>
    rw [show k+1+(k+1) = k+k+2 by omega,append r (k+k) 2,append r k 1]
    change L (r (run r k s)) x = r (r (run r (k+k) (L s x)))
    rw [give,ih]

/-- Every word is an even shift or a single row. The two possible
products are obtained by moving the centre forwards or backwards. -/
theorem forms (w : Word L f) : (∃ n, f = run r (n+n)) ∨ ∃ t, f = L t := by
  induction w with
  | empty => exact .inl ⟨0,rfl⟩
  | push s _ ih =>
    rcases ih with ⟨k,rfl⟩|⟨t,rfl⟩
    · obtain ⟨v,hv⟩ : ∃ v, run r k v = s := by
        have onto (i : Nat) : Function.Surjective (run r i) := by
          induction i with
          | zero => exact fun y => ⟨y,rfl⟩
          | succ i ih => exact ih.comp (invertible h.cycles).2
        exact onto k s
      refine .inr ⟨v,?_⟩
      funext y
      change L s (run r (k+k) y) = L v y
      rw [← hv,h.double,h.across]
    · obtain ⟨k,hk⟩ := h.along t s
      refine .inl ⟨k,?_⟩
      funext y
      change L s (L t y) = run r (k+k) y
      rw [← hk,h.double,h.square]

theorem even : ∃ n, r = run r (n+n) := by
  rcases h.forms h.word with u|⟨s,e⟩
  · exact u
  · exact False.elim (h.clashShift s (by rw [e]))

theorem separate : Function.Injective L := by
  intro x y eq
  obtain ⟨k,rfl⟩ := h.along x y
  have fixed (z : X) : run r (k+k) z = z := by
    obtain ⟨v,rfl⟩ := h.law.onto x z
    exact (h.double x k v).symm.trans (congrFun eq v).symm
  obtain ⟨i,e⟩ := h.even
  have mul (j t : Nat) (z : X) : run r (j*t) z = run (run r j) t z := by
    induction t generalizing z with
    | zero => rw [Nat.mul_zero]; rfl
    | succ t ih => rw [Nat.mul_succ,Nat.add_comm,append,ih]; rfl
  have endAt (n : Nat) : run r ((k+k)*n) x = x := by
    induction n with
    | zero => rw [Nat.mul_zero]; rfl
    | succ n ih => rw [Nat.mul_succ,append,ih,fixed]
  have close := endAt i
  rw [show (k+k)*i = (i+i)*k by rw [Nat.add_mul,Nat.add_mul,Nat.mul_comm k i],mul,← e] at close
  exact close.symm
end Tour

theorem emergent (xs : List X) (full : ∀ x, x ∈ xs)
    (law : Law L) (mov : Active L) (clash : OrderEffect L)
    (ne : a ≠ b) (conn : Connected (Bond L a b)) (thin : Thin (Bond L a b)) :
    Function.Injective L := by
  obtain ⟨r,w,f,s⟩ := forward law mov clash ne conn
  have cyc := periodic xs full (w.motion (a := a) (b := b) law).cancel
  have t : Tour L a b r := ⟨law,clash,conn,thin,w,f,s,cyc⟩
  exact t.separate

theorem complete (xs : List X) (full : ∀ x, x ∈ xs) (ne : a ≠ b) :
    (Function.Injective L ∧ Generates L a b) ↔
      Active L ∧ OrderEffect L ∧ Closed L ∧ Connected (Bond L a b) ∧ Thin (Bond L a b) := by
  constructor
  · rintro ⟨faith,h⟩
    exact (criterion xs full faith ne).mp h
  · intro ok
    obtain ⟨mov,clash,closed,conn,thin⟩ := ok
    have law := transport closed (rows closed xs full mov) mov clash
    have inj := emergent xs full law mov clash ne conn thin
    exact ⟨inj,(fixedPair xs full law inj ne).mpr ⟨conn,thin⟩⟩

end UHM.OrbitSupport
