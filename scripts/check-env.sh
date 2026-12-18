#!/usr/bin/env bash
set -euo pipefail

echo "🔍 Verificando prerrequisitos para Blindando Kubernetes..."
echo ""

missing=0
check_cmd() {
  local cmd="$1"
  local required="$2"
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "  ✅ $cmd: instalado"
  elif [ "$required" = "required" ]; then
    missing=1
    echo "  ❌ $cmd: NO encontrado (requerido)"
  else
    echo "  ⚠️  $cmd: no encontrado (opcional según el laboratorio)"
  fi
}

echo "1) Herramientas cliente:"
check_cmd kubectl required
check_cmd helm required
check_cmd trivy optional
check_cmd kubeseal optional

if (( missing )); then
  echo "Instala las herramientas requeridas antes de continuar." >&2
  exit 1
fi

context=$(kubectl config current-context)
echo "Contexto activo: $context"
echo "Comprueba que sea un entorno de laboratorio desechable."

echo ""
echo "2) Conexión al clúster:"
if kubectl --request-timeout=10s cluster-info >/dev/null 2>&1; then
  echo "  ✅ Clúster accesible:"
  kubectl get nodes -o wide
else
  echo "  ❌ No se pudo conectar al clúster Kubernetes (verifica tu kubeconfig)."
  exit 1
fi
