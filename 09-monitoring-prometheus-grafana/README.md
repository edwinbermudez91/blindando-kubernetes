# 📊 Lab 09: Monitoreo Integral del Clúster y Postura de Seguridad (Trivy + Grafana)

¡Bienvenido al laboratorio final de observabilidad! En este módulo aprenderás a instalar el estándar de la industria para monitoreo en Kubernetes: **kube-prometheus-stack**. Este conjunto de herramientas extrae y grafica automáticamente las métricas de todos tus nodos y pods. Además, integraremos los resultados de seguridad del **Lab 03 (Trivy)** para tener un único dashboard que combine rendimiento y seguridad.

---

## 🎯 Objetivos de Aprendizaje

- Instalar y configurar `kube-prometheus-stack` mediante Helm.
- Explorar los dashboards de Grafana que vienen preconfigurados para monitorear el estado global del clúster (CPU, Memoria, Red por Pod y Nodo).
- Exponer Grafana usando el Gateway API del Lab 01.
- Conectar **Trivy Operator** a Prometheus mediante un `ServiceMonitor`.
- Importar y utilizar el Dashboard oficial de Trivy en Grafana para visualizar vulnerabilidades y configuraciones inseguras (kube-bench) en tiempo real.

---

## 🗺️ Pipeline de Observabilidad de Seguridad

```mermaid
flowchart LR
    subgraph TrivyNS["🛡️ Namespace: trivy-system"]
        TRIVY["Trivy Operator<br/>(:8080/metrics)"] --> SM["📡 ServiceMonitor<br/>(trivy-servicemonitor.yaml)"]
    end

    subgraph MonNS["📊 Namespace: monitoring"]
        KSM["☸️ kube-state-metrics<br/>& node-exporter"] -->|"Métricas Clúster"| PROM["🔥 Prometheus"]
        SM -->|"Scrape cross-namespace"| PROM
        PROM -->|"DataSource"| GRAF["📈 Grafana<br/>(Dashboards Seguridad & Clúster)"]
    end

    GRAF -->|"Acceso"| USER["👤 Port-Forward (:3000/grafana/)<br/>o Gateway API (/grafana)"]

    style TrivyNS fill:#f5f3ff,stroke:#7c3aed,color:#4c1d95
    style MonNS fill:#fff7ed,stroke:#ea580c,color:#7c2d12
    style TRIVY fill:#7c3aed,color:#fff
    style SM fill:#0284c7,color:#fff
    style PROM fill:#ea580c,color:#fff
    style GRAF fill:#16a34a,color:#fff
    style USER fill:#475569,color:#fff
```

---

## ⚙️ Prerrequisitos

