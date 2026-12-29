#!/usr/bin/env python3
"""Validate a test-vector CSV; optionally write vectors for the testbench."""
import csv, sys

FIELDS = ["case_id", "reset", "enable", "input_a", "input_b", "expected_output"]

def main(path, out=None):
    with open(path, newline="") as f:
        lines = [l for l in f if l.strip() and not l.startswith("#")]
    reader = csv.DictReader(lines)
    errors, rows, seen = [], [], set()
    if reader.fieldnames != FIELDS:
        errors.append(f"header must be {','.join(FIELDS)}")
    else:
        for r in reader:
            cid = r["case_id"] or "?"
            bad = [k for k in FIELDS[1:] if r[k] not in ("0", "1")]
            for k in bad:
                what = "missing value" if not r[k] else f"value {r[k]!r} is not 0 or 1"
                errors.append(f"{cid}: {k}: {what}")
            if not r["case_id"] or cid in seen:
                errors.append(f"{cid}: case_id missing or duplicated")
            seen.add(cid)
            if bad:
                continue
            rst, en, a, b, exp = (int(r[k]) for k in FIELDS[1:])
            spec = int(not rst and en and a and b)
            if exp != spec:
                errors.append(f"{cid}: expected_output={exp} but specification gives {spec}")
            rows.append(f"{rst}{en}{a}{b}{exp}")
        if not rows and not errors:
            errors.append("no data rows")
    if errors:
        for e in errors:
            print("REJECTED", e)
        return 1
    print(f"ACCEPTED {len(rows)} rows from {path}")
    if out:
        with open(out, "w") as f:
            f.write("\n".join(rows) + "\n")
    return 0

if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:]))
