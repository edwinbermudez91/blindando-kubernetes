"""Contratos entre las cargas base y los controles de los proyectos."""
from pathlib import Path
import re
import subprocess
import unittest

import yaml


def load(path):
    return yaml.safe_load(Path(path).read_text())


class Proyectos(unittest.TestCase):
    def test_guias(self):
        for path in Path('proyectos').rglob('*.md'):
            for block in re.findall(r'^```bash\n(.*?)^```', path.read_text(), re.M | re.S):
                with self.subTest(guide=path):
                    subprocess.run(['bash', '-n'], input=block, text=True, check=True)

    def test_identidad(self):
        role, binding = yaml.safe_load_all(Path('proyectos/p1/acceso.yaml').read_text())
        account = load('12-projected-tokens/cuenta.yaml')['metadata']['name']
        self.assertEqual(binding['subjects'], [
            {'kind': 'ServiceAccount', 'name': account, 'namespace': 'proyecto-p1'}])
        self.assertEqual(binding['roleRef']['name'], role['metadata']['name'])
        self.assertEqual(role['rules'], [{'apiGroups': [''], 'resources': ['pods'], 'verbs': ['list']}])

    def test_red(self):
        api, config = yaml.safe_load_all(Path('proyectos/p2/api.yaml').read_text())
        policy = load('proyectos/p2/red.yaml')['spec']
        self.assertEqual(policy['podSelector']['matchLabels'], api['metadata']['labels'])
        rule, = policy['ingress']
        self.assertEqual(rule['from'], [{'podSelector': {'matchLabels': {'acceso': 'autorizado'}}}])
        probe = api['spec']['containers'][0]['readinessProbe']['httpGet']
        self.assertEqual(rule['ports'], [{'protocol': 'TCP', 'port': probe['port']}])
        self.assertEqual(api['spec']['volumes'][0]['configMap']['name'], config['metadata']['name'])
        self.assertEqual(config['data']['index.html'], 'pedido-42')

    def test_capacidad(self):
        limits, quota = yaml.safe_load_all(Path('11-resource-quotas/limites.yaml').read_text())
        replicas = load('13-disruption-budget/carga.yaml')['spec']['replicas']
        cpu = limits['spec']['limits'][0]['defaultRequest']['cpu']
        self.assertEqual(f'{replicas * int(cpu[:-1])}m', quota['spec']['hard']['requests.cpu'])
        for path in ('10-pod-security/carga.yaml', '13-disruption-budget/carga.yaml'):
            spec = load(path)['spec']
            self.assertNotIn('resources', spec.get('template', {}).get('spec', spec)['containers'][0])
