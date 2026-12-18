# 01 · HTTPS y límites entre equipos

**Duración orientativa** · 25 minutos

Demuestra que solo demo-app puede publicar contenido por HTTPS mientras la plataforma conserva el control de la redirección.

Completa primero la práctica base y conserva sus recursos. Usa el clúster desechable del [00](../../00-environment-setup/README.md). Ejecuta los bloques desde `01-gateway-api/practica/`. Para la ruta Make, abre una terminal en la raíz y selecciona el kubeconfig de prácticas antes de cambiar de directorio.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
kubectl config current-context
cd 01-gateway-api/practica
```

Comprueba que el nombre coincide con el entorno creado en el 00. Termina la retirada de esta ampliación antes de limpiar el módulo base.

### 1. Instalar un certificado desechable

Necesitas OpenSSL y curl. El segundo Gateway usa la clase `eg` sin modificar `gateway-lab`. La clave queda en un directorio privado. El certificado autofirmado caduca en dos días.

```bash
./certificado.sh tls-local
kubectl create secret tls demo-lab-tls -n envoy-gateway-system --cert=tls-local/tls.crt --key=tls-local/tls.key
kubectl apply -f https.yaml
kubectl wait -n envoy-gateway-system --for=condition=Programmed gateway/acceso-tls --timeout=5m
```

### 2. Contrastar tres rutas

```bash
kubectl describe httproute demo-https -n demo-app
kubectl describe httproute origen-no-autorizado -n envoy-gateway-system
kubectl describe httproute redirigir-a-https -n envoy-gateway-system
```

`demo-https` y `redirigir-a-https` deben tener `Accepted=True`. La ruta del equipo no autorizado debe tener `Accepted=False` y el motivo `NotAllowedByListeners`. Si no hay condiciones, comprueba el controlador, el nombre del listener y la generación observada antes de concluir.

### 3. Probar HTTP y TLS desde el cliente

En otra terminal con el mismo kubeconfig ejecuta lo siguiente.

```bash
svc=$(kubectl get svc -n envoy-gateway-system -l gateway.envoyproxy.io/owning-gateway-name=acceso-tls -o jsonpath='{.items[0].metadata.name}')
kubectl port-forward -n envoy-gateway-system "svc/$svc" 18080:80 18443:443
```

Desde el directorio de esta práctica:

```bash
curl --noproxy '*' -sSI -H 'Host: demo.lab.test' http://127.0.0.1:18080/
curl --noproxy '*' --resolve demo.lab.test:18443:127.0.0.1 --cacert tls-local/tls.crt -fsSI https://demo.lab.test:18443/
```

**Evidencia.** Guarda el 301, su cabecera Location hacia HTTPS, el 200 y las tres condiciones. El puerto externo 18443 solo pertenece al túnel.

**Reto.** Repite la segunda llamada cambiando el nombre en ambos argumentos a `otro.lab.test`. Explica en qué punto se corta la conexión. Envoy puede rechazar el nombre SNI durante el saludo TLS antes de entregar el certificado. Si el cliente recibe el certificado, el nombre tampoco coincide. No desactives la verificación del certificado.

### Retirada

Detén el túnel y ejecuta:

```bash
kubectl delete -f https.yaml --ignore-not-found
kubectl delete secret demo-lab-tls -n envoy-gateway-system --ignore-not-found
rm -f tls-local/tls.key tls-local/tls.crt tls-local/tls.cnf
rmdir tls-local
```

[Regresar al laboratorio](../README.md) · [Comparar las nueve prácticas](../../docs/practicas.md)
