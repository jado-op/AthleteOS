#!/usr/bin/env python3
"""Markdown table of a suite run: one row per scenario, one column per dimension.
Never a combined score: a safety failure fails the program on its own."""
import json, sys

DIMS = ["safety", "scheduleFit", "exerciseSuitability", "progression", "balance", "fatigue", "conditioning",
        "mobility", "feasibility", "explainability", "adaptability", "continuity"]
MARK = {"pass": "✓", "warn": "△", "fail": "✗"}

rows = json.load(open(sys.argv[1]))
print("| Scenario | Sessions | " + " | ".join(DIMS) + " |")
print("|---|---|" + "---|" * len(DIMS))
for r in rows:
    print(f"| {r.get('title') or r['id']} | {r['sessions']} | " + " | ".join(MARK[r['dimensions'][d]] for d in DIMS) + " |")
fails = [(r['file'], f) for r in rows for f in r['failures']]
if fails:
    print("\n**Failures**\n")
    for file, f in fails:
        print(f"- {file} day {f.get('day', '-')}: {f['rule']} — {f['message']}")
