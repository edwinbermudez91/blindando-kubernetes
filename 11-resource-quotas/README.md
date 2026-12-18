# 11 · Cuotas de recursos

**Objetivo** · Distinguir solicitudes, límites y cuota. Tiempo estimado de 20 minutos.

El [LimitRange](limites.yaml) asigna al [cliente](carga.yaml) una solicitud de 50m y un límite de 100m. ResourceQuota contabiliza las solicitudes. El [segundo pod](exceso.yaml) pide 80m, por lo que el equipo necesitaría 130m frente a una cuota de 100m.

```mermaid
flowchart LR
    A["Cuotas de recursos"] --> B["50m de CPU"]
    B --> C["50m disponibles"]
    A --> D["50m más 80m"]
    D --> E["Supera 100m"]
    classDef good fill:#dcfce7,stroke:#15803d,color:#14532d
    classDef stop fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d
    class C good
    class E stop
    linkStyle 0,1 stroke:#16a34a,stroke-width:3px
    linkStyle 2,3 stroke:#dc2626,stroke-width:3px
```

## 1. Preparar

Desde la raíz, usa el clúster de [preparación](../00-environment-setup/README.md). Si aún no existe, ejecuta `make cluster-up`. Trabaja en una terminal dedicada. El namespace `lab-11` queda reservado para esta práctica.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
make lab-11
```

## 2. Verificar y recoger evidencia

Busca 50m usados sobre 100m en requests.cpu y el mensaje `exceeded quota: equipo`. Guarda el cálculo que explica el rechazo.

```bash
make test-11
kubectl -n lab-11 describe quota equipo
kubectl -n lab-11 describe limitrange predeterminados
```

## 3. Reto

Prueba una segunda solicitud que consuma exactamente el saldo. Explica por qué el uso registrado sigue en 50m tras la simulación.

```bash
sed 's/cpu: 80m/cpu: 50m/' 11-resource-quotas/exceso.yaml | kubectl -n lab-11 create --dry-run=server -f -
```

## 4. Limpiar

El comando elimina el namespace del ejercicio y todo su contenido. Conserva el clúster si vas a continuar.

```bash
make clean-11
```

[Volver al itinerario](../README.md)
