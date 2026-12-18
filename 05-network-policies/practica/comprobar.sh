#!/usr/bin/env bash
set -euo pipefail
case "${1:-}" in
  inicial|excepcion) expected=permitido ;;
  restringido) expected=bloqueado ;;
  *) echo 'Usa inicial, restringido o excepcion' >&2; exit 2 ;;
esac
kubectl wait -n destino-lab05 --for=condition=Ready pod/eco --timeout=2m
probe() {
  kubectl --request-timeout=30s exec -n security-lab "$1" -- curl -fsS --connect-timeout 4 --max-time 8 "http://$2"
}
# El control externo no está seleccionado por las políticas del frontend.
check_control() {
  local response attempt
  for attempt in 1 2 3; do
    if response=$(probe "$1" "$2") && [[ "$response" == "$3" ]]; then
      return 0
    fi
    sleep 2
  done
  echo "Prueba inconclusa: $1 no alcanza $2. Comprueba DNS y endpoints." >&2
  return 1
}
check_control pod/attacker eco.destino-lab05 destino-05 || exit 1
check_control deployment/frontend backend-svc 'Hello from backend' || exit 1
address=$(kubectl get svc eco -n destino-lab05 -o jsonpath='{.spec.clusterIP}')
[[ -n $address && $address != None ]] || exit 1
if [[ $address == *:* ]]; then address="[$address]"; fi
actual=$(kubectl --request-timeout=30s exec -n security-lab deployment/frontend -- sh -c '
  body=$(curl -fsS --connect-timeout 4 --max-time 8 "http://$1")
  case $? in
    0) [ "$body" = destino-05 ] || exit 1; echo permitido ;;
    28) echo bloqueado ;;
    *) exit 1 ;;
  esac' sh "$address")
echo "DNS y backend correctos. Frontend hacia eco: $actual (esperado $expected)"
[[ "$actual" == "$expected" ]] || exit 1
