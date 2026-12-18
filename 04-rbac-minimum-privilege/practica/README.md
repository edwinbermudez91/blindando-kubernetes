# 04 · Separación de funciones y revocación

**Duración orientativa** · 15 minutos

Separa el equipo que observa aplicaciones del que revisa eventos y comprueba que la revocación no afecte a terceros.

Completa primero la práctica base y conserva sus recursos. Usa el clúster desechable del [00](../../00-environment-setup/README.md). Ejecuta los bloques desde `04-rbac-minimum-privilege/practica/`. Para la ruta Make, abre una terminal en la raíz y selecciona el kubeconfig de prácticas antes de cambiar de directorio.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
kubectl config current-context
cd 04-rbac-minimum-privilege/practica
```

Comprueba que el nombre coincide con el entorno creado en el 00. Termina la retirada de esta ampliación antes de limpiar el módulo base.

### 1. Contrastar identidades

Usa `viewer` del 04 y una cuenta de auditoría sin montaje automático. La matriz requiere permisos para suplantar ambas cuentas de laboratorio.

```bash
kubectl apply -f equipo.yaml
./matriz.sh
```

| Operación en security-lab | viewer | auditor-eventos |
| --- | --- | --- |
| Listar pods | Sí | No |
| Listar eventos del grupo principal | No | Sí |
| Leer Secrets, borrar pods o crear RoleBindings | No | No |
| Listar pods en default | No | No |

El script comprueba 12 decisiones y devuelve error si alguna difiere. Si aparece un permiso adicional, revisa también los ClusterRoleBindings. Los permisos de los roles se acumulan.

### 2. Retirar el vínculo

```bash
kubectl delete rolebinding auditor-lector-eventos -n security-lab
kubectl auth can-i list events -n security-lab --as=system:serviceaccount:security-lab:auditor-eventos
kubectl auth can-i list pods -n security-lab --as=system:serviceaccount:security-lab:viewer
kubectl apply -f equipo.yaml
./matriz.sh
```

**Evidencia.** Tras la retirada espera `no` con código 1 y luego `yes`. Después de restaurar el vínculo, las 12 decisiones deben volver a coincidir.

**Reto.** Decide si un operador que solo necesita ver eventos debe recibir acceso a `pods/log`. Justifica tu respuesta indicando qué datos podría revelar ese subrecurso.

### Retirada

```bash
kubectl delete -f equipo.yaml --ignore-not-found
```

[Regresar al laboratorio](../README.md) · [Comparar las nueve prácticas](../../docs/practicas.md)
