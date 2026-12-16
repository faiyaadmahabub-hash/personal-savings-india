"""Independent check using the entire source CSV. Requires Python 3.10+."""
import csv
import hashlib
from pathlib import Path
from statistics import correlation, mean
import sys

EXPENSES = """Rent Loan_Repayment Insurance Groceries Transport Eating_Out
Entertainment Utilities Healthcare Education Miscellaneous""".split()


def explained(values, labels):
    groups = {}
    for value, label in zip(values, labels, strict=True):
        groups.setdefault(label, []).append(value)
    centre = mean(values)
    between = sum(len(group) * (mean(group) - centre)**2 for group in groups.values())
    return between / sum((v - centre)**2 for v in values)


def run(path):
    print("Input SHA-256", hashlib.sha256(path.read_bytes()).hexdigest())
    with path.open(encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    if len(rows) != 20000:
        raise ValueError("Expected 20,000 rows in the original data.csv")
    savings = [round(float(r["Income"]) - sum(float(r[k]) for k in EXPENSES), 2)
               for r in rows]
    print(f"Full file, n = {len(rows):,}")
    for goal in ("Desired_Savings", "Desired_Savings_Percentage"):
        targets = [round(float(r[goal]), 2) for r in rows]
        print(f"{goal} vs estimated savings, Pearson r = {correlation(targets, savings):.4f}")
    for key in ("City_Tier", "Occupation"):
        labels = [r[key] for r in rows]
        print(f"{key} share of variation = {explained(savings, labels):.2%}")
    print("Records with negative estimated savings", sum(v < 0 for v in savings))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Usage: python check.py path/to/data.csv")
    run(Path(sys.argv[1]))
