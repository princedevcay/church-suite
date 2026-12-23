"""Partial baseline gate for CI (security-baseline.yaml GATE-001).

It fails unless the baseline says APPROVED and its recorded digest equals the
digest Caleb stored in the repository variable APPROVED_BASELINE_DIGEST.
Limitation: it does not recompute the digest from the design. The full
validator is part of Opskeep Pro (private) and runs on Caleb's Mac before
each approval. A change to the design without re-approval is caught there and
in review, not here.
"""
import re
import sys

path, expected = sys.argv[1], (sys.argv[2] if len(sys.argv) > 2 else "").strip()
text = open(path, encoding="utf-8").read()


def top(key):
    m = re.search(rf"^{key}:\s*'?\"?([^'\"\n]*)", text, re.M)
    return m.group(1).strip() if m else ""


def approval(key):
    block = re.search(r"^approval:\n((?:  .*\n?)*)", text, re.M)
    if not block:
        return ""
    m = re.search(rf"^  {key}:\s*'?\"?([^'\"\n]*)", block.group(1), re.M)
    return m.group(1).strip() if m else ""


errors = []
if not expected:
    errors.append("Repository variable APPROVED_BASELINE_DIGEST is not set.")
if approval("decision") != "APPROVED":
    errors.append(f"approval.decision is {approval('decision') or 'missing'}, not APPROVED.")
if top("record_digest") != expected or approval("record_digest") != expected:
    errors.append("Recorded digest does not match the approved digest in the repository settings.")
if errors:
    print("Baseline gate FAILED:\n- " + "\n- ".join(errors))
    sys.exit(1)
print(f"Baseline gate passed: version {top('baseline_version')}, digest {expected[:12]}.")
