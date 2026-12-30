"""Prints the line coverage of coverage/lcov.info, without generated files.

Run after `flutter test --coverage`:
    python tool/coverage_summary.py
    python tool/coverage_summary.py --min 60    # exit 1 below 60 % (CI)

The same as the course's tool/coverage.sh with lcov, for machines (like
Windows) that do not have lcov.
"""
import argparse
import sys
from collections import defaultdict
from pathlib import Path

GENERATED = (".g.dart", ".freezed.dart")


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("lcov", nargs="?", default="coverage/lcov.info")
    parser.add_argument("--min", type=float, dest="minimum")
    args = parser.parse_args()
    path = Path(args.lcov)
    minimum = args.minimum
    found = defaultdict(int)
    hit = defaultdict(int)
    current = None
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("SF:"):
            current = line[3:].replace("\\", "/")
            if "/lib/" in current:
                current = "lib/" + current.split("/lib/", 1)[1]
        elif line.startswith("LF:") and current:
            found[current] += int(line[3:])
        elif line.startswith("LH:") and current:
            hit[current] += int(line[3:])

    files = sorted(f for f in found if not f.endswith(GENERATED))
    width = max(len(f) for f in files)
    for f in files:
        pct = 100 * hit[f] / found[f] if found[f] else 100
        print(f"{f:<{width}}  {hit[f]:>4}/{found[f]:<4}  {pct:5.1f} %")
    total_found = sum(found[f] for f in files)
    total_hit = sum(hit[f] for f in files)
    print("-" * (width + 20))
    total = 100 * total_hit / total_found
    print(
        f"{'Total (' + str(len(files)) + ' files)':<{width}}  "
        f"{total_hit:>4}/{total_found:<4}  {total:5.1f} %"
    )
    if minimum is not None and total < minimum:
        print(f"Line coverage {total:.1f} % is below the minimum of {minimum} %.")
        sys.exit(1)


if __name__ == "__main__":
    main()
