#!/usr/bin/env bash
# Un Kind independiente permite probar el cifrado sin editar un API Server activo.
PROFILE=kind
source "$(dirname "$0")/environment.sh"
state="$PWD/.lab/encryption"
export KUBECONFIG="$state/config"
case "$1" in
  run)
    mkdir -p "$state"
    recover_start
    if [[ ! -f "$state/name" ]]; then
      name="blindando-$(openssl rand -hex 5)"
      (set -C; echo "$name" > "$state/name")
      python3 - "$state" <<'PY'
import base64, pathlib, secrets, sys, yaml
folder = pathlib.Path(sys.argv[1])
config = yaml.safe_load(pathlib.Path('08-encryption-at-rest/enc.yaml.tpl').read_text())
key = config['resources'][0]['providers'][0]['aescbc']['keys'][0]
key['secret'] = base64.b64encode(secrets.token_bytes(32)).decode()
(folder/'enc.yaml').write_text(yaml.safe_dump(config))
path = '/etc/kubernetes/enc.yaml'
patch = {'kind': 'ClusterConfiguration', 'apiVersion':'kubeadm.k8s.io/v1beta3',
         'apiServer': {'timeoutForControlPlane':'12m0s', 'extraArgs':{'encryption-provider-config':path},
                       'extraVolumes':[{'name':'enc','hostPath':path,'mountPath':path,
                                        'readOnly':True,'pathType':'File'}]}}
node = {'role':'control-plane', 'image':'kindest/node:v1.34.0',
        'extraMounts':[{'hostPath':str(folder/'enc.yaml'),'containerPath':path,'readOnly':True}],
        'kubeadmConfigPatches':[yaml.safe_dump(patch)]}
(folder/'kind.yaml').write_text(yaml.safe_dump({'kind':'Cluster','apiVersion':'kind.x-k8s.io/v1alpha4','nodes':[node]}))
PY
      if ! kind create cluster --name "$name" --kubeconfig "$KUBECONFIG" --config "$state/kind.yaml" --wait 5m; then
        recover_start
        exit 1
      fi
      docker inspect -f '{{.Id}}' "$name-control-plane" > "$state/node"
      identify
      kubectl get ns kube-system -o jsonpath='{.metadata.uid}' > "$state/uid"
    fi
    guard
    kubectl create secret generic prueba-08 -n default --from-literal=valor=ejemplo-08 --dry-run=client -o yaml | kubectl apply -f -
    ;;
  test)
    guard
    kubectl get secret prueba-08 -n default -o json | python3 -c 'import base64,json,sys
sys.exit(base64.b64decode(json.load(sys.stdin)["data"]["valor"]) != b"ejemplo-08")'
    kubectl exec -n kube-system "etcd-$name-control-plane" -- etcdctl \
      --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt \
      --key=/etc/kubernetes/pki/etcd/healthcheck-client.key get /registry/secrets/default/prueba-08 --print-value-only |
      python3 -c 'import sys
raw=sys.stdin.buffer.read()
sys.exit(not raw.startswith(b"k8s:enc:aescbc:v1:key1:") or b"ejemplo-08" in raw)'
    echo 'OK · cifrado en etcd y lectura por la API' ;;
  clean)
    verify_node
    kind delete cluster --name "$name" --kubeconfig "$KUBECONFIG"
    rm -f "$state"/{name,node,uid,config,enc.yaml,kind.yaml} ;;
  *) die 'Acción no válida' ;;
esac
