# 📏 Lab 11: Cuotas de Recursos (`LimitRange` y `ResourceQuota`)

> ⬅️ [Anterior: Lab 10](../10-pod-security/README.md) · 🏠 [Inicio](../README.md) · [Siguiente: Lab 12](../12-projected-tokens/README.md) ➡️

> **[Ruta automatizada](../00-environment-setup/README.md)** · Desde la raíz, ejecuta `make lab-11`, comprueba con `make test-11` y al terminar usa `make clean-11`.

En un clúster compartido, un solo equipo sin límites puede agotar la CPU o la memoria del nodo y afectar a todos los demás servicios. En este laboratorio combinarás **`LimitRange`** (valores por defecto por contenedor) con **`ResourceQuota`** (techo total del namespace) para controlar y auditar el consumo real de solicitudes.

---

## 🎯 Objetivos de Aprendizaje

- Diferenciar entre **`requests`** (recursos reservados para scheduling y cuota) y **`limits`** (tope máximo en ejecución).
- Entender cómo `LimitRange` inyecta valores por defecto en Pods que no declaran `resources`.
- Verificar cómo `ResourceQuota` rechaza un Pod cuando la suma de `requests` supera el presupuesto del namespace.
- Probar con `--dry-run=server` el margen exacto disponible sin alterar el consumo registrado.

---

## 🗺️ Presupuesto de CPU en `lab-11`

```mermaid
flowchart TB
    accTitle: Cálculo de cuota de CPU en lab-11
    A["ResourceQuota · equipo<br/>hard requests.cpu = 100m"]:::core --> B["Pod cliente<br/>LimitRange asigna 50m req / 100m lim"]
    B --> C["✅ Admitido<br/>Usado: 50m · Libre: 50m"]:::ok
    C --> D["Pod exceso · pide 80m<br/>Total requerido: 130m &gt; 100m"]
    D --> E["❌ Rechazado · exceeded quota: equipo"]:::bad

    classDef default fill:#eff6ff,stroke:#2563eb,color:#172554,stroke-width:1.5px
    classDef core fill:#164e63,stroke:#155e75,color:#ffffff,stroke-width:1.5px
    classDef ok fill:#dcfce7,stroke:#15803d,color:#14532d,stroke-width:1.5px
    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:1.5px

    linkStyle default stroke:#159447,stroke-width:2.5px
    linkStyle 3 stroke:#e13b40,stroke-width:2.5px
```

> **Clave del ejercicio:** `ResourceQuota` mide `requests.cpu` (`100m`), **no** `limits.cpu`. Por eso `cliente` consume `50m` de cuota aunque su límite asignado por `LimitRange` sea `100m`.

---

## 📋 Manifiestos del Laboratorio

| Archivo | Recurso | Propósito clave |
| :--- | :--- | :--- |
| [`namespace.yaml`](namespace.yaml) | `Namespace/lab-11` | Espacio aislado para el equipo. |
| [`limites.yaml`](limites.yaml) | `LimitRange/predeterminados` + `ResourceQuota/equipo` | Valores por defecto (`50m`/`16Mi` req, `100m`/`32Mi` lim) y cuota (`100m`/`64Mi` req). |
| [`carga.yaml`](carga.yaml) | `Pod/cliente` | No declara `resources`; hereda los valores del `LimitRange`. |
| [`exceso.yaml`](exceso.yaml) | `Pod/exceso` | Solicita `80m` de CPU (`50m + 80m = 130m > 100m`). |

---

## 🛠️ Instrucciones Paso a Paso

### 1️⃣ Preparar el entorno

Desde la raíz del repositorio, usando el clúster de [preparación](../00-environment-setup/README.md) (si no existe, ejecuta `make cluster-up`):

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
make lab-11
```

> **Salida esperada:** se aplican `LimitRange`, `ResourceQuota` y `pod/cliente` en el namespace `lab-11`.

---

### 2️⃣ Verificar y recoger evidencia

Ejecuta la prueba automatizada e inspecciona el estado de la cuota y del `LimitRange`:

```bash
make test-11
kubectl -n lab-11 describe quota equipo
kubectl -n lab-11 describe limitrange predeterminados
```

> **🎯 Qué debes observar:**
> - `requests.cpu` muestra **`50m`** usados de **`100m`** (saldo libre: `50m`).
> - `make test-11` comprueba que `pod/cliente` recibió `limits.cpu: 100m` del `LimitRange`.
> - La simulación de `exceso.yaml` devuelve `Rechazo confirmado · exceeded quota: equipo`.

---

### 3️⃣ Reto práctico · Ajustar la solicitud al saldo exacto

Modifica en memoria la solicitud de CPU de `80m` a `50m` (`50m + 50m = 100m`) y confirma que el servidor admite la simulación **sin** aumentar el uso real en `quota/equipo`:

```bash
sed 's/cpu: 80m/cpu: 50m/' 11-resource-quotas/exceso.yaml \
  | kubectl -n lab-11 create --dry-run=server -f -
kubectl -n lab-11 get quota equipo
```

> **Pregunta de repaso:** ¿Por qué el uso de `requests.cpu` sigue en `50m` después del comando anterior?

---

### 4️⃣ Limpieza

Elimina el namespace `lab-11` y sus recursos asociados:

```bash
make clean-11
```

---

## 📚 Conceptos Clave para Producción y CKS

- **Cuotas y `LimitRange` juntos:** si un namespace tiene `ResourceQuota` pero no `LimitRange`, cualquier Pod que omita `resources.requests` será rechazado.
- **Orden de admisión:** `LimitRange` (mutación) rellena los valores por defecto **antes** de que `ResourceQuota` (validación) sume el total.
- **Memoria vs CPU:** superar `requests.memory` bloquea la creación; superar `limits.memory` provoca `OOMKilled` (`Exit Code 137`), mientras que la CPU solo sufre *throttling*.

---

⬅️ [Lab 10: Pod Security Admission](../10-pod-security/README.md) · 🏠 [Volver al itinerario](../README.md) · ➡️ [Lab 12: Tokens proyectados](../12-projected-tokens/README.md)
