# Lab 02 · Auditoría CIS con kube-bench

## ¿Qué es kube-bench?

[kube-bench](https://github.com/aquasecurity/kube-bench) es una herramienta de código abierto desarrollada por Aqua Security que comprueba si Kubernetes está desplegado de forma segura según las directrices de seguridad documentadas en el **CIS (Center for Internet Security) Kubernetes Benchmark**.

Las pruebas de evaluación están definidas en archivos YAML, lo que facilita la comprensión y actualización a medida que las especificaciones evolucionan.

## Objetivo del Laboratorio

En este laboratorio ejecutarás **kube-bench** como un Job dentro del clúster para obtener un resumen del estado de cumplimiento frente al CIS Kubernetes Benchmark y revisarás algunos hallazgos clave para entender su impacto.

> Nota: adapta los comandos a tu entorno (bare metal, managed, etc.). En servicios manejados (EKS, GKE, AKS), muchas comprobaciones del plano de control no aplican directamente ya que son gestionadas por el proveedor.

## 🗺️ Flujo de Auditoría CIS

```mermaid
flowchart LR
    subgraph Cluster["☸️ Namespace: security-lab"]
        JOB["📋 Job: kube-bench<br/>(Toleration Control-Plane · hostPID)"]
    end

    subgraph Host["🖥️ Nodo Host (Control Plane / Worker)"]
        FILES["📂 Archivos del Clúster (Solo Lectura)<br/>/etc/kubernetes · /var/lib/etcd · kubelet"]
    end

    subgraph Report["📊 Resultado CIS Benchmark"]
        direction TB
        P["✅ [PASS] Configuración segura"]
        W["⚠️ [WARN] Revisar manualmente"]
        F["❌ [FAIL] Brecha ➔ Aplicar Hardening"]
    end

    JOB -->|"Monta hostPath (RO)"| FILES
    FILES -->|"Audita controles CIS"| Report

    style Cluster fill:#eff6ff,stroke:#2563eb,color:#1e3a8a
    style Host fill:#f8fafc,stroke:#475569,color:#0f172a
    style Report fill:#f8fafc,stroke:#cbd5e1,color:#0f172a
    style JOB fill:#0284c7,color:#fff
    style P fill:#16a34a,color:#fff
    style W fill:#d97706,color:#fff
    style F fill:#dc2626,color:#fff
```

## Pasos

1. Crear namespace de laboratorio (opcional):

```bash
kubectl create namespace security-lab
```

2. Aplicar el Job de kube-bench:

```bash
kubectl apply -f kube-bench-job.yaml -n security-lab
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

## Limpieza

```bash
kubectl delete job kube-bench -n security-lab --ignore-not-found
rm -f kube-bench-results.txt
```


---

<div align="center">

[⬅️ Lab 01: Gateway API](../01-gateway-api/README.md) · [🏠 Índice Principal](../README.md) · [Lab 03: Trivy ➡️](../03-trivy-k8s/README.md)

</div>
