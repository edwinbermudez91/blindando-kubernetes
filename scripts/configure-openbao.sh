#!/bin/sh
set -e
export BAO_ADDR=http://127.0.0.1:8200
export BAO_TOKEN=root

# 1. Cargar secretos separados por capa
bao kv put secret/app/backend INTERNAL_API_KEY=super-key-v1 JWT_SECRET=jwt-secret-v1
bao kv put secret/app/api INTERNAL_API_KEY=super-key-v1 DB_PASSWORD=db-pass-super-secreta

# 2. Habilitar autenticación con Kubernetes
if ! bao auth list | grep -q "^kubernetes/"; then
  bao auth enable kubernetes
fi
bao write auth/kubernetes/config kubernetes_host="https://kubernetes.default.svc"

# 3. Políticas de mínimo privilegio
bao policy write backend-policy - <<EOF
path "secret/data/app/backend" {
  capabilities = ["read"]
}
EOF

bao policy write api-policy - <<EOF
path "secret/data/app/api" {
  capabilities = ["read"]
}
EOF

# 4. Vincular cada ServiceAccount a su política
bao write auth/kubernetes/role/backend-role \
  bound_service_account_names=backend-sa \
  bound_service_account_namespaces=demo-openbao \
  policies=backend-policy \
  ttl=1h

bao write auth/kubernetes/role/api-role \
  bound_service_account_names=api-sa \
  bound_service_account_namespaces=demo-openbao \
  policies=api-policy \
  ttl=1h
