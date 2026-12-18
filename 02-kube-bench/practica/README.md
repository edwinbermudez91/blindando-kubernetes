# 02 · Comparación de auditorías CIS

**Duración orientativa** · 20 minutos

Determina qué controles cambiaron aunque dos informes tengan el mismo número de fallos.

Completa primero la práctica base y conserva sus recursos. Usa el clúster desechable del [00](../../00-environment-setup/README.md). Ejecuta los bloques desde `02-kube-bench/practica/`. Para la ruta Make, abre una terminal en la raíz y selecciona el kubeconfig de prácticas antes de cambiar de directorio.

```bash
export KUBECONFIG="$PWD/.lab/${PROFILE:-kind}/config"
kubectl config current-context
cd 02-kube-bench/practica
```

Comprueba que el nombre coincide con el entorno creado en el 00. Termina la retirada de esta ampliación antes de limpiar el módulo base.

### 1. Calibrar el análisis

```bash
python3 comparar.py antes.txt despues.txt
```

Los datos son sintéticos. Verifica que `1.2.1` quedó corregido, `1.2.2` es un fallo nuevo, `1.2.3` requiere revisión manual y `1.2.4` desapareció. Un control ausente cambia la cobertura del informe. No se puede contabilizar como corrección.

### 2. Comparar dos ejecuciones reales

Completa el Job del 02. Registra la versión del clúster, nodo, imagen y perfil de benchmark. Solo compara resultados del mismo entorno y alcance.

```bash
kubectl get pods -n security-lab -l job-name=kube-bench -o wide
kubectl logs job/kube-bench -n security-lab > corrida-a.log
kubectl delete job kube-bench -n security-lab --wait=true
kubectl apply -n security-lab -f ../kube-bench-job.yaml
kubectl wait --for=condition=complete job/kube-bench -n security-lab --timeout=12m
kubectl logs job/kube-bench -n security-lab > corrida-b.log
python3 comparar.py corrida-a.log corrida-b.log
```

Sin cambios deliberados, investiga cualquier diferencia. Para estudiar una mejora de hardening, usa una segunda medición tras un cambio aprobado en una VM recuperable. No edites el plano de control solo para obtener un PASS.

**Evidencia.** Entrega una fila por hallazgo con ID, resultado anterior, resultado posterior, riesgo, responsable, acción y verificación. Adjunta únicamente fragmentos revisados. Si aparecen IDs duplicados, separa los informes por nodo o perfil.

**Reto.** Explica por qué una reducción de FAIL con menor cobertura puede ocultar un riesgo. Propón qué evidencia convertiría una advertencia en un control revisado.

### Retirada

Usa la limpieza del 02. Conserva los informes en almacenamiento privado o retira los dos archivos locales.

[Regresar al laboratorio](../README.md) · [Comparar las nueve prácticas](../../docs/practicas.md)
