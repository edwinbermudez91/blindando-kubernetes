# 🔒 Política de Seguridad (Security Policy)

## 🎯 Alcance

**Blindando Kubernetes** es un repositorio educativo con laboratorios prácticos de seguridad para Kubernetes (`CKS / Hardening`). Algunos manifiestos contienen intencionalmente configuraciones vulnerables o credenciales de demostración en entornos locales aislados (por ejemplo, tokens de desarrollo de OpenBao o secretos de prueba) para fines didácticos.

**Nunca** uses contraseñas, llaves o configuraciones `dev` de estos laboratorios en entornos productivos.

---

## 🚨 Reportar una Vulnerabilidad Real

Si detectas:
- Un secreto real expuesto por error en el historial o en un manifiesto.
- Una falla crítica en scripts (`scripts/*.sh`) o workflows de GitHub Actions.
- Un riesgo de seguridad no documentado en una guía marcada como *Hardened*.

Por favor **no abras un Issue público** si el hallazgo expone credenciales o datos sensibles:

1. Usa **Private Vulnerability Reporting** desde la pestaña **Security** del repositorio en GitHub, o
2. Contacta directamente al autor vía [LinkedIn](https://www.linkedin.com/in/edwin-bermudez-cuervo).

Responderemos a la brevedad para validar y corregir el problema.
