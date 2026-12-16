import InquiryAccess
import InquiryRoutes
import InquiryPort
set_option autoImplicit false

/-! Source-level compilation. Only measured, context-independent words
in the original alphabet are executable. No swap, spare bit or complete
interaction graph is built into the instruction set. -/
namespace OperationalNetwork.Inquiry.Coupling
open Cuts
variable {X A B : Type} (s : Survey X A) (op : B → X → X)

def Link (i j : s.Port) := Access.Available s op (Routes.permute [(i,j)])

theorem compiled {w : Routes.Word s.Port} (ok : Routes.Valid (Link s op) w) :
    Access.Available s op (Routes.permute w) := by
  induction w with
  | nil => exact ⟨[],fun _ => rfl⟩
  | cons p w ih =>
    have first := ok p List.mem_cons_self
    have rest := ih (fun e he => ok e (List.mem_cons_of_mem _ he))
    have h := Access.compose s op first rest
    have eq : Routes.permute (p :: w) = Routes.permute w ∘ Routes.permute [p] :=
      funext fun x => Routes.permute_append [p] w x
    rw [eq]
    exact h

theorem component (i j : s.Port) : Routes.Reach (Link s op) i j ↔ Link s op i j := by
  refine ⟨fun h => ?_,Routes.Reach.edge⟩
  obtain ⟨w,ok,eq⟩ := h.exchange
  have same : Routes.permute w.reverse = Routes.permute [(i,j)] := by
    funext x k
    simp only [Routes.permute,Routes.backward,List.reverse_reverse,eq]
    rfl
  unfold Link
  rw [← same]
  exact compiled s op ok.reverse

variable {V : Type}
abbrev Locations (V : Type) := V × V × V × V
def names (p : Locations V) := [p.1,p.2.1,p.2.2.1,p.2.2.2]
def read (p : Locations V) (y : V → Bool) : Product.Four :=
  (y p.1,y p.2.1,y p.2.2.1,y p.2.2.2)

def gate [DecidableEq V] (p : Locations V) (y : V → Bool) (i : V) :=
  if i ∈ names p ∧ Product.weight (read p y) = 2 then !y i else y i

theorem inside [DecidableEq V] (p : Locations V) (y : V → Bool) :
    read p (gate p y) = Product.step (read p y) := by
  by_cases h : Product.weight (read p y) = 2
  · rw [Product.step,ite_eq_left h]
    simp only [read,Product.flip,gate] at *
    simp [names,h]
  rw [Product.step,ite_eq_right h]
  simp only [read,gate] at *
  simp [h]

/-- It suffices to measure a nontrivial symmetric conservative response,
and to test that the exterior is undisturbed. The response must be the
same on every background. -/
theorem identify (p : Locations s.Port) (w : List B)
    (f : Branching.State 4 → Branching.State 4)
    (iso : Branching.Isotropic f) (mass : Branching.Conserves f) (live : f ≠ id)
    (test : ∀ x, Port.toState (read p (s.code (run op w x))) =
      f (Port.toState (read p (s.code x))))
    (out : ∀ x i, i ∉ names p → s.code (run op w x) i = s.code x i) :
    Access.realizes s op (gate p) w := by
  have eq := (Branching.isotropy iso mass).resolve_left live
  intro x
  have h := test x
  rw [eq,← Port.step_middle,← inside] at h
  have r := congrArg Port.ofState h
  rw [Port.of_to,Port.of_to] at r
  funext i
  rcases Decidable.em (i ∈ names p) with m|m
  · simp only [names,List.mem_cons,List.not_mem_nil,or_false] at m
    rcases m with rfl|rfl|rfl|rfl
    · exact congrArg Prod.fst r
    · exact congrArg (fun q => q.2.1) r
    · exact congrArg (fun q => q.2.2.1) r
    · exact congrArg (fun q => q.2.2.2) r
  rw [out x i m]
  simp [gate,m]

theorem move [DecidableEq V] (w : Routes.Word V) (p q : Locations V)
    (toQ : (names p).map (Routes.forward w) = names q) (x : V → Bool) :
    Routes.permute w.reverse (gate q (Routes.permute w x)) = gate p x := by
  have same : read q (Routes.permute w x) = read p x := by
    have h := congrArg (List.map (Routes.permute w x)) toQ
    simp only [List.map_map,Function.comp_def,Routes.read_forward] at h
    simp only [names,List.map_cons,List.map_nil,List.cons.injEq] at h
    simp only [read,Prod.mk.injEq]
    exact ⟨h.1.symm,h.2.1.symm,h.2.2.1.symm,h.2.2.2.1.symm⟩
  funext i
  have member : Routes.forward w i ∈ names q ↔ i ∈ names p := by
    rw [← toQ,List.mem_map]
    exact ⟨by rintro ⟨j,m,e⟩; exact Routes.forward_injective w e ▸ m,fun m => ⟨_,m,rfl⟩⟩
  change gate q (Routes.permute w x) (Routes.forward w.reverse.reverse i) = _
  rw [List.reverse_reverse,gate,gate,same,Routes.read_forward]
  simp only [member]

theorem transport {p q : Locations s.Port}
    (left : (names p).Nodup) (right : (names q).Nodup)
    (path : Routes.Linked (Link s op) (names p) (names q))
    (use : Access.Available s op (gate q)) : Access.Available s op (gate p) := by
  obtain ⟨w,ok,fwd,_⟩ := path.route left right
  have eq : Routes.permute w.reverse ∘ (gate q ∘ Routes.permute w) = gate p :=
    funext (move w p q fwd)
  rw [← eq]
  exact Access.compose s op (Access.compose s op (compiled s op ok) use) (compiled s op ok.reverse)

#print axioms component
#print axioms identify
#print axioms transport
end OperationalNetwork.Inquiry.Coupling
