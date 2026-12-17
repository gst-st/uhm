import ActicaResolution
set_option autoImplicit false

/-! If the declared commands generate the experiment, a certified
local chart needs to be tested only on those commands. Otherwise the
whole history of that chart can miss additional modes. -/
namespace OperationalNetwork.Actica
open EchoSource WordResponse
variable {A : Type} [DecidableEq A] {G : Arena A} {a b : A}
local infixl:70 " ◇ " => G.mul

theorem instrumentOfMemory (ne : a ◇ b ≠ b ◇ a) (h : Essential G) :
    ∃ (vis : ∃ x, G.point x ≠ G.point G.e) (P : Pairing (G.visible ⟨a,b,ne⟩ vis))
      (all : Finest G (G.visible ⟨a,b,ne⟩ vis)), ∀ F,
      (P.menu F).Reciprocal ∧ (P.menu F).Local ∧
      Growth (P.connected F all).source.bench.q steps 3 := by
  have lost := essentialIff.mp h
  have law := trackIff.mp (Cycles.carries lost)
  have fine := law.fine ne (law.signal ne) (Cycles.complete lost ne)
  exact ⟨law.signal ne,G.reconstruct _ _ fine.shared (fusionIff _ _ |>.mp fine).2⟩

def Generates {A : Type} (G : Arena A) (xs : List A) :=
  ∀ y, ∃ w : List A, (∀ t ∈ w, t ∈ xs) ∧ G.execute w G.e = y

namespace Chart
variable (C : Chart G a b)

def accepts (xs : List A) :=
  xs.all fun t => EchoGroup.labels.any fun u => decide (C.map u = t)

theorem fullFromInputs (xs : List A) (reach : Generates G xs) :
    C.accepts xs = true ↔ ∀ y, ∃ u, C.map u = y := by
  simp only [accepts,List.all_eq_true,List.any_eq_true,decide_eq_true_iff]
  constructor
  · intro ok y
    obtain ⟨w,good,rfl⟩ := reach y
    suffices transfer : ∀ z, ∃ u, C.map u = G.execute w (C.map z) by
      simpa only [C.one] using transfer Witness.G.e
    induction w with
    | nil => exact fun z => ⟨z,rfl⟩
    | cons t w ih =>
      obtain ⟨u,_,eq⟩ := ok t (good t List.mem_cons_self)
      intro z
      change ∃ v, C.map v = G.execute w (t ◇ C.map z)
      rw [← eq,← C.link]
      exact ih (fun v h => good v (List.mem_cons_of_mem _ h)) _
  intro all t _
  obtain ⟨i,e⟩ := all t
  exact ⟨i,EchoGroup.full _,e⟩

theorem total : (∀ y, ∃ u, C.map u = y) ↔ Essential G := by
  have d := (chartIff.mp (Nonempty.intro C)).1
  constructor
  · intro all
    have law : Track G := by
      intro u v
      obtain ⟨i,rfl⟩ := all u
      obtain ⟨j,rfl⟩ := all v
      rw [← C.link,← C.link,← C.link]
      exact (ContextCases.q8Context i j).imp (congrArg C.map) (congrArg C.map)
    have only := (law.ontoIff d C).mp all
    have pass := selectedIff.mpr ⟨⟨a,b,d⟩,law.signal d,law.fine d _ only⟩
    exact @((resolution G).mp ((inventoryIff G).mpr pass)).2
  intro essential
  have h := essentialIff.mp essential
  exact ((trackIff.mp (Cycles.carries h)).ontoIff d C).mpr (Cycles.complete h d)

theorem basis (xs : List A) (reach : Generates G xs) :
    C.accepts xs = true ↔ Essential G := (C.fullFromInputs xs reach).trans C.total

end Chart

namespace Parallel
def inclusion : Chart H first second where
  map x := (x,false)
  one := rfl
  first := rfl
  second := rfl
  link _ _ := rfl
  injective := fun _ _ h => congrArg Prod.fst h

theorem invisible :
    Essential Witness.G ∧ ¬ Essential H ∧
    ∀ w v : List EchoGroup.A, ∀ x,
      H.execute (w.map inclusion.map) x = H.execute (v.map inclusion.map) x ↔
      Witness.execute Witness.G w Witness.G.e = Witness.execute Witness.G v Witness.G.e := by
  refine ⟨((resolution _).mp ((inventoryIff _).mpr
      (selectedIff.mpr ⟨Witness.order,Witness.signal,(fusionIff _ _).mpr Witness.attained⟩))).2,
    fun h => ?_,inclusion.outcomes⟩
  obtain ⟨u,e⟩ := inclusion.total.mpr h extra
  exact Bool.noConfusion (show false = true from congrArg Prod.snd e)

end Parallel
#print axioms instrumentOfMemory
#print axioms Chart.basis
#print axioms Parallel.invisible
end OperationalNetwork.Actica
