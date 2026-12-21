import ActicaCriterionGeometry
set_option autoImplicit false

namespace UHM.Criterion

/-- Number of recovery contacts before the last wake-up in each episode. -/
def time (r : Book) := (r.map Prod.fst).sum

def total : Nat → Nat
  | 0 => 0
  | k+1 => total k + k

def ceilingAt (m : Nat) : Nat → Nat
  | 0 => 0
  | k+1 => ceilingAt m k + min k (m-k)

def limit (m : Nat) := ceilingAt m (m+1)

theorem sum_rule {r : Book} (ok : valid r) :
    time r + time (mirror r) = total r.length := by
  induction r with
  | nil => rfl
  | cons e r ih =>
    have sz : e.1+e.2 = r.length := ok.1
    have small := ih ok.2
    change e.1 + time r + (e.2 + time (mirror r)) = total r.length + r.length
    omega

theorem duration_bound {r : Book} {m : Nat}
    (ok : valid r) (sz : r.length = m+1) (h : favors r) : time r ≤ limit m := by
  suffices bound : ∀ a b : Book, r = a ++ b → time b ≤ ceilingAt m b.length from
    (by have result := bound [] r rfl; rw [sz] at result; exact result)
  intro a b
  induction b generalizing a with
  | nil => exact fun _ => Nat.le_refl _
  | cons e b ih =>
    intro eq
    have allOk : valid (a ++ e::b) := eq ▸ ok
    have allH : favors (a ++ e::b) := eq ▸ h
    have allSz : (a ++ e::b).length = m+1 := eq ▸ sz
    have c : e.1 ≤ a.length := (forced (x:=e.1) (y:=e.2) (r:=b) (extra:=a) allOk allH).1
    have t : e.1+e.2 = b.length := (suffix a allOk).1
    have below := ih (a++[e]) (by rw [List.append_assoc,List.singleton_append,← eq])
    rw [List.length_append,List.length_cons] at allSz
    change e.1 + time b ≤ ceilingAt m b.length + min b.length (m-b.length)
    omega

private theorem shift_sum (m n : Nat) (le : n ≤ m+1) :
    ceilingAt (m+2) (n+1) = ceilingAt m n + n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    change ceilingAt (m+2) (n+1) + min (n+1) (m+2-(n+1)) =
      ceilingAt m n + min n (m-n) + (n+1)
    rw [ih (by omega)]
    omega

theorem separation (m : Nat) :
    2 * limit m + (m+1)/2 = total (m+1) := by
  let P := fun i => 2 * limit i + (i+1)/2 = total (i+1)
  suffices pair : P m ∧ P (m+1) from pair.1
  induction m with
  | zero => exact ⟨rfl,rfl⟩
  | succ m ih =>
    refine ⟨ih.2,?_⟩
    have prev := ih.1
    unfold P at prev ⊢
    have e : limit (m+2) = limit m + (m+1) := by
      rw [limit,ceilingAt,shift_sum m (m+1) (Nat.le_refl _),limit]
      omega
    rw [e]
    change _ = total (m+1)+(m+1)+(m+2)
    omega

/-- Opposite strict comparisons at a matched positive level cannot
also be matched in total recovery time. -/
theorem clock {r s : Book} {m : Nat}
    (a : valid r) (b : valid s) (l : r.length = m+1) (k : s.length = m+1)
    (p : favors r) (q : favors (mirror s)) :
    time r + (m+1)/2 ≤ time s := by
  have bound := duration_bound a l p
  have other := duration_bound (mirrored b) (show (mirror s).length = m+1 by
    rw [mirror,List.length_map,k]) q
  have tot := sum_rule b
  rw [k] at tot
  have := separation m
  omega

end UHM.Criterion
