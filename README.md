<div align="center">

# 🛡️ Blindando Kubernetes: Seguridad, Auditoría y Control Total

<!-- Fila 1: Badges Principales -->
<p align="center">
  <a href="https://github.com/edwinbermudez91/blindando-kubernetes/actions/workflows/ci.yml"><img src="https://github.com/edwinbermudez91/blindando-kubernetes/actions/workflows/ci.yml/badge.svg" alt="CI Validation" /></a>
  <a href="https://github.com/edwinbermudez91/blindando-kubernetes/actions/workflows/check-links.yml"><img src="https://github.com/edwinbermudez91/blindando-kubernetes/actions/workflows/check-links.yml/badge.svg" alt="Validar Enlaces" /></a>
  <a href="./02-kube-bench/README.md"><img src="./assets/botones/badge-cks.svg" height="24" alt="Certificación CKS Hardening" /></a>
  <a href="./03-trivy-k8s/README.md"><img src="./assets/botones/badge-secops.svg" height="24" alt="SecOps Trivy Falco" /></a>
  <a href="./00-environment-setup/README.md"><img src="./assets/botones/badge-kind.svg" height="24" alt="Entorno Kind + Kubernetes" /></a>
  <a href="./LICENSE"><img src="./assets/botones/badge-mit.svg" height="24" alt="Licencia MIT" /></a>
</p>

<!-- Fila 2: Redes Sociales y Portafolio de Edwin Bermúdez -->
<p align="center">
  <a href="https://edwinbermudez91.github.io/"><img src="./assets/botones/soc-web.svg" height="26" alt="Portafolio Web" /></a>
  <a href="https://www.linkedin.com/in/edwin-bermudez-cuervo"><img src="./assets/botones/soc-linkedin.svg" height="26" alt="LinkedIn" /></a>
  <a href="https://www.youtube.com/@edwinbermudez91"><img src="./assets/botones/soc-youtube.svg" height="26" alt="YouTube @edwinbermudez91" /></a>
  <a href="https://www.instagram.com/ing.edwinbermudez/"><img src="./assets/botones/soc-instagram.svg" height="26" alt="Instagram @ing.edwinbermudez" /></a>
  <a href="https://www.credly.com/users/edwin-harley-bermudez-cuervo/"><img src="./assets/botones/soc-credly.svg" height="26" alt="Credly" /></a>
  <a href="https://github.com/edwinbermudez91"><img src="./assets/botones/soc-github.svg" height="26" alt="GitHub @edwinbermudez91" /></a>
</p>

<p align="center">
  <b>Guía interactiva y paso a paso de Defensa en Profundidad (Defense-in-Depth) para seguridad, auditoría y <i>hardening</i> de Kubernetes (CKS).</b><br>
  14 laboratorios prácticos y 3 proyectos integradores en un clúster local con <b>Kind + Calico</b>.<br>
  <sub>🔗 Complementa el workshop <a href="https://github.com/edwinbermudez91/Fundamentos-Kubernetes"><b>Fundamentos-Kubernetes</b></a>.</sub>
</p>

<!-- Barra Limpia de Módulos del Curso -->
<p align="center">
  <a href="./00-environment-setup/README.md"><img src="./assets/botones/mod-00.svg" height="24" alt="00 Entorno" /></a>
  <a href="./01-gateway-api/README.md"><img src="./assets/botones/mod-01-05.svg" height="24" alt="01–05 Perímetro y RBAC" /></a>
  <a href="./06-falco-overview/README.md"><img src="./assets/botones/mod-06-09.svg" height="24" alt="06–09 Runtime y Cifrado" /></a>
  <a href="./10-pod-security/README.md"><img src="./assets/botones/mod-10-13.svg" height="24" alt="10–13 Admisión y PDB" /></a>
  <a href="./proyectos/README.md"><img src="./assets/botones/mod-p1-p3.svg" height="24" alt="P1–P3 Proyectos" /></a>
</p>

</div>

