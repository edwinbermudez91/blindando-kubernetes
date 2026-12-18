# Nueve prácticas de profundización

Elige un módulo después de completar su guía base. La ampliación es independiente de `make lab-NN`. Requiere el entorno del módulo, excepto en los ejercicios locales señalados en cada guía. Reserva unas **3 h 40 min** para la serie completa, sin contar instalaciones.

| Práctica | Tiempo | Resultado |
| --- | --- | --- |
| [01 · HTTPS y límites entre equipos](../01-gateway-api/practica/README.md) | 25 min | Demuestra que solo demo-app puede publicar contenido por HTTPS mientras la plataforma conserva el control de la redirección. |
| [02 · Comparación de auditorías CIS](../02-kube-bench/practica/README.md) | 20 min | Determina qué controles cambiaron aunque dos informes tengan el mismo número de fallos. |
| [03 · Inventario de imágenes y admisión progresiva](../03-trivy-k8s/practica/README.md) | 30 min | Compara las bibliotecas de dos imágenes y verifica la diferencia entre avisar y denegar una creación de Pod. |
| [04 · Separación de funciones y revocación](../04-rbac-minimum-privilege/practica/README.md) | 15 min | Separa el equipo que observa aplicaciones del que revisa eventos y comprueba que la revocación no afecte a terceros. |
| [05 · Salida mínima, DNS y comunicación entre namespaces](../05-network-policies/practica/README.md) | 25 min | Mantén el acceso al backend y concede una única excepción hacia otro namespace. |
| [06 · Clasificar alertas y verificar la contención](../06-falco-overview/practica/README.md) | 20 min | Distingue varias ejecuciones de un mismo proceso de incidentes independientes y comprueba el cese de actividad. |
| [07 · Recuperación de Secrets y revocación de sesiones](../07-secrets/practica/README.md) | 25 min | Compara qué sucede al retirar una credencial gestionada por un controlador y una sesión emitida por OpenBao. |
| [08 · Rotación gradual de la clave de cifrado](../08-encryption-at-rest/practica/README.md) | 35 min | Ensaya una rotación manteniendo la capacidad de leer los datos escritos con la clave anterior. |
| [09 · De una métrica ausente a una alerta verificable](../09-monitoring-prometheus-grafana/practica/README.md) | 25 min | Distingue un operador sin métricas de una aplicación sin vulnerabilidades notificadas. |

## Comprobaciones reproducibles

Desde la raíz, usa `make practicas` para las nueve pruebas locales o `make validate` para la suite completa. Necesitas Bash, OpenSSL, Python 3 y PyYAML. Los casos locales usan datos de ejemplo y clientes simulados. Conserva las evidencias del clúster para acreditar los resultados en vivo.

El [workflow manual](../.github/workflows/integration.yml) ejecuta Trivy para el 03 y Promtool para el 09 en runners Linux x86-64. Los hallazgos de las imágenes de ejemplo se muestran para revisión. La prueba de Alertmanager en el clúster y las demás ampliaciones se realizan desde cada guía.

## Entrega y evaluación

Entrega un informe corto por ejercicio. Registra contexto y versiones, una hipótesis, los resultados antes y después, el motivo de cualquier diferencia y la comprobación de retirada. Omite tokens, claves, contraseñas y datos internos. Usa datos ficticios. No publiques logs completos.

| Criterio | Puntos |
| --- | ---: |
| Reproducir el escenario y registrar las condiciones iniciales | 2 |
| Demostrar el resultado esperado y el caso de fallo o contraste | 4 |
| Resolver el reto con una explicación basada en la evidencia | 2 |
| Restaurar el estado y proteger las credenciales | 2 |

Se recomienda aprobar con 8/10 y evidencia del control principal. Una instalación fallida o un comando sin permisos no prueban que un control funcione.

[Volver al índice](../README.md)

[Consultar los resultados de validación de la fase 3](validacion-fase-3.md)
