#!/usr/bin/env bash
source "$(dirname "$0")/environment.sh"
action=${1:-}
lab=${2:-}
[[ $lab =~ ^(0[1-9]|1[0-3])$ && $action =~ ^(run|test|clean)$ ]] || die 'Se espera run, test o clean y un número entre 01 y 13'
if [[ $lab == 08 ]]; then exec scripts/encryption.sh "$action"; fi
guard
root=$PWD
cd "$lab"-*/
marker="$state/$name-$lab"
if [[ $lab == 1? ]]; then
  source "$root/scripts/controles.sh"
  echo "OK · $action $lab"
  exit 0
fi
if [[ $action == run ]]; then
  case $lab in
    05)
      policies=$(kubectl get networkpolicy -n security-lab -o name)
      [[ -z "$policies" ]] || die 'Ya existen políticas en security-lab. Revisa el estado antes de repetir.' ;;
    07) command -v kubeseal >/dev/null || die 'Instala kubeseal antes de iniciar el 07' ;;
    09) kubectl get deployment trivy-operator -n trivy-system -o name >/dev/null || die 'Ejecuta make lab-03 primero' ;;
  esac
  touch "$marker"
elif [[ $action == clean && ! -f $marker ]]; then
  die "El laboratorio $lab no fue iniciado por make"
fi

sec() { kubectl -n security-lab "$@"; }
mode=deploy
source "$root/scripts/charts.sh"
uninstall_chart() {
  helm uninstall "$1" -n "$2" --ignore-not-found --wait --timeout 6m
}
ready() { kubectl -n "$1" rollout status deployment/"$2" --timeout=10m; }
retry() {
  local i
  for i in {1..60}; do
    if "$@"; then return 0; fi
    sleep 5
  done
  die "Se agotó la espera para $1"
}
trivy_reports() {
  sec get vulnerabilityreports -o name | grep -E 'demo-secure-' &&
    sec get configauditreports -o name | grep -E 'demo-secure-'
}
trivy_target() {
  kubectl get --raw '/api/v1/namespaces/monitoring/services/http:kube-prometheus-kube-prome-prometheus:9090/proxy/api/v1/targets?state=active' |
    python3 -c 'import json,sys
targets=json.load(sys.stdin)["data"]["activeTargets"]
sys.exit(not any(t["health"]=="up" and t["labels"].get("namespace")=="trivy-system" and t["labels"].get("service")=="trivy-operator" for t in targets))'
}
falco_event() {
  kubectl logs -n falco -l app.kubernetes.io/name=falco --tail=250 | grep 'ALERTA CRITICA' | grep 'crypto-miner'
}
allow_viewer() {
  local answer rc=0
  answer=$(kubectl auth can-i "$2" "$3" -n "$4" --as=system:serviceaccount:security-lab:viewer) || rc=$?
  echo "$2 $3 ($4): $answer"
  [[ $answer == "$1" && ( $answer == yes && $rc == 0 || $answer == no && $rc == 1 ) ]]
}
case "$action-$lab" in
  run-01)
    chart eg
    kubectl apply -f manifests/01-gateway.yaml
    kubectl apply -f manifests/02-demo-app.yaml
    kubectl apply -f manifests/03-httproute.yaml
    ready demo-app demo-app ;;
  test-01)
    ready demo-app demo-app
    kubectl wait -n envoy-gateway-system --for=condition=Programmed gateway/gateway-lab --timeout=5m
    kubectl get httproute demo-app-route -n demo-app -o json | python3 -c 'import json,sys
