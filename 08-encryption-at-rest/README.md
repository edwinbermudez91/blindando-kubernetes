# 🔒 Lab 08: Cifrado de Datos en Reposo (Encryption at Rest)

> ⬅️ [Anterior: Lab 07](../07-secrets/README.md) · 🏠 [Inicio](../README.md) · [Siguiente: Lab 09](../09-monitoring-prometheus-grafana/README.md) ➡️

> **[Ruta automatizada](../00-environment-setup/README.md)** · Desde la raíz, ejecuta `make lab-08`, comprueba con `make test-08` y al terminar usa `make clean-08`. Crea y retira un Kind independiente.

**[Práctica ampliada · Rotación gradual de la clave de cifrado](./practica/README.md)** · 35 min. Ensaya una rotación manteniendo la capacidad de leer los datos escritos con la clave anterior.

Este módulo cubre la configuración del cifrado de datos en reposo para los recursos almacenados en la API de Kubernetes (como los Secrets), basándose en la [documentación oficial de Kubernetes](https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/).

## Conceptos Clave

*   **¿Qué es?** Por defecto, Kubernetes almacena los recursos (incluyendo los Secrets) en texto plano dentro de la base de datos `etcd`. El cifrado en reposo permite cifrar estos datos en `etcd`, añadiendo una capa de seguridad adicional al cifrado a nivel de disco que ya puedas tener implementado en los nodos.
*   **EncryptionConfiguration:** Es un archivo YAML que le indica al proceso `kube-apiserver` qué recursos cifrar y qué proveedores de cifrado utilizar.
*   **Proveedores de Cifrado:**
    *   `identity`: No aplica ningún cifrado (almacena en texto plano). Se usa como valor por defecto, como respaldo o durante transiciones para leer datos antiguos no cifrados.
    *   `aescbc` / `aesgcm` / `secretbox`: Proveedores locales que usan una llave simétrica proporcionada directamente en el archivo de configuración.
    *   `kms` (Key Management Service): Usa un servicio externo (como AWS KMS, Azure Key Vault, Google Cloud KMS) para administrar las llaves mediante un modelo de "envelope encryption" (cifrado de sobre). Es la opción más recomendada para entornos de producción reales.
*   **Implementación:** Se debe pasar el argumento `--encryption-provider-config` al Static Pod del `kube-apiserver` indicando la ruta del archivo de configuración.

---

## 🗺️ Flujo de Cifrado en Reposo (etcd)

```mermaid
flowchart TB
    accTitle: Escritura de un Secret en etcd
    A["kubectl create secret"] -->|"HTTPS"| B["kube-apiserver"]:::core
    B -->|"Sin cifrado en reposo"| C["Escritura sin cifrar"] --> D["etcd · Contenido legible"]:::bad
    B -->|"Con EncryptionConfiguration"| E["aescbc cifra los datos<br/>antes de escribir"] --> F["etcd · Contenido cifrado<br/>k8s:enc:aescbc:v1:…"]:::ok

    classDef default fill:#eff6ff,stroke:#2563eb,color:#172554,stroke-width:1.5px
    classDef core fill:#164e63,stroke:#155e75,color:#ffffff,stroke-width:1.5px
    classDef ok fill:#dcfce7,stroke:#15803d,color:#14532d,stroke-width:1.5px
    classDef bad fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d,stroke-width:1.5px

    linkStyle default stroke:#159447,stroke-width:2.5px
    linkStyle 1,2 stroke:#e13b40,stroke-width:2.5px
```

Con `aescbc` primero e `identity` después, las nuevas escrituras se cifran. Los Secrets anteriores siguen siendo legibles y deben reescribirse para quedar cifrados.

---

## Ejercicio Práctico: Configurar Cifrado Local (aescbc)

En este ejercicio, configuraremos el cifrado de datos en reposo utilizando el proveedor `aescbc` con una llave generada localmente.

### Paso 0. Aislar la práctica y comprobar el respaldo

Usa un clúster **desechable y exclusivo**, con un único plano de control, API Server como Static Pod y etcd local de kubeadm. No reutilices el entorno de los demás laboratorios. Si el API Server ya tiene un proveedor de cifrado, detente. Necesitas acceso administrativo al nodo y una terminal que conserve acceso al sistema aunque la API deje de responder.

En el cliente, confirma el nombre del contexto y del nodo antes de seguir.

```bash
kubectl config current-context
kubectl get nodes
kubectl get --raw=/readyz
```

