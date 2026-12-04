#!/usr/bin/env bash
set -eu
dsl=$(cd "$(dirname "$0")/.." && pwd)
mathlib=${1:-"$dsl/../../map/corpusenv/mathlib"}
mathlib_path=$(cd "$mathlib" && lake env printenv LEAN_PATH)
cd "$dsl"
lake build StatementDSL >&2
LEAN_PATH="$dsl/.lake/build/lib/lean:$mathlib_path" lean evaluation/MathlibViews.lean
