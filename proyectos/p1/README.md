# P1 · Acceso temporal al inventario

> ⬅️ [Anterior: Proyectos](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: P2](../p2/README.md) ➡️

Un servicio de informes necesita consultar la lista de pods durante una revisión. El equipo debe poder revocar ese permiso manteniendo la carga en ejecución.

[Preparación y evaluación](../README.md) · [RBAC](../../04-rbac-minimum-privilege/README.md) · [Admisión](../../10-pod-security/README.md) · [Tokens](../../12-projected-tokens/README.md)

```mermaid
flowchart LR
    A["Cuenta lector"] --> B["Rol consulta"]
    B --> C["Listar pods locales"]
    A --> D["Leer Secrets"]
    A --> E["Listar pods en default"]
    linkStyle 0,1 stroke:#16a34a,stroke-width:3px
    linkStyle 2,3 stroke:#dc2626,stroke-width:3px
```

## Preparar y predecir

Revisa [el vínculo y el rol](acceso.yaml). Anota las tres decisiones de acceso que esperas. El pod usa el perfil restricted y solicita un token para informes.lab.

```bash
make proyecto-p1
kubectl -n proyecto-p1 get pod cliente -o custom-columns=UID:.metadata.uid,CUENTA:.spec.serviceAccountName
make test-p1
kubectl -n proyecto-p1 get pod cliente -o custom-columns=UID:.metadata.uid,CUENTA:.spec.serviceAccountName
```

## Interpretar y resolver

La prueba comprueba el archivo proyectado y la ausencia del montaje automático. Evalúa permisos mediante impersonación de la cuenta. Debes ver permiso local, dos denegaciones, pérdida del permiso local al retirar el vínculo y recuperación al reponerlo. El UID del pod debe mantenerse.

**Reto.** Explica por qué poder listar pods mediante impersonación no demuestra que la API acepte el token de audiencia informes.lab. Verifica además que la cuenta no pueda eliminar pods. El código 1 acompañado de `no` es el resultado esperado.

```bash
kubectl auth can-i delete pods -n proyecto-p1 --as=system:serviceaccount:proyecto-p1:lector
```

Si falla la restauración, inspecciona el RoleBinding y vuelve a aplicar el archivo antes de repetir. Registra la evidencia y retira el proyecto.

```bash
make clean-p1
```

---

<div align="center">

⬅️ [Anterior: Proyectos](../README.md) · 🏠 [Inicio](../../README.md) · [Siguiente: P2](../p2/README.md) ➡️

</div>
