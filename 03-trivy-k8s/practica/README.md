# 03 · Inventario de imágenes y admisión progresiva

**Duración orientativa** · 30 minutos

Compara las bibliotecas de dos imágenes y verifica la diferencia entre avisar y denegar una creación de Pod.

Completa primero la práctica base y conserva sus recursos. Usa el clúster desechable del [00](../../00-environment-setup/README.md). Ejecuta los bloques desde `03-trivy-k8s/practica/`. Para la ruta Make, abre una terminal en la raíz y selecciona el kubeconfig de prácticas antes de cambiar de directorio.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
kubectl config current-context
cd 03-trivy-k8s/practica
```

Comprueba que el nombre coincide con el entorno creado en el 00. Termina la retirada de esta ampliación antes de limpiar el módulo base.

### 1. Generar dos SBOM

Necesitas Trivy CLI, Python con PyYAML y acceso al registro. El script lee las imágenes de los Deployments, sin ejecutar sus contenedores. Trivy puede descargar bases de datos al primer uso. Reserva al menos 2 GiB para su caché. Las imágenes de prueba son antiguas. El objetivo es medir sus diferencias y no asumir que la etiqueta del Deployment indica ausencia de CVE.

```bash
./sbom.sh inventarios
python3 inventario.py inventarios/insecure.cdx.json inventarios/secure.cdx.json
```

`-` marca componentes exclusivos de la base y `+` componentes exclusivos de la candidata. Cambiar de versión puede producir ambas líneas. Registra los identificadores de imagen y la plataforma. El número de paquetes no mide por sí solo el riesgo. Con una base de vulnerabilidades actualizada, contrasta los inventarios:

```bash
trivy sbom --severity HIGH,CRITICAL inventarios/insecure.cdx.json
trivy sbom --severity HIGH,CRITICAL inventarios/secure.cdx.json
```

### 2. Probar admisión sin iniciar pods

Usa Kubernetes 1.30 o superior con ValidatingAdmissionPolicy y permisos administrativos en el entorno desechable. Esta política nativa se limita a pods nuevos etiquetados `ejercicio=registros-03` de `security-lab`. La selección por etiqueta facilita la prueba y no sirve como restricción obligatoria para todos los equipos. La política opcional de Kyverno del 03 conserva su configuración.

```bash
kubectl apply -f admision.yaml
kubectl get validatingadmissionpolicy lab03-registros -o yaml
kubectl run prueba-03 -n security-lab --labels=ejercicio=registros-03 --image=example.invalid/demo:v1 --dry-run=server
```

Espera a que aparezca la advertencia `LAB03` sin errores de tipado. Activa el bloqueo y repite la prueba con una imagen admitida y otra rechazada.

```bash
kubectl patch validatingadmissionpolicybinding lab03-registros --type=merge -p '{"spec":{"validationActions":["Deny","Audit"]}}'
kubectl run prueba-03 -n security-lab --labels=ejercicio=registros-03 --image=docker.io/library/nginx:alpine --dry-run=server
kubectl run prueba-03 -n security-lab --labels=ejercicio=registros-03 --image=example.invalid/demo:v1 --dry-run=server
```

**Evidencia.** La última operación debe fallar con `LAB03`. Un fallo de permisos o de conexión no acredita el bloqueo. Si todavía aparece Warn, espera la propagación y repite. La acción Audit requiere registros de auditoría habilitados para observarla.

**Reto.** Diseña una prueba con un contenedor normal permitido y un initContainer rechazado. Explica por qué el origen autorizado no demuestra que la imagen esté firmada.

### Retirada

```bash
kubectl delete -f admision.yaml --ignore-not-found
```

Conserva los dos inventarios si necesitas comparar una reconstrucción. Evita publicar detalles internos de paquetes.

[Regresar al laboratorio](../README.md) · [Comparar las nueve prácticas](../../docs/practicas.md)
