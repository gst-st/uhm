import InquiryCoupling
import InquiryCarrierLoop
set_option autoImplicit false

/-! Compile the trial and change of partners to words of the measured
action table. The two words are chosen once, before the starting state.
No fresh site or state-conditioned command occurs in the loop. -/
namespace OperationalNetwork.Inquiry.Medium
open Cuts Coupling CarrierLoop

structure Sites (V : Type) where
  a : V
  b : V
  c : V
  d : V
  e : V
  separate : [a,b,c,d,e].Nodup

variable {V X A B : Type}
def names5 (p : Sites V) := [p.a,p.b,p.c,p.d,p.e]
def quartet (p : Sites V) : Locations V := (p.a,p.c,p.d,p.e)
def row (p : Sites V) (u : V → Bool) : Row := (u p.a,u p.b,u p.c,u p.d,u p.e)

theorem distinct (p : Sites V) : (names (quartet p)).Nodup := by
  have h := p.separate
  simp [List.nodup_cons] at h
  simp [names,quartet,h]

def Preserves (p : Sites V) (f : Access.Effect V) :=
  ∀ u i, i ∉ names5 p → f u i = u i

theorem external [DecidableEq V] (p : Sites V) : Preserves p (gate (quartet p)) := by
  intro u i outside
  simp [names5] at outside
  simp [gate,names,quartet,outside]

def rear (p : Sites V) (tick : Bool) :=
  if tick then [p.c,p.d,p.e,p.b,p.a] else [p.c,p.b,p.d,p.e,p.a]

theorem ordered (p : Sites V) (tick : Bool) : (rear p tick).Nodup := by
  have h := p.separate
  simp [List.nodup_cons] at h
  cases tick <;> simp [rear,List.nodup_cons,ne_comm,h] <;> grind

def rearrange (tick : Bool) (z : Row) :=
  if tick then place (split z) z.2.1 else rotate z

theorem unpack [DecidableEq V] (p : Sites V) (tick : Bool) (w : Routes.Word V)
    (order : (rear p tick).map (Routes.forward w) = names5 p) (x : V → Bool) :
    row p (Routes.permute w x) = rearrange tick (row p x) := by
  have h := (Routes.carries_iff w _ _).mpr order x
  cases tick <;> simp only [names5,rear,Bool.false_eq_true,ite_false,ite_true,
    List.map_cons,List.map_nil,List.cons.injEq] at h <;>
    exact Prod.ext h.1 (Prod.ext h.2.1 (Prod.ext h.2.2.1
      (Prod.ext h.2.2.2.1 h.2.2.2.2.1)))

theorem contact [DecidableEq V] (p : Sites V) (x : V → Bool) :
    rearrange true (row p (gate (quartet p) x)) = step (row p x) := by
  have miss : p.b ∉ names (quartet p) := by
    have h := p.separate
    simp [List.nodup_cons] at h
    simp [quartet,names,h,Ne.symm h.1.1]
  change place (read (quartet p) (gate (quartet p) x)) (gate (quartet p) x p.b) = _
  rw [inside,show gate (quartet p) x p.b = x p.b by simp [gate,miss]]
  rfl

variable (s : Survey X A) (op : B → X → X) (p : Sites s.Port)

def Connected := ∀ i ∈ names5 p, ∀ j ∈ names5 p, Routes.Reach (Link s op) i j

def Acts (word : List B) (f : Row → Row) :=
  ∀ x, row p (s.code (run op word x)) = f (row p (s.code x)) ∧
    ∀ i, i ∉ names5 p → s.code (run op word x) i = s.code x i

theorem routing (conn : Connected s op p) (tick : Bool) :
    ∃ w : Routes.Word s.Port, Routes.Valid (Link s op) w ∧
      (rear p tick).map (Routes.forward w) = names5 p ∧ Preserves p (Routes.permute w) := by
  have sub : rear p tick ⊆ names5 p := by
    intro i m
    cases tick <;> simp [rear,names5] at m ⊢ <;>
      rcases m with rfl|rfl|rfl|rfl|rfl <;> simp
  have path : Routes.Linked (Link s op) (rear p tick) (names5 p) :=
    (Routes.linked_iff _ _ _).mpr ⟨by cases tick <;> rfl,
      fun _ _ _ => conn _ (sub (List.getElem_mem _)) _ (List.getElem_mem _)⟩
  obtain ⟨w,ok,mv,still⟩ := path.route (ordered p tick) p.separate
  refine ⟨w,ok,mv,fun x i out => ?_⟩
  have h := Routes.read_forward w x i
  rwa [still i (fun hi => out (sub hi)) out] at h

