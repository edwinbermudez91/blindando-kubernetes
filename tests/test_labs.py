"""Contratos locales de los laboratorios. No requieren conexión con Kubernetes."""
import re
import subprocess
import unittest
from pathlib import Path

import yaml


def folder(number):
    path, = Path('.').glob(f'{number:02}-*')
    return path


def read(number, path):
    return (folder(number) / path).read_text(encoding='utf8')


def document(number, path):
    return yaml.safe_load(read(number, path))


def spec(number, path):
    return document(number, path)['spec']


class Labs(unittest.TestCase):
    def test_00_guides(self):
        for number in range(14):
            for path in folder(number).rglob('*.yaml'):
                if path.name.startswith('sealed-'):
                    continue
                with self.subTest(file=path):
                    list(yaml.safe_load_all(path.read_text()))
            for path in folder(number).rglob('README.md'):
                for block in re.findall(r'^`{3}bash\n(.*?)^`{3}', path.read_text(), re.M | re.S):
                    with self.subTest(guide=path):
                        subprocess.run(['bash', '-n'], input=block, text=True, check=True)

    def test_01_route(self):
        route = spec(1, 'manifests/03-httproute.yaml')
        _, app, service = yaml.safe_load_all(read(1, 'manifests/02-demo-app.yaml'))
        target = route['rules'][0]['backendRefs'][0]
        self.assertEqual(target['name'], service['metadata']['name'])
        self.assertEqual(target['port'], service['spec']['ports'][0]['port'])
        self.assertEqual(service['spec']['selector'], app['spec']['selector']['matchLabels'])

    def test_02_host_mounts(self):
        pod = spec(2, 'kube-bench-job.yaml')['template']['spec']
        mounts = pod['containers'][0]['volumeMounts']
        self.assertTrue(mounts and all(m['readOnly'] for m in mounts))
        self.assertEqual({v['name'] for v in pod['volumes']}, {m['name'] for m in mounts})

    def test_03_trivy(self):
        pod = spec(3, 'secure-deployment.yaml')['template']['spec']
        self.assertFalse(pod['automountServiceAccountToken'])
        self.assertTrue(pod['securityContext']['runAsNonRoot'])
        self.assertEqual(spec(3, 'image-policy.yaml')['validationFailureAction'], 'Audit')

    def test_04_permissions(self):
        role = document(4, 'ns-readonly-role.yaml')
        binding = document(4, 'ns-readonly-rolebinding.yaml')
        self.assertEqual(binding['roleRef']['name'], role['metadata']['name'])
        self.assertEqual(binding['subjects'][0]['name'], 'viewer')
        for rule in role['rules']:
            self.assertEqual(set(rule['verbs']), {'get', 'list', 'watch'})
        self.assertFalse(spec(4, 'pod-automount-test.yaml')['automountServiceAccountToken'])

    def test_05_isolation(self):
        deny = spec(5, 'backend-deny-all.yaml')
        allow = spec(5, 'backend-allow-frontend.yaml')
        service, _, backend, frontend = yaml.safe_load_all(read(5, 'frontend-backend.yaml'))
        self.assertFalse(deny.get('ingress'))
        self.assertEqual(deny['policyTypes'], ['Ingress'])
        self.assertEqual(deny['podSelector'], allow['podSelector'])
        self.assertEqual(allow['podSelector'], backend['spec']['selector'])
        rule, = allow['ingress']
        self.assertEqual(rule['from'], [{'podSelector': frontend['spec']['selector']}])
        self.assertEqual(rule['ports'], [{'protocol': 'TCP', 'port': service['spec']['ports'][0]['targetPort']}])

    def test_06_alert(self):
        rules = yaml.safe_load(document(6, 'falco-values.yaml')['customRules']['custom-miner-rules.yaml'])
        self.assertEqual(rules[-1]['priority'], 'CRITICAL')
        self.assertIn('stratum+tcp', rules[-1]['condition'])
        self.assertIn('stratum+tcp', read(6, 'miner-deploy.yaml'))

    def test_07_credentials(self):
        base = '01-sealed-secrets/manifests/strict/'
        raw = document(7, base + 'secret-raw.yaml')['metadata']
        for case in ('success', 'fail'):
            pod = document(7, base + 'pod-' + case + '.yaml')
            self.assertEqual(pod['metadata']['namespace'] == raw['namespace'], case == 'success')
            self.assertEqual(pod['spec']['containers'][0]['envFrom'][0]['secretRef']['name'], raw['name'])
        for name in ('01-api', '02-backend'):
            resources = yaml.safe_load_all(read(7, '02-openbao/manifests/' + name + '.yaml'))
            tpl = next(o for o in resources if o['kind'] == 'Deployment')['spec']['template']
            app = name[3:]
            self.assertEqual(tpl['spec']['serviceAccountName'], app + '-sa')
            self.assertEqual(tpl['metadata']['annotations']['vault.hashicorp.com/agent-inject-secret-config'], 'secret/data/app/' + app)

    def test_08_providers(self):
        config = yaml.safe_load(read(8, 'README.md').split('```yaml\n')[1].split('```')[0])
        self.assertEqual(config, document(8, 'enc.yaml.tpl'))
        resource, = config['resources']
        self.assertEqual(resource['resources'], ['secrets'])
        cipher, fallback = resource['providers']
        self.assertEqual(cipher['aescbc']['keys'][0]['name'], 'key1')
        self.assertEqual(fallback, {'identity': {}})

    def test_09_metrics(self):
        monitor = spec(9, 'trivy-servicemonitor.yaml')
        self.assertEqual(monitor['selector']['matchLabels']['app.kubernetes.io/name'], 'trivy-operator')
        self.assertEqual(monitor['endpoints'][0]['port'], 'metrics')
        self.assertNotIn('adminPassword', document(9, 'values-prometheus.yaml')['grafana'])

    def test_10_restricted(self):
        labels = document(10, 'namespace.yaml')['metadata']['labels']
        self.assertEqual(labels['pod-security.kubernetes.io/enforce'], 'restricted')
        pod = spec(10, 'carga.yaml')
        context = pod['containers'][0]['securityContext']
        self.assertFalse(context['allowPrivilegeEscalation'])
        context['allowPrivilegeEscalation'] = True
        self.assertEqual(pod, spec(10, 'rechazado.yaml'))

    def test_11_budget(self):
        limits, quota = yaml.safe_load_all(read(11, 'limites.yaml'))
        default = limits['spec']['limits'][0]['defaultRequest']['cpu']
        extra = spec(11, 'exceso.yaml')['containers'][0]['resources']['requests']['cpu']
        hard = quota['spec']['hard']['requests.cpu']
        self.assertEqual((default, extra, hard), ('50m', '80m', '100m'))
        self.assertNotIn('resources', spec(11, 'carga.yaml')['containers'][0])

    def test_12_projection(self):
        pod = spec(12, 'carga.yaml')
        account = document(12, 'cuenta.yaml')
        self.assertEqual(pod['serviceAccountName'], account['metadata']['name'])
        for obj in (pod, account):
            self.assertIs(obj['automountServiceAccountToken'], False)
        mount, = pod['containers'][0]['volumeMounts']
        self.assertTrue(mount['readOnly'])
        self.assertEqual(mount['name'], pod['volumes'][0]['name'])

    def test_13_availability(self):
        workload = spec(13, 'carga.yaml')
        budget = spec(13, 'presupuesto.yaml')
        self.assertEqual(workload['template']['metadata']['labels'], budget['selector']['matchLabels'])
        self.assertEqual(workload['replicas'] - budget['minAvailable'], 1)
