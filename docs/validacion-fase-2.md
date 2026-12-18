# Validación de la automatización

Se comprobaron las rutas de Make de los nueve módulos, los manifiestos, las plantillas Helm y los workflows. **La ejecución completa en clúster queda pendiente.** Las pruebas de la [fase 1](validacion-fase-1.md) corresponden a otra ejecución.

| Comprobación | Resultado | Alcance |
| --- | --- | --- |
| `make validate` | 17 pruebas aprobadas | Contratos por módulo, protecciones del contexto, errores de red y ciclo de Make con clientes simulados |
| `make charts` | 7 charts renderizados | Envoy, Trivy, Falco, Sealed Secrets, OpenBao, Prometheus y Kyverno |
| `make schemas` | 59 objetos válidos en 40 archivos, sin omisiones | Kubeconform 0.7.0, esquemas de Kubernetes 1.34 y CRD extraídos de los charts |
| `actionlint` | Ambos workflows sin diagnósticos | Análisis local de GitHub Actions |
| Mermaid | Diagrama del 00 renderizado | Chrome local |

## Qué falta comprobar en ejecución

En Docker Desktop sobre arm64, Kind no logró iniciar de forma estable el nodo temporal con Kubernetes 1.34.0. El primer inicio agotó la espera del plano de control. El intento de cifrado y el reintento del perfil principal se detuvieron durante la preparación de los nodos, antes de poder probar las aplicaciones. Kind retiró los nodos fallidos. No se modificó el contexto habitual. Minikube y la guía para VM no se ejecutaron en este equipo.

En un entorno con Docker operativo, sigue el [laboratorio 00](../00-environment-setup/README.md) o selecciona la opción `todos` del [workflow manual](../.github/workflows/integration.yml). Comprueba especialmente la denegación de ambos clientes en el estado aislado del 05, el acceso exclusivo del frontend al final, la lectura del 08 por la API y el estado UP del target del 09. La simulación local de comandos no acredita estos resultados.
