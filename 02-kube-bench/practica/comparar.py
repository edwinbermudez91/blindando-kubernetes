"""Compara resultados por ID y rechaza informes ambiguos."""
import re
import sys
from pathlib import Path


def read_checks(path):
    text = re.sub(r'\x1b\[[0-9;]*m', '', Path(path).read_text())
    checks = {}
    for state, control in re.findall(r'^\s*\[(PASS|FAIL|WARN)\]\s+(\d+(?:\.\d+)+)\s', text, re.M):
        if control in checks:
            raise ValueError(f'Control duplicado {control} en {path}')
        checks[control] = state
    if not checks:
        raise ValueError(f'Sin controles identificables en {path}')
    return checks


def compare(before, after):
    for cid in sorted(before.keys() | after.keys(), key=lambda k: tuple(map(int, k.split('.')))):
        old, new = before.get(cid, 'AUSENTE'), after.get(cid, 'AUSENTE')
        if old == new == 'PASS':
            continue
        if 'AUSENTE' in (old, new):
            label = 'cobertura distinta'
        elif new == 'WARN':
            label = 'revisión manual'
        elif new == 'FAIL':
            label = 'pendiente' if old == 'FAIL' else 'nuevo fallo'
        else:
            label = 'corregido' if old == 'FAIL' else 'ahora cumple'
        yield f'{cid}\t{old} → {new}\t{label}'


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit('Uso: comparar.py antes.txt despues.txt')
    try:
        print('Control\tCambio\tAcción')
        print(*compare(*map(read_checks, sys.argv[1:])), sep='\n')
    except (OSError, ValueError) as exc:
        sys.exit(str(exc))
