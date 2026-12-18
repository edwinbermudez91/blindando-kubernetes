#!/usr/bin/env bash
# Todos los comandos de gestión usan un kubeconfig privado.
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
profile=${PROFILE:-kind}
case "$profile" in
  kind|minikube) ;;
  *) echo 'PROFILE debe ser kind o minikube' >&2; exit 2 ;;
esac
state="$PWD/.lab/$profile"
export KUBECONFIG="$state/config"
export KIND_EXPERIMENTAL_PROVIDER=docker
unset HELM_KUBECONTEXT HELM_KUBEAPISERVER HELM_KUBETOKEN HELM_KUBECAFILE HELM_KUBEINSECURE_SKIP_TLS_VERIFY
die() { echo "$*" >&2; exit 1; }
identify() {
  [[ -s "$state/name" && -s "$KUBECONFIG" ]] || die 'Ejecuta make cluster-up'
  name=$(cat "$state/name")
  [[ "$name" =~ ^blindando-[0-9a-f]{10}$ ]] || die 'Nombre de clúster no válido'
  context=$name
  if [[ $profile == kind ]]; then context="kind-$name"; fi
  [[ $(kubectl config current-context) == "$context" ]] || die 'Contexto inesperado'
}
verify_node() {
  identify
  [[ -s "$state/node" ]] || die 'Falta el identificador del nodo'
  [[ $(docker inspect -f '{{.Id}}' "$name$node_suffix") == "$(cat "$state/node")" ]] || die 'El nodo no pertenece a este entorno'
}
node_suffix=
if [[ $profile == kind ]]; then node_suffix=-control-plane; fi
guard() {
  identify
  local uid
  [[ -s "$state/uid" ]] || die "Falta la identidad del entorno"
  uid=$(kubectl --request-timeout=20s get ns kube-system -o jsonpath='{.metadata.uid}')
  [[ -n "$uid" && "$uid" == "$(cat "$state/uid")" ]] || die 'Identidad del clúster inesperada'
}

# Kind elimina los nodos si no termina kubeadm. Solo libera el estado de
# arranque si Docker confirma que el nodo temporal ya no existe.
recover_start() {
  if [[ $profile == kind && -s "$state/name" && ! -s "$state/node" ]]; then
    local previous nodes
    previous=$(cat "$state/name")
    [[ $previous =~ ^blindando-[0-9a-f]{10}$ ]] || die 'Estado incompleto no reconocido'
    nodes=$(docker ps -a --filter "name=${previous}-control-plane" --format '{{.Names}}')
    [[ -z "$nodes" ]] || die 'El arranque no terminó y el nodo aún existe. Revisa Docker.'
    rm -f "$state"/{name,node,uid,config,cni-installed,enc.yaml,kind.yaml}
  fi
}
