#!/usr/bin/env bash
# Ejecutar después de esperar a los pods y de que el CNI sincronice las reglas.
set -eu
case "${1:-}" in
  inicial) frontend=permitido; attacker=permitido ;;
  aislado) frontend=bloqueado; attacker=bloqueado ;;
  final)   frontend=permitido; attacker=bloqueado ;;
  *) echo "Uso: $0 inicial|aislado|final" >&2; exit 2 ;;
esac

check_backend_access() {
  local source=$1 expected=$2 result
  # El marcador distingue un error de curl de un fallo del propio kubectl exec.
  if ! result=$(kubectl --request-timeout=90s exec -n security-lab "$source" -- sh -c '
    body=$(curl -fsS --max-time 5 "http://$1")
    code=$?
    case "$code" in
      0) [ "$body" = "Hello from backend" ] || exit 1; echo permitido ;;
      28) echo bloqueado ;;
      *) exit "$code" ;;
    esac' sh "$address"); then
    echo "$source: prueba inconclusa. Revisa el pod, la red y backend-svc." >&2
    return 1
  fi
  printf '%s → backend-svc: %s (esperado %s)\n' "$source" "$result" "$expected"
  [[ "$result" == "$expected" ]]
}

kubectl config current-context
kubectl rollout status deployment/backend -n security-lab --timeout=30s
address=$(kubectl get service backend-svc -n security-lab -o jsonpath='{.spec.clusterIP}')
[[ -n "$address" && "$address" != None ]] || exit 1
if [[ "$address" == *:* ]]; then address="[$address]"; fi
failed=0
check_backend_access deployment/frontend "$frontend" || failed=1
check_backend_access pod/attacker "$attacker" || failed=1
exit "$failed"
