"""Ensayos del CLI con binarios aislados. No sustituye a las pruebas en Kind."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

import yaml


class Dispatch(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        for folder in [Path("scripts"), Path("proyectos"), *Path(".").glob("[01][0-9]-*")]:
            shutil.copytree(folder, self.root / folder.name, ignore=shutil.ignore_patterns('sealed-*.yaml'))
        shutil.copy('Makefile', self.root)
        self.env = dict(os.environ, PATH=f'{self.root}:{os.environ["PATH"]}', PROFILE='kind')
        state = self.root / '.lab/kind'
        state.mkdir(parents=True)
        for file, value in [('name', 'blindando-0123456789'), ('node', 'node'), ('uid', 'uid'), ('config', 'private')]:
            (state / file).write_text(value)
        for tool in ('kubectl', 'helm', 'kind', 'docker', 'kubeseal', 'sleep'):
            exe = self.root / tool
            exe.write_text("""#!/bin/bash
set -eu
state=$(dirname "$KUBECONFIG")
[[ $state == "$TEST_ROOT/.lab/kind" || $state == "$TEST_ROOT/.lab/encryption" ]] || exit 41
echo "${0##*/} $*" >> "$TEST_ROOT/log"
case "${0##*/}" in
  kind) [[ "$1" == create ]] && echo private > "$KUBECONFIG"; exit 0 ;;
  docker) [[ "$1" == inspect ]] && echo node; exit 0 ;;
  helm|kubeseal|sleep) exit 0 ;;
esac
for ((i=1; i<=$#; i++)); do
  if [[ ${!i} == -f ]]; then
    j=$((i+1)); path=${!j}
    [[ $path == - || -e $path ]] || exit 42
  fi
done
case "$*" in
  'config current-context') echo "kind-$(cat "$state/name")" ;;
  'create -f - -o '*) grep -q 'name: proyecto-p' || exit 42; echo uid ;;
  'get ns proyecto-'*) echo uid ;;
  'auth can-i list pods -n proyecto-p1 '*)
    if [[ -e $state/revoked ]]; then echo no; exit 1; fi
    echo yes ;;
  '-n proyecto-p1 delete rolebinding consulta') touch "$state/revoked" ;;
  '-n proyecto-p1 apply -f proyectos/p1/acceso.yaml') rm -f "$state/revoked" ;;
  '-n proyecto-p2 get pod api '*) echo 10.10.0.2 ;;
  '-n proyecto-p2 label pod cliente acceso-') echo bloqueado > "$state/http" ;;
  '-n proyecto-p2 label pod cliente acceso=autorizado'*) echo permitido > "$state/http" ;;
  '-n proyecto-p2 exec cliente '*)
    if [[ -e $state/fail && $(cat "$state/http") == bloqueado ]]; then exit 23; fi
    cat "$state/http" ;;
  '-n proyecto-p3 scale deploy/web --replicas=1') touch "$state/free" ;;
  '-n proyecto-p3 scale deploy/web --replicas=2') rm -f "$state/free" ;;
  '-n proyecto-p3 create --dry-run=server '*)
    if [[ ! -e $state/free ]]; then echo 'exceeded quota: equipo'; exit 1; fi ;;
  'create -f namespace.yaml '*|'get ns lab-'*) echo uid ;;
  *'create --dry-run=server -f rechazado.yaml') echo 'violates PodSecurity'; exit 1 ;;
  *'create --dry-run=server -f exceso.yaml') echo 'exceeded quota: equipo'; exit 1 ;;
  '-n lab-11 get pod cliente '*) echo 100m ;;
  '-n lab-12 get pod cliente '*) cat carga.yaml | python3 -c 'import yaml,json,sys; print(json.dumps(yaml.safe_load(sys.stdin)))' ;;
  *'get ns kube-system'*) echo uid ;;
  *'get service backend-svc'*) echo 10.0.0.1 ;;
  *'apply -f backend-deny-all.yaml'*) echo deny > "$state/net" ;;
  *'apply -f backend-allow-frontend.yaml'*) echo allow > "$state/net" ;;
  *'exec -n security-lab '*)
    rule=$(cat "$state/net" 2>/dev/null || echo initial)
    if [[ $rule == deny || ( $rule == allow && $5 == pod/attacker ) ]]; then
      echo bloqueado
    else
      echo permitido
    fi ;;
  *'get httproute '*) echo '{"status":{"parents":[{"conditions":[{"type":"Accepted","status":"True"},{"type":"ResolvedRefs","status":"True"}]}]}}' ;;
  *'logs job/'*) echo 'Summary total' ;;
  *'get vulnerabilityreports'*|*'get configauditreports'*) echo 'report/demo-secure-123-demo' ;;
  *'auth can-i list pods -n security-lab'*) echo yes ;;
  *'auth can-i'*) echo no; exit 1 ;;
  *'get pod automount-test'*) echo '{"spec":{"automountServiceAccountToken":false}}' ;;
  *'logs -n falco'*) echo 'ALERTA CRITICA crypto-miner' ;;
  *'get secret prueba-08'*) echo '{"data":{"valor":"ZWplbXBsby0wOA=="}}' ;;
  *'etcdctl '*) echo 'k8s:enc:aescbc:v1:key1:ciphertext' ;;
  *'proxy/api/v1/targets'*) echo '{"data":{"activeTargets":[{"health":"up","labels":{"namespace":"trivy-system","service":"trivy-operator"}}]}}' ;;
