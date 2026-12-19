# P2 · Aislar la API de pedidos

> ⬅️ [Anterior: P1](../p1/README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: P3](../p3/README.md) ➡️

Una API devuelve el pedido ficticio 42. El equipo necesita demostrar que el acceso cambia con la identidad declarada del cliente y que la API sigue disponible.

[Preparación y evaluación](../README.md) · [Red](../../05-network-policies/README.md) · [Admisión](../../10-pod-security/README.md)

```mermaid
flowchart LR
    A["Cliente autorizado"] -->|"TCP 8080"| B["API interna"]
    C["Cliente sin etiqueta"] -->|"Bloqueado"| D["Política de entrada"]
    B --> E["pedido-42"]
    linkStyle 0,2 stroke:#16a34a,stroke-width:3px
    linkStyle 1 stroke:#dc2626,stroke-width:3px
```

## Desplegar y observar

Lee la [política](red.yaml) y la [API](api.yaml). Identifica qué selector elige el destino y cuál limita los orígenes. Ambos pods usan el perfil restricted.

```bash
make proyecto-p2
kubectl -n proyecto-p2 get pods --show-labels
make test-p2
kubectl -n proyecto-p2 describe networkpolicy acceso-api
```

## Interpretar y resolver

La prueba consulta directamente la IP del pod de la API, valida el cuerpo de la respuesta, retira la etiqueta del cliente y espera un timeout. Al reponerla exige de nuevo el contenido original. Un error al ejecutar el comando o una respuesta HTTP incorrecta deben interrumpir la prueba.

**Reto.** Comprueba si el cliente puede cambiar etiquetas por sí mismo. En el entorno base se espera `no` con código 1. Explica qué riesgo supondría autorizarlo a modificar su propio pod.

```bash
kubectl auth can-i patch pods -n proyecto-p2 --as=system:serviceaccount:proyecto-p2:default
```

Si el tráfico sigue permitido, revisa Calico y otras políticas que permitan la entrada. Si falta la etiqueta tras una interrupción, repón `acceso=autorizado` en el cliente. Guarda la evidencia y limpia.

```bash
make clean-p2
```

---

<div align="center">

⬅️ [Anterior: P1](../p1/README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: P3](../p3/README.md) ➡️

</div>
