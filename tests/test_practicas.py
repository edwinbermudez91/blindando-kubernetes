"""Pruebas locales de las nueve ampliaciones, sin usar el contexto del usuario."""
import base64
import json
import os
from pathlib import Path
import runpy
import ssl
import subprocess
import tempfile
import unittest

import yaml


def practice(number):
    directory, = Path('.').glob(f'{number:02}-*/practica')
    return directory


def resources(number, filename):
    return list(yaml.safe_load_all((practice(number) / filename).read_text()))


class PracticalExercises(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)
        self.env = dict(os.environ, PATH=f'{tmp.name}:{os.environ["PATH"]}', TEMP_LAB=tmp.name)

    def stub(self, name, script):
        path = self.tmp / name
        path.write_text('#!/bin/sh\nset -eu\n' + script)
        path.chmod(0o700)

    def execute(self, number, *args, success=True, **variables):
        result = subprocess.run(args, cwd=practice(number), capture_output=True, text=True,
                                timeout=15, env=dict(self.env, **variables))
        self.assertEqual(result.returncode == 0, success, result.stdout + result.stderr)
        return result.stdout

    def test_01_certificate_and_listeners(self):
        dest = self.tmp / 'tls'
        self.execute(1, './certificado.sh', dest)
        self.assertEqual((dest/'tls.key').stat().st_mode & 0o077, 0)
        ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        ctx.load_cert_chain(dest/'tls.crt', dest/'tls.key')
        gw, redirect, app, denied = resources(1, 'https.yaml')
        http, tls = gw['spec']['listeners']
        text = self.execute(1, 'openssl', 'x509', '-noout', '-text', '-in', dest/'tls.crt')
        self.assertIn('DNS:' + tls['hostname'], text)
        self.assertEqual(http['name'], redirect['spec']['parentRefs'][0]['sectionName'])
        self.assertEqual(redirect['spec']['rules'][0]['filters'][0]['requestRedirect']['statusCode'], 301)
        allowed = tls['allowedRoutes']['namespaces']['selector']['matchLabels']['kubernetes.io/metadata.name']
        self.assertEqual(allowed, app['metadata']['namespace'])
        self.assertNotEqual(allowed, denied['metadata']['namespace'])

    def test_02_coverage(self):
        result = self.execute(2, 'python3', 'comparar.py', 'antes.txt', 'despues.txt')
        for outcome in ('corregido', 'nuevo fallo', 'revisión manual', 'cobertura distinta'):
            self.assertEqual(result.count(outcome), 1)
        duplicate = self.tmp/'duplicate'
        duplicate.write_text('[PASS] 1.2 A\n[FAIL] 1.2 B\n')
        self.execute(2, 'python3', 'comparar.py', duplicate, 'antes.txt', success=False)

    def test_03_packages_and_binding(self):
        paths = [self.tmp / name for name in ('base', 'candidate')]
        for path, version in zip(paths, ('1', '2')):
            path.write_text(json.dumps({'bomFormat': 'CycloneDX', 'components': [
                {'type': 'library', 'name': 'app', 'version': version}]}))
        result = self.execute(3, 'python3', 'inventario.py', *paths)
        self.assertIn('- app@1', result)
        self.assertIn('+ app@2', result)
        policy, binding = resources(3, 'admision.yaml')
        self.assertEqual(binding['spec']['policyName'], policy['metadata']['name'])
        self.assertEqual(binding['spec']['validationActions'], ['Warn', 'Audit'])
        self.assertEqual(binding['spec']['matchResources']['objectSelector']['matchLabels'], {'ejercicio': 'registros-03'})

    def test_04_rbac_and_unexpected_permission(self):
        account, role, binding = resources(4, 'equipo.yaml')
        self.assertEqual(role['rules'][0]['resources'], ['events'])
        self.assertEqual(binding['subjects'][0]['name'], account['metadata']['name'])
        self.stub('kubectl', """case "$*" in
  'get sa '*) exit 0 ;;
  *'list pods -n security-lab '*:viewer|*'list events -n security-lab '*:auditor-eventos) echo yes ;;
  *) if [ "$LEAK" = 1 ]; then echo yes; else echo no; exit 1; fi ;;
esac""")
        self.assertEqual(self.execute(4, './matriz.sh', LEAK='0').count('esperado'), 12)
        self.execute(4, './matriz.sh', LEAK='1', success=False)

    def test_05_dns_and_cross_namespace(self):
        dns, backend = resources(5, 'salida.yaml')[0]['spec']['egress']
        self.assertEqual({(p['protocol'], p['port']) for p in dns['ports']}, {('TCP', 53), ('UDP', 53)})
        self.assertEqual(backend['ports'][0]['port'], 8080)
        target, = resources(5, 'excepcion.yaml')[0]['spec']['egress'][0]['to']
        pod, svc = resources(5, 'destino.yaml')
        self.assertEqual(target['podSelector']['matchLabels'], svc['spec']['selector'])
        self.assertEqual(target['namespaceSelector']['matchLabels']['kubernetes.io/metadata.name'], pod['metadata']['namespace'])
        self.stub('kubectl', """case "$*" in
  wait*) exit 0 ;;
  get*) echo 10.1.1.2 ;;
  *'-- curl '*eco.destino-lab05) [ "$RESULT" != unavailable ] || exit 7; echo destino-05 ;;
  *'-- curl '*backend-svc) echo 'Hello from backend' ;;
  *'-- sh -c '*) shift 6; exec "$@" ;;
  *) exit 1 ;;
esac""")
        self.stub('sleep', 'exit 0')
        self.stub('curl', 'echo destino-05; exit "$RESULT"')
        self.execute(5, './comprobar.sh', 'inicial', RESULT='unavailable', success=False)
        self.execute(5, './comprobar.sh', 'inicial', RESULT='0')
        self.execute(5, './comprobar.sh', 'restringido', RESULT='28')
        self.execute(5, './comprobar.sh', 'restringido', RESULT='7', success=False)
        self.execute(5, './comprobar.sh', 'excepcion', RESULT='0')

    def test_06_simulator_only(self):
        summarize = runpy.run_path(str(practice(6)/'agrupar.py'))['summarize']
        self.assertEqual(summarize((practice(6)/'eventos.txt').read_text().splitlines()),
                         {('security-lab', 'crypto-miner-abc', 'xmrig'): 2})
        event = {'rule': 'Miner de Criptomonedas Detectado', 'output': 'ALERTA CRITICA:',
                 'output_fields': {'k8s.pod.name': 'crypto-miner-json', 'proc.name': 'bash',
                                   'k8s.ns.name': 'security-lab', 'proc.cmdline': 'dato privado'}}
        self.assertEqual(summarize([json.dumps(event), json.dumps(dict(event, rule='otra'))]),
                         {('security-lab', 'crypto-miner-json', 'bash'): 1})
        with self.assertRaises(ValueError):
            summarize(['ALERTA CRITICA: sin metadatos'])

    def test_07_revocation_requires_403(self):
        self.stub('kubectl', 'exec sh -es')
        self.stub('cat', 'echo jwt-ficticio')
        self.stub('bao', """case "$1" in
  write) echo token-ficticio ;;
  token) touch "$TEMP_LAB/revoked" ;;
  kv)
    if [ -f "$TEMP_LAB/revoked" ]; then echo "Code: $CODE" >&2; exit 2; fi
    echo confidencial ;;
esac""")
        for code in ('403', '503'):
            (self.tmp/'revoked').unlink(missing_ok=True)
            result = self.execute(7, './revocar.sh', CODE=code, success=code == '403')
            self.assertNotIn('confidencial', result)
            self.assertNotIn('token-ficticio', result)

    def test_08_key_order_and_permissions(self):
        cfg = (practice(8).parent/'enc.yaml.tpl').read_text()
        source = self.tmp/'initial'
        source.write_text(cfg.replace('<BASE_64_ENCODED_SECRET>', base64.b64encode(os.urandom(32)).decode()))
        dest = self.tmp/'output'
        self.execute(8, 'python3', 'rotacion.py', source, dest)
        stages = []
        for file in sorted(dest.iterdir()):
            self.assertEqual(file.stat().st_mode & 0o077, 0)
            cipher, fallback = yaml.safe_load(file.read_text())['resources'][0]['providers']
            self.assertEqual(fallback, {'identity': {}})
            stages.append(cipher['aescbc']['keys'])
        self.assertEqual(stages[0], stages[1][::-1])
        self.assertEqual(stages[1][0]['name'], 'key2')
        self.assertNotEqual(stages[0][0]['secret'], stages[1][0]['secret'])
        self.execute(8, 'python3', 'rotacion.py', source, dest, success=False)

    def test_09_dashboard_and_alert(self):
        rule = resources(9, 'alerta.yaml')[0]['spec']['groups'][0]['rules'][0]
        panels = json.loads((practice(9)/'dashboard.json').read_text())['panels']
        self.assertEqual(rule['for'], '2m')
        self.assertIn('or vector(0)', rule['expr'])
        self.assertEqual(len({p['id'] for p in panels}), 3)
        for panel in panels[:2]:
            self.assertIn('service="trivy-operator"', panel['targets'][0]['expr'])
