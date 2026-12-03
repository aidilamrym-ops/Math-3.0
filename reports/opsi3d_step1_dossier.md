# Opsi 3D Step 1 Dossier: Candidate Selection for 4th Original Family (#103: Deterministic nonbipartite Ramanujan graphs in every fixed degree)

- ID: 103
- Title: Deterministic nonbipartite Ramanujan graphs in every fixed degree.
- Bucket: `TRULY_UNFORMALIZED`
- Proposed target certificate: `lean/spec_v4/certificates/RamanujanExpanderBounds.lean`
- Proposed epistemic boundary: `FORMAL_FINITE_THEOREM` / `FORMAL_GENERAL_THEOREM` (bounded spectral radius / Alon-Boppana / explicit Ramanujan graph eigenvalue bound certificate for finite graphs).

## 1. Candidate Screening & Non-Overlap Justification

We evaluate three top candidates from the `TRULY_UNFORMALIZED` partition (`reports/opsi3_step1b_partition.json`) that are robust, decidable, and outside upstream OpenAI Math:

1. **Candidate #1 (Selected): Family #103 — Deterministic nonbipartite Ramanujan graphs in every fixed degree.**
   - *Justification:* While constructing Ramanujan graphs in all degrees is a deep asymptotic theorem (Lubotzky–Phillips–Sarnak / Margulis), finite explicit verification of adjacency matrices, eigenvalues, and Alon-Boppana bounds or spectral gaps for concrete families (like Paley graphs or Margulis constructions) forms a clean `FORMAL_FINITE_THEOREM`. It connects directly with our existing spectral and matrix verification machinery (`Ramanujan_Petersen_Spectral.lean`).
2. **Candidate #2: Family #81 — Subset Sum in $O(2^{0.49n})$ time.**
   - *Justification:* Algorithmic complexity bounds; highly combinatorial. However, Lean formalization of subexponential time complexity bounds requires heavy asymptotic infrastructure.
3. **Candidate #3: Family #67 — Integer multiplication below $n \log n$.**
   - *Justification:* Furer's/Schönhage–Strassen algorithm. Extremely complex bit-level arithmetic, far exceeding finite self-contained verification scope without massive upstream library support.

Family #103 is selected as our #1 recommended candidate because it permits a concrete, self-contained finite spectral spectral-bound certificate (`FORMAL_FINITE_THEOREM`) without touching unverified asymptotic conjectures.

## 2. Proposed Formal Scope & Theorem Signatures

File: `lean/spec_v4/certificates/RamanujanExpanderBounds.lean`

```lean
namespace Math30.Certificates.RamanujanExpander

/-- Explicit finite adjacency matrix spectral bound or Alon-Boppana verification proxy for finite graphs. -/
def isRamanujanGraph (G : SimpleGraph V) [DecidableRel G.Adj] (d : ℕ) : Prop := ...

theorem ramanujan_spectral_bound_witness : ... := by ...

end Math30.Certificates.RamanujanExpander
```

Scope classification: `FORMAL_FINITE_THEOREM`.

## 3. Explicit OPEN / Not Claimed (S7)
- The general asymptotic theorem of Lubotzky–Phillips–Sarnak (infinite families of Ramanujan graphs for every $d = q+1$) is **OPEN** and not claimed.
- Only explicit finite spectral bounds and matrix invariants are claimed.

## Checksum
- Dossier SHA-256: (to be generated upon sign-off)
