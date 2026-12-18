# 10 · Pod Security Admission

**Objetivo** · Aplicar el perfil restricted. Tiempo estimado de 15 minutos.

Compara [la carga válida](carga.yaml) con [el caso rechazado](rechazado.yaml). La etiqueta de [admisión](namespace.yaml) fija el perfil restricted en v1.34. Ambos pods se ejecutan con UID 10001 y descartan todas las capacidades. La diferencia relevante es `allowPrivilegeEscalation`.

```mermaid
flowchart LR
    A["Pod Security Admission"] --> B["Pod sin escalada"]
    B --> C["Admitido"]
    A --> D["Escalada habilitada"]
    D --> E["Rechazado"]
    classDef good fill:#dcfce7,stroke:#15803d,color:#14532d
    classDef stop fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d
    class C good
    class E stop
    linkStyle 0,1 stroke:#16a34a,stroke-width:3px
    linkStyle 2,3 stroke:#dc2626,stroke-width:3px
```

## 1. Preparar

Desde la raíz, usa el clúster de [preparación](../00-environment-setup/README.md). Si aún no existe, ejecuta `make cluster-up`. Trabaja en una terminal dedicada. El namespace `lab-10` queda reservado para esta práctica.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
make lab-10
```

## 2. Verificar y recoger evidencia

El cliente queda Ready. La simulación de creación devuelve `violates PodSecurity`. Identifica la etiqueta que aplica el perfil y el campo que causa el rechazo.

```bash
make test-10
kubectl -n lab-10 get ns lab-10 --show-labels
kubectl -n lab-10 get pod cliente -o jsonpath='{.spec.containers[0].securityContext}'
```

## 3. Reto

Corrige solo ese campo en memoria. ¿Se admite ahora la solicitud? Comprueba que la simulación no creó un segundo pod.

```bash
sed 's/allowPrivilegeEscalation: true/allowPrivilegeEscalation: false/' 10-pod-security/rechazado.yaml | kubectl -n lab-10 create --dry-run=server -f -
```

## 4. Limpiar

El comando elimina el namespace del ejercicio y todo su contenido. Conserva el clúster si vas a continuar.

```bash
make clean-10
```

[Volver al itinerario](../README.md)
