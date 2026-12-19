# 🔒 Lab 07: Gestión Segura de Secretos (Sealed Secrets vs. OpenBao)

> ⬅️ [Anterior: Lab 06](../06-falco-overview/README.md) · 🏠 [Inicio](../README.md) · [Siguiente: Lab 08](../08-encryption-at-rest/README.md) ➡️

> **[Ruta automatizada](../00-environment-setup/README.md)** · Desde la raíz, ejecuta `make lab-07`, comprueba con `make test-07` y al terminar usa `make clean-07`. Requiere kubeseal.

**[Práctica ampliada · Recuperación de Secrets y revocación de sesiones](./practica/README.md)** · 25 min. Compara qué sucede al retirar una credencial gestionada por un controlador y una sesión emitida por OpenBao.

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

Ambas prácticas son independientes. Usa datos ficticios y un entorno dedicado. Antes de retirar el controlador de Sealed Secrets, elimina sus recursos de prueba. En OpenBao, el modo dev pierde los datos al reiniciar el servidor. Sigue la limpieza de cada subguía antes de retirar sus componentes.

```mermaid
flowchart TB
    accTitle: Entrega de secretos
    A["SealedSecret cifrado en Git"] -->|"kubectl apply"| B["El controlador descifra los datos"]:::core --> C["Secret de Kubernetes<br/>Persistido en etcd"]:::note --> D["El pod lee una variable<br/>o un volumen"]:::ok
    E["JWT de la cuenta del pod"] -->|"Autenticación de Kubernetes"| F["OpenBao valida la identidad<br/>y los permisos de lectura"]:::core --> G["El agente escribe en memoria<br/>/vault/secrets/config"] --> H["La aplicación lee el archivo"]:::ok

    classDef default fill:#eff6ff,stroke:#2563eb,color:#172554,stroke-width:1.5px
    classDef core fill:#164e63,stroke:#155e75,color:#ffffff,stroke-width:1.5px
    classDef ok fill:#dcfce7,stroke:#15803d,color:#14532d,stroke-width:1.5px
    classDef note fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:1.5px

    linkStyle default stroke:#159447,stroke-width:2.5px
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