En el **nodo de control**, abre una sesión de administrador. Usa Bash, `crictl`, `sha256sum` y el `etcdctl` incluido en el contenedor etcd. Verifica que el directorio de datos sea `/var/lib/etcd` y que los certificados coincidan con las rutas indicadas. Mantén esta sesión para las consultas de etcd. Si falla algún paso, detente antes de editar el manifiesto.

```bash
umask 077
manifest=/etc/kubernetes/manifests/kube-apiserver.yaml
test -r "$manifest" || exit 1
if grep -qF -- --encryption-provider-config "$manifest"; then
  echo "Este nodo ya tiene cifrado configurado. Detén la práctica."
  exit 1
fi
backup=$(mktemp -d /root/lab08.XXXXXX) || exit 1
cd "$backup" || exit 1
cp -p "$manifest" original.yaml || exit 1
id=$(crictl --timeout 90s ps --name etcd -q | head -1)
test -n "$id" || exit 1
etcdlab() {
  crictl --timeout 90s exec "$id" etcdctl --cacert=/etc/kubernetes/pki/etcd/ca.crt \
    --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
    --key=/etc/kubernetes/pki/etcd/healthcheck-client.key "$@"
}
snapshot="$(basename "$backup").snapshot.db"
etcdlab snapshot save "/var/lib/etcd/$snapshot" &&
  mv "/var/lib/etcd/$snapshot" ./before.snapshot.db &&
  test -s before.snapshot.db &&
  sha256sum original.yaml before.snapshot.db > SHA256SUMS &&
  sha256sum -c SHA256SUMS || exit 1
```

