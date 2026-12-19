# Lab 02 · Auditoría CIS con kube-bench

> ⬅️ [Anterior: Lab 01](../01-gateway-api/README.md) · 🏠 [Inicio](../README.md) · [Siguiente: Lab 03](../03-trivy-k8s/README.md) ➡️

> **[Ruta automatizada](../00-environment-setup/README.md)** · Desde la raíz, ejecuta `make lab-02`, comprueba con `make test-02` y al terminar usa `make clean-02`.

**[Práctica ampliada · Comparación de auditorías CIS](./practica/README.md)** · 20 min. Determina qué controles cambiaron aunque dos informes tengan el mismo número de fallos.

## ¿Qué es kube-bench?

[kube-bench](https://github.com/aquasecurity/kube-bench) es una herramienta de código abierto desarrollada por Aqua Security que comprueba si Kubernetes está desplegado de forma segura según las directrices de seguridad documentadas en el **CIS (Center for Internet Security) Kubernetes Benchmark**.

Las pruebas de evaluación están definidas en archivos YAML, lo que facilita la comprensión y actualización a medida que las especificaciones evolucionan.

## Objetivo del Laboratorio

En este laboratorio ejecutarás **kube-bench** como un Job dentro del clúster para obtener un resumen del estado de cumplimiento frente al CIS Kubernetes Benchmark y revisarás algunos hallazgos clave para entender su impacto.

> Nota: adapta los comandos a tu entorno (bare metal, managed, etc.). En servicios manejados (EKS, GKE, AKS), muchas comprobaciones del plano de control no aplican directamente ya que son gestionadas por el proveedor.

## 🗺️ Flujo de Auditoría CIS

```mermaid
flowchart TB
    accTitle: Auditoría del nodo
    A["Job · kube-bench<br/>Acceso a procesos con hostPID"] -->|"hostPath de solo lectura"| B["Configuración del nodo<br/>Kubernetes, kubelet y etcd"] --> C["Evaluación de controles CIS"]:::core
    C --> D["PASS<br/>Cumple el control"]:::ok
    C --> E["WARN<br/>Revisar manualmente"]:::note
    C --> F["FAIL<br/>Corregir y repetir la prueba"]:::bad

    classDef default fill:#eff6ff,stroke:#2563eb,color:#172554,stroke-width:1.5px
    classDef core fill:#164e63,stroke:#155e75,color:#ffffff,stroke-width:1.5px
    classDef ok fill:#dcfce7,stroke:#15803d,color:#14532d,stroke-width:1.5px
    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:1.5px
    classDef note fill:#fef3c7,stroke:#b45309,color:#78350f,stroke-width:1.5px

    linkStyle default stroke:#159447,stroke-width:2.5px
    linkStyle 4 stroke:#e13b40,stroke-width:2.5px
```

## Pasos

1. Preparar el namespace compartido:

```bash
kubectl create namespace security-lab --dry-run=client -o yaml | kubectl apply -f -
```

2. Aplicar el Job de kube-bench:

```bash
kubectl apply -f kube-bench-job.yaml -n security-lab
kubectl wait -n security-lab --for=condition=complete job/kube-bench --timeout=10m
kubectl get jobs -n security-lab
```

3. Ver logs del Job y guardar resultados:

```bash
kubectl logs job/kube-bench -n security-lab | tee kube-bench-results.txt
```

4. Visualizar los resultados y localizar hallazgos:

Para facilitar la lectura, puedes imprimir el archivo de resultados aplicando colores (rojo para `FAIL`, amarillo para `WARN`, verde para `PASS` y cian para `INFO`):

```bash
awk '
/\[FAIL\]/ {print "\033[1;31m" $0 "\033[0m"; next}
/\[WARN\]/ {print "\033[1;33m" $0 "\033[0m"; next}
/\[PASS\]/ {print "\033[1;32m" $0 "\033[0m"; next}
/\[INFO\]/ {print "\033[1;36m" $0 "\033[0m"; next}
{print}
' kube-bench-results.txt
```

Si prefieres filtrar directamente para ver solo los problemas y el resumen final:

```bash
grep -E "\[FAIL\]|\[WARN\]|Summary" kube-bench-results.txt
```
> 💡 **Respuesta esperada:**
> Verás líneas clasificadas por severidad y un resumen por sección al final:
> ```text
> [PASS] 1.2.1 Ensure that the --anonymous-auth argument is set to false
> [FAIL] 1.2.6 Ensure that the --kubelet-certificate-authority argument is set as appropriate
> [WARN] 1.2.10 Ensure that the admission control plugin EventRateLimit is set
> == Summary total ==
> 42 checks PASS
> 12 checks FAIL
> 18 checks WARN
> ```
> - **`[PASS]`**: cumple con el CIS Benchmark.
> - **`[FAIL]`**: riesgo detectado que requiere remediación/hardening.
> - **`[WARN]`**: verificación manual recomendada (depende de tu arquitectura).

5. Elegir 1–2 hallazgos relevantes y discutir:

- ¿A qué componente afectan (API server, kubelet, etcd...)?
- ¿Qué impacto tendría en producción?
- ¿Cómo lo priorizarías en tu backlog de hardening?

Si el Job no termina, revisa `kubectl describe job kube-bench -n security-lab` y los eventos del pod. El manifiesto exige la etiqueta `node-role.kubernetes.io/control-plane`. Para repetir la auditoría, elimina primero el Job anterior.

## Limpieza

```bash
kubectl delete job kube-bench -n security-lab --ignore-not-found
rm -f kube-bench-results.txt
```


---

<div align="center">

[⬅️ Lab 01: Gateway API](../01-gateway-api/README.md) · [🏠 Índice Principal](../README.md) · [Lab 03: Trivy ➡️](../03-trivy-k8s/README.md)

</div>
