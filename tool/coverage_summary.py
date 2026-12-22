"""Prints the line coverage of coverage/lcov.info, without generated files.

Run after `flutter test --coverage`:
    python tool/coverage_summary.py

The same as the course's tool/coverage.sh with lcov, for machines (like
Windows) that do not have lcov.
"""
import sys
from collections import defaultdict
from pathlib import Path

GENERATED = (".g.dart", ".freezed.dart")


def main() -> None:
    path = Path(sys.argv[1] if len(sys.argv) > 1 else "coverage/lcov.info")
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
    print(
        f"{'Total (' + str(len(files)) + ' files)':<{width}}  "
        f"{total_hit:>4}/{total_found:<4}  {100 * total_hit / total_found:5.1f} %"
    )


if __name__ == "__main__":
    main()