---

<img src="./assets/titulos/sec-mapa.svg" width="100%" alt="Mapa de laboratorios y proyectos" />

<br>

<div align="center">
  <img src="./assets/arquitectura-defensa.svg" width="100%" alt="Entorno del laboratorio 00, cinco capas de seguridad en los laboratorios 01 a 13 y tres proyectos integradores P1 a P3" />
  <br>
  <a href="https://www.youtube.com/@edwinbermudez91">Ver EHBC Tecnología en YouTube</a>
</div>

---

<img src="./assets/titulos/sec-ruta.svg" width="100%" alt="Ruta de Aprendizaje y Laboratorios" />

<br>

Usa un clúster desechable y comprueba el contexto con `kubectl config current-context`. Ejecuta cada guía desde su directorio. El laboratorio 08 requiere un entorno separado. Usa solo datos ficticios y evita exponer los paneles fuera de la red de pruebas.

### [00 · Preparar el entorno y automatizar los ejercicios](./00-environment-setup/README.md)

Desde la raíz, con los requisitos del 00 instalados, prueba el aislamiento de red de principio a fin.

```bash
make validate
make doctor
make cluster-up
make bootstrap
make lab-05
make test-05
make clean-05
make cluster-down
```

El perfil predeterminado usa Kind y Calico. Cada laboratorio tiene objetivos `lab-NN`, `test-NN` y `clean-NN`. El 08 usa un Kind independiente que se retira con `make clean-08`. Para monitorización, inicia el 03 antes del 09 y limpia en orden inverso (y conserva el Gateway del 01 si usas rutas opcionales en 03, 06 o 09).

> 💡 **Prácticas ampliadas y proyectos integradores:** los módulos `01`–`09` incluyen una carpeta `practica/` ([índice](./docs/practicas.md)). Al terminar los laboratorios, puedes ejecutar los tres escenarios integradores (**P1–P3**) con `make proyectos` ([guía y ficha de evidencia](./proyectos/README.md)).

<details>
<summary><img src="./assets/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🧭 Rutas recomendadas según tu objetivo</b></summary>
<br>

| Ruta | Módulos | Ideal para |
| :--- | :--- | :--- |
| **⚡ Ruta rápida (~1 h)** | `00` → `04` → `05` → `10` | Dominar entorno, RBAC, NetworkPolicies y Pod Security Admission. |
| **🛡️ Ruta CKS completa** | `00` → `01` → … → `13` | Cubrir defensa en profundidad: perímetro, auditoría, runtime, secretos, cifrado y continuidad. |
| **🧩 Evaluación práctica** | `P1` · `P2` · `P3` ([`proyectos/`](./proyectos/README.md)) | Validar decisiones reales combinando múltiples controles en namespaces aislados. |

</details>

