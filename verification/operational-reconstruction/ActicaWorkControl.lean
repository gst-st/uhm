import ActicaWorkPort
set_option autoImplicit false

namespace UHM.Work.Port
open ReturnPort Powered
abbrev View := Bool × Bool
def read (s : Body) : View := (s.2,(contact s).2)

inductive Policy where
  | stop
  | probe (retain : View → Bool) (thenDo : View → Policy)

def receive : Policy → Body → Nat
  | .stop,_ => 0
  | .probe retain more,s =>
    if retain (read s) then take s + receive (more (read s)) (drain s)
    else receive (more (read s)) (cycle s)

theorem ceiling (p : Policy) (s : Body) : receive p s ≤ capacity s := by
  suffices ∀ E, store table E → receive p s ≤ E s from this capacity storage
  intro E cert
  induction p generalizing s with
  | stop => exact Nat.zero_le _
  | probe retain more ih =>
    rw [receive]
    split
    · have debit : take s + E (drain s) ≤ 0 + E s :=
        cert s ⟨drain s,take s,0⟩ (List.mem_cons_of_mem _ List.mem_cons_self)
      have h := ih (read s) (drain s)
      omega
    have loan : 0 + E (cycle s) ≤ 0 + E s := cert s ⟨cycle s,0,0⟩ List.mem_cons_self
    have h := ih (read s) (cycle s)
    omega

def collect : Nat → Policy
  | 0 => .stop
  | n+1 => .probe (fun _ => true) (fun _ => collect n)

def waitFor : Nat → Policy → Policy
  | 0,p => p
  | n+1,p => .probe (fun _ => false) (fun _ => waitFor n p)

def select (d : Bool) := waitFor (if d then 1 else 3) (collect 6)

/-- One bit at entry suffices, no access to the other four internal sites. -/
theorem one_bit (s : Body) :
    receive (select s.1.2.2.2.1) s = capacity s := by
  have all : ∀ a b c d e q : Bool, let x := ((a,b,c,d,e),q)
      receive (select d) x = capacity x := by decide +kernel
  exact all s.1.1 s.1.2.1 s.1.2.2.1 s.1.2.2.2.1 s.1.2.2.2.2 s.2

def bad : Body := ((true,true,true,true,false),true)
def pool := [bad,cycle bad,cycle (cycle bad),cycle (cycle (cycle bad))]

private theorem phase (s : Body) (h : s ∈ pool) :
    read s = (true,true) ∧ capacity s = 4 ∧ ∃ r ∈ pool, cycle r = s := by
  simp only [pool,List.mem_cons,List.not_mem_nil,or_false] at h
  rcases h with rfl|rfl|rfl|rfl <;> decide +kernel

/-- Before the first diversion even the pair of pre-contact and
in-contact readings agrees at all four phases. Every finite policy
misses the optimum at some phase. -/
theorem blind (p : Policy) : ∃ s ∈ pool, receive p s < capacity s := by
  have start : bad ∈ pool := List.mem_cons_self
  induction p with
  | stop => exact ⟨bad,start,by rw [receive,(phase bad start).2.1]; decide⟩
  | probe retain more ih =>
    cases eq : retain (true,true) with
    | true =>
      refine ⟨bad,start,?_⟩
      rw [receive,(phase bad start).1,ite_eq_left eq]
      have cut : take bad + capacity (drain bad) < capacity bad := by decide +kernel
      exact Nat.lt_of_le_of_lt (Nat.add_le_add_left (ceiling _ _) _) cut
    | false =>
      obtain ⟨s,hs,miss⟩ := ih (true,true)
      obtain ⟨r,hr,back⟩ := (phase s hs).2.2
      refine ⟨r,hr,?_⟩
      rw [receive,(phase r hr).1,eq,ite_eq_right (by decide),back,(phase r hr).2.1]
      rwa [(phase s hs).2.1] at miss

end UHM.Work.Port
