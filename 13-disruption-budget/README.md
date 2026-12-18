# 13 · Interrupciones voluntarias

**Objetivo** · Medir el margen para mantenimiento. Tiempo estimado de 20 minutos.

El [Deployment](carga.yaml) mantiene dos réplicas. El [PodDisruptionBudget](presupuesto.yaml) selecciona ambas por la etiqueta app=web. La prueba eleva temporalmente el mínimo disponible a dos y restaura el manifiesto. Observa la capacidad de desalojo voluntario sin drenar nodos.

```mermaid
flowchart LR
    A["Interrupciones voluntarias"] --> B["Mínimo de 1"]
    B --> C["Una interrupción"]
    A --> D["Mínimo de 2"]
    D --> E["Sin margen"]
    classDef good fill:#dcfce7,stroke:#15803d,color:#14532d
    classDef stop fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d
    class C good
    class E stop
    linkStyle 0,1 stroke:#16a34a,stroke-width:3px
    linkStyle 2,3 stroke:#dc2626,stroke-width:3px
```

## 1. Preparar

Desde la raíz, usa el clúster de [preparación](../00-environment-setup/README.md). Si aún no existe, ejecuta `make cluster-up`. Trabaja en una terminal dedicada. El namespace `lab-13` queda reservado para esta práctica.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
make lab-13
```

## 2. Verificar y recoger evidencia

Con dos pods sanos, disruptionsAllowed pasa de 1 a 0 y vuelve a 1. Para observar la transición, abre otra terminal con el mismo KUBECONFIG y ejecuta `kubectl -n lab-13 get pdb web -w` antes de la prueba.

```bash
make test-13
kubectl -n lab-13 get pods -l app=web
kubectl -n lab-13 get pdb web
```

## 3. Reto

Relaciona los tres valores. ¿Qué margen quedaría si una réplica dejara de estar sana? Distingue un desalojo voluntario de la pérdida de un nodo.

```bash
kubectl -n lab-13 get pdb web -o jsonpath='{.status.currentHealthy} {.status.desiredHealthy} {.status.disruptionsAllowed}'
```

## 4. Limpiar

El comando elimina el namespace del ejercicio y todo su contenido. Conserva el clúster si vas a continuar.

```bash
make clean-13
```

[Volver al itinerario](../README.md)
