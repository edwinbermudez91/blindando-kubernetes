# ⚙️ Scripts de Automatización del Laboratorio

> 🏠 [Inicio](../README.md) · 📄 [Documentación](../docs/README.md) · 🧩 [Proyectos](../proyectos/README.md)

Estos scripts respaldan los comandos `make` definidos en [`Makefile`](../Makefile). Ejecuta siempre los ejercicios desde la raíz del repositorio usando `make` en lugar de invocar los scripts internos directamente.

| Script | Propósito |
| :--- | :--- |
| [`setup.sh`](./setup.sh) | Crea/prepara el entorno local y dependencias base. |
| [`environment.sh`](./environment.sh) | Gestiona el ciclo de vida del clúster Kind + Calico. |
| [`check-env.sh`](./check-env.sh) | Diagnóstico de herramientas y contexto (`make doctor`). |
| [`lab.sh`](./lab.sh) | Despacha `lab-NN`, `test-NN` y `clean-NN` para cada módulo. |
| [`proyecto.sh`](./proyecto.sh) | Ejecuta, prueba y limpia los proyectos integradores `P1`–`P3`. |
| [`validate.sh`](./validate.sh) | Validaciones estáticas de manifiestos y estructura (`make validate`). |
| [`charts.sh`](./charts.sh) | Utilidades para instalación y gestión de charts Helm. |
| [`controles.sh`](./controles.sh) | Helpers para comprobar controles de seguridad (RBAC, NetPol, PSA). |
| [`configure-openbao.sh`](./configure-openbao.sh) | Configuración del escenario de OpenBao del Lab 07. |
| [`encryption.sh`](./encryption.sh) | Utilidades del entorno aislado de cifrado `etcd` (Lab 08). |
| [`export-schemas.py`](./export-schemas.py) | Exporta esquemas de apoyo para validación offline. |

---

⬅️ [Volver al repositorio principal](../README.md)
