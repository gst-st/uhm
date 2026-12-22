"""An accepted subgraph is insufficient when a requested root is missing."""
import json
from pathlib import Path
import tempfile
import unittest

from audit_lean import require_export_roots


class ExportInventory(unittest.TestCase):
    def check(self, roots, *declarations):
        names = [
            {'in': 1, 'str': {'pre': 0, 'str': 'Example'}},
            {'in': 2, 'str': {'pre': 1, 'str': 'law'}},
            {'in': 3, 'str': {'pre': 1, 'str': 'verdict'}},
        ]
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / 'proofs.ndjson'
            path.write_text(''.join(json.dumps(row) + '\n' for row in [*names, *declarations]))
            require_export_roots(path, roots)

    def test_name_or_reference_cannot_stand_in_for_definition(self):
        roots = ['Example.law', 'Example.verdict']
        proof = {'thm': {'name': 2}}
        with self.assertRaisesRegex(RuntimeError, r'Example\.verdict'):
            self.check(roots, proof, {'const': {'name': 3, 'us': []}, 'ie': 1})
        self.check(roots, proof, {'def': {'name': 3}})

    def test_inductive_members_are_declarations(self):
        self.check(['Example', 'Example.law', 'Example.verdict'],
                   {'inductive': {'types': [{'name': 1}], 'ctors': [{'name': 2}],
                                  'recs': [{'name': 3}]}})

    def test_dotted_atom_is_not_a_namespace(self):
        with self.assertRaisesRegex(RuntimeError, r'Example\.law'):
            self.check(['Example.law'], {'in': 4, 'str': {'pre': 0, 'str': 'Example.law'}},
                       {'thm': {'name': 4}})

    def test_empty_inventory_fails(self):
        with self.assertRaises(ValueError):
            self.check([])
