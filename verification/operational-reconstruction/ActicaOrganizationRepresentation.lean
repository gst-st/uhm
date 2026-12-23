import ActicaOrganizationSearch
set_option autoImplicit false

namespace UHM.Organization
open List ContactTransport ContactLearning ContactTrace.Panel.Echo Accumulation
variable {X : Type} {L : X → X → X} {lamp : X → Bool} {t : X}
  {p d : X × X} {ps qs rs : Path X} {m : Nat}

private theorem enlarge {xs ys : List X} {x : X} (s : xs <+ ys) (m : x ∈ ys) :
    ∃ zs, xs ⊆ zs ∧ x ∈ zs ∧ zs <+ ys ∧ zs.length ≤ xs.length + 1 := by
  induction s with
  | slnil => contradiction
  | @cons l l' y h ih =>
    rcases mem_cons.mp m with rfl|tail
    · exact ⟨_,subset_cons_self _ _,mem_cons_self,h.cons_cons _,Nat.le_refl _⟩
    obtain ⟨zs,i,j,k,l⟩ := ih tail
    exact ⟨zs,i,j,k.cons _,l⟩
  | cons_cons y h ih =>
    rcases mem_cons.mp m with rfl|tail
    · exact ⟨_,fun _ e => e,mem_cons_self,h.cons_cons _,Nat.le.step (Nat.le_refl _)⟩
    obtain ⟨zs,i,j,k,l⟩ := ih tail
    exact ⟨y::zs,cons_subset_cons _ i,mem_cons_of_mem _ j,k.cons_cons _,Nat.succ_le_succ l⟩

theorem represent (h : Includes L ps qs) :
    ∃ rs, rs <+ qs ∧ rs.length ≤ ps.length ∧ Includes L ps rs := by
  induction ps with
  | nil => exact ⟨[],nil_sublist _,Nat.le_refl _,fun p e => False.elim (not_mem_nil e)⟩
  | cons p ps ih =>
    obtain ⟨q,m,e⟩ := h p mem_cons_self
    obtain ⟨u,s,len,inc⟩ := ih (fun r i => h r (mem_cons_of_mem _ i))
    obtain ⟨v,i,j,k,l⟩ := enlarge s m
    refine ⟨v,k,Nat.le_trans l (Nat.succ_le_succ len),?_⟩
    intro r mem
    rcases mem_cons.mp mem with rfl|tail
    · exact ⟨q,j,e⟩
    obtain ⟨z,hs,eq⟩ := inc r tail
    exact ⟨z,i hs,eq⟩

theorem simulation :
    Simulates L ps qs ↔ ∀ p ∈ ps, ∃ w, Legal qs w ∧ play L w = effect L p := by
  refine ⟨fun h p m => h [p] (by simpa [Legal] using m),?_⟩
  intro h w l
  induction w with
  | nil => exact ⟨[],by simp [Legal],rfl⟩
  | cons p w ih =>
    obtain ⟨v,m,e⟩ := h p (l p mem_cons_self)
    obtain ⟨u,k,f⟩ := ih (fun q i => l q (mem_cons_of_mem _ i))
    refine ⟨v++u,fun q i => (mem_append.mp i).elim (m q) (k q),funext fun x => ?_⟩
    rw [concatenate,e,f,play]

theorem through (h : Simulates L ps qs) (g : Simulates L qs rs) : Simulates L ps rs := by
  intro w m
  obtain ⟨u,n,e⟩ := h w m
  obtain ⟨v,k,f⟩ := g u n
  exact ⟨v,k,f.trans e⟩

theorem substituteShelf [DecidableEq X] {a c : X} (e : Encounter L a c)
    (g : OrbitSupport.Chain L a c) (span : e.frame.Spans a)
    (b : Bench L lamp t) (clock : Period L (a,c) m) (spare : X × X) :
    Includes L qs (shelf L lamp t (a,c) m ps spare) ↔ Simulates L qs ps := by
  rw [simulation]
  exact ⟨fun h p i => (indexed e g span b clock ps spare p).mp (h p i),
    fun h p i => (indexed e g span b clock ps spare p).mpr (h p i)⟩

end UHM.Organization
