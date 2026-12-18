#!/usr/bin/env bash
source "$(dirname "$0")/environment.sh"
action=${1:-}
id=${2:-}
[[ $id =~ ^p[123]$ && $action =~ ^(run|test|clean)$ ]] || die 'Usa run, test o clean con p1, p2 o p3'
guard
ns="proyecto-$id"
marker="$state/$name-$id"
k() { kubectl -n "$ns" "$@"; }
if [[ $action == run ]]; then
  [[ ! -e $marker ]] || die "Ejecuta make clean-$id antes de repetir"
  uid=$(sed "s/name: lab-10/name: $ns/" 10-pod-security/namespace.yaml |
    kubectl create -f - -o jsonpath='{.metadata.uid}')
  [[ -n $uid ]] || die 'Falta UID del namespace'
  echo "$uid" > "$marker"
else
  [[ -s $marker ]] || die "Ejecuta make proyecto-$id primero"
  uid=$(kubectl get ns "$ns" --ignore-not-found -o jsonpath='{.metadata.uid}')
  if [[ -n $uid ]]; then
    [[ $uid == "$(cat "$marker")" ]] || die "Cambió el UID de $ns"
  elif [[ $action != clean ]]; then
    die "Falta $ns"
  fi
  if [[ $action == clean ]]; then
    if [[ -n $uid ]]; then kubectl delete ns "$ns" --timeout=5m; fi
    rm -f "$marker"
    exit 0
  fi
fi

permiso() {
  local rc=0 resultado
  resultado=$(kubectl auth can-i "$2" "$3" -n "$4" --as="system:serviceaccount:$ns:lector") || rc=$?
  echo "$2 $3 ($4) = $resultado"
  [[ $resultado == "$1" && ( $resultado == yes && $rc == 0 || $resultado == no && $rc == 1 ) ]]
}
probar_http() {
  local esperado=$1 i resultado
  for i in {1..12}; do
    resultado=$(k exec cliente -- sh -c '
      if data=$(wget -T 3 -qO- "$1" 2>&1); then
        test "$data" = pedido-42 || exit 2
        echo permitido
      else
        case "$data" in *"timed out"*) echo bloqueado ;; *) echo "$data" >&2; exit 3 ;; esac
      fi' sh "$url")
    if [[ $resultado == "$esperado" ]]; then echo "HTTP $resultado"; return 0; fi
    sleep 2
  done
  die "Se esperaba HTTP $esperado"
}
margen() {
  k wait --for=jsonpath='{.status.currentHealthy}'="$1" pdb/web --timeout=180s
  k wait --for=jsonpath='{.status.disruptionsAllowed}'="$2" pdb/web --timeout=180s
  echo "Réplicas sanas $1 · interrupciones permitidas $2"
}
case "$action-$id" in
  run-p1)
    k apply -f 12-projected-tokens/cuenta.yaml -f proyectos/p1/acceso.yaml
    k apply -f 12-projected-tokens/carga.yaml ;;
  test-p1)
    k wait --for=condition=Ready pod/cliente --timeout=180s
    k exec cliente -- sh -ec 'test -s /var/run/identidad/token && test ! -e /var/run/secrets/kubernetes.io/serviceaccount/token'
    permiso yes list pods "$ns"
    permiso no get secrets "$ns"
    permiso no list pods default
    trap 'k apply -f proyectos/p1/acceso.yaml' EXIT
    k delete rolebinding consulta
    permiso no list pods "$ns"
    k apply -f proyectos/p1/acceso.yaml
    trap - EXIT
    permiso yes list pods "$ns" ;;
  run-p2)
    k apply -f proyectos/p2/red.yaml -f proyectos/p2/api.yaml
    k apply -f 10-pod-security/carga.yaml
    k label pod cliente acceso=autorizado ;;
  test-p2)
    k wait --for=condition=Ready pod/api pod/cliente --timeout=180s
    url="http://$(k get pod api -o jsonpath='{.status.podIP}'):8080/"
    probar_http permitido
    trap 'k label pod cliente acceso=autorizado --overwrite' EXIT
    k label pod cliente acceso-
    probar_http bloqueado
    k label pod cliente acceso=autorizado --overwrite
    trap - EXIT
    probar_http permitido ;;
  run-p3)
    k apply -f 11-resource-quotas/limites.yaml -f 13-disruption-budget/presupuesto.yaml
    k wait --for=jsonpath='{.status.hard.requests\.cpu}'=100m quota/equipo --timeout=120s
    k apply -f 13-disruption-budget/carga.yaml ;;
  test-p3)
    k rollout status deploy/web --timeout=180s
    margen 2 1
    k wait --for=jsonpath='{.status.used.requests\.cpu}'=100m quota/equipo --timeout=120s
    if salida=$(k create --dry-run=server -f 10-pod-security/carga.yaml 2>&1); then
      die 'Se admitió un pod fuera de cuota'
    fi
    [[ $salida == *"exceeded quota: equipo"* ]] || die "$salida"
    echo 'Cuota agotada · tercera solicitud denegada'
    trap 'k scale deploy/web --replicas=2' EXIT
    k scale deploy/web --replicas=1
    margen 1 0
    k wait --for=jsonpath='{.status.used.requests\.cpu}'=50m quota/equipo --timeout=180s
    k create --dry-run=server -f 10-pod-security/carga.yaml
    k scale deploy/web --replicas=2
    trap - EXIT
    margen 2 1 ;;
esac
echo "OK · $action $id"
