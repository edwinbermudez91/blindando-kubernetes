# 06 · Clasificar alertas y verificar la contención

**Duración orientativa** · 20 minutos

Distingue varias ejecuciones de un mismo proceso de incidentes independientes y comprueba el cese de actividad.

Completa primero la práctica base y conserva sus recursos. Usa el clúster desechable del [00](../../00-environment-setup/README.md). Ejecuta los bloques desde `06-falco-overview/practica/`. Para la ruta Make, abre una terminal en la raíz y selecciona el kubeconfig de prácticas antes de cambiar de directorio.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
kubectl config current-context
cd 06-falco-overview/practica
```

Comprueba que el nombre coincide con el entorno creado en el 00. Termina la retirada de esta ampliación antes de limpiar el módulo base.

### 1. Trabajar sin clúster

```bash
python3 agrupar.py < eventos.txt
```

El conjunto sintético contiene cuatro líneas. El resultado esperado es una fila de `crypto-miner-abc` con dos eventos. El script filtra la regla de la práctica y evita imprimir argumentos, usuarios o identificadores de contenedor. No lo uses para descartar otras alertas en una investigación real.

### 2. Correlacionar una ventana de cinco minutos

```bash
kubectl get pods -n security-lab -l app=crypto-miner -o wide
kubectl logs -n falco -l app.kubernetes.io/name=falco --since=5m --tail=-1 | python3 agrupar.py
kubectl get events -n security-lab --sort-by=.lastTimestamp
```

Compara el pod, el nodo y el momento de creación con la alerta. Comprueba que el pod pertenece al simulador autorizado. Una coincidencia de nombre por sí sola no demuestra actividad de minería. Si no hay alertas revisa el driver, la regla cargada y los metadatos de Kubernetes. El analizador admite JSON por línea y la salida de texto de `falco-values.yaml`. El proceso puede figurar como `bash` si la regla coincidió con el argumento del simulador.

### 3. Contener el simulador

Ejecuta solo contra el Deployment del ejercicio, cuyo estado inicial es una réplica.

```bash
kubectl scale deployment/crypto-miner -n security-lab --replicas=0
kubectl wait --for=delete pod -l app=crypto-miner -n security-lab --timeout=2m
kubectl rollout status daemonset/falco -n falco --timeout=2m
sleep 45
kubectl logs -n falco -l app.kubernetes.io/name=falco --since=30s --tail=-1 | grep 'ALERTA CRITICA' | grep 'crypto-miner'
```

**Evidencia.** Registra el recuento previo y el resultado posterior. Se espera que el último filtro no tenga coincidencias. Verifica por separado que Falco esté operativo y que `kubectl logs` haya funcionado. Un fallo del sensor tampoco genera eventos.

**Reto.** Redacta un criterio de clasificación para un simulador autorizado con responsable y fecha de caducidad. Explica por qué silenciar todo el namespace ocultaría futuras detecciones.

### Restauración

```bash
kubectl scale deployment/crypto-miner -n security-lab --replicas=1
kubectl rollout status deployment/crypto-miner -n security-lab --timeout=3m
```

Repite el análisis cuando lleguen eventos nuevos y ejecuta la limpieza del 06.

[Regresar al laboratorio](../README.md) · [Comparar las nueve prácticas](../../docs/practicas.md)
