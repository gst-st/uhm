import ActicaPredictWire
set_option autoImplicit false

/-! Construct a finite order of first visits along source-to-reader paths.
Later settings may use earlier cells as scratch space. Writing in reverse
order then restores the scratch cells. -/
namespace UHM.PredictWire
open MathFoundations.Autogeny.ActionReflection
open OperationalNetwork.Inquiry.Waiting (Path)
variable {V : Type} (g : V → V → Bool) (s d : V)

inductive Plan : List V → Prop
  | nil : Plan []
  | add {x xs} : Plan xs → x ∉ xs → Core g s d x →
      (x = s ∨ ∃ y ∈ xs, Edge g y x) → Plan (x::xs)

variable {g s d} {xs : List V}

theorem Plan.distinct (p : Plan g s d xs) : xs.Nodup := by
  induction p with
  | nil => exact .nil
  | add _ fresh _ _ ih => exact List.nodup_cons.mpr ⟨fresh,ih⟩

theorem Plan.inside (p : Plan g s d xs) : ∀ x ∈ xs, Core g s d x := by
  induction p with
  | nil => exact fun _ m => by contradiction
  | add _ _ h _ ih =>
    intro x m
    rcases List.mem_cons.mp m with rfl|k
    · exact h
    exact ih _ k

variable [DecidableEq V]

theorem Plan.insert (p : Plan g s d xs) {x} (h : Core g s d x)
    (link : x = s ∨ ∃ y ∈ xs, Edge g y x) :
    ∃ ys, Plan g s d ys ∧ x ∈ ys ∧ ∀ z ∈ xs, z ∈ ys := by
  by_cases seen : x ∈ xs
  · exact ⟨xs,p,seen,fun _ m => m⟩
  exact ⟨x::xs,.add p seen h link,.head _,fun _ m => .tail _ m⟩

theorem Plan.extend (p : Plan g s d xs) {i j} (a : i ∈ xs)
    (walk : Path (Edge g) i j) (observe : Path (Edge g) j d) :
    ∃ ys, Plan g s d ys ∧ j ∈ ys ∧ ∀ z ∈ xs, z ∈ ys := by
  induction walk generalizing xs with
  | nil => exact ⟨xs,p,a,fun _ m => m⟩
  | @cons u v _ edge later ih =>
    have hv : Core g s d v :=
      ⟨(p.inside u a).1.cat (.single edge),later.cat observe⟩
    obtain ⟨ys,q,b,inc⟩ := p.insert hv (.inr ⟨u,a,edge⟩)
    obtain ⟨zs,r,c,keep⟩ := ih q b observe
    exact ⟨zs,r,c,fun z m => keep z (inc z m)⟩

theorem organize (targets : List V) (h : ∀ i ∈ targets, Core g s d i) :
    ∃ xs, Plan g s d xs ∧ ∀ i ∈ targets, i ∈ xs := by
  induction targets with
  | nil => exact ⟨[],.nil,fun _ m => by contradiction⟩
  | cons i l ih =>
    obtain ⟨xs,p,inc⟩ := ih (fun j m => h j (.tail _ m))
    obtain ⟨a,b⟩ := h i (.head _)
    obtain ⟨ys,q,r,keep⟩ := p.insert (x := s) ⟨.nil,a.cat b⟩ (.inl rfl)
    obtain ⟨zs,f,k,t⟩ := q.extend r a b
    refine ⟨zs,f,?_⟩
    intro j m
    rcases List.mem_cons.mp m with rfl|m
    · exact k
    exact t _ (keep _ (inc _ m))

