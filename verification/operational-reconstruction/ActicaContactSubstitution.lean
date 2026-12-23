import ActicaContactRepertoire
set_option autoImplicit false

/-! Closing the set of actors under the source's own binary contact
does not defeat the orbit test. Inputs enter as actions on probes. -/
namespace UHM.ContactTrace.Panel.Echo
open ContactTransport
variable {X : Type} (L : X → X → X) (a : X) (xs : List X)

def Together (f g : X → X) :=
  ∀ z, Accessible L a (bank L a xs) z →
    Accessible L a (bank L a xs) (f z) ∧ f z = g z

def Related (x y : X) :=
  Together L a xs (forward L a x) (forward L a y) ∧
  Together L a xs (backward L a x) (backward L a y)

/-- Constants are positions in the actual encounter list, not
independently selectable elements of the world. -/
inductive Term (xs : List X) where
  | input
  | reference
  | saved (x : X) (mem : x ∈ xs)
  | contact (left right : Term xs)

def eval (x : X) : Term xs → X
  | .input => x
  | .reference => a
  | .saved y _ => y
  | .contact t u => L (eval x t) (eval x u)

variable {L a xs} {lamp : X → Bool} {x y : X}

theorem follow {p : X × X} {z : X} (m : p ∈ bank L a xs)
    (hit : Accessible L a (bank L a xs) z) :
    Accessible L a (bank L a xs) (effect L p z) := by
  obtain ⟨w,legal,rfl⟩ := hit
  refine ⟨p::w,?_,rfl⟩
  intro q mq
  rcases List.mem_cons.mp mq with rfl|m'
  · exact m
  exact legal _ m'

variable (h : Bench L lamp a)
include h

theorem inputs (mx : x ∈ xs)
    (eq : ∀ z, Accessible L a (bank L a xs) z → forward L a x z = forward L a y z) :
    Related L a xs x y := by
  have fp (z : X) (hit : Accessible L a (bank L a xs) z) :
      Accessible L a (bank L a xs) (forward L a x z) := by
    have e := follow (L := L) (a := a) (xs := xs)
      (List.mem_append.mpr (.inl (List.mem_map.mpr ⟨x,mx,rfl⟩))) hit
    rw [show effect L (capture L a (a,a) x) z = forward L a x z from firstRead h _ _ _ 0] at e
    exact e
  have bp (z : X) (hit : Accessible L a (bank L a xs) z) :
      Accessible L a (bank L a xs) (backward L a x z) := by
    have e := follow (L := L) (a := a) (xs := xs) (p := (capture L a (a,a) x).swap)
      (List.mem_append.mpr (.inr (List.mem_map.mpr
        ⟨_,List.mem_map.mpr ⟨x,mx,rfl⟩,rfl⟩))) hit
    rw [reverseRead h] at e
    exact e
  refine ⟨fun z hz => ⟨fp z hz, eq z hz⟩,?_⟩
  intro z hz
  refine ⟨bp z hz,?_⟩
  apply (h.law.cancel y).comp (h.law.cancel a)
  change forward L a y _ = forward L a y _
  rw [← eq _ (bp z hz)]
  unfold forward backward
  rw [h.mirror a,h.mirror x,h.mirror a,h.mirror y]

theorem combine {u v : X} (f : Related L a xs x y) (g : Related L a xs u v) :
    Related L a xs (L x u) (L y v) := by
  constructor
  · intro z hz
    rw [(compound h _ _ _).1,(compound h _ _ _).1]
    obtain ⟨m,e⟩ := f.1 z hz
    obtain ⟨n,d⟩ := g.2 _ m
    obtain ⟨k,c⟩ := f.1 _ n
    exact ⟨k,by rw [c,d,e]⟩
  intro z hz
  rw [(compound h _ _ _).2,(compound h _ _ _).2]
  obtain ⟨m,e⟩ := f.2 z hz
  obtain ⟨n,d⟩ := g.1 _ m
  obtain ⟨k,c⟩ := f.2 _ n
  exact ⟨k,by rw [c,d,e]⟩

theorem nested (same : Related L a xs x y) (t : Term xs) :
    Related L a xs (eval L a xs x t) (eval L a xs y t) := by
  induction t with
  | input => exact same
  | saved v m => exact inputs h m (fun _ _ => rfl)
  | reference =>
    constructor <;> intro z hz <;> exact ⟨by change Accessible _ _ _ (L a (L a z)); rw [h.mirror a]; exact hz,rfl⟩
  | contact _ _ i j => exact combine h i j

theorem ceiling {base : List (Device X)} {n : Nat}
    (rest : Rest L lamp a base xs (learner L lamp a base xs n))
    (mx : x ∈ xs) (my : y ∈ xs)
    (same : read L lamp a base (learner L lamp a base xs n).questions (capture L a (a,a) x) =
      read L lamp a base (learner L lamp a base xs n).questions (capture L a (a,a) y))
    (t : Term xs) (z : X) (hz : Accessible L a (bank L a xs) z) :
    forward L a (eval L a xs x t) z = forward L a (eval L a xs y t) z := by
  have agree := (classified h rest (List.mem_map.mpr ⟨x,mx,rfl⟩)
    (List.mem_map.mpr ⟨y,my,rfl⟩)).mp same
  refine ((nested h (inputs h mx ?_) t).1 z hz).2
  intro w hw
  exact (firstRead h (a,a) x w 0).symm.trans ((agree w hw).trans (firstRead h _ _ _ 0))

end UHM.ContactTrace.Panel.Echo
