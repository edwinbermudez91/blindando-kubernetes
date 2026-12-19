# 🛡️ Lab 10: Pod Security Admission (Perfil `restricted`)

> ⬅️ [Anterior: Lab 09](../09-monitoring-prometheus-grafana/README.md) · 🏠 [Inicio](../README.md) · [Siguiente: Lab 11](../11-resource-quotas/README.md) ➡️

> **[Ruta automatizada](../00-environment-setup/README.md)** · Desde la raíz, ejecuta `make lab-10`, comprueba con `make test-10` y al terminar usa `make clean-10`.

En Kubernetes moderno, **Pod Security Admission (PSA)** reemplaza a las antiguas `PodSecurityPolicy` y actúa como un controlador de admisión nativo que valida cada Pod antes de guardarlo en `etcd`. En este laboratorio aplicarás el perfil más estricto (`restricted`) en `v1.34`, compararás un Pod seguro contra uno inseguro y corregirás el campo exacto que provoca el rechazo.

---

## 🎯 Objetivos de Aprendizaje

- Aplicar el perfil `restricted` mediante etiquetas de namespace (`pod-security.kubernetes.io/enforce`).
- Distinguir entre los tres niveles oficiales de **Pod Security Standards**: `privileged`, `baseline` y `restricted`.
- Comparar un manifiesto compatible ([`carga.yaml`](carga.yaml)) frente a uno bloqueado ([`rechazado.yaml`](rechazado.yaml)).
- Validar correcciones de forma segura usando `--dry-run=server` sin crear Pods innecesarios.

---

## 🗺️ Flujo de Admisión en `lab-10`

```mermaid
flowchart TB
    accTitle: Validación de Pod Security Admission en lab-10
    A["Solicitud de creación de Pod"] --> B["Pod Security Admission<br/>enforce: restricted · v1.34"]:::core
    B -->|"allowPrivilegeEscalation: false"| C["✅ Pod cliente admitido"]:::ok
    B -->|"allowPrivilegeEscalation: true"| D["❌ Rechazado · violates PodSecurity"]:::bad

    classDef default fill:#eff6ff,stroke:#2563eb,color:#172554,stroke-width:1.5px
    classDef core fill:#164e63,stroke:#155e75,color:#ffffff,stroke-width:1.5px
    classDef ok fill:#dcfce7,stroke:#15803d,color:#14532d,stroke-width:1.5px
    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:1.5px

    linkStyle default stroke:#159447,stroke-width:2.5px
    linkStyle 2 stroke:#e13b40,stroke-width:2.5px
```

Tanto [`carga.yaml`](carga.yaml) como [`rechazado.yaml`](rechazado.yaml) se ejecutan con UID `10001`, `runAsNonRoot: true`, `seccompProfile: RuntimeDefault`, `readOnlyRootFilesystem: true` y `capabilities.drop: ["ALL"]`. La única diferencia es **`allowPrivilegeEscalation`**.

---

## 📋 Manifiestos del Laboratorio

| Archivo | Recurso | Propósito clave |
| :--- | :--- | :--- |
| [`namespace.yaml`](namespace.yaml) | `Namespace/lab-10` | Activa `enforce: restricted` y `enforce-version: v1.34`. |
| [`carga.yaml`](carga.yaml) | `Pod/cliente` | Carga endurecida admitida (`allowPrivilegeEscalation: false`). |
| [`rechazado.yaml`](rechazado.yaml) | `Pod/rechazado` | Idéntico al válido salvo `allowPrivilegeEscalation: true`. |

---

## 🛠️ Instrucciones Paso a Paso

### 1️⃣ Preparar el entorno

Desde la raíz del repositorio, usando el clúster de [preparación](../00-environment-setup/README.md) (si no existe, ejecuta `make cluster-up`):

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
make lab-10
```

> **Salida esperada:** se crea el namespace `lab-10` con las etiquetas de admisión y el Pod `cliente`.

---

### 2️⃣ Verificar y recoger evidencia

Ejecuta la prueba automatizada e inspecciona las etiquetas del namespace y el `securityContext` efectivo del Pod admitido:

```bash
make test-10
kubectl -n lab-10 get ns lab-10 --show-labels
kubectl -n lab-10 get pod cliente -o jsonpath='{.spec.containers[0].securityContext}'
```

> **🎯 Qué debes observar:**
> - `make test-10` espera a que `pod/cliente` esté `Ready` y confirma `Rechazo confirmado · violates PodSecurity` al simular `rechazado.yaml`.
> - El namespace muestra `pod-security.kubernetes.io/enforce=restricted,pod-security.kubernetes.io/enforce-version=v1.34`.
> - El contenedor muestra `"allowPrivilegeEscalation":false` y `"drop":["ALL"]`.

---

### 3️⃣ Reto práctico · Corregir en memoria sin tocar el disco

Corrige únicamente `allowPrivilegeEscalation` en la tubería hacia `--dry-run=server` y comprueba que la API ahora sí admite la solicitud **sin** crear un segundo Pod:

```bash
sed 's/allowPrivilegeEscalation: true/allowPrivilegeEscalation: false/' 10-pod-security/rechazado.yaml \
  | kubectl -n lab-10 create --dry-run=server -f -
kubectl -n lab-10 get pods
```

> **Pregunta de repaso:** ¿Qué diferencia habría entre usar `pod-security.kubernetes.io/enforce: restricted` frente a `warn` o `audit`?

---

### 4️⃣ Limpieza

Elimina el namespace `lab-10` y todos sus recursos (conservando el clúster para el siguiente laboratorio):

```bash
make clean-10
```

---

## 📚 Conceptos Clave para Producción y CKS

- **Modos de PSA:** `enforce` bloquea la creación; `audit` registra la violación en los logs de auditoría; `warn` muestra una advertencia al usuario sin bloquear.
- **Versionado explícito:** fijar `enforce-version` (ej. `v1.34`) evita que una actualización de Kubernetes rompa despliegues existentes de forma inesperada.
- **Defensa en profundidad:** combina `restricted` con `readOnlyRootFilesystem: true`, `automountServiceAccountToken: false` y `capabilities.drop: ["ALL"]`.

---

⬅️ [Lab 09: Monitoreo](../09-monitoring-prometheus-grafana/README.md) · 🏠 [Volver al itinerario](../README.md) · ➡️ [Lab 11: Cuotas de recursos](../11-resource-quotas/README.md)