theorem compile (conn : Connected s op p)
    (use : Access.Available s op (gate (quartet p))) :
    ∃ u v, Acts s op p u step ∧ Acts s op p v rotate := by
  obtain ⟨w,ok,mv,still⟩ := routing s op p conn true
  obtain ⟨z,hz,turn,fixed⟩ := routing s op p conn false
  obtain ⟨u,hu⟩ := Access.compose s op use (compiled s op ok)
  obtain ⟨v,hv⟩ := compiled s op hz
  refine ⟨u,v,fun x => ?_,fun x => ?_⟩
  · rw [hu,Function.comp_apply,unpack p true w mv,contact]
    exact ⟨rfl,fun i h => (still _ i h).trans (external p _ i h)⟩
  rw [hv,unpack p false z turn]
  exact ⟨rfl,fixed _⟩

theorem join {u v : List B} {f g : Row → Row}
    (a : Acts s op p u f) (b : Acts s op p v g) :
    Acts s op p (u ++ v) (g ∘ f) := by
  intro x
  rw [append,(b _).1,(a _).1]
  exact ⟨rfl,fun i h => ((b _).2 i h).trans ((a _).2 i h)⟩

def periodWord (u v : List B) := u ++ u ++ u ++ v
def fourfold (w : List B) := w ++ w ++ w ++ w
def checkLive (x : X) := live (row p (s.code x))
def sees (w : List B) (x : X) :=
  checkLive s p x || checkLive s p (run op w x) ||
  checkLive s p (run op w (run op w x)) || checkLive s p (run op w (run op w (run op w x)))

theorem visit_source {w : List B} (h : Acts s op p w round) (x : X) :
    sees s op p w x = eligible (row p (s.code x)) := by
  simp only [sees,checkLive,fun z => (h z).1]
  exact visit_iff _

theorem restoration {w : List B} (h : Acts s op p w round) (x : X)
    (yes : eligible (row p (s.code x)) = true) : run op (fourfold w) x = x := by
  have final := join s op p (join s op p (join s op p h h) h) h x
  simp only [Function.comp_apply] at final
  have eq := final.1.trans (four (row p (s.code x)) yes)
  apply s.faithful
  funext i
  rcases Decidable.em (i ∈ names5 p) with mem|out
  · simp only [names5,List.mem_cons,List.not_mem_nil,or_false] at mem
    simp only [row,Prod.mk.injEq] at eq
    rcases mem with rfl|rfl|rfl|rfl|rfl
    · exact eq.1
    · exact eq.2.1
    · exact eq.2.2.1
    · exact eq.2.2.2.1
    · exact eq.2.2.2.2
  exact final.2 i out

theorem realize (conn : Connected s op p)
    {q : Locations s.Port} (nd : (names q).Nodup)
    (path : Routes.Linked (Link s op) (names (quartet p)) (names q))
    (use : Access.Available s op (gate q)) :
    ∃ u v, Acts s op p u step ∧ Acts s op p v rotate ∧
      ∀ x, sees s op p (periodWord u v) x = eligible (row p (s.code x)) ∧
        (eligible (row p (s.code x)) = true →
          run op (fourfold (periodWord u v)) x = x) := by
  obtain ⟨u,v,a,b⟩ := compile s op p conn (transport s op (distinct p) nd path use)
  have h : Acts s op p (periodWord u v) round :=
    join s op p (join s op p (join s op p a a) a) b
  exact ⟨u,v,a,b,fun x => ⟨visit_source s op p h x,restoration s op p h x⟩⟩

#print axioms distinct
#print axioms ordered
#print axioms routing
#print axioms realize
end OperationalNetwork.Inquiry.Medium
