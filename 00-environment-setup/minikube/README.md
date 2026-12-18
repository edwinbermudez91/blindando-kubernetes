# Perfil Minikube

Utiliza Minikube instalado localmente y el driver Docker. Desde la raíz, en una terminal dedicada:

```bash
export PROFILE=minikube
make doctor
make cluster-up
make bootstrap
make status
make lab-05
make test-05
make clean-05
make cluster-down
unset PROFILE
```

La configuración queda en `.lab/minikube/config`. Minikube administra Calico con `--cni=calico`. El módulo 08 crea siempre un Kind separado. La disponibilidad del módulo 06 depende del kernel del host Docker.

[Regresar al 00](../README.md)
