#!/usr/bin/env bash
set -euo pipefail
fail=0
for account in viewer auditor-eventos; do
  kubectl get sa "$account" -n security-lab -o name
  for cell in list:pods list:events get:secrets delete:pods create:rolebindings list:pods:default; do
    IFS=: read -r verb resource ns <<<"$cell"
    ns=${ns:-security-lab}
    expected=no
    case "$account/$cell" in viewer/list:pods|auditor-eventos/list:events) expected=yes ;; esac
    rc=0
    actual=$(kubectl auth can-i "$verb" "$resource" -n "$ns" --as="system:serviceaccount:security-lab:$account") || rc=$?
    printf '%s\t%s\t%s\t%s\t%s (esperado %s)\n' "$account" "$ns" "$verb" "$resource" "$actual" "$expected"
    [[ $actual == "$expected" && ( $actual == yes && $rc == 0 || $actual == no && $rc == 1 ) ]] || fail=1
  done
done
exit "$fail"
