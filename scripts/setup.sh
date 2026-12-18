#!/usr/bin/env bash
source "$(dirname "$0")/environment.sh"
case "${1:-}" in
  doctor)
    for cmd in docker "$profile" kubectl helm python3 curl openssl; do
      command -v "$cmd" || die "Falta $cmd"
    done
    python3 -c 'import yaml' || die 'Instala PyYAML según la guía 00'
    docker info --format 'Docker {{.ServerVersion}}'
    kubectl version --client
    helm version --short
    "$profile" version
    if [[ -f "$state/uid" ]]; then guard; scripts/check-env.sh; fi
    ;;
  up)
    mkdir -p "$state"
    recover_start
    if [[ ! -e "$state/name" ]]; then
      name="blindando-$(openssl rand -hex 5)"
      (set -C; echo "$name" > "$state/name")
      if [[ $profile == kind ]]; then
        if ! kind create cluster --config 00-environment-setup/kind/cluster.yaml --name "$name" --kubeconfig "$KUBECONFIG"; then
          recover_start
          exit 1
        fi
      else
        minikube start -p "$name" --driver=docker --cni=calico --kubernetes-version=v1.34.0
      fi
      docker inspect -f '{{.Id}}' "$name$node_suffix" > "$state/node"
    fi
    verify_node
    if [[ ! -s "$state/uid" ]]; then
      kubectl get ns kube-system -o jsonpath='{.metadata.uid}' > "$state/uid"
    fi
    guard
    if [[ $profile == kind && ! -f "$state/cni-installed" ]]; then
      file="$state/calico.yaml"
      curl -fsSL --retry 3 https://raw.githubusercontent.com/projectcalico/calico/v3.31.3/manifests/calico.yaml -o "$file"
      python3 - "$file" <<'PY'
import hashlib, pathlib, sys
if hashlib.sha256(pathlib.Path(sys.argv[1]).read_bytes()).hexdigest() != "4b2e4053abc87427c214128f0e1b065d2f0dbadeb6be4ca3bdc6754e33af0ca7":
    sys.exit("SHA-256 inesperado para Calico")
PY
      kubectl apply --server-side -f "$file"
      touch "$state/cni-installed"
    fi
    kubectl rollout status daemonset/calico-node -n kube-system --timeout=12m
    kubectl wait --for=condition=Ready node --all --timeout=3m
    kubectl rollout status deploy/coredns -n kube-system --timeout=5m
    ;;
  bootstrap)
    guard
    kubectl create namespace security-lab --dry-run=client -o yaml | kubectl apply -f -
    ;;
  status)
    guard
    kubectl get nodes -o wide
    kubectl get pods -A
    helm list -A
    ;;
  down)
    verify_node
    if [[ $profile == kind ]]; then
      kind delete cluster --name "$name" --kubeconfig "$KUBECONFIG"
    else
      minikube delete -p "$name"
    fi
    rm -f "$state"/{name,node,uid,config,cni-installed,calico.yaml} "$state/$name"-0[1-9] "$state/$name"-1[0-3] "$state/$name"-p[123]
    ;;
  *) die 'Usa doctor, up, bootstrap, status o down' ;;
esac
