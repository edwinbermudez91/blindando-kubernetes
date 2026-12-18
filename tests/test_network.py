"""Prueba la interpretación de resultados sin simular el funcionamiento del CNI."""
import os
import subprocess
import tempfile
import unittest
from pathlib import Path


class NetworkChecks(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.env = dict(os.environ, PATH=f'{tmp.name}:{os.environ["PATH"]}')
        for name, text in {
            'kubectl': '''case "$1" in
  config|rollout) exit 0 ;;
  get) echo 10.0.0.1 ;;
  --request-timeout=*)
    case "$5" in
      deployment/frontend) export RESULT=$FRONTEND ;;
      pod/attacker) export RESULT=$ATTACKER ;;
      *) exit 2 ;;
    esac
    shift 6
    exec "$@" ;;
  *) exit 2 ;;
esac''',
            'curl': '''if [ "$RESULT" = 0 ]; then echo 'Hello from backend'; fi
exit "$RESULT"''',
        }.items():
            path = Path(tmp.name) / name
            path.write_text('#!/bin/sh\n' + text + '\n')
            path.chmod(0o700)

    def check_stage(self, stage, frontend, attacker, expected):
        result = subprocess.run(['05-network-policies/check-access.sh', stage],
                                env=dict(self.env, FRONTEND=str(frontend), ATTACKER=str(attacker)),
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, expected, result.stderr)

    def test_three_stages(self):
        self.check_stage('inicial', 0, 0, 0)
        self.check_stage('aislado', 28, 28, 0)
        self.check_stage('final', 0, 28, 0)

    def test_unrestricted_cni(self):
        self.check_stage('final', 0, 0, 1)

    def test_unrelated_error(self):
        self.check_stage('final', 0, 7, 1)