parents=json.load(sys.stdin)["status"]["parents"]
sys.exit(not any({"Accepted","ResolvedRefs"} <= {c["type"] for c in p["conditions"] if c["status"]=="True"} for p in parents))' ;;
  clean-01)
    kubectl delete -f manifests/03-httproute.yaml --ignore-not-found
    kubectl delete deployment/demo-app service/demo-app -n demo-app --ignore-not-found
    kubectl delete -f manifests/01-gateway.yaml --ignore-not-found
    uninstall_chart eg envoy-gateway-system ;;
  run-02) sec apply -f kube-bench-job.yaml ;;
  test-02)
    sec wait job/kube-bench --for=condition=complete --timeout=12m
    sec logs job/kube-bench | grep -A4 'Summary total' ;;
  clean-02) sec delete -f kube-bench-job.yaml --ignore-not-found ;;
  run-03)
    chart trivy-operator
    sec apply -f secure-deployment.yaml
    ready security-lab demo-secure ;;
  test-03)
    ready trivy-system trivy-operator
    retry trivy_reports ;;
  clean-03)
    [[ ! -f "$state/$name-09" ]] || die 'Ejecuta make clean-09 primero'
    sec delete -f secure-deployment.yaml --ignore-not-found
    uninstall_chart trivy-operator trivy-system ;;
  run-04)
    sec create serviceaccount viewer --dry-run=client -o yaml | kubectl apply -f -
    kubectl apply -f ns-readonly-role.yaml -f ns-readonly-rolebinding.yaml -f pod-automount-test.yaml ;;
  test-04)
    allow_viewer yes list pods security-lab
    allow_viewer no delete pods security-lab
    allow_viewer no list pods default
    sec get pod automount-test -o json | python3 -c 'import json,sys
s=json.load(sys.stdin)["spec"]
sys.exit(s.get("automountServiceAccountToken") is not False or any("serviceAccountToken" in p for v in s.get("volumes",[]) for p in v.get("projected",{}).get("sources",[])))' ;;
  clean-04)
    kubectl delete -f pod-automount-test.yaml -f ns-readonly-rolebinding.yaml -f ns-readonly-role.yaml --ignore-not-found
    sec delete sa viewer --ignore-not-found ;;
  run-05)
    sec apply -f frontend-backend.yaml -f attacker-pod.yaml
    ready security-lab backend
    ready security-lab frontend
    sec wait --for=condition=Ready pod/attacker --timeout=10m
    ./check-access.sh inicial
    sec apply -f backend-deny-all.yaml
    sleep 5
    ./check-access.sh aislado
    sec apply -f backend-allow-frontend.yaml
    sleep 5
    ./check-access.sh final ;;
  test-05)
    sec get networkpolicy backend-deny-all backend-allow-frontend
    ./check-access.sh final ;;
  clean-05)
    sec delete -f frontend-backend.yaml -f attacker-pod.yaml --ignore-not-found
    sec delete -f backend-allow-frontend.yaml -f backend-deny-all.yaml --ignore-not-found ;;
  run-06)
    chart falco
    sec apply -f miner-deploy.yaml ;;
  test-06) ready security-lab crypto-miner; retry falco_event ;;
  clean-06)
    sec delete -f miner-deploy.yaml --ignore-not-found
    uninstall_chart falco falco ;;
  run-07)
    chart sealed-secrets-controller
    kubeseal --scope strict --format=yaml < 01-sealed-secrets/manifests/strict/secret-raw.yaml | kubectl apply -f -
    chart openbao
    kubectl exec -i -n openbao openbao-0 -- sh -es < "$root/scripts/configure-openbao.sh"
    kubectl apply -f 02-openbao/manifests/ ;;
  test-07)
    kubectl wait -n default --for=condition=Synced sealedsecret/strict-creds --timeout=90s
    kubectl get secret strict-creds -n default -o name
    for app in api backend frontend; do ready demo-openbao "$app"; done
    for app in api backend; do kubectl exec -n demo-openbao deployment/"$app" -c "$app" -- test -s /vault/secrets/config; done ;;
  clean-07)
    kubectl delete -f 02-openbao/manifests/01-api.yaml -f 02-openbao/manifests/02-backend.yaml -f 02-openbao/manifests/03-frontend.yaml --ignore-not-found
    kubectl delete sa api-sa backend-sa frontend-sa -n demo-openbao --ignore-not-found
    uninstall_chart openbao openbao
    if kubectl get crd sealedsecrets.bitnami.com -o name --ignore-not-found | grep -q .; then
      kubectl delete sealedsecret strict-creds -n default --ignore-not-found
    fi
    uninstall_chart sealed-secrets-controller kube-system ;;
  run-09)
    ready trivy-system trivy-operator
    chart kube-prometheus
    kubectl apply -f trivy-servicemonitor.yaml ;;
  test-09)
    ready monitoring kube-prometheus-grafana
    retry trivy_target ;;
  clean-09)
    kubectl delete -f trivy-servicemonitor.yaml --ignore-not-found
    uninstall_chart kube-prometheus monitoring ;;
esac
if [[ $action == clean ]]; then rm -f "$marker"; fi
echo "OK · $action $lab"
