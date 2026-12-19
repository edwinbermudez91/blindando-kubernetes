# Fase 5 · Proyectos integradores

> ⬅️ [Anterior: Lab 13](../13-disruption-budget/README.md) · 🏠 [Inicio](../README.md) · [Siguiente: P1](./p1/README.md) ➡️

Un equipo de pedidos necesita revisar permisos, separar el tráfico interno y programar un mantenimiento. Cada proyecto reproduce una decisión del equipo en un namespace independiente. Puedes hacerlos en cualquier orden. Reserva 90 minutos para resolver los tres.

| Proyecto | Laboratorios | Decisión | Tiempo |
| --- | --- | --- | --- |
| [P1 · Acceso temporal](p1/README.md) | 04, 10, 12 | ¿Puede el equipo retirar un permiso sin reemplazar el pod? | 25 min |
| [P2 · Aislamiento de pedidos](p2/README.md) | 05, 10 | ¿Cómo demostrar que el bloqueo depende de la política? | 30 min |
| [P3 · Mantenimiento con cuota](p3/README.md) | 10, 11, 13 | ¿Hay margen para otra réplica o para un desalojo? | 35 min |

## Preparación común

Sigue el [laboratorio 00](../00-environment-setup/README.md). Desde la raíz, en una terminal dedicada, crea el entorno si aún no existe. Usa Kind con Calico para reproducir el perfil de integración.

```bash
make doctor
make cluster-up
export KUBECONFIG="$PWD/.lab/kind/config"
kubectl config current-context
```

Para estudiar cada escenario, usa su guía. Para ejecutar la serie completa y limpiar cada namespace después de pasar sus pruebas, usa `make proyectos`. No mezcles ambas modalidades en el mismo entorno. Si falla un proyecto, conserva el namespace para diagnóstico. Repite `make test-p1` o usa `make clean-p1` cambiando el identificador según corresponda.

Los namespaces `proyecto-p1`, `proyecto-p2` y `proyecto-p3` son exclusivos. El programa registra su UID y rechaza una limpieza si ha cambiado. Al finalizar todos los ejercicios, `make cluster-down` retira el clúster completo del curso.

## Entrega y evaluación

Completa una [ficha de evidencia](evidencia.md) por proyecto. Guarda solo estados, códigos y nombres ficticios. No registres tokens, archivos kubeconfig ni credenciales.

| Criterio por proyecto | Puntos |
| --- | ---: |
| Predicción antes de ejecutar y control que la fundamenta | 2 |
| Evidencias del estado inicial y del cambio, con el motivo exacto | 3 |
| Recuperación comprobada y limpieza | 2 |
| Resolución del reto y explicación de un límite de la prueba | 3 |

Se aprueba cada proyecto con 8/10 y evidencia de recuperación. La puntuación máxima conjunta es 30.

[Volver al itinerario](../README.md)