<table width="100%">
  <thead>
    <tr>
      <th align="left" width="26%">🛡️ Módulo</th>
      <th align="center" width="18%">🏷️ Nivel &amp; Tiempo</th>
      <th align="left">🧭 Qué vas a dominar y Herramientas</th>
      <th align="center" width="16%">🚀 Accesos</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><b>00 · Preparación del Entorno</b><br/><code>00-environment-setup/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Básico-16A34A?style=flat-square" alt="Básico" /><br/><sub>⏱️ ~10 min</sub></td>
      <td>Clúster reproducible con <b>Kind + Calico</b>, guías para <b>Minikube</b> y <b>kubeadm</b>, y automatización vía <code>Makefile</code>.</td>
      <td align="center"><a href="./00-environment-setup/README.md">⚙️ Guía</a><br/><sub><a href="./00-environment-setup">📂 Setup</a></sub></td>
    </tr>
    <tr>
      <td><b>01 · Kubernetes Gateway API</b><br/><code>01-gateway-api/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Intermedio-0284C7?style=flat-square" alt="Intermedio" /><br/><sub>⏱️ ~20 min</sub></td>
      <td>Tráfico de entrada con <b>Envoy Gateway</b>, <code>HTTPRoute</code> y separación de roles entre plataforma y apps.</td>
      <td align="center"><a href="./01-gateway-api/README.md">📖 Guía</a><br/><sub><a href="./01-gateway-api/practica/README.md">🧪 Práctica</a></sub></td>
    </tr>
    <tr>
      <td><b>02 · Auditoría CIS Benchmark</b><br/><code>02-kube-bench/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Básico-16A34A?style=flat-square" alt="Básico" /><br/><sub>⏱️ ~15 min</sub></td>
      <td>Cumplimiento del plano de control y nodos con <b>kube-bench</b> (<code>[PASS]</code>, <code>[WARN]</code>, <code>[FAIL]</code>).</td>
      <td align="center"><a href="./02-kube-bench/README.md">🛡️ Guía</a><br/><sub><a href="./02-kube-bench/practica/README.md">🧪 Práctica</a></sub></td>
    </tr>
    <tr>
      <td><b>03 · Escaneo &amp; Hardening</b><br/><code>03-trivy-k8s/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Intermedio-0284C7?style=flat-square" alt="Intermedio" /><br/><sub>⏱️ ~25 min</sub></td>
      <td>CVEs con <b>Trivy CLI &amp; Operator</b>, <code>securityContext</code> endurecido y políticas de registros confiables.</td>
      <td align="center"><a href="./03-trivy-k8s/README.md">🔍 Guía</a><br/><sub><a href="./03-trivy-k8s/practica/README.md">🧪 Práctica</a></sub></td>
    </tr>
    <tr>
      <td><b>04 · RBAC y Mínimo Privilegio</b><br/><code>04-rbac-minimum-privilege/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Intermedio-0284C7?style=flat-square" alt="Intermedio" /><br/><sub>⏱️ ~20 min</sub></td>
      <td><code>Role</code>, <code>ClusterRole</code>, impersonación, simulación de robo de token y <code>automountServiceAccountToken: false</code>.</td>
      <td align="center"><a href="./04-rbac-minimum-privilege/README.md">🔐 Guía</a><br/><sub><a href="./04-rbac-minimum-privilege/practica/README.md">🧪 Práctica</a></sub></td>
    </tr>
    <tr>
      <td><b>05 · NetworkPolicies Zero-Trust</b><br/><code>05-network-policies/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Intermedio-0284C7?style=flat-square" alt="Intermedio" /><br/><sub>⏱️ ~15 min</sub></td>
      <td>Aislamiento Pod-a-Pod con <code>backend-deny-all</code> y apertura controlada mediante <code>podSelector</code>.</td>
      <td align="center"><a href="./05-network-policies/README.md">🕸️ Guía</a><br/><sub><a href="./05-network-policies/practica/README.md">🧪 Práctica</a></sub></td>
    </tr>
    <tr>
      <td><b>06 · Detección en Runtime</b><br/><code>06-falco-overview/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Avanzado-DC2626?style=flat-square" alt="Avanzado" /><br/><sub>⏱️ ~25 min</sub></td>
      <td>Inspección de <i>syscalls</i> en tiempo real con <b>Falco (eBPF)</b>, <b>Falcosidekick</b> y detección de crypto-miners.</td>
      <td align="center"><a href="./06-falco-overview/README.md">🦅 Guía</a><br/><sub><a href="./06-falco-overview/practica/README.md">🧪 Práctica</a></sub></td>
    </tr>
    <tr>
      <td><b>07 · Gestión Segura de Secretos</b><br/><code>07-secrets/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Intermedio-0284C7?style=flat-square" alt="Intermedio" /><br/><sub>⏱️ ~40 min</sub></td>
      <td>Dos enfoques: <b>Sealed Secrets</b> (GitOps con <code>kubeseal</code>) y <b>OpenBao + Agent Injector</b> (credenciales de aplicación en <code>tmpfs</code>).</td>
      <td align="center"><a href="./07-secrets/README.md">🔑 Guía</a><br/><sub><a href="./07-secrets/practica/README.md">🧪 Práctica</a></sub></td>
    </tr>
    <tr>
      <td><b>08 · Cifrado en Reposo (etcd)</b><br/><code>08-encryption-at-rest/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Avanzado-DC2626?style=flat-square" alt="Avanzado" /><br/><sub>⏱️ ~20 min</sub></td>
      <td>Protección criptográfica <code>aescbc</code> en <code>kube-apiserver</code> y verificación directa con <code>etcdctl</code>.</td>
      <td align="center"><a href="./08-encryption-at-rest/README.md">🔒 Guía</a><br/><sub><a href="./08-encryption-at-rest/practica/README.md">🧪 Práctica</a></sub></td>
    </tr>
    <tr>
      <td><b>09 · Monitoreo de Seguridad</b><br/><code>09-monitoring-prometheus-grafana/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Intermedio-0284C7?style=flat-square" alt="Intermedio" /><br/><sub>⏱️ ~25 min</sub></td>
      <td><b>Prometheus</b>, <b>Grafana</b> y <code>ServiceMonitor</code> para visualizar CVEs de Trivy Operator en tiempo real.</td>
      <td align="center"><a href="./09-monitoring-prometheus-grafana/README.md">📊 Guía</a><br/><sub><a href="./09-monitoring-prometheus-grafana/practica/README.md">🧪 Práctica</a></sub></td>
    </tr>
    <tr>
      <td><b>10 · Pod Security Admission</b><br/><code>10-pod-security/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Intermedio-0284C7?style=flat-square" alt="Intermedio" /><br/><sub>⏱️ ~15 min</sub></td>
      <td>Perfil <code>restricted</code> (<code>v1.34</code>) por etiquetas de namespace, bloqueo de <code>allowPrivilegeEscalation</code> y validación con <code>--dry-run=server</code>.</td>
      <td align="center"><a href="./10-pod-security/README.md">🛡️ Guía</a><br/><sub><a href="./10-pod-security">📂 YAMLs</a></sub></td>
    </tr>
    <tr>
      <td><b>11 · Cuotas de Recursos</b><br/><code>11-resource-quotas/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Intermedio-0284C7?style=flat-square" alt="Intermedio" /><br/><sub>⏱️ ~20 min</sub></td>
      <td><code>LimitRange</code> + <code>ResourceQuota</code>: diferencia entre <code>requests</code>, <code>limits</code> y rechazo por <code>exceeded quota</code>.</td>
      <td align="center"><a href="./11-resource-quotas/README.md">📏 Guía</a><br/><sub><a href="./11-resource-quotas">📂 YAMLs</a></sub></td>
    </tr>
    <tr>
      <td><b>12 · Tokens Proyectados</b><br/><code>12-projected-tokens/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Intermedio-0284C7?style=flat-square" alt="Intermedio" /><br/><sub>⏱️ ~20 min</sub></td>
      <td><code>automountServiceAccountToken: false</code> y proyección efímera con <code>audience: informes.lab</code> y vigencia de <code>600 s</code>.</td>
      <td align="center"><a href="./12-projected-tokens/README.md">🪪 Guía</a><br/><sub><a href="./12-projected-tokens">📂 YAMLs</a></sub></td>
    </tr>
    <tr>
      <td><b>13 · Interrupciones Voluntarias</b><br/><code>13-disruption-budget/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Intermedio-0284C7?style=flat-square" alt="Intermedio" /><br/><sub>⏱️ ~20 min</sub></td>
      <td><code>PodDisruptionBudget</code> (<code>minAvailable</code>) y transición de <code>disruptionsAllowed</code> para mantenimientos seguros sin bloquear <code>drain</code>.</td>
      <td align="center"><a href="./13-disruption-budget/README.md">🔄 Guía</a><br/><sub><a href="./13-disruption-budget">📂 YAMLs</a></sub></td>
    </tr>
    <tr>
      <td><b>P1 · Acceso Temporal</b><br/><code>proyectos/p1/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Integrador-6366F1?style=flat-square" alt="Integrador" /><br/><sub>⏱️ ~25 min</sub></td>
      <td>Escenario combinado de <b>RBAC</b>, <b>Pod Security Admission</b> y <b>tokens proyectados</b> (integra labs 04, 10 y 12).</td>
      <td align="center"><a href="./proyectos/p1/README.md">🧩 Guía</a><br/><sub><a href="./proyectos/README.md">📋 Rúbrica</a></sub></td>
    </tr>
    <tr>
      <td><b>P2 · Aislar API de Pedidos</b><br/><code>proyectos/p2/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Integrador-6366F1?style=flat-square" alt="Integrador" /><br/><sub>⏱️ ~30 min</sub></td>
      <td>Escenario combinado de <b>NetworkPolicies Zero-Trust</b> y <b>Pods restringidos</b> (integra labs 05 y 10).</td>
      <td align="center"><a href="./proyectos/p2/README.md">🧩 Guía</a><br/><sub><a href="./proyectos/README.md">📋 Rúbrica</a></sub></td>
    </tr>
    <tr>
      <td><b>P3 · Mantenimiento con Cuota</b><br/><code>proyectos/p3/</code></td>
      <td align="center"><img src="https://img.shields.io/badge/Integrador-6366F1?style=flat-square" alt="Integrador" /><br/><sub>⏱️ ~35 min</sub></td>
      <td>Escenario combinado de <b>Cuotas</b>, <b>Admisión</b> y <b>PodDisruptionBudget</b> (integra labs 10, 11 y 13).</td>
      <td align="center"><a href="./proyectos/p3/README.md">🧩 Guía</a><br/><sub><a href="./proyectos/README.md">📋 Rúbrica</a></sub></td>
    </tr>
  </tbody>
