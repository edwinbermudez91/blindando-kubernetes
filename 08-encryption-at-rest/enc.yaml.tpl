---
apiVersion: apiserver.config.k8s.io/v1
kind: EncryptionConfiguration
resources:
  - resources:
      - secrets
    providers:
      - aescbc:
          keys:
            - name: key1
              secret: <BASE_64_ENCODED_SECRET>
      - identity: {} # Importante: Permite leer secretos antiguos que no están cifrados
