# 07 · Recuperación de Secrets y revocación de sesiones

**Duración orientativa** · 25 minutos

Compara qué sucede al retirar una credencial gestionada por un controlador y una sesión emitida por OpenBao.

Requiere los dos entornos del [07](../README.md). Si usas Make, inicia `make lab-07` una sola vez. Ejecuta los bloques desde `07-secrets/practica/`. Para la ruta Make, abre una terminal en la raíz y selecciona el kubeconfig de prácticas antes de cambiar de directorio.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
kubectl config current-context
cd 07-secrets/practica
```

Comprueba que el nombre coincide con el entorno creado en el 00. Termina la retirada de esta ampliación antes de limpiar el módulo base.

### 1. Recuperación con Sealed Secrets

Usa exclusivamente el ejemplo de datos ficticios `strict-creds` del 07.01. Comprueba que el Secret pertenece al SealedSecret y confirma que los consumidores son de laboratorio. No hagas esta prueba con claves privadas de sellado.

```bash
kubectl get secret strict-creds -n default -o jsonpath='{.metadata.ownerReferences[*].name}'
kubectl get sealedsecret strict-creds -n default
```

Si el propietario es `strict-creds` y el recurso está sincronizado, conserva el UID y comprueba la reconciliación. El siguiente bloque fuerza una actualización de metadatos del recurso cifrado si se necesita reconciliar.

```bash
antes=$(kubectl get secret strict-creds -n default -o jsonpath='{.metadata.uid}')
kubectl delete secret strict-creds -n default
kubectl annotate sealedsecret strict-creds -n default lab07-reconcile="$(date +%s)" --overwrite
kubectl wait --for=create secret/strict-creds -n default --timeout=90s
despues=$(kubectl get secret strict-creds -n default -o jsonpath='{.metadata.uid}')
test -n "$despues" && test "$antes" != "$despues" && echo 'Secret recreado'
kubectl annotate sealedsecret strict-creds -n default lab07-reconcile-
```

Si no se recrea, revisa los eventos del controlador y vuelve a sellar el ejemplo con su certificado público. Distingue recuperar el Secret a partir del objeto sellado de recuperar un clúster sin su clave privada.

### 2. Rotar y revocar en OpenBao

Realiza la [rotación del 07.02](../02-openbao/README.md). Observa el cambio de estado del backend de 200 a 401 y de nuevo a 200. Espera la actualización de ambos agentes. Después ejecuta:

```bash
./revocar.sh
kubectl exec -n demo-openbao deploy/backend -c backend -- test -s /vault/secrets/config
```

El script abre una sesión adicional con el rol del backend, comprueba una lectura, revoca únicamente esa sesión y exige un 403 al repetirla. No imprime el JWT, el token ni el contenido. El agente original conserva su propia sesión. Un error de conexión no acredita revocación.

**Evidencia.** Entrega la comparación de UID, la secuencia de códigos HTTP y el resultado de la lectura revocada. No incluyas valores sensibles.

**Reto.** Explica por qué revocar una sesión no invalida una copia que la aplicación ya leyó. Decide cuándo necesitas rotar también la credencial en el servicio de destino.

### Retirada

Comprueba que ambas capas usan la misma versión ficticia y ejecuta la limpieza de los dos submódulos.

[Regresar al laboratorio](../README.md) · [Comparar las nueve prácticas](../../docs/practicas.md)