</table>

<details>
<summary><img src="./assets/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>✅ Checklist de Progreso del Estudiante (CKS / Hardening)</b></summary>

- [ ] **Lab 00:** Preparar el entorno reproducible con `make cluster-up`, `make bootstrap` y validar el contexto con `make doctor`.
- [ ] **Lab 01:** Exponer servicios con `GatewayClass`, `Gateway` y `HTTPRoute` separando roles entre namespaces.
- [ ] **Lab 02:** Auditar el nodo del plano de control con `kube-bench` e interpretar hallazgos `[FAIL]` / `[WARN]`.
- [ ] **Lab 03:** Detectar CVEs y aplicar `securityContext` endurecido + políticas de registros confiables con Trivy/Kyverno.
- [ ] **Lab 04:** Diseñar roles de mínimo privilegio y desactivar el montaje automático de tokens (`automountServiceAccountToken: false`).
- [ ] **Lab 05:** Aplicar política `backend-deny-all` y habilitar tráfico selectivo por `podSelector`.
- [ ] **Lab 06:** Escribir reglas personalizadas en Falco para detectar binarios maliciosos y conexiones Stratum.
- [ ] **Lab 07:** Sellar secretos para GitOps y comprobar los límites de `strict`, `namespace-wide` y `cluster-wide`.
- [ ] **Lab 08:** Configurar cifrado `aescbc` en `kube-apiserver` y verificar secretos cifrados en `etcd`.
- [ ] **Lab 09:** Integrar métricas de Trivy Operator en Prometheus y visualizarlas en Grafana.
- [ ] **Lab 10:** Aplicar el perfil `restricted` con Pod Security Admission y corregir `allowPrivilegeEscalation`.
- [ ] **Lab 11:** Combinar `LimitRange` y `ResourceQuota` para distinguir `requests`, `limits` y margen de cuota.
- [ ] **Lab 12:** Proyectar un `serviceAccountToken` con audiencia (`informes.lab`) y expiración corta (`600 s`).
- [ ] **Lab 13:** Configurar un `PodDisruptionBudget` y comprobar la variación de `disruptionsAllowed`.
- [ ] **Proyecto P1:** Integrar RBAC, admisión y tokens proyectados en acceso temporal.
- [ ] **Proyecto P2:** Aislar la API de pedidos con NetworkPolicies y Pods restringidos.
- [ ] **Proyecto P3:** Planificar mantenimiento con cuotas, admisión y disponibilidad (`PDB`).

