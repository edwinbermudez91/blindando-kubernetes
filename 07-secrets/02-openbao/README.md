# 🛡️ Parte 2: OpenBao + Agent Injector (Cero Secretos en `etcd`)

En esta segunda parte del **Lab 07** aprenderás un enfoque completamente distinto al de *Sealed Secrets*: en lugar de cifrar manifiestos YAML para guardarlos en Git y crear un `Secret` nativo en Kubernetes, usarás **OpenBao** (el fork open-source de HashiCorp Vault bajo la Linux Foundation) junto con su **Agent Injector**.

> 🎯 **Enfoque de este módulo:** **Zero Static Secrets** — los pods se autentican usando su `ServiceAccount` de Kubernetes y reciben los secretos directamente en **memoria RAM (`tmpfs`)**, sin crear **ningún** recurso `Secret` en `etcd`.

---

## 🗺️ Arquitectura del Laboratorio (Frontend + Backend + API)

```mermaid
flowchart LR
    User["🌐 Navegador<br/>(localhost:8081)"] -->|"port-forward :8081"| FE

    subgraph APP["📦 Namespace: demo-openbao (❌ 0 Secrets en etcd)"]
        direction TB
        FE["🖥️ Frontend (nginx)<br/>SA: frontend-sa<br/>Sin acceso a OpenBao"] -->|"/api/status"| BE["⚙️ Backend (python + vault-agent)<br/>SA: backend-sa<br/>⚡ /vault/secrets/config (tmpfs RAM)"]
        BE -->|"Header: X-API-Key"| API["🗄️ API (python + vault-agent)<br/>SA: api-sa<br/>⚡ /vault/secrets/config (tmpfs RAM)"]
    end

    subgraph BAO_NS["🏦 Namespace: openbao"]
        BAO["🛡️ OpenBao Server<br/>+ Agent Injector"]
        P_BE["📜 backend-policy<br/>secret/data/app/backend"]
        P_API["📜 api-policy<br/>secret/data/app/api"]
        BAO --- P_BE
        BAO --- P_API
    end

    P_BE -->|"JWT K8s Auth (Solo lectura)"| BE
    P_API -->|"JWT K8s Auth (Solo lectura)"| API
    BE -.->|"❌ 403 Permission Denied"| P_API

    style APP fill:#f8fafc,stroke:#334155,color:#0f172a
    style BAO_NS fill:#eff6ff,stroke:#2563eb,color:#1e3a8a
    style User fill:#475569,color:#fff
    style FE fill:#0284c7,color:#fff
    style BE fill:#7c3aed,color:#fff
    style API fill:#16a34a,color:#fff
    style BAO fill:#0f172a,color:#fff
```

**Regla de mínimo privilegio aplicada:**
- **Frontend (`frontend-sa`):** no tiene anotaciones de OpenBao; **no accede a ningún secreto**.
- **Backend (`backend-sa`):** solo puede leer `secret/data/app/backend` (`INTERNAL_API_KEY`, `JWT_SECRET`).
- **API (`api-sa`):** solo puede leer `secret/data/app/api` (`INTERNAL_API_KEY`, `DB_PASSWORD`).

---

## ⚙️ Prerrequisitos

