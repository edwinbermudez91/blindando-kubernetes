# Validación de los nueve laboratorios

Se utilizó un clúster temporal Kind con Kubernetes 1.34.0, un nodo Linux arm64 y kubeconfig independiente. Los controladores de los charts se evaluaron mediante plantillas Helm. Instalar sus esquemas permite validar recursos personalizados, pero no ejecuta los controladores ni sus webhooks.

## Qué se comprobó

| Lab | Comprobación realizada | Verificación pendiente |
| --- | --- | --- |
| [01](../01-gateway-api/README.md) | Chart de Envoy v1.5.9 y admisión simulada de los recursos de plataforma y aplicación | Respuesta HTTP a través de Envoy |
| [02](../02-kube-bench/README.md) | Job completado. 58 PASS, 12 FAIL y 15 WARN en este nodo temporal | Revisar los hallazgos en cada entorno |
| [03](../03-trivy-k8s/README.md) | Chart de Trivy 0.38.1 y manifiestos, incluida la política con el CRD de Kyverno 3.10.0 | Escaneo, informes y evaluación efectiva de la política |
| [04](../04-rbac-minimum-privilege/README.md) | Role y RoleBinding aplicados. Para pods en security-lab, viewer obtuvo acceso a get, list y watch. Se denegaron create y delete y la lista en default. Pudo listar nodos y no namespaces. En simulación, el pod sin montaje automático no recibió volumen de token | Comprobar el sistema de archivos del pod |
| [05](../05-network-policies/README.md) | Ambos orígenes recibieron respuesta en las tres etapas con la red predeterminada de Kind. El comprobador final detectó la conexión indebida y devolvió código 1 | Matriz de conectividad con un CNI que aplique NetworkPolicy |
| [06](../06-falco-overview/README.md) | Chart de Falco 9.2.2 con valores locales, servicio de UI en 2802, ruta y simulador | Alerta real del driver en el nodo |
| [07](../07-secrets/README.md) | Charts de Sealed Secrets 2.22.0 y OpenBao 0.30.8, recursos de prueba y aplicación | Sellado, inyección, permisos y rotación |
| [08](../08-encryption-at-rest/README.md) | Snapshot de etcd, SHA-256, texto plano inicial, reinicio del API Server, prefijo aescbc en ambos registros y descifrado de ambos por la API | Restauración en un clúster nuevo |
| [09](../09-monitoring-prometheus-grafana/README.md) | Chart kube-prometheus-stack 94.2.0, generación de contraseña, selector del ServiceMonitor y puerto metrics de Trivy | Target UP y consultas desde Grafana |

## Alcance de las pruebas

- Se comprobaron sintaxis YAML, enlaces internos, sintaxis Bash del script de entorno y bloques Bash de las guías. También se comprobó el fallo de `check-env.sh` al faltar Helm.
- El API Server aceptó 59 objetos de 40 archivos con `kubectl apply --dry-run=server --validate=strict`. Los dos archivos de valores Helm se procesaron con sus respectivos charts. La configuración del 08 está incluida en la guía.
- Para repetir la simulación, prepara primero los namespaces, las cuentas de servicio y los CRD requeridos. Ejecuta el comando anterior con `-f ARCHIVO` y el namespace de la guía para cada manifiesto. Un recurso creado en simulación no está disponible para el siguiente comando.
- El CRD de Kyverno reconoce `ClusterPolicy` y advierte de su obsolescencia. La migración requiere probar la política equivalente con el controlador activo.
- Los resultados pendientes son necesarios para considerar validado el recorrido completo. Los comandos de limpieza deben ejecutarse solamente sobre recursos propios del laboratorio.
