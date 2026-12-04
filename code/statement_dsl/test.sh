#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
lake build
for suite in Examples.lean Adversarial.lean tests/ClauseEdits.lean tests/ExposureChecks.lean tests/SharingProbe.lean tests/VisualChecks.lean; do
  echo "Checking $suite"
  lake env lean "$suite"
done
python3 -m unittest discover -s tests -p 'test_visual_*.py'
