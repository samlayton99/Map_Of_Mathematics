import sys
import unittest
from pathlib import Path
from xml.etree import ElementTree as ET

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from visualizer.dag import render


class DiagramTests(unittest.TestCase):
    def test_svg_preserves_distinct_nodes_and_parallel_relations(self):
        def node(key, side):
            return dict(id=key, tag='BIND', side=side, math='x : Nat',
                        dsl='bind x : Nat;', role='input')
        graph = dict(title='A < B & C', nodes=[node('H1', 'context'), node('T1', 'target')],
                     edges=[dict(source='H1', target='T1', kind=k, label='x')
                            for k in ('scope', 'reference')])
        root = ET.fromstring(render(graph, '.svg'))
        groups = lambda cls: root.findall(f'.//{{*}}g[@class="{cls}"]')
        self.assertEqual({n.attrib['id'] for n in groups('node')}, {'H1', 'T1'})
        self.assertEqual(len(groups('cluster')), 2)
        self.assertEqual(len(groups('edge')), 2)
        self.assertEqual(sum('stroke-dasharray' in e.find('.//{*}path').attrib
                             for e in groups('edge')), 1)
        self.assertIn('A < B & C', ''.join(root.itertext()))
        for n in groups('node'):
            self.assertIn('bind x : Nat;', ''.join(n.itertext()))
            self.assertIn(r'\mathbb{N}', n.find('.//{*}a').get('{http://www.w3.org/1999/xlink}title'))

    def test_empty_context_is_named_and_has_no_dependency_edges(self):
        graph = dict(title='True', nodes=[
            dict(id='T1', tag='COMP', side='target', math='True', dsl='assert True', role='true')
        ], edges=[])
        dot = render(graph, '.dot')
        self.assertIn('cluster_context', dot)
        self.assertIn('empty_context', dot)
        self.assertNotIn(' -> ', dot)
