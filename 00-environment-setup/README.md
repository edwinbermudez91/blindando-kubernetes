# 00 · Preparar, comprobar y retirar el entorno

> 🏠 [Inicio](../README.md) · [Siguiente: Lab 01](../01-gateway-api/README.md) ➡️

Al terminar tendrás un clúster de prácticas separado de tu contexto habitual y sabrás distinguir un fallo de despliegue de un control que realmente bloquea tráfico. Ejecuta los comandos `make` desde la raíz del repositorio, de uno en uno.

| Perfil | Uso | Gestión |
| --- | --- | --- |
| [Kind](kind/cluster.yaml) | Ruta predeterminada con Calico | `make cluster-up` |
| [Minikube](minikube/README.md) | Alternativa local sobre Docker | `make cluster-up PROFILE=minikube` |
| [kubeadm](kubeadm/README.md) | Práctica avanzada en una VM desechable | Preparación y recuperación manuales |

## Cómo se separan los entornos

```mermaid
flowchart TB
    accTitle: Preparación y ciclo de vida de los entornos de práctica
    A["make doctor<br/>Herramientas y Docker"] --> B{"¿Qué ejercicio vas a ejecutar?"}:::core
    B -->|"01–07 y 09–13"| C["make cluster-up<br/>Kind o Minikube con Calico"]
    C --> D["make bootstrap<br/>Namespace security-lab"]
    D --> E["make lab-NN<br/>Despliegue del ejercicio"]
    E --> F["make test-NN<br/>Verificación funcional"]:::ok
    F --> G["make clean-NN<br/>Retirar el ejercicio"]
    G --> H["make cluster-down<br/>Retirar el entorno principal"]:::close
    B -->|"08"| I["make lab-08<br/>Kind independiente con cifrado"]
    I --> J["make test-08<br/>Verificar etcd y la API"]:::ok
    J --> K["make clean-08<br/>Retirar el nodo y su clave"]:::close

    classDef default fill:#eff6ff,stroke:#2563eb,color:#172554,stroke-width:1.5px
    classDef core fill:#164e63,stroke:#155e75,color:#ffffff,stroke-width:1.5px
    classDef ok fill:#dcfce7,stroke:#15803d,color:#14532d,stroke-width:1.5px
    classDef close fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:1.5px
    linkStyle default stroke:#159447,stroke-width:2.5px
```

## 1. Comprobar el equipo

Necesitas Bash, Make, Python 3 con PyYAML, Docker en ejecución, Kind o Minikube, kubectl, Helm, curl y OpenSSL. Instala kubeseal para el 07. El 08 automatizado siempre requiere Kind. Usa una versión de kubectl compatible con Kubernetes 1.34. Prevé espacio para las imágenes y evita ejecutar todos los operadores a la vez.

```bash
python3 -m venv .venv
source .venv/bin/activate
python3 -m pip install PyYAML
make validate
make doctor
```

`make validate` comprueba los archivos y sus relaciones sin contactar con un clúster. `make charts` renderiza los seis charts de la ruta automática y el chart de Kyverno para Kubernetes 1.34 y requiere acceso a los registros o `CHART_DIR` con los paquetes correspondientes. El catálogo de versiones está en [charts.sh](../scripts/charts.sh).

Para validar también los esquemas instala Kubeconform 0.7.0 en el PATH y ejecuta `make schemas`. El comando procesa los manifiestos YAML versionados de los módulos 01–13, extrae los CRD de los charts y descarga los esquemas estándar de Kubernetes 1.34. Los archivos de valores se comprueban con Helm. El 08 se comprueba desde su plantilla con `make validate`.

## 2. Crear el entorno

```bash
make cluster-up
make bootstrap
make status
```

Kind usa un nodo y Calico 3.31.3. El instalador verifica la suma SHA-256 del manifiesto antes de aplicarlo. Espera a que el nodo, Calico y CoreDNS estén disponibles. `bootstrap` crea el namespace compartido `security-lab` y se puede repetir. Los operadores se instalan bajo demanda.

Los comandos gestionados usan un kubeconfig propio en `.lab/kind/config`. Para consultar el entorno desde otra terminal en la raíz, usa `kubectl --kubeconfig .lab/kind/config get nodes`. Para seguir una guía manual en una terminal dedicada, ejecuta `export KUBECONFIG="$PWD/.lab/kind/config"` y comprueba `kubectl config current-context`. No mezcles instalaciones manuales y automáticas con los mismos nombres.

## 3. Demostrar que la red está aislada

```bash
make lab-05
make test-05
make clean-05
```

