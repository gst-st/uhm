import SevenCertificate
set_option autoImplicit false
namespace OperationalNetwork.ChangeSpectrum.Seven
set_option maxRecDepth 4096
set_option maxHeartbeats 4000000

def censusData := (checked.map Prod.fst).eraseDups

theorem counts :
    censusData.length = 241 ∧
    (spectrum.map fun s => censusData.countP (fun t => t.2 == s)) = [30,105,70,35,1] ∧
    (censusData.map Prod.fst).Nodup ∧
    (censusData.all (fun e => spectrum.contains e.2)) ∧
    spectrum.all (fun s => censusData.any (fun r => r.2 == s)) := by decide +kernel

theorem valid : checked.all Prod.snd := by decide +kernel

def hidden := allTags.filter fun t => !pairTests.contains t
def canonical (k : List Tag) := allTags.filter k.contains
def silent := family.filter fun k => pattern k == [0]
/-- Nontrivial pair collisions identify the entire even kernel. Exactly
eight distinct kernels give no pair collision at all. -/
theorem shape :
    family.length = 248 ∧ family.Nodup ∧ family.all (fun k => canonical k == k) ∧
    ((family.filter fun k => pattern k != [0]).map pattern).Nodup ∧
    silent = hidden.map (fun z => [0,z]) ++ [[0]] ∧
    hidden = [31,47,55,59,61,62,63] ∧
    (censusData.filter (fun p => p.1 == [0])) = [([0],22,0)] := by decide +kernel

theorem tabulated : atlas = censusData := by
  have tab : kernels.map (fun h => (pattern h,summary h)) = checked.map Prod.fst := by
    rw [frozen, ← certified, List.map_map]
    rfl
  unfold atlas censusData
  rw [tab]

theorem accepted {k : List Tag} (mem : k ∈ kernels) : admissible k = true := by
  have all := valid
  rw [← certified, ← frozen] at all
  exact List.all_eq_true.mp all (cell k) (List.mem_map.mpr ⟨k,mem,rfl⟩)

#print axioms counts
#print axioms shape
#print axioms tabulated
#print axioms accepted
end OperationalNetwork.ChangeSpectrum.Seven
