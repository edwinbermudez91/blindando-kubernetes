# 🪪 Lab 12: Tokens Proyectados de ServiceAccount

> ⬅️ [Anterior: Lab 11](../11-resource-quotas/README.md) · 🏠 [Inicio](../README.md) · [Siguiente: Lab 13](../13-disruption-budget/README.md) ➡️

> **[Ruta automatizada](../00-environment-setup/README.md)** · Desde la raíz, ejecuta `make lab-12`, comprueba con `make test-12` y al terminar usa `make clean-12`.

Por defecto, Kubernetes monta un token de `ServiceAccount` dentro de cada Pod en `/var/run/secrets/kubernetes.io/serviceaccount/token`, aunque la aplicación nunca hable con la API del clúster. En este laboratorio aplicarás el principio de **mínima exposición**: desactivarás el montaje automático y proyectarás un token efímero con **audiencia acotada (`informes.lab`)** y **vigencia corta (`600 s`)**.

---

## 🎯 Objetivos de Aprendizaje

- Desactivar el montaje automático de credenciales tanto en la `ServiceAccount` como en el `Pod`.
- Configurar un volumen `projected` de solo lectura con `serviceAccountToken`, `audience` y `expirationSeconds`.
- Verificar dentro del contenedor que el token proyectado existe y la ruta automática no existe (sin imprimir el secreto).
- Distinguir entre **audiencia del token** (quién puede aceptarlo) y **RBAC** (qué puede hacer la identidad en la API).

---

## 🗺️ Exposición de Credenciales en `lab-12`

```mermaid
flowchart TB
    accTitle: Comparación entre montaje automático y token proyectado en lab-12
    A["ServiceAccount · lector<br/>automountServiceAccountToken: false"]:::core --> B["Ruta automática<br/>.../serviceaccount/token"]
    B --> C["❌ No montada"]:::bad
    A --> D["Volumen projected (readOnly)<br/>/var/run/identidad/token"]
    D --> E["✅ Token acotado<br/>audience: informes.lab · 600 s"]:::ok

    classDef default fill:#eff6ff,stroke:#2563eb,color:#172554,stroke-width:1.5px
    classDef core fill:#164e63,stroke:#155e75,color:#ffffff,stroke-width:1.5px
    classDef ok fill:#dcfce7,stroke:#15803d,color:#14532d,stroke-width:1.5px
    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:1.5px

    linkStyle default stroke:#159447,stroke-width:2.5px
    linkStyle 1 stroke:#e13b40,stroke-width:2.5px
```

> **Buena práctica de seguridad:** las pruebas verifican la existencia y configuración del archivo **sin ejecutar `cat`** sobre el token para no filtrar credenciales en logs ni terminales.

---

## 📋 Manifiestos del Laboratorio

| Archivo | Recurso | Propósito clave |
| :--- | :--- | :--- |
| [`namespace.yaml`](namespace.yaml) | `Namespace/lab-12` | Espacio aislado para el ejercicio. |
| [`cuenta.yaml`](cuenta.yaml) | `ServiceAccount/lector` | Desactiva `automountServiceAccountToken: false`. |
| [`carga.yaml`](carga.yaml) | `Pod/cliente` | Monta el volumen `projected` `identidad` en `/var/run/identidad/token` (`audience: informes.lab`, `expirationSeconds: 600`). |

---

## 🛠️ Instrucciones Paso a Paso

### 1️⃣ Preparar el entorno

Desde la raíz del repositorio, usando el clúster de [preparación](../00-environment-setup/README.md) (si no existe, ejecuta `make cluster-up`):

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
make lab-12
```

> **Salida esperada:** se crean el namespace `lab-12`, la `ServiceAccount` `lector` y el Pod `cliente`.

---

### 2️⃣ Verificar y recoger evidencia

Ejecuta la comprobación automatizada e inspecciona la definición del volumen proyectado (sin imprimir el valor del token):

```bash
make test-12
kubectl -n lab-12 get pod cliente -o jsonpath='{.spec.volumes[0].projected.sources[0].serviceAccountToken}'; echo
```

> **🎯 Qué debes observar:**
> - `make test-12` valida que `/var/run/identidad/token` existe y tiene contenido (`test -s`) y que `/var/run/secrets/kubernetes.io/serviceaccount/token` **no** existe.
> - La salida JSON muestra `{"audience":"informes.lab","expirationSeconds":600,"path":"token"}`.
> *(Este laboratorio no incluye un servicio receptor que valide el token.)*

---

### 3️⃣ Reto práctico · Audiencia vs RBAC

Antes de ejecutar el comando, predice si la cuenta `lector` puede leer `Secrets` en `lab-12`:

```bash
kubectl -n lab-12 auth can-i get secrets --as=system:serviceaccount:lab-12:lector
```

> **Salida esperada:** `no` (código de salida `1`).  
> **Pregunta de repaso:** si mañana un atacante roba el token de `/var/run/identidad/token`, ¿qué dos barreras limitan el daño? (Pista: **`audience`** + **`expirationSeconds`** + **RBAC mínimo**.)

---

### 4️⃣ Limpieza

Elimina el namespace `lab-12` y sus recursos:

```bash
make clean-12
```

---

## 📚 Conceptos Clave para Producción y CKS

- **Tokens ligados (`Bound ServiceAccount Tokens`):** tienen expiración corta y se rotan automáticamente por el `kubelet` antes de vencer.
- **Restricción por audiencia:** un token emitido para `informes.lab` debe ser rechazado por la API de Kubernetes y por cualquier servicio que espere otra audiencia.
- **Regla de oro:** si un Pod no consume ninguna API con identidad Kubernetes, simplemente deja `automountServiceAccountToken: false` y no proyectes ningún volumen.

---

⬅️ [Lab 11: Cuotas de recursos](../11-resource-quotas/README.md) · 🏠 [Volver al itinerario](../README.md) · ➡️ [Lab 13: Interrupciones voluntarias](../13-disruption-budget/README.md)
