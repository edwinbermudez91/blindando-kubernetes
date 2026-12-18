# Perfil avanzado con kubeadm

Usa una VM Linux desechable de un solo nodo, con kubeadm, kubelet, kubectl y un runtime CRI configurados según la [guía de creación de clústeres](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/). Crea una instantánea de la VM antes de iniciar. Los comandos de aprovisionamiento y destrucción de Make se limitan a los perfiles locales de Docker.

1. Inicializa el nodo de laboratorio con `sudo kubeadm init --pod-network-cidr=10.244.0.0/16` si esa red está libre.
2. En la VM, usa una copia privada de admin.conf sin sobrescribir tu configuración habitual.

```bash
umask 077
export KUBECONFIG="$(mktemp)"
sudo cat /etc/kubernetes/admin.conf > "$KUBECONFIG"
kubectl config current-context
kubectl get nodes
```

3. Instala un CNI que aplique NetworkPolicy. Comprueba que el nodo quede Ready. En una VM de prácticas con un único nodo, habilita la planificación de pods de aplicación en él según la guía de kubeadm.
4. Desde la raíz del repositorio, ejecuta `./scripts/check-env.sh`, sigue las prácticas manuales y valida la conectividad con el ejercicio 05.
5. Reserva otra VM para el [08](../../08-encryption-at-rest/README.md). Al terminar, retira la VM desechable y sus credenciales, o vuelve a una instantánea coherente de todo el entorno.

[Regresar al 00](../README.md)
