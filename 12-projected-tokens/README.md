# 12 · Tokens proyectados

**Objetivo** · Limitar la exposición de la identidad del pod. Tiempo estimado de 20 minutos.

La [cuenta lector](cuenta.yaml) y el [pod](carga.yaml) desactivan el montaje automático. Un volumen de solo lectura solicita un token para la audiencia ficticia `informes.lab`. La prueba comprueba la configuración y la presencia del archivo sin imprimir la credencial.

```mermaid
flowchart LR
    A["Tokens proyectados"] --> B["Proyección explícita"]
    B --> C["informes.lab · 600 s"]
    A --> D["Montaje automático"]
    D --> E["Desactivado"]
    classDef good fill:#dcfce7,stroke:#15803d,color:#14532d
    classDef stop fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d
    class C good
    class E stop
    linkStyle 0,1 stroke:#16a34a,stroke-width:3px
    linkStyle 2,3 stroke:#dc2626,stroke-width:3px
```

## 1. Preparar

Desde la raíz, usa el clúster de [preparación](../00-environment-setup/README.md). Si aún no existe, ejecuta `make cluster-up`. Trabaja en una terminal dedicada. El namespace `lab-12` queda reservado para esta práctica.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
make lab-12
```

## 2. Verificar y recoger evidencia

Anota la audiencia y la vigencia solicitada. El archivo proyectado debe existir y la ruta automática debe estar ausente. El ejercicio no incluye un servicio que valide el token.

```bash
make test-12
kubectl -n lab-12 get pod cliente -o jsonpath='{.spec.volumes[0].projected.sources[0].serviceAccountToken}'
```

## 3. Reto

Predice si la cuenta puede leer Secrets. En el entorno inicial debe devolver `no` y código 1. Explica qué determina la audiencia y qué determina RBAC.

```bash
kubectl -n lab-12 auth can-i get secrets --as=system:serviceaccount:lab-12:lector
```

## 4. Limpiar

El comando elimina el namespace del ejercicio y todo su contenido. Conserva el clúster si vas a continuar.

```bash
make clean-12
```

[Volver al itinerario](../README.md)