- Un clúster de Kubernetes activo.
- [Helm](https://helm.sh/docs/intro/install/) instalado.
- Haber completado el **Lab 03 (Trivy Operator)**, de modo que el namespace `trivy-system` ya exista y el operador esté corriendo.
- (Opcional) Haber completado el **Lab 01 (Gateway API)** para exponer Grafana a través de Envoy.

---

## 🛠️ Instrucciones Paso a Paso

### 1️⃣ Instalar kube-prometheus-stack
Primero, descargamos el stack oficial de la comunidad. Este Helm chart instala Prometheus, Grafana, Alertmanager y exportadores clave como `node-exporter` (métricas de servidores físicos/máquinas virtuales) y `kube-state-metrics` (métricas de objetos de Kubernetes).

```bash
# Agregar el repositorio de Prometheus a Helm
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Crear un namespace dedicado para monitoreo (idempotente)
kubectl create namespace monitoring --dry-run=client -o yaml | kubectl apply -f -

# Instalar el stack con nuestros valores personalizados
helm upgrade --install kube-prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring \
  -f values-prometheus.yaml
```

Verifica que todos los componentes estén en `Running` (puede tardar 1–2 minutos la primera vez):
```bash
kubectl get pods -n monitoring
```
> 💡 **Respuesta esperada:** verás en estado **`Running`** los Pods de `kube-prometheus-kube-state-metrics-*`, `kube-prometheus-prometheus-node-exporter-*`, `prometheus-kube-prometheus-prometheus-0`, `alertmanager-*` y `kube-prometheus-grafana-*`.

### 2️⃣ Acceso a Grafana y Monitoreo del Clúster 📈
Existen dos formas de acceder al dashboard de Grafana.

#### Opción A: Port-Forward (Local)
```bash
kubectl port-forward service/kube-prometheus-grafana 3000:80 -n monitoring --address 0.0.0.0
```
Abre tu navegador en **`http://localhost:3000/grafana/`** *(es obligatorio incluir `/grafana/` porque `serve_from_sub_path: true` está activo en `values-prometheus.yaml`)*.  
*(Usuario: `admin`, Contraseña: `prom-operator`).*

#### Opción B: Gateway API (Si completaste el Lab 01)
Si tienes `envoy-gateway` y `gateway-lab` desplegados (del Lab 01), expón Grafana a través de un `HTTPRoute`:

1. Aplica el manifiesto de la ruta que expone Grafana bajo el prefijo `/grafana` y verifica que sea aceptada:
   ```bash
   kubectl apply -f grafana-route.yaml
   kubectl get httproute grafana-route -n monitoring
   ```
   > 💡 **Respuesta esperada:** `ACCEPTED: True` y `RECONCILED: True` (si `Parent` falla, asegúrate de haber desplegado `01-gateway.yaml` del Lab 01).

2. Obtén la IP del nodo y el puerto de tu Gateway:
   ```bash
   export NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
   export NODE_PORT=$(kubectl get service -n envoy-gateway-system -l gateway.envoyproxy.io/owning-gateway-name=gateway-lab -o jsonpath='{.items[0].spec.ports[0].nodePort}')
   echo "Accede en clúster/iximiuz: http://$NODE_IP:$NODE_PORT/grafana/"
   echo "Accede en Docker Desktop:   http://localhost:$NODE_PORT/grafana/"
   ```
   > 💡 **¿Usas Kind en macOS/Windows?** La IP interna de los nodos Docker (`172.18.0.x`) no suele ser enrutable directamente desde el navegador del host. Puedes exponer el Gateway por `port-forward` así:
   > ```bash
   > export GW_SVC=$(kubectl get svc -n envoy-gateway-system -l gateway.envoyproxy.io/owning-gateway-name=gateway-lab -o jsonpath='{.items[0].metadata.name}')
   > kubectl port-forward -n envoy-gateway-system svc/$GW_SVC 8080:80
   > ```
   > Y abrir **`http://localhost:8080/grafana/`**.

**🌟 Explora tu Clúster:** 
Una vez en Grafana, ve al menú **Dashboards** > **General**. Abre el dashboard **"Kubernetes / Compute Resources / Cluster"**. ¡Todo tu clúster ya está siendo monitoreado de caja! Puedes ver el uso de CPU y memoria de todos tus Pods y Nodos.

### 3️⃣ Integración de Seguridad: Trivy + Grafana 🛡️
Ahora conectaremos los escaneos de seguridad y cumplimiento (CIS benchmarks/kube-bench) que hace Trivy Operator, para visualizarlos aquí mismo.

1. **Crear el ServiceMonitor para Trivy:**
   Aplicaremos una regla que le dice a Prometheus que comience a raspar las métricas expuestas por el Trivy Operator (requiere que `trivy-system` del Lab 03 exista).
   ```bash
   kubectl apply -f trivy-servicemonitor.yaml
   kubectl get servicemonitor -n trivy-system
   ```
   > 💡 **Respuesta esperada:** verás `trivy-operator-monitor` en `trivy-system`. Prometheus lo detecta automáticamente gracias a `serviceMonitorSelectorNilUsesHelmValues: false` en `values-prometheus.yaml` *(el config-reloader tarda ~30–60 segundos en recargar la configuración)*. Para verificar el target (`UP`) en la UI de Prometheus: `kubectl port-forward svc/kube-prometheus-kube-prome-prometheus 9090:9090 -n monitoring` y entra a **Status ➔ Targets**.

2. **Importar el Dashboard de Trivy en Grafana:**
   - En la interfaz de Grafana, ve al menú lateral izquierdo, haz clic en el ícono del símbolo **"+"** y selecciona **Import**.
   - En la casilla que dice *Import via grafana.com*, escribe el ID **`17813`** (o `17214`) y presiona el botón **Load**.
   - En la siguiente pantalla, selecciona **Prometheus** en el menú desplegable que aparece en la parte inferior y haz clic en **Import**.

**¡Magia! ✨** 
Ahora tienes un panel interactivo que te muestra exactamente cuántas vulnerabilidades Críticas y Altas hay en tu clúster, y un resumen de las malas configuraciones descubiertas por la lógica interna de kube-bench. Todo centralizado.

---

## 🧹 Limpieza del Laboratorio

Para eliminar los recursos creados:

```bash
kubectl delete -f trivy-servicemonitor.yaml --ignore-not-found
kubectl delete -f grafana-route.yaml --ignore-not-found
helm uninstall kube-prometheus -n monitoring
kubectl delete namespace monitoring
```


---

<div align="center">

[⬅️ Lab 08: Encryption at Rest](../08-encryption-at-rest/README.md) · [🏠 Índice Principal](../README.md)

</div>
