# Fase 4 · Validación de los módulos 10 a 13

Se desplegaron los cuatro módulos en un Kind temporal con Kubernetes 1.34.0 y Calico. Cada módulo usó un namespace propio. Las pruebas se ejecutaron dos veces sobre las mismas cargas para comprobar que se pueden repetir.

| Guía | Resultado observado | Comprobación adicional |
| --- | --- | --- |
| [10 · Admisión](../10-pod-security/README.md) | El cliente llegó a Ready y la API rechazó el pod que permitía escalada. | Al desactivar la escalada, la simulación del servidor admitió el pod. |
| [11 · Cuotas](../11-resource-quotas/README.md) | El cliente recibió una solicitud de 50m y un límite de 100m. La cuota rechazó 80m adicionales. | La API admitió una solicitud adicional de 50m en simulación. |
| [12 · Identidad](../12-projected-tokens/README.md) | Se comprobó el archivo proyectado, la ausencia del montaje automático y el valor de audiencia y duración solicitado. | RBAC denegó a lector el permiso de leer Secrets. No se probó la expiración ni se expuso el token. |
| [13 · Disponibilidad](../13-disruption-budget/README.md) | Con dos réplicas listas, el margen bajó de una interrupción a cero y volvió a una al restaurar el presupuesto. | Se verificó el estado del controlador sin drenar el nodo. |

La primera limpieza del 11 agotó la espera con el pod en terminación. Tras ajustar el tiempo de cierre de las cargas y la espera de limpieza, se repitió el ciclo completo de despliegue, prueba y retirada de los cuatro módulos con éxito.

## Repetir las pruebas

Desde la raíz, tras preparar el [entorno 00](../00-environment-setup/README.md), reserva los namespaces lab-10 a lab-13 exclusivamente para estos módulos. La limpieza elimina su contenido.

```bash
make validate
for n in 10 11 12 13; do
  make "lab-$n" "test-$n" "clean-$n" || break
done
```

Las 31 pruebas locales incluyen los contratos de los módulos anteriores y el rechazo de la limpieza cuando cambia el UID del namespace. Se validó la sintaxis de los flujos con actionlint. La ejecución remota en GitHub Actions y el perfil Minikube quedan fuera de este ensayo.
