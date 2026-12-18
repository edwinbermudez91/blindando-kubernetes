import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path


class Guards(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        shutil.copytree('scripts', self.root / 'scripts')
        self.env = dict(os.environ, PATH=f'{self.root}:{os.environ["PATH"]}', PROFILE='kind')
        self.state = self.root / '.lab/kind'
        self.state.mkdir(parents=True)
        for filename, value in [('name', 'blindando-123456abcd'), ('node', 'own'), ('uid', 'own'), ('config', 'example')]:
            (self.state / filename).write_text(value)
        for tool in ('docker', 'kubectl', 'kind'):
            path = self.root / tool
            path.write_text('''#!/bin/sh
echo "$@" >> calls
case "$1" in
  config) echo "$TEST_CONTEXT" ;;
  get|inspect|--request-timeout=*) echo foreign ;;
  *) exit 42 ;;
esac
''')
            path.chmod(0o700)

    def blocked(self, *args):
        result = subprocess.run(args, cwd=self.root, env=self.env, capture_output=True, text=True)
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertNotRegex((self.root / 'calls').read_text(), r'delete|apply|create|uninstall')

    def test_wrong_context(self):
        self.env['TEST_CONTEXT'] = 'production'
        self.blocked('scripts/setup.sh', 'bootstrap')

    def test_changed_uid(self):
        self.env['TEST_CONTEXT'] = 'kind-blindando-123456abcd'
        self.blocked('scripts/setup.sh', 'bootstrap')

    def test_replaced_node(self):
        self.env['TEST_CONTEXT'] = 'kind-blindando-123456abcd'
        self.blocked('scripts/setup.sh', 'down')
