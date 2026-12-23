import ActicaRouteGrid
import MathFoundations.Autogeny.ActionDynamics
set_option autoImplicit false

/-! A local conflict consumes the next available contact. Both possible
outcomes are represented. No orientation or frequency is assigned. -/
namespace UHM.ContactBalance
open MathFoundations.Autogeny.ActionDynamics RouteGrid

structure Plan where
  pending : List Int
  left : Int
  right : Int

def flip (s : Plan) : Plan := ⟨s.pending,s.right,s.left⟩
def grant (b : Bool) (s : Plan) : Plan :=
  match s.pending with
  | [] => s
  | g::xs => if b then ⟨xs,s.left,s.right+g⟩ else ⟨xs,s.left+g,s.right⟩

def step (s t : Plan) := s.pending ≠ [] ∧ ∃ b, t = grant b s
def start (base : Int) (xs : List Int) : Plan := ⟨xs,base,base⟩

theorem exchange (b : Bool) (s : Plan) : flip (grant b s) = grant (!b) (flip s) := by
  rcases s with ⟨_|⟨_,_⟩,_,_⟩ <;> cases b <;> rfl

theorem symmetric (s t : Plan) (a : step s t) : step (flip s) (flip t) := by
  obtain ⟨h,b,rfl⟩ := a
  exact ⟨h,!b,exchange _ _⟩

theorem halt (s : Plan) : End step s ↔ s.pending = [] := by
  constructor
  · intro h
    cases e : s.pending with
    | nil => rfl
    | cons g xs => exact (h _ ⟨by rw [e];simp,false,rfl⟩).elim
  · rintro h _ ⟨a,_⟩
    exact a h

theorem wellFounded : WellFounded (fun t s => step s t) := by
  apply Subrelation.wf (r := (measure (fun s : Plan => s.pending.length)).rel)
    _ (measure _).wf
  rintro _ ⟨_|⟨g,xs⟩,l,r⟩ ⟨h,b,rfl⟩
  · exact (h rfl).elim
  · cases b <;> exact Nat.lt_succ_self _

theorem offer (s : Plan) : End step s ∨ ∃ t, step s t := by
  cases e : s.pending with
  | nil => exact .inl ((halt _).mpr e)
  | cons g xs => exact .inr ⟨_,by rw [e];simp,false,rfl⟩

theorem mirrored {b xs t} (p : Finish step (start b xs) t) :
    Finish step (start b xs) (flip t) :=
  reflectFinish _ flip (fun _ => rfl) symmetric p

theorem endpoint {s t} (e : Finish step s t) :
    t.left + t.right = s.left + s.right + s.pending.sum ∧
    Routes s.pending ((t.left - t.right) - (s.left - s.right)) := by
  obtain ⟨p,h⟩ := e
  induction p with
  | here =>
    rw [(halt _).mp h,List.sum_nil,Int.sub_self,Int.add_zero]
    exact ⟨rfl,.nil⟩
  | @next s u t a _ ih =>
    obtain ⟨mass,net⟩ := ih h
    obtain ⟨ne,b,rfl⟩ := a
    rcases s with ⟨_|⟨g,xs⟩,l,r⟩
    · exact (ne rfl).elim
    cases b <;> simp only [grant,Bool.false_eq_true,↓reduceIte,List.sum_cons] at mass net ⊢
    · refine ⟨by omega,?_⟩
      rw [show t.left-t.right-(l-r) = g + (t.left-t.right-(l+g-r)) by omega]
      exact .left _ net
    · refine ⟨by omega,?_⟩
      rw [show t.left-t.right-(l-r) = -g + (t.left-t.right-(l-(r+g))) by omega]
      exact .right _ net

theorem complete {xs d} (r : Routes xs d) (l k : Int) :
    ∃ t, Finish step ⟨xs,l,k⟩ t ∧ t.left-t.right = l-k+d := by
  induction r generalizing l k with
  | nil => exact ⟨_,⟨.here _,(halt _).mpr rfl⟩,by simp⟩
  | @left ys a g _ ih =>
    obtain ⟨t,⟨p,h⟩,m⟩ := ih (l+g) k
    exact ⟨t,⟨.next ⟨by simp,false,rfl⟩ p,h⟩,by omega⟩
  | @right ys a g _ ih =>
    obtain ⟨t,⟨p,h⟩,m⟩ := ih l (k+g)
    exact ⟨t,⟨.next ⟨by simp,true,rfl⟩ p,h⟩,by omega⟩

theorem exactRange (b : Int) (xs : List Int) (d : Int) :
    (∃ t, Finish step (start b xs) t ∧ t.left-t.right = d) ↔ Routes xs d := by
  constructor
  · rintro ⟨t,e,rfl⟩
    simpa only [start,Int.sub_self,Int.sub_zero] using (endpoint e).2
  · intro r
    obtain ⟨t,h,g⟩ := complete r b b
    exact ⟨t,h,by omega⟩

theorem nonnegative {s t} (e : Path step s t) (p : Positive s.pending)
    (l : 0 ≤ s.left) (r : 0 ≤ s.right) : 0 ≤ t.left ∧ 0 ≤ t.right := by
  induction e with
  | here => exact ⟨l,r⟩
  | next a _ ih =>
    obtain ⟨ne,b,rfl⟩ := a
    rename_i s _ _
    rcases s with ⟨_|⟨g,xs⟩,i,j⟩
    · exact (ne rfl).elim
    have u := p g (by simp)
    have v : Positive xs := fun z m => p z (List.mem_cons_of_mem g m)
    cases b <;> apply ih v <;> simp_all only [grant,Bool.false_eq_true,↓reduceIte] <;> omega

end UHM.ContactBalance
