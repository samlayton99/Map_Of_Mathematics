"""Draw a theorem's typed clause graph using Graphviz's layered dot layout."""
from graphlib import TopologicalSorter
import html
import json
import os
from pathlib import Path
import shutil
import subprocess
import textwrap
import xml.etree.ElementTree as ET

from .notation import render_math

# Foreground, border, fill. The label carries the type as well as the color.
COLORS = {
    "BIND": ("#12605b", "#589d91", "#e1f4ec"),
    "DEF": ("#633e83", "#a186bb", "#f1e9fa"),
    "ASSERT": ("#7c451a", "#ce9d63", "#fff1da"),
    "COMP": ("#2b5085", "#7798c0", "#e6effc"),
}
SIDES = (("context", "Context"), ("target", "Target"))


def quoted(value):
    return json.dumps(value, ensure_ascii=False)


def math_label(source):
    """Translate our safe MathML token tree to the typesetting supported by dot."""
    tex, markup = render_math(source)
    row = ET.fromstring(markup).find('./{*}semantics/{*}mrow')

    def inline(el):
        tag = el.tag.rsplit('}', 1)[-1]
        if tag == 'mspace':
            return ' '
        if tag in ('msub', 'msup'):
            script = 'SUB' if tag == 'msub' else 'SUP'
            return inline(el[0]) + f'<{script}>' + inline(el[1]) + f'</{script}>'
        if list(el):
            return ''.join(map(inline, el))
        glyph = html.escape(el.text or '')
        if tag == 'mi' and el.get('mathvariant') != 'normal':
            return '<I>' + glyph + '</I>'
        if tag == 'mo' and glyph not in ('(', ')', '[', ']', '{', '}', ',', '.'):
            return ' ' + glyph + ' '
        return glyph

    return tex, inline(row).strip()


def text_lines(text, width):
    # Wrap long declarations before Graphviz measures their nodes.
    return [part for line in text.splitlines() for part in
            (textwrap.wrap(line, width=width, break_on_hyphens=False) or [''])] or ['']


def node_line(n):
    fg, border, fill = COLORS[n['tag']]
    math = '<BR/>'.join(math_label(line)[1] for line in text_lines(n['math'], 55))
    code = '<BR/>'.join(html.escape(line) for line in text_lines(n['dsl'], 62))
    label = (
        '<TABLE BORDER="0" CELLBORDER="0" CELLSPACING="0" CELLPADDING="2">'
        f'<TR><TD><FONT POINT-SIZE="9" COLOR="{fg}">{n["tag"]} &#183; {n["id"]}</FONT></TD></TR>'
        f'<TR><TD><FONT FACE="Georgia" POINT-SIZE="18">{math}</FONT></TD></TR>'
        f'<TR><TD><FONT FACE="Courier" POINT-SIZE="10">{code}</FONT></TD></TR></TABLE>'
    )
    tex, _ = render_math(n['math'])
    tip = f"{n['id']} · {n['role']}\n{tex}\n{n.get('fullDsl', n['dsl'])}"
    return (f'{quoted(n["id"])} [id={quoted(n["id"])}, label=<{label}>, '
            f'tooltip={quoted(tip)}, color="{border}", fillcolor="{fill}"];')


def rank_direction(graph):
    # Wide dependency layers read better stacked vertically with arrows going right.
    order = TopologicalSorter()
    for node in graph['nodes']:
        order.add(node['id'])
    for edge in graph['edges']:
        order.add(edge['target'], edge['source'])
    order.prepare()
    widths = []
    while order.is_active():
        layer = order.get_ready()
        widths.append(len(layer))
        order.done(*layer)
    return "LR" if max(widths, default=0) >= max(5, len(widths)) else "TB"


def to_dot(graph):
    title = html.escape(graph['title'])
    lines = [
        'digraph Theorem {',
        f'graph [rankdir={rank_direction(graph)}, newrank=true, splines=spline, nodesep=0.38, ranksep=0.62, '
        'pad=0.22, bgcolor="white", outputorder=edgesfirst, fontname="Helvetica", '
        f'labelloc=t, label=<<FONT FACE="Georgia" POINT-SIZE="24">{title}</FONT>>];',
        'node [shape=ellipse, style=filled, margin="0.04,0.03", penwidth=1.25, '
        'fontname="Helvetica", fontcolor="#192c39"];',
        'edge [arrowhead=normal, arrowsize=0.72, penwidth=1.35];',
    ]
    for side, label in SIDES:
        lines.extend([f'subgraph cluster_{side} {{',
                      f'graph [label="{label}", labeljust=l, labelloc=t, fontsize=15, '
                      'fontcolor="#415568", style="rounded", color="#c7d1d8", margin=16];'])
        side_nodes = [n for n in graph['nodes'] if n['side'] == side]
        lines.extend(node_line(n) for n in side_nodes)
        if not side_nodes:
            lines.append(f'empty_{side} [shape=plaintext, style="", label="∅", tooltip="Empty {side}"];')
        lines.append('}')
    for i, e in enumerate(graph['edges']):
        scope = e['kind'] == 'scope'
        color = '#344f68' if scope else '#7f7466'
        tip = f"{e['kind']}: {e['source']} → {e['target']} ({e['label']})"
        lines.append(f'{quoted(e["source"])} -> {quoted(e["target"])} '
                     f'[id="edge{i}", style={"solid" if scope else "dashed"}, '
                     f'color="{color}", weight={5 if scope else 1}, tooltip={quoted(tip)}];')
    lines.append('}')
    return '\n'.join(lines) + '\n'


def svg(dot):
    program = shutil.which('dot')
    if program:
        return subprocess.check_output([program, '-Tsvg'], input=dot, text=True)
    # Viz.js is the same Graphviz engine compiled to WebAssembly. Also works on
    # hosts with Node and @viz-js/viz but without a native Graphviz installation.
    env = dict(os.environ)
    bundled = (Path.home() / '.cache/codex-runtimes/codex-primary-runtime'
               / 'dependencies/node/node_modules')
    env['NODE_PATH'] = os.pathsep.join(filter(None, [env.get('NODE_PATH'), str(bundled)]))
    if not shutil.which('node') or subprocess.run(
            ['node', '-e', 'require.resolve("@viz-js/viz")'], env=env,
            cwd=Path(__file__).parent, capture_output=True).returncode:
        raise ValueError('Install Graphviz (dot) or Node with @viz-js/viz to render the diagram.')
    js = ('const src=require("fs").readFileSync(0,"utf8");'
          'require("@viz-js/viz").instance().then(v=>{'
          'process.stdout.write(v.renderString(src,{engine:"dot",format:"svg"}));'
          '}).catch(e=>{console.error(e);process.exitCode=1})')
    return subprocess.check_output(['node', '-e', js], cwd=Path(__file__).parent,
                                   env=env, input=dot, text=True)


def render(graph, suffix):
    source = to_dot(graph)
    if suffix == '.dot':
        return source
    drawing = svg(source)
    if suffix == '.html':
        return ('<!doctype html><meta charset="utf-8"><title>' + html.escape(graph['title'])
                + '</title>' + drawing[drawing.index('<svg'):])
    return drawing
