# 🤝 Guía de Contribución — Blindando Kubernetes

¡Gracias por tu interés en mejorar **Blindando Kubernetes**! Toda contribución (corrección de comandos, mejoras en manifiestos YAML, nuevos escenarios de seguridad o claridad en la documentación) es bienvenida.

---

## 🛠️ Cómo Contribuir

1. **Haz un Fork** del repositorio y crea una rama descriptiva:
   ```bash
   git checkout -b fix/lab-09-prometheus
   # o para nuevas mejoras:
   git checkout -b feat/lab-07-openbao-policy
   ```
2. **Realiza tus cambios** siguiendo la estructura del módulo correspondiente (`01-` a `09-`).
3. **Prueba en un clúster real** (por ejemplo, Kind con Cilium usando [`Fundamentos-Kubernetes`](https://github.com/edwinbermudez91/Fundamentos-Kubernetes)) que los comandos y manifiestos funcionen sin errores.
4. **Valida la sintaxis** antes de hacer commit:
   - Todos los `.yaml` / `.yml` deben ser YAML válidos.
   - Los enlaces relativos en los `README.md` deben apuntar a archivos o carpetas existentes.
5. **Abre un Pull Request** hacia `master` describiendo qué probaste y qué problema resuelve.

---

## 🐛 Reportar Errores

Si algún comando o manifiesto falla en tu entorno, abre un **Issue** usando la plantilla de reporte de errores e incluye:
- Número de laboratorio (`01`–`09`).
- Tipo de clúster (`Kind`, `Minikube`, `iximiuz Labs`, etc.) y versión de Kubernetes (`kubectl version`).
- Comando exacto y salida de error.
