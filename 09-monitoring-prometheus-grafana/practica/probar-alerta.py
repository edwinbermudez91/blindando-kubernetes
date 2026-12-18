"""Prueba la regla real del recurso PrometheusRule sin interrumpir el operador."""
from pathlib import Path
import subprocess
import tempfile
import yaml


def main():
    rule = yaml.safe_load(Path(__file__).with_name('alerta.yaml').read_text())['spec']
    definition = rule['groups'][0]['rules'][0]
    expected = [{'exp_labels': definition['labels'], 'exp_annotations': definition['annotations']}]
    cases = []
    for title, values, times in [
        ('activo', ['1x10'], [('4m', False)]),
        ('caída breve', ['1 0 0 1x7'], [('2m30s', False)]),
        ('caída y recuperación', ['0x5 1x4'], [('1m30s', False), ('2m', True), ('3m', False)]),
        ('sin descubrimiento', [], [('2m30s', True)]),
        ('una réplica disponible', ['0x10', '1x10'], [('4m', False)]),
    ]:
        series = [{'series': 'up{namespace="trivy-system",service="trivy-operator",instance="%d"}' % i,
                   'values': value} for i, value in enumerate(values)]
        checks = [{'eval_time': time, 'alertname': definition['alert'],
                   'exp_alerts': expected if firing else []} for time, firing in times]
        cases.append({'name': title, 'interval': '30s', 'input_series': series, 'alert_rule_test': checks})
    with tempfile.TemporaryDirectory() as folder:
        tmp = Path(folder)
        (tmp/'rules.yml').write_text(yaml.safe_dump(rule))
        (tmp/'tests.yml').write_text(yaml.safe_dump({'rule_files': ['rules.yml'],
                                                      'evaluation_interval': '30s', 'tests': cases}))
        subprocess.run(['promtool', 'test', 'rules', 'tests.yml'], cwd=tmp, check=True)


if __name__ == '__main__':
    main()
