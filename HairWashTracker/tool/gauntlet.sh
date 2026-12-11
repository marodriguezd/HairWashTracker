#!/usr/bin/env bash
# The gauntlet: this repo's single quality gate. CI runs exactly this
# on every push/PR to main (see .github/workflows/test.yml); run it
# locally before pushing. Order: format gate, analyzer with every
# severity fatal, then the whole suite — the guardrail tests in test/
# (android_contract_test.dart, guardrails_test.dart) are part of it.
set -euo pipefail
cd "$(dirname "$0")/.."

dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos --fatal-warnings
flutter test
