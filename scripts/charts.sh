#!/usr/bin/env bash
# Un único catálogo para instalar y comprobar las mismas versiones y opciones.
install_chart() {
  local release=$1 ns=$2 chart=$3 version=$4
  shift 4
  if [[ ${mode:-deploy} == render ]]; then
    if [[ -n ${CHART_DIR:-} ]]; then
      chart="$CHART_DIR/${chart##*/}-$version.tgz"
      if [[ ${1:-} == --repo ]]; then shift 2; fi
    fi
    helm template "$release" "$chart" --version "$version" --kube-version 1.34.0 -n "$ns" --include-crds "$@" |
      python3 "$root/scripts/export-schemas.py" "$schema_dir"
    echo "OK · $release $version"
  else
    helm upgrade --install "$release" "$chart" --version "$version" -n "$ns" --create-namespace --wait --timeout 12m "$@"
  fi
}
chart() {
  case "$1" in
    eg) install_chart eg envoy-gateway-system oci://docker.io/envoyproxy/gateway-helm v1.5.9 ;;
    trivy-operator) install_chart trivy-operator trivy-system trivy-operator 0.38.1 --repo https://aquasecurity.github.io/helm-charts/ \
      --set targetNamespaces=security-lab,operator.scanJobsConcurrentLimit=1,operator.scanJobTimeout=10m ;;
    falco) install_chart falco falco falco 9.2.2 --repo https://falcosecurity.github.io/charts -f "$root/06-falco-overview/falco-values.yaml" \
      --set falcosidekick.enabled=true,falcosidekick.webui.enabled=true,falcosidekick.webui.redis.storageEnabled=false ;;
    sealed-secrets-controller) install_chart sealed-secrets-controller kube-system sealed-secrets 2.22.0 --repo https://bitnami.github.io/sealed-secrets ;;
    openbao) install_chart openbao openbao openbao 0.30.8 --repo https://openbao.github.io/openbao-helm --set server.dev.enabled=true,injector.enabled=true,ui.enabled=true ;;
    kube-prometheus) install_chart kube-prometheus monitoring kube-prometheus-stack 94.2.0 --repo https://prometheus-community.github.io/helm-charts -f "$root/09-monitoring-prometheus-grafana/values-prometheus.yaml" ;;
    kyverno) install_chart kyverno kyverno kyverno 3.10.0 --repo https://kyverno.github.io/kyverno/ ;;
    *) return 2 ;;
  esac
}
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  set -euo pipefail
  root=$(cd "$(dirname "$0")/.." && pwd)
  mode=render
  schema_dir=$(mktemp -d)
  trap 'rm -f "$schema_dir"/*.json; rmdir "$schema_dir"' EXIT
  for release in eg trivy-operator falco sealed-secrets-controller openbao kube-prometheus kyverno; do
    chart "$release"
  done
  if [[ ${1:-} == schemas ]]; then
    cd "$root"
    git ls-files --cached --others --exclude-standard -z '0[1-9]*/*.yaml' '1[0-3]*/*.yaml' 'proyectos/*/*.yaml' ':!*values*.yaml' |
      xargs -0 kubeconform -strict -summary -kubernetes-version 1.34.0 \
        -schema-location "$schema_dir/{{.ResourceKind}}-{{.ResourceAPIVersion}}.json" -schema-location default
  fi
fi
