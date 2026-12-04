#!/usr/bin/env python3
"""Compile a theorem with Lean and print its two-sided clause graph as a layered Graphviz diagram."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

from visualizer.dag import render

ROOT = Path(__file__).resolve().parent


def lean_name(value):
    # A qualified declaration or module name. Quoted components handle punctuation.
    component = r"(?:[^\W\d][\w'₀-₉]*|«[^«»\r\n]+»)"
    if not re.fullmatch(rf"{component}(?:\.{component})*", value):
        raise argparse.ArgumentTypeError(f"invalid Lean name: {value}")
    return value


def lean_path(project):
    return subprocess.check_output(["lake", "env", "printenv", "LEAN_PATH"],
                                   cwd=project, text=True).strip()


def export(args, scratch):
    subprocess.run(["lake", "build", "Visual"], cwd=ROOT, check=True)
    paths = [str(scratch), lean_path(ROOT)]
    imports = ["Visual", *args.imports]
    if args.mathlib:
        mathlib = ROOT.parents[1] / "map/corpusenv/mathlib"
        if not (mathlib / ".lake/build/lib/lean/Mathlib.olean").is_file():
            raise ValueError(f"compiled mathlib missing in {mathlib}")
        paths.append(lean_path(mathlib))
        imports.append("Mathlib")
    env = dict(os.environ, LEAN_PATH=os.pathsep.join(paths))
    if args.file:
        source = args.file.resolve(strict=True)
        if source.suffix != ".lean":
            raise ValueError("--file expects a .lean module")
        module = lean_name(source.stem)
        subprocess.run(["lean", "-R", str(source.parent), "-o",
                        str(scratch / (source.stem + ".olean")), str(source)],
                       cwd=ROOT, env=env, check=True)
        imports.append(module)

    destination = json.dumps(str(scratch / "graph.json"), ensure_ascii=False)
    body = [f"import {name}" for name in dict.fromkeys(imports)]
    if args.decl:
        body.append(f"#export_statement_graph {args.decl} to {destination}")
    elif args.dsl:
        body.extend([f"math_statement enteredStatement {args.dsl}",
                     f"#export_statement_graph enteredStatement to {destination}"])
    else:
        body.append(f"#export_statement_term ({args.term}) to {destination}")
    driver = scratch / "GraphDriver.lean"
    driver.write_text("\n".join(body) + "\n")
    subprocess.run(["lean", str(driver)], cwd=ROOT, env=env, check=True)
    graph = json.loads((scratch / "graph.json").read_text())
    if args.title or not args.decl:
        graph["title"] = args.title or "Theorem statement"
    return graph


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--term", help="closed Lean proposition")
    source.add_argument("--dsl", help="authored DSL: requires { … } results { … }")
    source.add_argument("--decl", type=lean_name, help="name of a Lean theorem or DSL declaration")
    parser.add_argument("--file", type=Path, help="local Lean file defining the named declaration")
    parser.add_argument("--import", dest="imports", action="append", default=[],
                        type=lean_name, metavar="MODULE", help="additional compiled Lean module")
    parser.add_argument("--mathlib", action="store_true", help="use the map's pinned mathlib")
    parser.add_argument("--title", help="diagram title")
    parser.add_argument("-o", "--output", required=True, type=Path, help="output .svg, .dot, or .html path")
    args = parser.parse_args()
    if args.file and not args.decl:
        parser.error("--file requires --decl")
    if args.output.suffix.lower() not in {".svg", ".dot", ".html"}:
        parser.error("output must end in .svg, .dot, or .html")
    try:
        with tempfile.TemporaryDirectory(prefix="theorem-graph-") as tmp:
            graph = export(args, Path(tmp))
            drawing = render(graph, args.output.suffix.lower())
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(drawing)
    except (ValueError, OSError, argparse.ArgumentTypeError, subprocess.CalledProcessError) as exc:
        parser.exit(1, f"Graph generation failed: {exc}\n")
    print(f"{args.output.resolve()} ({len(graph['nodes'])} clauses, {len(graph['edges'])} edges)")


if __name__ == "__main__":
    main()
