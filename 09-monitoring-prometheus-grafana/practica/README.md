# 09 · De una métrica ausente a una alerta verificable

**Duración orientativa** · 25 minutos

Distingue un operador sin métricas de una aplicación sin vulnerabilidades notificadas.

Completa primero la práctica base y conserva sus recursos. Usa el clúster desechable del [00](../../00-environment-setup/README.md). Ejecuta los bloques desde `09-monitoring-prometheus-grafana/practica/`. Para la ruta Make, abre una terminal en la raíz y selecciona el kubeconfig de prácticas antes de cambiar de directorio.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
kubectl config current-context
cd 09-monitoring-prometheus-grafana/practica
```

Comprueba que el nombre coincide con el entorno creado en el 00. Termina la retirada de esta ampliación antes de limpiar el módulo base.

### 1. Probar cinco escenarios sin afectar al operador

Instala `promtool` en el PATH. El programa extrae la regla de `alerta.yaml` y crea casos temporales sin enviar notificaciones.

```bash
python3 probar-alerta.py
```

Espera `SUCCESS`. Los casos cubren un destino disponible, una caída breve, una caída sostenida con recuperación, ausencia de series y dos réplicas con una disponible. La regla espera dos minutos sin ningún destino disponible. Su propósito es medir cobertura, no contar CVE.

### 2. Publicar el panel y la regla

Usa el stack del 09 con su fuente de datos `prometheus` y el ServiceMonitor apuntando al 03. La regla se envía al Alertmanager del laboratorio. No conectes receptores externos durante la práctica.

```bash
kubectl apply -f alerta.yaml
kubectl create configmap lab09-trivy-panel -n monitoring --from-file=lab09-trivy.json=dashboard.json --dry-run=client -o yaml | kubectl label --local -f - grafana_dashboard=1 -o yaml | kubectl apply -f -
kubectl port-forward -n monitoring svc/kube-prometheus-kube-prome-prometheus 9090:9090
```

En Prometheus abre **Alerts** y busca `TrivySinMetricas`. En Grafana busca **Seguridad · Cobertura de Trivy**. El primer panel cuenta destinos disponibles y el segundo conserva los huecos por destino. El tercero agrupa vulnerabilidades por severidad. Si aparece vacío, revisa los informes del 03 y la métrica `trivy_image_vulnerabilities` antes de interpretar el resultado.

En otra terminal, abre el Alertmanager local:

```bash
kubectl port-forward -n monitoring svc/kube-prometheus-kube-prome-alertmanager 9093:9093
```

### 3. Simular pérdida de cobertura

Solo en el entorno dedicado, apunta temporalmente el monitor del laboratorio a una ruta inexistente. Comprueba que no haya otro monitor recopilando correctamente el mismo servicio.

```bash
kubectl patch servicemonitor trivy-operator-monitor -n trivy-system --type=json -p='[{"op":"replace","path":"/spec/endpoints/0/path","value":"/lab09-sin-metricas"}]'
```

Espera la recarga y verifica que `up` baja a cero. Cuenta los dos minutos desde la primera evaluación en **Pending**. La recarga del monitor y el primer sondeo pueden añadir tiempo antes de esa evaluación. Observa **Pending** y luego **Firing** en Prometheus. Busca la etiqueta `lab="09"` en el Alertmanager de `http://localhost:9093`. Restaura la ruta incluso si alguna verificación falla.

```bash
kubectl apply -f ../trivy-servicemonitor.yaml
```

**Evidencia.** Guarda los tiempos del primer fallo, disparo y recuperación. El target debe volver a UP y la alerta a Inactive. Si sigue en Firing, revisa la ruta, los selectores y los intervalos de evaluación.

**Reto.** Explica por qué usar únicamente `up == 0` dejaría sin cobertura un destino que desaparece del descubrimiento.

### Retirada

Detén los túneles y elimina únicamente los recursos de la ampliación:

```bash
kubectl delete -f alerta.yaml --ignore-not-found
kubectl delete configmap lab09-trivy-panel -n monitoring --ignore-not-found
```

[Regresar al laboratorio](../README.md) · [Comparar las nueve prácticas](../../docs/practicas.md)
