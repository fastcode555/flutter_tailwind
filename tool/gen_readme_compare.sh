#!/usr/bin/env bash
# Regenerates images/compare/*.png — the "native Flutter vs flutter_tailwind"
# side-by-side images used by the README files.
#
# Each scenario lives in test/readme_compare/scenarios.dart. The generator
# fails if a native/tailwind pair does not render pixel-identical output.
set -euo pipefail
cd "$(dirname "$0")/.."
flutter test --run-skipped --tags readme test/readme_compare/readme_compare_test.dart "$@"
echo "Wrote images/compare/*.png and images/compare/summary.json"
