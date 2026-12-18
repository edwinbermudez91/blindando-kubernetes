"""Agrupa eventos del simulador sin guardar argumentos ni credenciales."""
from collections import Counter
import json
import re
import sys

FIELDS = re.compile(r'\bpod=(\S+) namespaces=(\S+) proc=(\S+) comando=')


def summarize(lines):
    groups = Counter()
    for line in lines:
        if 'ALERTA CRITICA:' not in line:
            continue
        if line.lstrip().startswith('{'):
            alert = json.loads(line)
            if alert.get('rule') != 'Miner de Criptomonedas Detectado':
                continue
            fields = alert.get('output_fields', {})
            pod, namespace, proc = [fields.get(k) for k in ('k8s.pod.name', 'k8s.ns.name', 'proc.name')]
            if not all((pod, namespace, proc)):
                raise ValueError('Faltan campos de Kubernetes o del proceso en el evento de Falco.')
        else:
            match = FIELDS.search(line)
            if not match:
                raise ValueError('Alerta sin campos reconocibles. Revisa el formato de Falco.')
            pod, namespace, proc = match.groups()
        if namespace != 'security-lab' or not pod.startswith('crypto-miner-'):
            continue
        groups[namespace, pod, proc] += 1
    return groups


if __name__ == '__main__':
    try:
        events = summarize(sys.stdin)
    except ValueError as exc:
        sys.exit(str(exc))
    if not events:
        sys.exit('No hay alertas del simulador en la ventana seleccionada.')
    print('Namespace\tPod\tProceso\tEventos')
    for key, count in sorted(events.items()):
        print(*key, count, sep='\t')
