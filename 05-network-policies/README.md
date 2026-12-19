# 🕸️ Lab 05: Aislamiento de Red con NetworkPolicies

> ⬅️ [Anterior: Lab 04](../04-rbac-minimum-privilege/README.md) · 🏠 [Inicio](../README.md) · [Siguiente: Lab 06](../06-falco-overview/README.md) ➡️

> **[Ruta automatizada](../00-environment-setup/README.md)** · Desde la raíz, ejecuta `make lab-05`, comprueba con `make test-05` y al terminar usa `make clean-05`.

**[Práctica ampliada · Salida mínima, DNS y comunicación entre namespaces](./practica/README.md)** · 25 min. Mantén el acceso al backend y concede una única excepción hacia otro namespace.

¡Bienvenido a la defensa en profundidad a nivel de red! 🧱 Por defecto, los pods en Kubernetes pueden comunicarse libremente entre sí. En este laboratorio, desplegaremos un escenario compuesto por un `frontend`, un `backend` y un pod malicioso (`attacker`). Utilizaremos **NetworkPolicies** para bloquear el tráfico no deseado y aplicar el principio de *Zero Trust* en nuestra red.

---

## 🎯 Objetivos de Aprendizaje

- Entender el comportamiento por defecto (flat network) de Kubernetes.
- Aislar componentes críticos aplicando políticas *Default Deny* (Denegar todo).
- Permitir tráfico legítimo explícitamente usando selectores de pods (`podSelector`).
- Comprobar la efectividad del aislamiento de red frente a intentos de conexión no autorizados.

---

## 🗺️ Aislamiento Zero Trust con NetworkPolicies

```mermaid
flowchart TB
    accTitle: Acceso al backend con las dos políticas activas
    A["Pod · frontend<br/>app=frontend"] --> B["backend-svc · puerto 80"]
    C["Pod · attacker"] --> B
    B --> D{"¿Origen con app=frontend<br/>y destino TCP 8080?"}:::core
    D -->|"Sí"| E["Permitido<br/>Pod con app=backend"]:::ok
    D -->|"No"| F["Bloqueado<br/>La conexión expira"]:::bad

    classDef default fill:#eff6ff,stroke:#2563eb,color:#172554,stroke-width:1.5px
    classDef core fill:#164e63,stroke:#155e75,color:#ffffff,stroke-width:1.5px
    classDef ok fill:#dcfce7,stroke:#15803d,color:#14532d,stroke-width:1.5px
    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:1.5px

    linkStyle default stroke:#159447,stroke-width:2.5px
    linkStyle 4 stroke:#e13b40,stroke-width:2.5px
```

`backend-deny-all` aísla la entrada a los pods del backend. `backend-allow-frontend` permite el tráfico del frontend en el mismo namespace hacia el puerto 8080.

---

## ⚙️ Prerrequisitos

> **⚠️ Importante:** Para que las NetworkPolicies surtan efecto, tu clúster de Kubernetes debe tener instalado un plugin de red (CNI) que las soporte, como **Calico**, **Cilium** o **Weave Net**. Si usas minikube o kind con su configuración básica, las reglas podrían no aplicarse.

---

## 🛠️ Instrucciones Paso a Paso

### 1️⃣ Preparación del Entorno
Garantizamos la existencia del namespace de laboratorio.

```bash
kubectl create namespace security-lab --dry-run=client -o yaml | kubectl apply -f -
```

### 2️⃣ Despliegue del Escenario Inicial
Vamos a simular una aplicación web clásica y a un actor malintencionado en el mismo clúster.

```bash
# Desplegamos la aplicación legítima (Frontend y Backend)
kubectl apply -f frontend-backend.yaml -n security-lab

# Desplegamos el pod atacante
kubectl apply -f attacker-pod.yaml -n security-lab

kubectl rollout status deployment/backend -n security-lab --timeout=10m
kubectl rollout status deployment/frontend -n security-lab --timeout=10m
kubectl wait -n security-lab --for=condition=Ready pod/attacker --timeout=10m
kubectl get pods -n security-lab -o wide
```