/-- A command writing a single selected cell may disturb earlier cells. -/
theorem Plan.setOne (p : Plan g s d xs) (i : V) (m : i ∈ xs) (b : Bool) :
    ∃ w : List (Cmd g), w.length ≤ xs.length ∧
      (∀ x, fire g s d w x i = b) ∧ ∀ x j, j ∉ xs → fire g s d w x j = x j := by
  induction p generalizing i with
  | nil => contradiction
  | @add z l _ _ _ link ih =>
    rcases List.mem_cons.mp m with e|e
    · subst i
      rcases link with rfl|⟨j,a,h⟩
      · refine ⟨[.write b],Nat.succ_le_succ (Nat.zero_le _),fun _ => ite_eq_left rfl,?_⟩
        exact fun _ _ n => ite_eq_right (fun e => n (List.mem_cons.mpr (.inl e)))
      obtain ⟨u,le,set,rest⟩ := ih j a
      refine ⟨u++[.copy j z h],?_,?_,?_⟩
      · rw [List.length_append]
        exact Nat.succ_le_succ le
      · intro x
        unfold fire
        rw [append]
        exact (show put (fire g s d u x) z (fire g s d u x j) z = _ from
          ite_eq_left rfl).trans (set x)
      intro x k n
      unfold fire
      rw [append]
      have diff : k ≠ z := fun e => n (List.mem_cons.mpr (.inl e))
      exact (show put (fire g s d u x) z (fire g s d u x j) k = _ from
        ite_eq_right diff).trans (rest _ _ (fun m => n (.tail _ m)))
    obtain ⟨w,le,set,rest⟩ := ih i e
    exact ⟨w,Nat.le_succ_of_le le,set,fun x j n => rest x j (fun m => n (.tail _ m))⟩

/-- The same program prepares the desired pattern from every initial store. -/
theorem Plan.load (p : Plan g s d xs) (goal : State V) :
    ∃ w : List (Cmd g), w.length ≤ xs.length * xs.length ∧
      (∀ x i, i ∈ xs → fire g s d w x i = goal i) ∧
      ∀ x i, i ∉ xs → fire g s d w x i = x i := by
  induction p with
  | nil => exact ⟨[],Nat.le_refl _,fun _ _ m => by contradiction,fun _ _ _ => rfl⟩
  | @add z l q fresh h edge ih =>
    obtain ⟨v,k,f,t⟩ := ih
    obtain ⟨u,a,b,c⟩ := (Plan.add q fresh h edge).setOne z (.head _) (goal z)
    refine ⟨u++v,?_,?_,?_⟩
    · rw [List.length_append,List.length_cons,Nat.succ_mul,Nat.mul_succ]
      rw [List.length_cons] at a
      omega
    · intro x i m
      unfold fire
      rw [append]
      rcases List.mem_cons.mp m with rfl|r
      · exact (t _ _ fresh).trans (b x)
      exact f _ _ r
    intro x i n
    unfold fire
    rw [append]
    exact (t _ _ (fun m => n (.tail _ m))).trans (c _ _ n)

/-- Clearing a cell does not require restoring its parent. One write
per site suffices in the forward order. -/
theorem Plan.clear (p : Plan g s d xs) :
    ∃ w : List (Cmd g), w.length = xs.length ∧
      ∀ x i, i ∈ xs → fire g s d w x i = false := by
  induction p with
  | nil => exact ⟨[],rfl,fun _ _ m => by contradiction⟩
  | @add z l _ fresh _ link ih =>
    obtain ⟨w,e,f⟩ := ih
    have last (a : Cmd g) (h : ∀ x, step g s a (fire g s d w x) =
        put (fire g s d w x) z false) :
        ∀ x i, i ∈ z::l → fire g s d (w++[a]) x i = false := by
      intro x i m
      unfold fire
      rw [append]
      change step g s a (fire g s d w x) i = _
      rw [h]
      by_cases eq : i = z
      · exact ite_eq_left eq
      exact (ite_eq_right eq).trans (f _ _ ((List.mem_cons.mp m).resolve_left eq))
    rcases link with rfl|⟨i,m,k⟩
    · exact ⟨w++[.write false],by rw [List.length_append,e]; rfl,last _ (fun _ => rfl)⟩
    refine ⟨w++[.copy i z k],by rw [List.length_append,e]; rfl,last _ ?_⟩
    intro x
    rw [step,f x i m]

end UHM.PredictWire