</details>

---

<img src="./assets/titulos/sec-estructura.svg" width="100%" alt="Estructura del Repositorio" />

<br>

```text
blindando-kubernetes/
├── 📂 00-environment-setup/             # Kind, Minikube y guía de kubeadm
├── 📂 01-gateway-api/                   # Gestión moderna de tráfico de entrada con Envoy Gateway
├── 📂 02-kube-bench/                    # Auditoría CIS del nodo de control
├── 📂 03-trivy-k8s/                     # Escaneo de vulnerabilidades, políticas y hardening de workloads
├── 📂 04-rbac-minimum-privilege/        # Diseño de Roles, simulación de robo de token y remediación
├── 📂 05-network-policies/              # Políticas Default-Deny y apertura controlada entre Pods
├── 📂 06-falco-overview/                # Reglas personalizadas en Falco para detectar Crypto-Miners
├── 📂 07-secrets/                       # Gestión de secretos: Sealed Secrets (GitOps) y OpenBao (credenciales en memoria)
├── 📂 08-encryption-at-rest/            # Cifrado de secretos en reposo en etcd (aescbc / KMS)
├── 📂 09-monitoring-prometheus-grafana/ # Observabilidad del clúster e integración con Trivy Operator
├── 📂 10-pod-security/                  # Pod Security Admission (perfil restricted)
├── 📂 11-resource-quotas/               # LimitRange y ResourceQuota
├── 📂 12-projected-tokens/              # Tokens proyectados con audiencia y expiración
├── 📂 13-disruption-budget/             # PodDisruptionBudget y margen de desalojo
├── 📂 docs/                             # Guías de prácticas y reportes de validación (Fases 1–5)
├── 📂 proyectos/                        # Tres escenarios integradores y rúbrica de evaluación
├── 📂 scripts/                          # Gestión del entorno, despliegue y pruebas
├── 📂 tests/                            # Validaciones locales y aislamiento del contexto
└── Makefile                            # Comandos comunes para los laboratorios
```

