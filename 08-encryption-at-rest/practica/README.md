# 08 · Rotación gradual de la clave de cifrado

**Duración orientativa** · 35 minutos

Ensaya una rotación manteniendo la capacidad de leer los datos escritos con la clave anterior.

El ensayo local solo requiere Python y PyYAML. Para la parte en vivo usa la VM manual del [08](../README.md). Ejecuta los bloques desde `08-encryption-at-rest/practica/`.

### 1. Ensayar sin tocar Kubernetes

En una terminal local, genera material aleatorio ficticio en un directorio temporal. No publiques los archivos.

```bash
umask 077
ensayo=$(mktemp -d)
python3 - "$ensayo" <<'PY'
from pathlib import Path
import base64, secrets, sys
text = Path('../enc.yaml.tpl').read_text()
key = base64.b64encode(secrets.token_bytes(32)).decode()
(Path(sys.argv[1])/'enc.yaml').write_text(text.replace('<BASE_64_ENCODED_SECRET>', key))
PY
python3 rotacion.py "$ensayo/enc.yaml" "$ensayo/fases"
grep 'name: key' "$ensayo"/fases/*.yaml
```

| Fase | Primera clave de escritura | Otras lecturas posibles |
| --- | --- | --- |
| Original | key1 | Datos antiguos sin cifrar |
| Preparar | key1 | key2 y datos antiguos |
| Activar | key2 | key1 y datos antiguos |

La herramienta acepta la plantilla inicial con una clave key1 de 32 bytes y conserva identity como respaldo. Rechaza sobrescribir el directorio. No genera una fase que retire automáticamente key1.

### 2. Verificación en la VM manual del 08

**Solo para la VM desechable de un único plano de control.** No sustituyas archivos en el Kind de `make lab-08`, cuyo montaje es de solo lectura. El ensayo anterior no contiene las claves de tu nodo. Nunca instales sus archivos en el clúster.

1. Completa el 08 manual hasta la migración, sin limpiar sus dos Secrets. Verifica la lectura de ambos y guarda fuera del nodo un respaldo protegido de etcd, el manifiesto y la configuración activa con key1. Detente si no puedes recuperar esos archivos.
2. En el nodo, ejecuta una sola vez `python3 rotacion.py /etc/kubernetes/enc/enc.yaml /root/lab08-rotacion` con acceso de administrador y PyYAML. Usa exclusivamente estas dos configuraciones derivadas de la clave real del laboratorio.
3. Instala primero `01-preparar.yaml` como `enc.yaml` con permisos 0600. Reinicia el Static Pod de forma controlada. Comprueba que el contenedor cambió, que `/readyz` devuelve `ok` y que los dos Secrets son legibles. Repite con `02-activar.yaml`. Conserva siempre ambas claves durante la transición.
4. Desde el cliente crea un dato nuevo y consulta los prefijos desde la sesión del nodo que conserva la función `etcdlab` de la guía.

```bash
kubectl create secret generic rotacion-08 -n default --from-literal=marca=segunda
kubectl get secret mi-secreto-cifrado rotacion-08 -n default -o name
```

```bash
for nombre in mi-secreto-cifrado rotacion-08; do
  etcdlab get "/registry/secrets/default/$nombre" --print-value-only | head -c 23
  echo
done
```

**Evidencia.** Espera key1 en el registro anterior y key2 en el nuevo. Reescribe solo `mi-secreto-cifrado` desde el cliente y repite la medición.

```bash
kubectl get secret mi-secreto-cifrado -n default -o json | kubectl replace -f -
kubectl get secret mi-secreto-cifrado -n default -o jsonpath='{.data.password}' | base64 -d
echo
```

Los dos prefijos medidos deben indicar key2 y el ejemplo debe seguir devolviendo `nuevosecreto`. Otros registros y copias pueden requerir key1. Si necesitas revertir la escritura, usa la fase de preparación con ambas claves. Nunca vuelvas a la configuración de una única clave tras escribir con key2.

**Reto.** Dibuja la ruta API Server → complemento KMS → servicio de claves. Identifica qué cambia en la custodia y cómo probarías la recuperación tras perder temporalmente el acceso a KMS.

### Retirada

En la VM, elimina solo `rotacion-08` del namespace default y sigue la limpieza del 08. En la terminal local elimina únicamente los ficheros del ensayo ficticio:

```bash
test -n "$ensayo" && rm -f "$ensayo/enc.yaml" "$ensayo/fases/01-preparar.yaml" "$ensayo/fases/02-activar.yaml"
rmdir "$ensayo/fases" "$ensayo"
```

[Regresar al laboratorio](../README.md) · [Comparar las nueve prácticas](../../docs/practicas.md)
