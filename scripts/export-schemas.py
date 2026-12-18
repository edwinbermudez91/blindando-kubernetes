"""Extrae los esquemas de los CRD utilizados, sin guardar los Secrets renderizados."""
import json
import re
import sys
from pathlib import Path

import yaml

class SchemaLoader(getattr(yaml, 'CSafeLoader', yaml.SafeLoader)):
    pass


# Las listas de operadores de Prometheus contienen el escalar '='.
SchemaLoader.add_constructor('tag:yaml.org,2002:value', SchemaLoader.construct_scalar)
output = Path(sys.argv[1])
kinds = {'Gateway', 'GatewayClass', 'EnvoyProxy', 'HTTPRoute', 'ServiceMonitor', 'ClusterPolicy', 'SealedSecret', 'PrometheusRule'}
for block in re.split(r'^---\s*$', sys.stdin.read(), flags=re.MULTILINE):
    if not re.search(r'^kind: CustomResourceDefinition\s*$', block, re.MULTILINE):
        continue
    spec = yaml.load(block, Loader=SchemaLoader)['spec']
    kind = spec['names']['kind']
    if kind not in kinds:
        continue
    for version in spec['versions']:
        if not version['served']:
            continue
        name = version['name']
        if not re.fullmatch(r'v[0-9a-z]+', name):
            sys.exit('Versión de CRD inesperada')
        schema = version['schema']['openAPIV3Schema']
        (output / f'{kind.lower()}-{name}.json').write_text(json.dumps(schema))