- Clúster de Kubernetes activo (Kind, Minikube o similar).
- `kubectl` y [Helm 3](https://helm.sh/docs/intro/install/) instalados.

---

## 🛠️ Instrucciones Paso a Paso

### 1️⃣ Instalar OpenBao + Agent Injector

Instalamos OpenBao en modo `dev` (ligero para laboratorio local, sin base de datos externa) con el **Agent Injector** y la **UI** habilitados:

```bash
helm repo add openbao https://openbao.github.io/openbao-helm
helm repo update openbao

helm upgrade --install openbao openbao/openbao \
  --namespace openbao \
  --create-namespace \
  --set "server.dev.enabled=true" \
  --set "injector.enabled=true" \
  --set "ui.enabled=true"
```

Espera a que tanto el injector como el pod `openbao-0` estén listos *(nota: `statefulset/openbao` usa estrategia `OnDelete`, por eso verificamos el pod directamente)*:

```bash
kubectl wait --timeout=3m -n openbao deployment/openbao-agent-injector --for=condition=Available
kubectl wait --timeout=3m -n openbao pod/openbao-0 --for=condition=Ready
kubectl get pods -n openbao
```

> 💡 *(Opcional)* Si quieres explorar la interfaz web de OpenBao: `kubectl port-forward -n openbao svc/openbao-ui 8200:8200` y entra a `http://localhost:8200` con el token `root`.

---

### 2️⃣ Cargar Secretos y Configurar Identidades (Kubernetes Auth)

Entramos al servidor OpenBao para:
1. Guardar los secretos separados por capa (`/backend` y `/api`).
2. Activar el método de autenticación de **Kubernetes**.
3. Crear políticas y roles que atan cada `ServiceAccount` únicamente a su ruta:

```bash
kubectl exec -n openbao openbao-0 -- sh -c '
export BAO_ADDR=http://127.0.0.1:8200
export BAO_TOKEN=root

# 1. Cargar secretos separados por capa
bao kv put secret/app/backend INTERNAL_API_KEY=super-key-v1 JWT_SECRET=jwt-secret-v1
bao kv put secret/app/api INTERNAL_API_KEY=super-key-v1 DB_PASSWORD=db-pass-super-secreta

# 2. Habilitar autenticación con Kubernetes
bao auth enable kubernetes || true
bao write auth/kubernetes/config kubernetes_host="https://kubernetes.default.svc"

# 3. Políticas de mínimo privilegio
bao policy write backend-policy - <<EOF
path "secret/data/app/backend" {
  capabilities = ["read"]
}
EOF

bao policy write api-policy - <<EOF
path "secret/data/app/api" {
  capabilities = ["read"]
}
EOF

# 4. Vincular cada ServiceAccount a su política
bao write auth/kubernetes/role/backend-role \
  bound_service_account_names=backend-sa \
  bound_service_account_namespaces=demo-openbao \
  policies=backend-policy \
  ttl=1h

bao write auth/kubernetes/role/api-role \
  bound_service_account_names=api-sa \
  bound_service_account_namespaces=demo-openbao \
  policies=api-policy \
  ttl=1h
'
```

---

### 3️⃣ Desplegar la Aplicación (Frontend + Backend + API)

Aplica los manifiestos del directorio [`manifests/`](./manifests/):

```bash
kubectl apply -f manifests/
kubectl wait --timeout=3m -n demo-openbao deployment/api deployment/backend deployment/frontend --for=condition=Available
kubectl get pods -n demo-openbao
```

> 💡 **¿Qué notarás en `kubectl get pods`?**  
> Los pods `api` y `backend` tienen **`2/2` contenedores** (la app + el sidecar `vault-agent` inyectado automáticamente), mientras que `frontend` tiene **`1/1`** porque no necesita secretos.

Abre la aplicación en tu navegador mediante `port-forward`:

```bash
kubectl port-forward -n demo-openbao svc/frontend 8081:80
```

Visita **`http://localhost:8081`** y verás el panel respondiendo **`HTTP 200`** con `Frontend ➔ Backend ➔ API` conectados usando los sufijos `****y-v1`.

---

## 🧪 Las 3 Pruebas Clave de Seguridad

### Prueba A: Demostrar que NO hay secretos en `etcd` (`tmpfs` en RAM)

1. Verifica los objetos `Secret` en el namespace de la aplicación:
   ```bash
   kubectl get secrets -n demo-openbao
   ```
   > ✅ **Resultado esperado:** `No resources found in demo-openbao namespace.` No se creó ningún `Secret` en `etcd`.

2. Verifica dónde viven los secretos dentro del pod `backend`:
   ```bash
   kubectl exec -n demo-openbao deploy/backend -c backend -- df -h /vault/secrets
   kubectl exec -n demo-openbao deploy/backend -c backend -- cat /vault/secrets/config
   ```
   > ✅ **Resultado esperado:** `/vault/secrets` está montado como **`tmpfs`** (memoria RAM volátil del pod). Si el pod muere, el archivo desaparece y nunca tocó disco ni `etcd`.

---

### Prueba B: Mínimo Privilegio (Aislamiento por `ServiceAccount`)

Intentamos autenticarnos como `backend-sa` y leer los secretos de la `api` (`secret/app/api`, donde vive `DB_PASSWORD`):

```bash
kubectl exec -n demo-openbao deploy/backend -c vault-agent -- sh -c '
export BAO_ADDR=http://openbao.openbao.svc:8200
JWT=$(cat /var/run/secrets/kubernetes.io/serviceaccount/token)
TOKEN=$(bao write -field=token auth/kubernetes/login role=backend-role jwt="$JWT")
BAO_TOKEN="$TOKEN" bao kv get secret/app/api
'
```

> ✅ **Resultado esperado:** `Code: 403. Errors: * permission denied`. Aunque un atacante comprometa el contenedor del `backend`, **no puede** leer las credenciales de base de datos de la `api`.

---

### Prueba C: Rotación en Caliente (Sin Reiniciar Pods ni Tocar `etcd`)

Tanto `api` como `backend` tienen la anotación `vault.hashicorp.com/template-static-secret-render-interval: "5s"` y leen `/vault/secrets/config` en cada petición.

1. Rota `INTERNAL_API_KEY` **solo** en la `api`:
   ```bash
   kubectl exec -n openbao openbao-0 -- sh -c \
     'BAO_ADDR=http://127.0.0.1:8200 BAO_TOKEN=root bao kv put secret/app/api INTERNAL_API_KEY=super-key-v2 DB_PASSWORD=db-pass-super-secreta'
   ```
   Espera ~5 segundos y recarga `http://localhost:8081` (o espera el auto-refresh): verás **`HTTP 401`** porque la API ya usa `****y-v2` mientras el Backend sigue con `****y-v1`.

2. Ahora actualiza `INTERNAL_API_KEY` también en el `backend`:
   ```bash
   kubectl exec -n openbao openbao-0 -- sh -c \
     'BAO_ADDR=http://127.0.0.1:8200 BAO_TOKEN=root bao kv put secret/app/backend INTERNAL_API_KEY=super-key-v2 JWT_SECRET=jwt-secret-v1'
   ```
   En ~5 segundos el panel vuelve automáticamente a **`HTTP 200`** con `****y-v2` en ambos servicios, **sin reiniciar ningún pod**.

---

## 🧹 Limpieza del Laboratorio

```bash
kubectl delete -f manifests/ --ignore-not-found
helm uninstall openbao -n openbao
kubectl delete namespace openbao
```

---

<div align="center">

[⬅️ Parte 1: Sealed Secrets](../01-sealed-secrets/README.md) · [🧭 Índice Lab 07](../README.md) · [Lab 08: Encryption at Rest ➡️](../../08-encryption-at-rest/README.md)

</div>
