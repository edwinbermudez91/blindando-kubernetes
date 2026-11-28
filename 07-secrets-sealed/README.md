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
flowchart TB
    Q{"¿Cómo quieres gestionar<br/>tus secretos?"}
    Q -->|"Subir YAML cifrados a Git<br/>(crea Secret en etcd)"| A["🔐 01 · Sealed Secrets<br/>kubeseal + SealedSecret"]
    Q -->|"Cero secretos en etcd +<br/>rotación e identidades"| B["🛡️ 02 · OpenBao<br/>Agent Injector (tmpfs en RAM)"]

    style Q fill:#475569,color:#fff
    style A fill:#0284c7,color:#fff
    style B fill:#16a34a,color:#fff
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
