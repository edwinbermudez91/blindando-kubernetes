# Cierre del plan de mejora

| Fase | Resultado | Evidencia |
| --- | --- | --- |
| 1 | Estandarización de los módulos originales | [Revisión inicial](validacion-fase-1.md) |
| 2 | Entorno 00 y automatización | [Pruebas de automatización](validacion-fase-2.md) |
| 3 | Nueve prácticas avanzadas | [Validación de los módulos 01–09](validacion-fase-3.md) |
| 4 | Cuatro laboratorios nuevos | [Validación de los módulos 10–13](validacion-fase-4.md) |
| 5 | Tres proyectos integradores | [Guías y evaluación](../proyectos/README.md) |

## Pruebas de la fase 5

Se ejecutó `make proyectos` sobre un clúster Kind independiente con Kubernetes 1.34.0 y Calico. El primer arranque agotó la espera del servidor de la API. El segundo completó los tres ciclos de despliegue, prueba y limpieza. Se comprobó la ausencia de los namespaces de proyecto antes de retirar el clúster.

| Escenario | Observación | Alcance |
| --- | --- | --- |
| P1 | La cuenta pudo listar pods locales, perdió el permiso al retirar el vínculo y lo recuperó al restaurarlo. Se denegaron la lectura de Secrets y el listado en default. | Se comprobaron el montaje y la autorización por impersonación. No se validó el token contra un servicio de informes. |
| P2 | El cliente obtuvo pedido-42, agotó la espera al perder la etiqueta y recibió el mismo contenido al recuperarla. | Se utilizó la IP interna del pod con Calico. |
| P3 | Al pasar de dos réplicas a una y volver a dos, el margen fue 1 → 0 → 1. La API rechazó la solicitud adicional con la cuota llena y la admitió en simulación al liberarse 50m. | Se escaló una carga de prueba sin drenar nodos. |

## Comprobaciones del repositorio

- `make validate` superó 37 pruebas locales, incluidas las de restauración ante errores y protección frente al reemplazo del namespace.
- Kubeconform validó los cinco recursos nuevos de los tres archivos YAML de proyectos sin omisiones.
- Se comprobaron 68 archivos YAML, los enlaces internos y la sintaxis de los flujos con actionlint.
- La opción `proyectos` del flujo manual ejecuta la serie en Kind. La ejecución remota en GitHub Actions y el perfil Minikube no se probaron en esta fase. Las pruebas en vivo de los módulos 01–13 corresponden a las fases anteriores.
