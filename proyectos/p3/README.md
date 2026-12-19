# P3 · Decidir un mantenimiento con cuota limitada

> ⬅️ [Anterior: P2](../p2/README.md) · 🏠 [Inicio](../../README.md)

Operaciones quiere añadir una réplica antes del mantenimiento. Calcula primero cuánta CPU queda y cuántas interrupciones voluntarias admite el presupuesto. Usa las [cuotas](../../11-resource-quotas/limites.yaml), el [presupuesto](../../13-disruption-budget/presupuesto.yaml) y el [perfil de admisión](../../10-pod-security/namespace.yaml).

[Preparación y evaluación](../README.md)

```mermaid
flowchart LR
    A["Dos réplicas · 100m"] -->|"Cuota agotada"| B["Tercera solicitud rechazada"]
    A -->|"Reducir a una"| C["50m libres · sin margen de desalojo"]
    C -->|"Restaurar dos"| D["Una interrupción permitida"]
    linkStyle 0,1 stroke:#dc2626,stroke-width:3px
    linkStyle 2 stroke:#16a34a,stroke-width:3px
```

## Ejecutar y contrastar

Las réplicas simulan capacidad con procesos de espera. El objetivo es observar los controladores de Kubernetes. Para seguir los cambios, abre una segunda terminal con el mismo KUBECONFIG y ejecuta `kubectl -n proyecto-p3 get pdb web -w` tras el despliegue.

```bash
make proyecto-p3
make test-p3
kubectl -n proyecto-p3 get quota,pdb,deploy
```

| Réplicas sanas | CPU solicitada | Interrupciones permitidas | Nueva solicitud de 50m |
| --- | --- | --- | --- |
| 2 | 100m | 1 | Rechazada |
| 1 | 50m | 0 | Admitida en simulación |
| 2 | 100m | 1 | Sin saldo |

La prueba modifica el número deseado de réplicas. El PDB informa del margen de desalojo voluntario y no impide el escalado manual. Si una réplica tarda en terminar, espera a que se libere la cuota antes de concluir que la recuperación falló.

**Reto.** Calcula las solicitudes de tres réplicas de 50m y 16Mi cada una. Identifica qué límite de la cuota actual habría que ampliar para admitirlas sin bajar de dos réplicas. Justifica si aprobarías el mantenimiento con una sola réplica sana.

Recoge la evidencia y retira el proyecto.

```bash
make clean-p3
```

---

<div align="center">

⬅️ [Anterior: P2](../p2/README.md) · 🏠 [Inicio](../../README.md)

</div>