esac
""")
            exe.chmod(0o700)
        self.env['TEST_ROOT'] = str(self.root)

    def make(self, goal, success=True):
        result = subprocess.run(['make', goal], cwd=self.root, env=self.env,
                                capture_output=True, text=True, timeout=30)
        self.assertEqual(result.returncode == 0, success, goal + result.stdout + result.stderr)

    def test_cycle(self):
        self.make('clean-01', False)
        for n in range(1, 14):
            lab = f'{n:02}'
            with self.subTest(lab=lab):
                self.make('lab-' + lab)
                self.make('test-' + lab)
                if n == 8:
                    directory = self.root / '.lab/encryption'
                    config = yaml.safe_load((directory / 'enc.yaml').read_text())
                    self.assertEqual(config['resources'][0]['providers'][1], {'identity': {}})
                    self.assertEqual((directory / 'enc.yaml').stat().st_mode & 0o077, 0)
                if n == 9:
                    self.make('clean-03', False)
                if n != 3:
                    self.make('clean-' + lab)
        self.make('clean-03')
        self.assertFalse((self.root / '.lab/encryption/enc.yaml').exists())
        deletions = [line for line in (self.root / 'log').read_text().splitlines()
                     if 'delete namespace' in line]
        self.assertEqual(deletions, [f'kubectl delete namespace lab-{n} --ignore-not-found --timeout=5m'
                                     for n in range(10, 14)])

    def test_replaced_namespace(self):
        self.make('lab-10')
        marker = self.root / '.lab/kind/blindando-0123456789-10'
        marker.write_text('previous-uid')
        self.make('clean-10', False)
        self.assertNotIn('delete namespace', (self.root / 'log').read_text())

    def test_projects(self):
        self.make('proyectos')
        calls = (self.root / 'log').read_text()
        for n in range(1, 4):
            self.assertEqual(calls.count(f'delete ns proyecto-p{n} '), 1)
        self.assertNotIn('delete ns security-lab', calls)

    def test_project_failure_restores_access(self):
        self.make('proyecto-p2')
        state = self.root / '.lab/kind'
        (state / 'fail').touch()
        self.make('test-p2', False)
        self.assertEqual((state / 'http').read_text().strip(), 'permitido')
        (state / 'blindando-0123456789-p2').write_text('foreign')
        self.make('clean-p2', False)
        self.assertNotIn('delete ns proyecto-p2', (self.root / 'log').read_text())
