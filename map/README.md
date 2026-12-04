# Map of Mathematics — research foundation

This folder preserves the existing MathRecord/MathMap research: formal expression extraction, proof replay and search, dependency graphs, and multiscale navigation. The overall project now focuses first on a higher-level language for theorem statements and definitions. **Start with [the current project synthesis](../code/design/best-so-far.md).**

## How to read the older results

The proof-search documents describe the August 2026 program. Their filenames, including `CURRENT_RESEARCH_DIRECTION.md` and `NEXT_RECOMMENDATION.md`, refer to that program's checkpoint. They do not override the current theorem-language direction.

- [Research direction](docs/CURRENT_RESEARCH_DIRECTION.md): historical exact replay of 380 reference theorems / 8,252 nodes, semantic action experiments, and ranking results.
- [Subsequent recommendation](NEXT_RECOMMENDATION.md): designates the reused 80-theorem benchmark as **DEV80**, with oracle/reference-guided results and no clean-test generalization claim. Its 64/80 semantic replay figure is a dated checkpoint, not a current benchmark rerun.
- [Representation definitions](docs/REPRESENTATION_DEFINITIONS.md): statement, proof-support, and use-event distinctions.
- [How this supports the language](../code/design/map-and-conversations.md): the evidence useful for the next stage and what it does not establish.

Reference replay tests machinery against known proofs. They do not establish cheap autonomous proofs of new variants or successful human navigation. Historical reports and their corrections remain intact. The cleanup does not certify the unfinished local semantic-replay changes.

## Running

From the repository root:

```sh
cd map
(cd mathrecord && lake build)  # pinned Lean 4.33.0
./tools/extract_full_mathlib.sh
./tools/run_prover.sh '<tag>:<tasks.json>:<banks>[:<budget>]'
~/venv/general_ml/bin/python tools/proof_audit.py '<out.jsonl>:<tasks.json>'
```

Extraction prepares dependencies and can download substantial mathlib caches. Existing large dumps and traces are local under `bigdata/`; do not delete them as part of routine cleanup. The core Python utility tests run from this folder:

```sh
~/venv/general_ml/bin/python -m pytest -q tools/test_atlas.py tools/test_study_path.py
```

Bank characters are documented by `tools/run_prover.sh` and the dated research notes. Guided/oracle modes need to be identified when reporting results. Run no more than two concurrent memory-heavy `lake env` processes on the original 16 GB research machine.

## Layout

- `mathrecord/`: Lean extraction, validation, proof engines, and command-line entry point.
- `tools/`: corpus tasks, proof auditing, replay analysis, ranking, and study utilities.
- `corpusenv/`: tracked environment configuration; the external mathlib checkout and build caches are ignored.
- `bigdata/`: ignored local datasets, traces, models, and run outputs.
- `docs/`, `decisions/`, `reports/`: research definitions, decisions, and dated evidence.
- `studies/`: phase 5 and phase 6 graph and navigation studies, with their recorded results.
- `sources/`: earlier vision and ecosystem records.
- `viz/`: historical corpus-map visualization.
- `archive/`: superseded studies, handoffs, and learning material.

Study defaults use paths relative to their scripts. Large historical experiments have not been rerun as part of the repository reorganization; their published numbers remain historical evidence.