> 💡 **Tip de Aprendizaje:** Cada directorio contiene su propio archivo `README.md` detallado con explicaciones, comandos listos para copiar y todos los manifiestos YAML necesarios.

---

<img src="./assets/titulos/sec-requisitos.svg" width="100%" alt="Requisitos Previos" />

<br>

Para aprovechar al máximo estos laboratorios sin bloqueos técnicos, asegúrate de contar con:

1. **Entorno Kubernetes Funcional:**
   - Un entorno de laboratorio en la nube como [**iximiuz Labs**](https://labs.iximiuz.com/) o **Killercoda**.
   - O un clúster local (`minikube`, `kind`, `k3d`, `Rancher Desktop`) con un CNI que soporte `NetworkPolicies` (como **Cilium** o **Calico**).
   - 🐳 **¿Vas a trabajar en local con Kind?** Puedes usar las plantillas y el script de arranque rápido del repositorio [**`Fundamentos-Kubernetes` (`0.prepara-tu-laboratorio`)**](https://github.com/edwinbermudez91/Fundamentos-Kubernetes/tree/main/semana-01-arquitectura/0.prepara-tu-laboratorio), que ya incluye topologías listas (`kind-cilium.yaml` con Cilium para `NetworkPolicies`, `kind-gateway.yaml`, `kind-multinode.yaml` y `setup-lab.sh`).
2. **Herramientas Cliente:**
   - `kubectl` y `helm` (v3+) instalados y autenticados contra tu clúster.
   - Opcional según el módulo: `trivy` (Lab 03), `kubeseal` (Lab 07) y `etcdctl` en el nodo de control plane (Lab 08).
3. **Privilegios:**
   - Permisos de `cluster-admin` para instalar operadores, CRDs, configuraciones RBAC y políticas de red.

---

<img src="./assets/titulos/sec-empezar.svg" width="100%" alt="Cómo Empezar" />

<br>

1. **Clona el repositorio** en tu máquina o entorno de laboratorio:
   ```bash
   git clone https://github.com/edwinbermudez91/blindando-kubernetes.git
   cd blindando-kubernetes
   ```

2. **Prepara tu entorno con el [laboratorio 00](./00-environment-setup/README.md)**. Si ya tienes un clúster de prácticas y sigues la ruta manual, verifica su contexto con
   ```bash
   ./scripts/check-env.sh
   ```

3. **Comprueba las descargas** si los pods tardan en arrancar. Desde el namespace del ejercicio, consulta `kubectl get events -n security-lab --sort-by=.lastTimestamp` y `kubectl describe pod NOMBRE -n security-lab`. En otros namespaces, ajusta `-n`. Si aparece `ImagePullBackOff`, revisa el acceso del nodo al registro, la etiqueta y la arquitectura antes de interpretar el fallo como un resultado del laboratorio. No desactives la validación TLS.

4. **¡Inicia el primer laboratorio!** Entra a [`01-gateway-api/README.md`](./01-gateway-api/README.md) y avanza módulo por módulo.

---

<img src="./assets/titulos/sec-autor.svg" width="100%" alt="Autor y Comunidad" />

<br>

Material diseñado y mantenido por **Edwin Bermúdez** — *Senior DevOps & SRE | Cloud Native Instructor*.

[![LinkedIn](https://img.shields.io/badge/LinkedIn-edwin--bermudez--cuervo-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/edwin-bermudez-cuervo)
[![YouTube](https://img.shields.io/badge/YouTube-@edwinbermudez91-FF0000?style=for-the-badge&logo=youtube&logoColor=white)](https://www.youtube.com/@edwinbermudez91)
[![GitHub](https://img.shields.io/badge/GitHub-@edwinbermudez91-181717?style=for-the-badge&logo=github&logoColor=white)](https://github.com/edwinbermudez91)
[![Portafolio](https://img.shields.io/badge/Web-edwinbermudez91.github.io-0D9488?style=for-the-badge&logo=googlechrome&logoColor=white)](https://edwinbermudez91.github.io/)
[![Fundamentos de Kubernetes](https://img.shields.io/badge/Curso-Fundamentos_de_Kubernetes-326CE5?style=for-the-badge&logo=kubernetes&logoColor=white)](https://github.com/edwinbermudez91/Fundamentos-Kubernetes)

<details>
<summary><img src="./assets/pill-desplegar.svg" height="20" align="absmiddle" alt="Desplegar" /> &nbsp;<b>🚀 Ecosistema de Repositorios Relacionados</b></summary>
<br>

| Repositorio | Enfoque |
| :--- | :--- |
| [**☸️ `Fundamentos-Kubernetes`**](https://github.com/edwinbermudez91/Fundamentos-Kubernetes) | Punto de partida (7 semanas desde cero hasta Helm y Proyecto Final). |
| [**📊 `labs-observabilidad`**](https://github.com/edwinbermudez91/labs-observabilidad) | Laboratorios de observabilidad con Prometheus, Grafana, Cilium y Gateway API. |
| [**🔄 `argocd`**](https://github.com/edwinbermudez91/argocd) | Guía de estudio y laboratorios paso a paso para la certificación **CNCF CAPA**. |

</details>

---

<img src="./assets/titulos/sec-licencia.svg" width="100%" alt="Licencia" />

<br>

Este proyecto está distribuido bajo la **Licencia MIT**. Consulta el archivo [LICENSE](./LICENSE) para más detalles.

*¡Es hora de blindar clústeres de principio a fin!* 🛡️☸️
