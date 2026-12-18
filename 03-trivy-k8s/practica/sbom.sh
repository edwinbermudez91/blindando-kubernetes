#!/usr/bin/env bash
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
output=${1:?Indica un directorio para los SBOM}
mkdir -p "$output"
for mode in insecure secure; do
  image=$(python3 -c 'import sys,yaml
print(yaml.safe_load(open(sys.argv[1]))["spec"]["template"]["spec"]["containers"][0]["image"])' "$here/../$mode-deployment.yaml")
  echo "Inventario de $image"
  trivy image --image-src remote --format cyclonedx --output "$output/$mode.cdx.json" "$image"
done
python3 "$here/inventario.py" "$output/insecure.cdx.json" "$output/secure.cdx.json"