Espera dos resultados `OK`. La suma comprueba la integridad de los archivos, no la restauración. Registra la ruta con `pwd` y protege las copias fuera del directorio de manifiestos. El snapshot puede contener credenciales. Si el nodo es efímero y necesitas conservarlo, guarda el respaldo en almacenamiento protegido externo. Consulta la [guía de recuperación de etcd](https://etcd.io/docs/v3.6/op-guide/recovery/) antes de una restauración.

### Paso 1: Verificar el estado actual (Texto plano)

1. Crea un Secret de prueba en el namespace por defecto:
   ```bash
   kubectl create secret generic mi-secreto-plano -n default --from-literal=password=supersecreto
   ```

2. Verifica cómo se almacena en `etcd` obteniendo los datos directamente de la base de datos. 

   En la sesión del nodo, consulta únicamente el dato ficticio.

   ```bash
   etcdlab get /registry/secrets/default/mi-secreto-plano --print-value-only | od -An -tc
   ```
   **Resultado:** Notarás que el valor `supersecreto` es perfectamente visible en la salida (texto plano).

### Paso 2: Generar una Llave de Cifrado

En el nodo de control plane, genera una llave aleatoria de 32 bytes y codifícala en base64:

```bash
head -c 32 /dev/urandom | base64
```
*Copia el valor generado, lo necesitarás en el siguiente paso para tu archivo de configuración.*

### Paso 3: Crear el Archivo de Configuración de Cifrado

En el nodo de control plane, crea un directorio para guardar la configuración y el archivo en sí.

```bash
mkdir -m 700 /etc/kubernetes/enc
vi /etc/kubernetes/enc/enc.yaml
chmod 600 /etc/kubernetes/enc/enc.yaml
```

Usa la [plantilla del laboratorio](./enc.yaml.tpl) que se muestra a continuación, reemplazando `<BASE_64_ENCODED_SECRET>` con el valor que generaste en el Paso 2:

```yaml
---
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
  - resources:
      - secrets
    providers:
      - aescbc:
          keys:
            - name: key1
              secret: <BASE_64_ENCODED_SECRET>
      - identity: {} # Importante: Permite leer secretos antiguos que no están cifrados
```

### Paso 4: Modificar el kube-apiserver

Conserva la clave en un lugar protegido mientras existan datos cifrados. Trabaja sobre una copia fuera de `manifests/` y combina los fragmentos con las listas existentes. No dupliques las claves YAML.

```bash
cp -p "$backup/original.yaml" "$backup/changed.yaml"
vi "$backup/changed.yaml"
```

1. Añade el argumento al comando de inicio del contenedor:
   ```yaml
   spec:
     containers:
     - command:
       - kube-apiserver
       # ... otros argumentos ...
       - --encryption-provider-config=/etc/kubernetes/enc/enc.yaml
   ```

2. Añade el montaje de volumen para que el contenedor pueda leer el archivo:
   ```yaml
       volumeMounts:
       # ... otros volumeMounts ...
       - name: enc
         mountPath: /etc/kubernetes/enc
         readOnly: true
   ```

3. Añade el volumen (`hostPath`) en la especificación del Pod:
   ```yaml
     volumes:
     # ... otros volumes ...
     - name: enc
       hostPath:
         path: /etc/kubernetes/enc
         type: Directory
   ```

En el nodo, revisa la diferencia con `diff -u original.yaml changed.yaml` e instala la versión editada con `mv "$backup/changed.yaml" "$manifest"`. Espera el reinicio. Desde el cliente, confirma que aparece el argumento nuevo y que la API devuelve `ok`. Una respuesta del proceso anterior no basta.

```bash
kubectl get pods -n kube-system -l component=kube-apiserver -o yaml | grep -- --encryption-provider-config
kubectl get --raw=/readyz
```

Si la API no vuelve, consulta `crictl ps -a --name kube-apiserver` y `crictl logs ID_DEL_CONTENEDOR` desde el nodo. Corrige el montaje o la configuración manteniendo las claves. No retires el proveedor si pudo haber escrituras cifradas.

### Paso 5: Verificar el Cifrado

1. Una vez la API esté arriba, crea un nuevo Secret:
   ```bash
   kubectl create secret generic mi-secreto-cifrado -n default --from-literal=password=nuevosecreto
   ```

2. Verifica cómo se almacena en `etcd` ahora (usando el mismo comando del Paso 1, pero apuntando al nuevo secreto):
   ```bash
   etcdlab get /registry/secrets/default/mi-secreto-cifrado --print-value-only | head -c 23
   echo
   ```
   **Resultado:** Deberías ver un prefijo indicando el proveedor y la versión de la llave (por ejemplo: `k8s:enc:aescbc:v1:key1:`) seguido de datos cifrados que son completamente ilegibles. No encontrarás "nuevosecreto" en texto plano.

3. Verifica que la API de Kubernetes es capaz de descifrarlo correctamente al consultarlo con kubectl:
   ```bash
   kubectl get secret mi-secreto-cifrado -n default -o yaml
   ```
   El valor base64 debe decodificarse correctamente a "nuevosecreto" si lo pasas por `echo <valor-base64> | base64 -d`.

### Paso 6. Migrar solo el Secret de prueba

Desde el cliente, reescribe únicamente el ejemplo anterior. Conserva `identity` en segundo lugar para poder leer los demás Secrets existentes.

```bash
kubectl get secret mi-secreto-plano -n default -o json | kubectl replace -f -
kubectl get secret mi-secreto-plano -n default -o jsonpath='{.data.password}' | base64 -d
echo
```

La API debe devolver `supersecreto`. En el nodo, verifica que ambos valores almacenados empiecen por `k8s:enc:aescbc:v1:key1:`.

```bash
for name in mi-secreto-plano mi-secreto-cifrado; do
  etcdlab get "/registry/secrets/default/$name" --print-value-only | head -c 23
  echo
done
```

> ⚠️ **Consideración de Seguridad (Local vs KMS):** Almacenar la llave de cifrado en un archivo en el disco del control plane (como hicimos con `aescbc`) protege contra la lectura pasiva de la base de datos `etcd` o la sustracción de backups de etcd. Sin embargo, si un atacante compromete a fondo el nodo de control plane, podrá leer el archivo `enc.yaml` y extraer la llave. Para máxima seguridad y cumplimiento, se debe utilizar el proveedor **KMS**.

---

## 🧹 Limpieza del Laboratorio

Elimina los secretos de prueba creados durante el ejercicio:

```bash
kubectl delete secret mi-secreto-plano mi-secreto-cifrado -n default --ignore-not-found
```

**Cierre recomendado.** Retira el entorno desechable completo tras confirmar su identidad. No restaures únicamente `original.yaml`. Otros componentes pueden haber escrito Secrets cifrados mientras el proveedor estaba activo.

**Si necesitas conservar el clúster**, mantén el cifrado habilitado. Para revertirlo de forma controlada, toma otro respaldo y conserva la clave. Pon `identity` primero y `aescbc` después con la misma clave, reinicia el API Server y confirma la nueva configuración. Reescribe todos los recursos afectados durante una ventana controlada y verifica tanto su lectura por la API como la ausencia de registros cifrados actuales en etcd. Solo entonces retira el proveedor. Si hay errores o dudas, conserva ambas entradas y las claves. Sigue el [procedimiento oficial de descifrado](https://kubernetes.io/docs/tasks/administer-cluster/encrypt-data/#decrypting-all-data).


---

<div align="center">

[⬅️ Lab 07: Gestión de Secretos](../07-secrets/README.md) · [🏠 Índice Principal](../README.md) · [Lab 09: Monitoreo ➡️](../09-monitoring-prometheus-grafana/README.md)

</div>
