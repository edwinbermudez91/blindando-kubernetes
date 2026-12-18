# Se carga desde lab.sh después de verificar la identidad del clúster.
ns="lab-$lab"
local_kube() { kubectl -n "$ns" "$@"; }
rechazo() {
  local motivo=$1 salida
  shift
  if salida=$(local_kube create --dry-run=server -f "$1" 2>&1); then
    die "Se admitió $1 inesperadamente"
  fi
  [[ $salida == *"$motivo"* ]] || die "$salida"
  echo "Rechazo confirmado · $motivo"
}
if [[ $action == run ]]; then
  [[ ! -e $marker ]] || die "Ejecuta make clean-$lab antes de repetir"
  uid=$(kubectl create -f namespace.yaml -o jsonpath='{.metadata.uid}')
  [[ -n $uid ]] || die "Namespace sin UID"
  echo "$uid" > "$marker"
  case $lab in
    11)
      local_kube apply -f limites.yaml
      local_kube wait --for=jsonpath='{.status.hard.requests\.cpu}'=100m quota/equipo --timeout=60s ;;
    12) local_kube apply -f cuenta.yaml ;;
    13) local_kube apply -f presupuesto.yaml ;;
  esac
  local_kube apply -f carga.yaml
  return 0
fi
[[ -s $marker ]] || die "Ejecuta make lab-$lab primero"
uid=$(kubectl get ns "$ns" --ignore-not-found -o jsonpath='{.metadata.uid}')
if [[ $action == clean && -z $uid ]]; then
  rm -f "$marker"
  return 0
fi
[[ $uid == "$(cat "$marker")" ]] || die "Cambió la identidad de $ns"
if [[ $action == clean ]]; then
  kubectl delete namespace "$ns" --ignore-not-found --timeout=5m
  rm -f "$marker"
  return 0
fi
if [[ $lab != 13 ]]; then
  local_kube wait --for=condition=Ready pod/cliente --timeout=180s
fi
case $lab in
  10) rechazo 'violates PodSecurity' rechazado.yaml ;;
  11)
    local_kube wait --for=jsonpath='{.status.used.requests\.cpu}'=50m quota/equipo --timeout=60s
    [[ $(local_kube get pod cliente -o jsonpath='{.spec.containers[0].resources.limits.cpu}') == 100m ]] || die 'Límite inesperado'
    rechazo 'exceeded quota: equipo' exceso.yaml ;;
  12)
    local_kube exec cliente -- sh -ec 'test -s /var/run/identidad/token && test ! -e /var/run/secrets/kubernetes.io/serviceaccount/token'
    local_kube get pod cliente -o json | python3 -c 'import json,sys
spec=json.load(sys.stdin)["spec"]
token=spec["volumes"][0]["projected"]["sources"][0]["serviceAccountToken"]
if token["audience"]!="informes.lab" or token["expirationSeconds"]!=600 or spec["serviceAccountName"]!="lector":
    sys.exit("Proyección inesperada")
print("Audiencia informes.lab · duración solicitada 600 s")' ;;
  13)
    local_kube rollout status deploy/web --timeout=180s
    local_kube wait --for=jsonpath='{.status.disruptionsAllowed}'=1 pdb/web --timeout=90s
    (
      trap 'local_kube apply -f presupuesto.yaml' EXIT
      local_kube patch pdb web --type=merge -p '{"spec":{"minAvailable":2}}'
      local_kube wait --for=jsonpath='{.status.disruptionsAllowed}'=0 pdb/web --timeout=60s
    )
    local_kube wait --for=jsonpath='{.status.disruptionsAllowed}'=1 pdb/web --timeout=60s ;;
esac
