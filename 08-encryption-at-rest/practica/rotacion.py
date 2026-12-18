"""Genera fases de rotación para el entorno manual de un solo API Server."""
import base64
import os
from pathlib import Path
import secrets
import sys
import yaml


def stages(config):
    resources, = config['resources']
    cipher, fallback = resources['providers']
    old, = cipher['aescbc']['keys']
    if (config['kind'] != 'EncryptionConfiguration' or resources['resources'] != ['secrets']
            or fallback != {'identity': {}} or old['name'] != 'key1'
            or len(base64.b64decode(old['secret'], validate=True)) != 32):
        raise ValueError('Se requiere la configuración original del ejercicio 08')
    new = {'name': 'key2', 'secret': base64.b64encode(secrets.token_bytes(32)).decode()}
    for step, keys in [('01-preparar', [old, new]), ('02-activar', [new, old])]:
        yield step, {**config, 'resources': [{**resources, 'providers': [
            {'aescbc': {'keys': keys}}, fallback]}]}


if __name__ == '__main__':
    if len(sys.argv) != 3:
        sys.exit('Uso: rotacion.py enc.yaml DIRECTORIO_NUEVO')
    os.umask(0o077)
    dest = Path(sys.argv[2])
    try:
        configs = list(stages(yaml.safe_load(Path(sys.argv[1]).read_text())))
        dest.mkdir(mode=0o700)
        for name, config in configs:
            with (dest / (name + '.yaml')).open('x') as out:
                yaml.safe_dump(config, out, sort_keys=False)
    except (OSError, KeyError, TypeError, ValueError, yaml.YAMLError):
        sys.exit('No se generaron las dos fases. Verifica las claves, permisos y directorio de destino.')
    print('Fases preparadas. El nodo no se ha modificado.')
