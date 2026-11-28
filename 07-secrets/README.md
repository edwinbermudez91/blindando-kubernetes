# 🔒 Lab 07: Gestión Segura de Secretos (Sealed Secrets vs. OpenBao)

¡Bienvenido al laboratorio de gestión de secretos en Kubernetes! 🚀  
Por defecto, los objetos `Secret` de Kubernetes solo están codificados en **Base64** (no cifrados) y se almacenan en **`etcd`**. En este laboratorio aprenderás **dos enfoques complementarios** usados en entornos productivos, organizados paso a paso:

---

## 🧭 ¿Qué enfoque elegir?

| Aspecto | 📁 [01-sealed-secrets/](./01-sealed-secrets/README.md) | 📁 [02-openbao/](./02-openbao/README.md) |
| :--- | :--- | :--- |
| **Enfoque principal** | **GitOps estático:** cifrar manifiestos YAML para subirlos a Git sin riesgo | **Runtime / Zero Static Secrets:** gestor centralizado con autenticación por identidad (`ServiceAccount`) |
| **¿Crea un `Secret` en `etcd`?** | **Sí** — el controlador descifra el `SealedSecret` y crea un `Secret` nativo en Kubernetes | **No** — con *Agent Injector* los secretos se montan en **RAM (`tmpfs`)** dentro del pod, nunca en `etcd` |
| **Autenticación** | Llave pública/privada del controlador en el clúster | **Kubernetes Auth Method** (JWT del `ServiceAccount` del pod + políticas por ruta) |
| **Rotación de secretos** | Debes volver a cifrar con `kubeseal` y hacer commit/apply | **Dinámica en caliente:** actualizas en OpenBao y el sidecar refresca el archivo en memoria |
| **Caso de uso ideal** | Repos GitOps simples (Argo CD / Flux) sin infraestructura extra de Vault | Microservicios (`Frontend + Backend + API`), mínimo privilegio estricto y cumplimiento CKS |

```mermaid
flowchart LR
    subgraph S1["🔐 Enfoque 1: Sealed Secrets (GitOps estático)"]
        direction LR
        GIT["📄 YAML cifrado<br/>(SealedSecret en Git)"] -->|"kubectl apply"| CTRL["⚙️ Controller"]
        CTRL -->|"Descifra"| ETCD["💾 Secret en etcd<br/>(Base64)"]
        ETCD -->|"Env / Volume"| POD1["📦 Pod"]
    end

    subgraph S2["🛡️ Enfoque 2: OpenBao (Zero Static Secrets)"]
        direction LR
        SA["🪪 ServiceAccount<br/>(JWT del Pod)"] -->|"Auth K8s"| BAO["🏦 OpenBao<br/>(Políticas por ruta)"]
        BAO -->|"Sidecar Injector"| RAM["⚡ tmpfs en RAM<br/>(/vault/secrets/config)"]
        RAM -->|"Lectura directa"| POD2["📦 Pod<br/>(❌ 0 Secrets en etcd)"]
    end

    style S1 fill:#eff6ff,stroke:#2563eb,color:#1e3a8a
    style S2 fill:#f0fdf4,stroke:#16a34a,color:#14532d
    style ETCD fill:#d97706,color:#fff
    style RAM fill:#16a34a,color:#fff
    style BAO fill:#0f172a,color:#fff
    style GIT fill:#0284c7,color:#fff
```

---

## 📚 Módulos de este Laboratorio

1. **[Parte 1 · Bitnami Sealed Secrets (`01-sealed-secrets/`)](./01-sealed-secrets/README.md)**
   - Cifrado asimétrico con `kubeseal`, scopes (`strict`, `namespace-wide`, `cluster-wide`) y flujo GitOps.
2. **[Parte 2 · OpenBao + Agent Injector (`02-openbao/`)](./02-openbao/README.md)**
   - Despliegue de OpenBao, autenticación por `ServiceAccount`, políticas de mínimo privilegio y arquitectura **Frontend + Backend + API** con:
     - Demostración de **0 secretos en `etcd`** (`tmpfs`).
     - Aislamiento por capa (`403 Permission Denied` si el Backend intenta leer secretos de la API).
     - **Rotación en caliente** sin reiniciar pods.

---

<div align="center">

[⬅️ Lab 06: Falco](../06-falco-overview/README.md) · [🏠 Índice Principal](../README.md) · [Lab 08: Encryption at Rest ➡️](../08-encryption-at-rest/README.md)

</div>
