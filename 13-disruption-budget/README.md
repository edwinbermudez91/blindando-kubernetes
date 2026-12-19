# 🔄 Lab 13: Presupuesto de Interrupciones (`PodDisruptionBudget`)

> ⬅️ [Anterior: Lab 12](../12-projected-tokens/README.md) · 🏠 [Inicio](../README.md) · [Siguiente: Proyectos](../proyectos/README.md) ➡️

> **[Ruta automatizada](../00-environment-setup/README.md)** · Desde la raíz, ejecuta `make lab-13`, comprueba con `make test-13` y al terminar usa `make clean-13`.

Durante tareas de mantenimiento (actualizaciones de nodos, parches de kernel o `kubectl drain`), Kubernetes necesita desalojar Pods de forma controlada sin dejar tus servicios fuera de línea. Un **`PodDisruptionBudget` (PDB)** define cuántas réplicas deben permanecer disponibles ante **interrupciones voluntarias**.

---

## 🎯 Objetivos de Aprendizaje

- Definir un `PodDisruptionBudget` que seleccione las réplicas de un `Deployment` por etiqueta (`app: web`).
- Interpretar en vivo las métricas **`CURRENT`**, **`DESIRED`** y **`ALLOWED DISRUPTIONS`**.
- Observar cómo `disruptionsAllowed` pasa de `1` a `0` al subir `minAvailable` de `1` a `2`.
- Distinguir una **interrupción voluntaria** (protegida por PDB) de una **involuntaria** (fallo de nodo o hardware).

---

## 🗺️ Margen de Desalojo en `lab-13`

```mermaid
flowchart TB
    accTitle: Margen de interrupciones voluntarias con PodDisruptionBudget en lab-13
    A["Deployment · web<br/>2 réplicas sanas (app=web)"]:::core --> B["PDB · minAvailable: 1"]
    B --> C["✅ disruptionsAllowed: 1<br/>Se permite 1 desalojo voluntario"]:::ok
    A --> D["PDB · minAvailable: 2"]
    D --> E["❌ disruptionsAllowed: 0<br/>Sin margen para drenar"]:::bad

    classDef default fill:#eff6ff,stroke:#2563eb,color:#172554,stroke-width:1.5px
    classDef core fill:#164e63,stroke:#155e75,color:#ffffff,stroke-width:1.5px
    classDef ok fill:#dcfce7,stroke:#15803d,color:#14532d,stroke-width:1.5px
    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:1.5px

    linkStyle default stroke:#159447,stroke-width:2.5px
    linkStyle 3 stroke:#e13b40,stroke-width:2.5px
```

---

## 📋 Manifiestos del Laboratorio

| Archivo | Recurso | Propósito clave |
| :--- | :--- | :--- |
| [`namespace.yaml`](namespace.yaml) | `Namespace/lab-13` | Espacio aislado para el ejercicio. |
| [`carga.yaml`](carga.yaml) | `Deployment/web` | Mantiene `replicas: 2` endurecidas (`runAsNonRoot`, UID `10001`). |
| [`presupuesto.yaml`](presupuesto.yaml) | `PodDisruptionBudget/web` | Exige `minAvailable: 1` para los Pods con `app: web`. |

---

## 🛠️ Instrucciones Paso a Paso

### 1️⃣ Preparar el entorno

Desde la raíz del repositorio, usando el clúster de [preparación](../00-environment-setup/README.md) (si no existe, ejecuta `make cluster-up`):

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
make lab-13
```

> **Salida esperada:** se despliegan `deploy/web` (2 réplicas) y `pdb/web` (`minAvailable: 1`) en `lab-13`.

---

### 2️⃣ Verificar y recoger evidencia

La prueba automatizada verifica el margen inicial (`disruptionsAllowed=1`), eleva temporalmente `minAvailable` a `2` para comprobar que el margen cae a `0` y restaura el manifiesto original (sin drenar nodos).

*(Opcional)* Abre una segunda terminal con el mismo `KUBECONFIG` y ejecuta `kubectl -n lab-13 get pdb web -w` antes de lanzar `make test-13` para ver la transición en vivo:

```bash
make test-13
kubectl -n lab-13 get pods -l app=web
kubectl -n lab-13 get pdb web
```

> **🎯 Qué debes observar:**
> - Durante la prueba, `ALLOWED DISRUPTIONS` cambia de **`1` → `0` → `1`**.
> - Al finalizar, ambos Pods siguen `Running` y `pdb/web` vuelve a `MIN AVAILABLE: 1`, `ALLOWED DISRUPTIONS: 1`.

---

### 3️⃣ Reto práctico · Analizar los tres contadores del PDB

Extrae los valores numéricos de estado y relaciónalos con la fórmula del margen (`currentHealthy - desiredHealthy`):

```bash
kubectl -n lab-13 get pdb web -o jsonpath='{.status.currentHealthy} {.status.desiredHealthy} {.status.disruptionsAllowed}'; echo
```

> **Salida esperada:** `2 1 1`  
> **Preguntas de repaso:**
> 1. ¿Qué margen quedaría si una de las 2 réplicas dejara de estar sana?
> 2. ¿Un PDB impide que se pierda un nodo físicamente o que un proceso sufra `OOMKilled`?

---

### 4️⃣ Limpieza

Elimina el namespace `lab-13` y todos sus recursos:

```bash
make clean-13
```

---

## 📚 Conceptos Clave para Producción y CKS

- **Voluntarias vs involuntarias:** los PDB solo gobiernan desalojos voluntarios (ej. `Eviction API` / `kubectl drain`). No protegen ante caídas de red, fallos de disco o `OOMKilled`.
- **Cuidado con bloquear drenajes:** fijar `minAvailable` igual al número de réplicas (o `maxUnavailable: 0`) deja `disruptionsAllowed: 0` y bloquea indefinidamente las actualizaciones de nodos.
- **Uso de porcentajes:** en Deployments que escalan con HPA, suele ser más seguro usar porcentajes (ej. `minAvailable: "50%"` o `maxUnavailable: "25%"`) en lugar de enteros fijos.

---

⬅️ [Lab 12: Tokens proyectados](../12-projected-tokens/README.md) · 🏠 [Volver al itinerario](../README.md) · [Siguiente: Proyectos](../proyectos/README.md) ➡️