| Prueba | frontend → backend | attacker → backend |
| --- | --- | --- |
| Inicial | Permitido | Permitido |
| Denegación de entrada | Bloqueado | Bloqueado |
| Excepción por etiqueta | Permitido | Bloqueado |

El despliegue se detiene si una comprobación falla. Si queda una política de una ejecución anterior, examina el estado y usa `make clean-05` antes de repetir. No confundas errores de descarga, falta de endpoints o fallos de `kubectl exec` con un bloqueo.

## 4. Recorrer los trece módulos

Sustituye NN por dos dígitos en `make lab-NN`, `make test-NN` y `make clean-NN`. Elige un módulo y completa su prueba antes de limpiar. Las guías amplían el escenario automatizado.

| Lab | Despliegue automático | Criterio de la prueba |
| --- | --- | --- |
| [01](../01-gateway-api/README.md) | Envoy, demo-app y HTTPRoute | Gateway programado y ruta aceptada con referencias resueltas |
| [02](../02-kube-bench/README.md) | Job con acceso al nodo de control | Job terminado y resumen CIS presente. Los hallazgos se revisan por separado |
| [03](../03-trivy-k8s/README.md) | Trivy Operator y demo-secure | Informes de vulnerabilidades y de configuración |
| [04](../04-rbac-minimum-privilege/README.md) | viewer, rol y pod sin montaje automático | Lectura local, denegación de borrado y de lectura externa, ausencia de token proyectado |
| [05](../05-network-policies/README.md) | Dos clientes, backend y dos políticas | Matriz anterior y repetición del estado final |
| [06](../06-falco-overview/README.md) | Falco, Falcosidekick y simulador | Alerta del simulador en los logs. Requiere kernel y driver compatibles |
| [07](../07-secrets/README.md) | Sealed Secrets estricto y OpenBao dev | Secret sincronizado y archivos inyectados en los dos servicios |
| [08](../08-encryption-at-rest/README.md) | Segundo Kind con cifrado desde el arranque | Prefijo de cifrado en etcd y valor original por la API |
| [09](../09-monitoring-prometheus-grafana/README.md) | Prometheus, Grafana y ServiceMonitor | Grafana disponible y target de Trivy en estado UP |
| [10](../10-pod-security/README.md) | Pod Security Admission | Aplicar el perfil restricted |
| [11](../11-resource-quotas/README.md) | Cuotas de recursos | Distinguir solicitudes, límites y cuota |
| [12](../12-projected-tokens/README.md) | Tokens proyectados | Limitar la exposición de la identidad del pod |
| [13](../13-disruption-budget/README.md) | Interrupciones voluntarias | Medir el margen para mantenimiento |

Para el 09 ejecuta primero `make lab-03` y conserva Trivy hasta después de `make clean-09`. El 08 funciona independientemente. Genera una clave aleatoria por clúster. La guía manual enseña la migración y recuperación. El 07 usa credenciales ficticias y pierde sus datos al retirar OpenBao.

### Validación en GitHub Actions

El [workflow de integración](../.github/workflows/integration.yml) se inicia manualmente desde **Actions → Laboratorios en Kind → Run workflow**. Elige un número o `todos`. Cada módulo se ejecuta en una máquina temporal con su propio clúster. La opción `todos` ejecuta hasta dos módulos simultáneos y conserva los resultados aunque falle otro módulo. Los eventos de push y pull request usan [validaciones locales](../.github/workflows/ci.yml) sin instalar operadores.

## 5. Cerrar la sesión

`make clean-NN` retira las aplicaciones del módulo iniciado con Make. Se conservan los namespaces compartidos y los CRD. `make cluster-down` destruye el clúster del perfil elegido, incluidos todos sus datos. Si usaste el 08, ejecuta también `make clean-08` para retirar su clúster y su clave. No borres `.lab/` antes de retirar los nodos.

Si el inicio se interrumpe, consulta `kind get clusters` y el nombre en `.lab/kind/name`. Si se creó el kubeconfig y quedó registrada la identidad del nodo, reintenta `make cluster-up`. Si Kind retiró el nodo tras un fallo, reintenta el mismo comando. El script consulta Docker antes de descartar el estado incompleto. En equipos con pocos recursos termina el perfil principal antes de iniciar el 08. Nunca apuntes los scripts a tu kubeconfig habitual.

[Volver al índice](../README.md) · [Continuar al 01](../01-gateway-api/README.md)

## Proyectos integradores

Con el entorno activo, sigue la [guía de los tres proyectos](../proyectos/README.md). No requieren conservar recursos de otros laboratorios.

---

<div align="center">

🏠 [Inicio](../README.md) · [Siguiente: Lab 01](../01-gateway-api/README.md) ➡️

</div>