### 3️⃣ Verificación de Conectividad Abierta 🔓
Comprobemos que, sin políticas de red, todos pueden hablar con el backend.

**Desde el Frontend:**
```bash
kubectl exec -n security-lab -it deployments/frontend -- curl -fsS --max-time 5 http://backend-svc
```
> Deberías recibir una respuesta correcta.

**Desde el Atacante:**
```bash
kubectl exec -it attacker -n security-lab -- curl -fsS --max-time 5 http://backend-svc
```
> El atacante también recibe respuesta. ¡Esto es un riesgo de seguridad enorme!

Comprueba ambas respuestas con `./check-access.sh inicial`. El script consulta la IP del Service para separar los fallos de DNS de los de conectividad. Verifica que el backend esté disponible y que ambos clientes reciban `Hello from backend`. Continúa solo si el comando termina con código 0.

### 4️⃣ Aislamiento del Backend (Deny-All) 🛑
Aplicamos una política restrictiva: prohibimos **todo** el tráfico de entrada al backend.

```bash
kubectl apply -f backend-deny-all.yaml -n security-lab
```
Espera unos segundos y ejecuta `./check-access.sh aislado`. Si alguno de los clientes obtiene respuesta, **detente aquí**. En Kind con la red predeterminada se observó este comportamiento incluso con ambas políticas creadas. Repite el ejercicio en un clúster con un CNI que aplique políticas de entrada.

> Repite las dos consultas anteriores. Ambas deben fallar. Si alguna responde, comprueba el CNI y las demás políticas antes de continuar. Un fallo de DNS o un backend sin endpoints tampoco demuestra aislamiento. Comprueba primero que ambas consultas funcionaban antes de aplicar la política.

### 5️⃣ Apertura Controlada (Allow-Frontend) ✅
Ahora creamos una excepción explícita que permite el tráfico *únicamente* desde pods etiquetados como `frontend`.

```bash
kubectl apply -f backend-allow-frontend.yaml -n security-lab
```

### 6️⃣ Verificación de Aislamiento Efectivo 🛡️
Ejecuta `./check-access.sh final`. El frontend debe recibir la respuesta del backend y el otro pod debe agotar el tiempo de conexión. El script devuelve 1 si el resultado difiere o hay un error de ejecución. Solo interpreta el código 28 de curl como tiempo agotado. Si tu CNI rechaza activamente la conexión, verifica sus registros. Un timeout por sí solo no identifica la causa.

También puedes comprobar cada origen manualmente.

**✅ Frontend al Backend (Debe Funcionar):**
```bash
kubectl exec -it deployments/frontend -n security-lab -- curl -fsS --max-time 5 http://backend-svc
```

**❌ Atacante al Backend (Debe Fallar/Timeout):**
```bash
kubectl exec -it attacker -n security-lab -- curl --max-time 3 http://backend-svc
```
> 💡 **Respuesta esperada:**
> - Desde **`frontend`**: responde inmediatamente con el mensaje/HTML del `backend` (tráfico permitido por `podSelector: app: frontend`).
> - Desde **`attacker`**: tras 3 segundos imprime **`curl: (28) Connection timed out after ... milliseconds`** (tráfico bloqueado por la política `backend-deny-all`).
> El atacante ya no puede acceder al backend. ¡Hemos protegido la aplicación!

---

## 🧹 Limpieza del Laboratorio

Deja el entorno limpio para el siguiente ejercicio:

```bash
kubectl delete -f backend-allow-frontend.yaml -n security-lab --ignore-not-found
kubectl delete -f backend-deny-all.yaml -n security-lab --ignore-not-found
kubectl delete -f attacker-pod.yaml -n security-lab --ignore-not-found
kubectl delete -f frontend-backend.yaml -n security-lab --ignore-not-found
```


---

<div align="center">

[⬅️ Lab 04: RBAC](../04-rbac-minimum-privilege/README.md) · [🏠 Índice Principal](../README.md) · [Lab 06: Falco ➡️](../06-falco-overview/README.md)

</div>
