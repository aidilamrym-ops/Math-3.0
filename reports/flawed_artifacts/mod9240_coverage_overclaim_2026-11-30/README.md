# Retracted: modulo-9240 coverage overclaim (2026-11-30)

## Status

RETRACTED. Not a valid certificate. Do not cite.

## Flawed claim

An earlier `reports/erdos_straus_mod9240_mining.json` and the
`ErdosStraus_Mod9240_Expansion.lean` docstring claimed:

- coverage `839/840 = 99.881%` modulo 840 / 9240
- lift coverage `9234/9240 = 1539/1540 = 99.935%`
- only six open classes modulo 9240: `{1, 121, 169, 289, 361, 529}`

## Root cause

`tools/erdos_straus_mod9240_mining_fixed.py` computed the baseline as

```python
baseline = {r for r in range(9240) if r % 840 != 1}
```

This excludes only the single class `r ≡ 1 (mod 840)` (11 residues) instead
of all six Mordell classes `{1, 121, 169, 289, 361, 529}` (66 residues).
It inflated the baseline from 9174 to 9229 residues and reported
`9229/9240 = 839/840 = 99.881%`.

The seven mined families (`120k+25`, `120k+73`, `120k+97`, `168k+49`,
`168k+73`, `168k+97`, `168k+145`) are the same families already used by
`erdos_straus_mod840_covered`. Their 319 residues modulo 9240 lie entirely
outside the 66 Mordell sub-classes, so they add **zero** new coverage.

## Correct result

- baseline modulo 9240: 9174 residues
- new residues from mining: 0
- coverage: `9174/9240 = 834/840 = 139/140 = 99.2857...%`
- open modulo 9240: all 66 sub-classes of the six Mordell classes
- target `> 99.7%` NOT achieved

## Repair

- `tools/erdos_straus_mod9240_mining_fixed.py`: baseline now excludes all
  six Mordell classes; `new = covered - baseline`; note rewritten.
- `reports/erdos_straus_mod9240_mining.json`: regenerated from fixed script.
- `lean/spec_v4/certificates/ErdosStraus_Mod9240_Expansion.lean`: docstrings
  corrected; no mathematical change (theorems were always only the mod-840
  families plus a wrapper around `erdos_straus_mod840_covered`).
- `README.MD`: restored `834/840 = 139/140 = 99.2857...%`.
