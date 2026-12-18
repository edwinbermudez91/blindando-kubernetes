# 05 · Salida mínima, DNS y comunicación entre namespaces

**Duración orientativa** · 25 minutos

Mantén el acceso al backend y concede una única excepción hacia otro namespace.

Completa primero la práctica base y conserva sus recursos. Usa el clúster desechable del [00](../../00-environment-setup/README.md). Ejecuta los bloques desde `05-network-policies/practica/`. Para la ruta Make, abre una terminal en la raíz y selecciona el kubeconfig de prácticas antes de cambiar de directorio.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
kubectl config current-context
cd 05-network-policies/practica
```

Comprueba que el nombre coincide con el entorno creado en el 00. Termina la retirada de esta ampliación antes de limpiar el módulo base.

### 1. Establecer un control positivo

Parte de la última etapa del 05, con el frontend autorizado y el pod `attacker` aislado del backend. Usa un CNI que aplique Egress y CoreDNS con la etiqueta indicada. No continúes si `destino-lab05` ya existe o los pods de cliente terminaron su espera de una hora.

```bash
../check-access.sh final
kubectl get pods -n kube-system -l k8s-app=kube-dns
kubectl create namespace destino-lab05
kubectl apply -f destino.yaml
./comprobar.sh inicial
```

El servicio `eco` ofrece una respuesta conocida desde otro namespace. Ambos clientes deben alcanzarlo. El script usa la IP para la prueba negativa y verifica por DNS el servicio local. Así se distingue un fallo de resolución de una denegación.

### 2. Restringir la salida del frontend

```bash
kubectl apply -f salida.yaml
./comprobar.sh restringido
```

Espera unos segundos si el CNI aún sincroniza reglas. El frontend conserva DNS por UDP y TCP 53 y el acceso al backend en TCP 8080. Solo el cliente de control debe alcanzar `eco`. Si usas NodeLocal DNSCache, revisa el destino DNS real antes de interpretar el resultado.

### 3. Abrir y cerrar una excepción

```bash
kubectl apply -f excepcion.yaml
./comprobar.sh excepcion
kubectl delete -f excepcion.yaml
./comprobar.sh restringido
```

**Evidencia.** Entrega la secuencia de acceso del frontend a eco. Debe pasar de permitido a bloqueado, volver a permitido y terminar bloqueado. El cliente de control y el backend deben seguir disponibles en cada prueba.

**Reto.** Explica cómo cambiaría la selección si `namespaceSelector` y `podSelector` quedaran en dos elementos distintos de `to`. Revisa el YAML sin abrir ese acceso en el clúster.

### Retirada

```bash
kubectl delete -f excepcion.yaml -f salida.yaml --ignore-not-found
kubectl delete -f destino.yaml --ignore-not-found
../check-access.sh final
```

El namespace de pruebas queda vacío y se retira al destruir el entorno.

[Regresar al laboratorio](../README.md) · [Comparar las nueve prácticas](../../docs/practicas.md)
