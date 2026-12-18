"""Compara componentes CycloneDX sin confundir cambios de paquetes con CVE."""
import json
import sys
from pathlib import Path


def components(path):
    data = json.loads(Path(path).read_text())
    if data.get('bomFormat') != 'CycloneDX':
        raise ValueError('El documento debe ser CycloneDX JSON')
    packages = {item.get('purl') or f"{item['name']}@{item['version']}"
                for item in data['components'] if item.get('type') == 'library'}
    if not packages:
        raise ValueError('No hay bibliotecas identificables en el inventario')
    return packages


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit('Uso: inventario.py base.cdx.json candidata.cdx.json')
    before, after = map(components, sys.argv[1:])
    print(f'Base: {len(before)} · Candidata: {len(after)} · Comunes: {len(before & after)}')
    for label, diff in [('-', before - after), ('+', after - before)]:
        for item in sorted(diff):
            print(label, item)
