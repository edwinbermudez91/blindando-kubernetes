#!/usr/bin/env bash
set -euo pipefail
# Una sesión independiente de la que mantiene el agente del pod.
kubectl exec -i -n demo-openbao deploy/backend -c vault-agent -- sh -es <<'SH'
export BAO_ADDR=http://openbao.openbao.svc:8200
jwt=$(cat /var/run/secrets/kubernetes.io/serviceaccount/token)
token=$(bao write -field=token auth/kubernetes/login role=backend-role jwt="$jwt")
test -n "$token"
export BAO_TOKEN="$token"
trap 'bao token revoke -self >/dev/null 2>&1 || true' EXIT
bao kv get secret/app/backend >/dev/null
echo 'Lectura inicial autorizada'
bao token revoke -self >/dev/null
trap - EXIT
if error=$(bao kv get secret/app/backend 2>&1 >/dev/null); then
  echo 'Error: la sesión revocada conserva acceso' >&2
  exit 1
fi
printf '%s' "$error" | grep -Eq 'Code: 403|403 Forbidden' || {
  echo 'Fallo inconcluso. Verifica la conexión con OpenBao.' >&2
  exit 1
}
echo 'Sesión de prueba revocada y lectura denegada (403)'
SH
