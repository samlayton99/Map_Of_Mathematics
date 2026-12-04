"""Run the graph round trip against the map's pinned local mathlib environment."""
from __future__ import annotations

import argparse
import hashlib
import json
import os
from collections import Counter
from pathlib import Path
import subprocess
import tempfile

DSL = Path(__file__).resolve().parents[1]
MATHLIB = DSL.parents[1] / 'map' / 'corpusenv' / 'mathlib'


# Expected internal structure from the corresponding human-readable mathlib
# statements. The named target-root checks in Corpus.lean cover a broader list.
GOLD_TARGETS = {
    'ContractingWith.exists_fixedPoint': 'exists(and(atom,and(atom,forall(atom))))',
    'Set.exists_max_image': 'exists(and(atom,forall(implies(atom,atom))))',
    'geometric_hahn_banach_open': 'exists(exists(and(forall(implies(atom,atom)),forall(implies(atom,atom)))))',
    'exists_extension_norm_eq': 'exists(and(forall(atom),atom))',
    'EuclideanDomain.gcd_dvd': 'and(atom,atom)',
    'continuous_iff_continuousAt': 'iff(atom,forall(atom))',
}

# These declarations put mathematically rich content under library constants.
GOLD_HEADS = {
    'Matrix.IsHermitian.spectral_theorem': 'Eq',
    'intermediate_value_Icc': 'LE.le',
    'Sylow.nonempty': 'Nonempty',
    'CompactSpace.uniformContinuous_of_continuous': 'UniformContinuous',
    'MeasureTheory.tendsto_integral_of_dominated_convergence': 'Filter.Tendsto',
    'existsUnique_eq': 'ExistsUnique',
}


def audit_examples(rows: list[dict]) -> dict[str, bool]:
    cases = {r['name']: r for r in rows if r['named'] and r['ok']}
    audit = {name: cases.get(name, {}).get('shape', '').partition(' => ')[2] == expected
             for name, expected in GOLD_TARGETS.items()}
    audit.update({name: cases.get(name, {}).get('head') == head
                  for name, head in GOLD_HEADS.items()})
    # The two universals over elementary tensors live inside one hypothesis.
    name = 'TensorProduct.lift.unique'
    audit[name] = cases.get(name, {}).get('shape', '').endswith(
        'assume(forall(forall(atom)))] => atom')
    return audit


def summarize(raw: Path, mathlib: Path) -> dict:
    records = [json.loads(line) for line in raw.read_text().splitlines()]
    run = records.pop()
    if 'attempted' not in run or run['attempted'] != len(records):
        raise RuntimeError('Incomplete corpus run')
    rows = sorted(records, key=lambda r: r['name'])
    if len(set(r['name'] for r in rows)) != len(rows):
        raise RuntimeError('Duplicate test case names')
    passed = [r for r in rows if r['ok']]
    failures = [r for r in rows if not r['ok']]
    if len(failures) != run['failed']:
        raise RuntimeError('Inconsistent failure count')
    differing = [r['name'] for r in passed if not r['exact']]
    frequency = Counter(r['head'] for r in passed if r['target'] == 'atom')
    domains = Counter(r['module'].split('.')[1] for r in rows)
    return {
        'lean_version': subprocess.check_output(['lean', '--version'], cwd=DSL, text=True).strip(),
        'mathlib_commit': subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=mathlib, text=True).strip(),
        'counts': {
            **run, 'sampled': sum(r['sampled'] for r in rows),
            'sample_and_named': sum(r['sampled'] and r['named'] for r in rows),
            'passed_kernel_readback_boundary': len(passed),
            'strictly_identical_expr': len(passed)-len(differing),
            'distinct_source_modules': len({r['module'] for r in rows}),
            'contains_exists': sum(r['counts']['witnesses'] > 0 for r in passed),
            'instance_binder_detected': sum(r['counts']['instanceBinders'] > 0 for r in passed),
            'fin_or_subtype_binder_detected': sum(r['counts']['restrictedDomains'] > 0 for r in passed),
        },
        'population': 'Imported Mathlib.* theorem declarations whose Lean Name.isInternalOrNum is false.',
        'selection': 'Lean 4.33 Name.hash mod modulus == 0, plus explicitly named examples. No prefilter on statement shape.',
        'attempted_names_sha256': hashlib.sha256(''.join(r['name']+'\n' for r in rows).encode()).hexdigest(),
        'target_kinds': dict(Counter(r['target'] for r in passed)),
        'common_atomic_target_heads': dict(frequency.most_common(20)),
        'source_module_areas': dict(domains.most_common()),
        'largest_graphs': sorted(({'name':r['name'], **r['counts']} for r in passed),
                                 key=lambda r: -r['nodes'])[:6],
        'non_identical_but_definitionally_equal': differing,
        'failures': failures,
        'hand_checked_formulation_tests': audit_examples(rows),
        'named_cases': [r for r in rows if r['named']],
    }


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--mathlib', type=Path, default=MATHLIB)
    parser.add_argument('--modulus', type=int, default=9,
                        help='name hash divisor; 1 selects every eligible theorem')
    parser.add_argument('--retain-rows', type=Path, help='retain all attempted rows at this path')
    parser.add_argument('--report', type=Path, default=Path(__file__).with_name('mathlib-results.json'))
    args = parser.parse_args()
    if args.modulus < 1:
        parser.error('--modulus must be positive')
    subprocess.run(['lake', 'build', 'StatementDSL'], cwd=DSL, check=True)
    pkg_path = subprocess.check_output(['lake', 'env', 'printenv', 'LEAN_PATH'], cwd=args.mathlib,
                                       text=True).strip()
    env = dict(os.environ, LEAN_PATH=os.pathsep.join([str(DSL/'.lake/build/lib/lean'), pkg_path]))
    with tempfile.TemporaryDirectory() as temporary:
        raw = args.retain_rows.resolve() if args.retain_rows else Path(temporary)/'rows.jsonl'
        subprocess.run(['lean', '--run', 'Corpus.lean', str(raw), str(args.modulus)], cwd=DSL,
                       env=env, check=True)
        result = summarize(raw, args.mathlib)
    args.report.write_text(json.dumps(result, indent=2, sort_keys=True, ensure_ascii=False)+'\n')
    counts = result['counts']
    if counts['failed'] or counts['namedFound'] != counts['namedExpected'] or not all(
            result['hand_checked_formulation_tests'].values()):
        raise SystemExit('Completed with failed or missing cases; see report')


if __name__ == '__main__':
    main()
