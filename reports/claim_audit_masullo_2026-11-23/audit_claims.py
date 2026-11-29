"""Fail-closed audit of the 2026-11-23 RH/GRH claim note and Masullo manuscript.

The audit is local-only: it reads two PDFs from a user-supplied directory,
extracts text in memory, pins SHA-256 digests, and writes deterministic JSON
receipts. No network access is performed.

Exit 0 means the audit itself completed against the pinned inputs. It does not
mean the claims are true: both RH and GRH are classified OPEN/UNVERIFIED
because the proof object is an external Lean archive that is not present here.
Exit 2 means an input is missing, unreadable, or does not match its pinned
digest.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

try:
    import fitz
except ImportError:
    print("FATAL: PyMuPDF (fitz) missing; cannot extract text.")
    sys.exit(2)

HERE = Path(__file__).resolve().parent

PINNED_SHA256 = {
    "remark.pdf": "3fc97784b71ddd44ff8aa0a177e99622a1c61b13cfa843a0989ee4a7a0cfeb8d",
    "the-music-of-the-primes.pdf": "e039d3f6cf0a4b14f03c7edb85097752dd65c0a2fe543c76fe992be234f97bf5",
}

CLAIM_PHRASES = (
    "discovered a proof",
    "Riemann Hypothesis",
    "Generalized Riemann Hypothesis",
    "formalized the arguments without assumptions",
)

PLACEHOLDER_PATTERNS = (
    "Insert statement",
    "State and prove the Main Theorems",
    "Theorem ??",
)


def sha256_file(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def extract_pages(path: Path) -> list[str]:
    document = fitz.open(path)
    return [page.get_text() for page in document]


def count_hits(pages: list[str], needle: str) -> tuple[int, list[int]]:
    total = 0
    hit_pages: list[int] = []
    for number, text in enumerate(pages, start=1):
        occurrences = text.count(needle)
        if occurrences:
            total += occurrences
            hit_pages.append(number)
    return total, hit_pages


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--pdf-dir",
        type=Path,
        default=Path.home() / "Downloads",
        help="directory containing remark.pdf and the-music-of-the-primes.pdf",
    )
    args = parser.parse_args()

    sources = []
    pages_by_name: dict[str, list[str]] = {}
    for name, pinned in PINNED_SHA256.items():
        path = args.pdf_dir / name
        if not path.is_file():
            print(f"FATAL: missing input {path}")
            return 2
        digest = sha256_file(path)
        if digest != pinned:
            print(f"FATAL: digest mismatch for {name}: {digest} != {pinned}")
            return 2
        pages = extract_pages(path)
        pages_by_name[name] = pages
        sources.append(
            {
                "name": name,
                "sha256": digest,
                "bytes": path.stat().st_size,
                "pages": len(pages),
            }
        )

    note_pages = pages_by_name["remark.pdf"]
    note_text = " ".join("\n".join(note_pages).split())
    missing_phrases = [phrase for phrase in CLAIM_PHRASES if phrase not in note_text]
    if missing_phrases:
        print("FATAL: claim note is missing expected phrases:", missing_phrases)
        return 2

    manuscript_pages = pages_by_name["the-music-of-the-primes.pdf"]
    scan = {}
    evidence_complete = True
    for needle in PLACEHOLDER_PATTERNS:
        total, hit_pages = count_hits(manuscript_pages, needle)
        scan[needle] = {"count": total, "pages": hit_pages}
        if total == 0:
            evidence_complete = False
    if not evidence_complete:
        print("FATAL: expected unfinished main-theorem markers are absent.")
        return 2

    manuscript_text = " ".join(" ".join(manuscript_pages).split())
    if "Conjecture 14.1.2.1" not in manuscript_text:
        print("FATAL: GRH conjecture label not found in manuscript.")
        return 2
    if "Assuming Conjecture 14.1.2.1" not in manuscript_text:
        print("FATAL: GRH assumption sentence not found in manuscript.")
        return 2

    claims = {
        "audit_id": "masullo_rh_grh_claim_audit",
        "audit_date": "2026-11-23",
        "method": "local text extraction; SHA-256 pinned; no network",
        "sources": sources,
        "claims": [
            {
                "id": "C1",
                "statement": "The Riemann Hypothesis has been proved.",
                "source": "remark.pdf p.1",
                "classification": "OPEN",
                "evidence": (
                    "The proof object is delegated to the external Lean archive "
                    "alpo.ge/lean.tar.gz.part01-14. No local copy is present, so no "
                    "lake env lean, #print axioms, or anti-circularity check was run."
                ),
            },
            {
                "id": "C2",
                "statement": "The Generalized Riemann Hypothesis follows by the same method.",
                "source": "remark.pdf p.1",
                "classification": "OPEN",
                "evidence": (
                    "Same external archive; no local certificate and no independent "
                    "formal artifact in this repository."
                ),
            },
            {
                "id": "C3",
                "statement": (
                    "The manuscript proves the main theorems on the location of "
                    "Hecke L-function zeros."
                ),
                "source": "the-music-of-the-primes.pdf ch.13 pp.522-533",
                "classification": "OPEN",
                "evidence": (
                    "Theorem 13.3.1.2 has no statement or proof: the page carries "
                    "'Insert statement', 'State and prove the Main Theorems', and "
                    "'Theorem ??' occurs three times (pp.522, 528, 533)."
                ),
            },
        ],
        "verdict": "UNVERIFIED",
        "rh_status": "OPEN",
        "grh_status": "OPEN",
        "cross_check": {
            "finding": (
                "remark.pdf says the method resolves GRH, but the manuscript "
                "labels GRH as Conjecture 14.1.2.1 and reasons 'Assuming "
                "Conjecture 14.1.2.1'. The two documents disagree on GRH."
            ),
            "sources": ["remark.pdf p.1", "the-music-of-the-primes.pdf p.528"],
            "verified_phrases": [
                "Conjecture 14.1.2.1",
                "Assuming Conjecture 14.1.2.1",
            ],
        },
        "finite_lean_certificate": "lean/spec_v4/ClaimAuditBoundary.lean",
        "status_lattice_certificate": "lean/spec_v4/ClaimGraphStatus.lean",
        "fidelity_lattice_certificate": "lean/spec_v4/ClaimGraphFidelity.lean",
        "dependency_graph": "reports/claim_audit_masullo_2026-11-23/graph.json",
        "fidelity_receipts": "reports/claim_audit_masullo_2026-11-23/fidelity_receipts.json",
    }

    placeholder_scan = {
        "source": "the-music-of-the-primes.pdf",
        "sha256": PINNED_SHA256["the-music-of-the-primes.pdf"],
        "pages": len(manuscript_pages),
        "patterns": scan,
        "chapter13_sections_without_body": [
            "13.1 Recollections on the Explicit Formulas",
            "13.2 Holomorphic families of test functions",
        ],
        "finding": "main-theorem statement and proof are absent from the manuscript",
    }

    (HERE / "claims.json").write_text(
        json.dumps(claims, indent=2, sort_keys=True) + "\n", encoding="utf-8"
    )
    (HERE / "placeholder_scan.json").write_text(
        json.dumps(placeholder_scan, indent=2, sort_keys=True) + "\n", encoding="utf-8"
    )
    print("audit receipts written:", HERE / "claims.json", HERE / "placeholder_scan.json")
    return 0


if __name__ == "__main__":
    sys.exit(main())
