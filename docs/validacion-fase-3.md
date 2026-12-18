# Validación de las nueve ampliaciones

Se ejecutaron los laboratorios 01 a 09 y sus pruebas base en Kind con Kubernetes 1.34.0. El 08 utilizó un clúster independiente. Los resultados dependen de las versiones e imágenes del ensayo. Las [guías de práctica](practicas.md) explican cómo repetir cada comprobación.

| Laboratorio | Evidencia observada |
| --- | --- |
| 01 · Gateway API | HTTP redirigió con 301 y HTTPS respondió 200. El Gateway rechazó la ruta de otro equipo con `NotAllowedByListeners`. |
| 02 · CIS | Dos auditorías devolvieron 56 PASS, 12 FAIL y 17 WARN cada una. El comparador confirmó que persistían los mismos fallos y advertencias. Se usaron muestras locales para los cambios de estado. |
| 03 · Trivy | El operador generó informes de vulnerabilidades y configuración. Los inventarios CycloneDX dieron 142 y 42 identificadores distintos de bibliotecas. Estos recuentos por sí solos no miden el riesgo. La API avisó, denegó y admitió los casos previstos en simulación de servidor. |
| 04 · RBAC | Se comprobaron 12 decisiones de autorización y se repitió la matriz tras retirar y reponer el vínculo de rol. |
| 05 · Red | Con Calico, el acceso entre namespaces pasó de permitido a bloqueado, se recuperó al aplicar la excepción y se bloqueó al retirarla. Se verificaron DNS y los controles de conectividad. |
| 06 · Falco | El analizador agrupó eventos JSON reales. Con el simulador detenido, Falco siguió disponible sin nuevas alertas del simulador durante la ventana de 30 segundos. Al reanudarlo se detectó el nuevo pod. |
| 07 · Secretos | El Secret se recreó con otro UID. La sesión revocada recibió 403. El servicio respondió 200, 401 y 200 al rotar la clave y actualizar el consumidor. |
| 08 · Cifrado | Se tomó una instantánea de etcd antes de rotar. El Secret ficticio siguió siendo legible con ambas configuraciones. El prefijo en etcd pasó de `key1` a `key2` al reescribirlo y la API devolvió el mismo valor. Se usaron archivos separados dentro del nodo Kind para conservar el montaje original de solo lectura. |
| 09 · Monitorización | La API de Grafana devolvió los tres paneles. Con la ruta de métricas alterada se observó Pending a las 08:43:36 y Firing a las 08:45:38. Alertmanager recibió la alerta. Tras restaurar la ruta se observó Inactive a las 08:47:39 y el destino volvió a UP. |

## Alcance de las pruebas

- `make validate` superó 26 pruebas locales, incluidas las nueve que también pueden ejecutarse con `make practicas`.
- `make schemas` validó 73 recursos de 47 archivos sin omisiones. Se comprobaron cinco escenarios de alertas con promtool y se revisaron los flujos con actionlint.
- Para evitar saturar el nodo local, la instalación automatizada de Trivy limita los escaneos a `security-lab`, con un trabajo simultáneo y diez minutos de plazo por trabajo.
- La ejecución de GitHub Actions queda pendiente en el repositorio remoto. El ensayo del 08 cubrió la rotación en Kind. La restauración completa de una instantánea y la integración con un KMS externo quedan fuera de esta prueba.
