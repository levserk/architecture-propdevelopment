#!/bin/bash

set -e

echo "=== Создание пользователей для кластера Kubernetes ==="
echo ""

USERS=("devops-admin" "sales-teamlead" "sales-developer" "tenant-developer" "operations-manager")

for USER in "${USERS[@]}"; do
    echo "Создание пользователя: $USER"
    
    mkdir -p ./certs
    
    openssl genrsa -out ./certs/${USER}.key 2048
    
    openssl req -new -key ./certs/${USER}.key -out ./certs/${USER}.csr -subj "/CN=${USER}/O=propdevelopment"
    
    openssl x509 -req -in ./certs/${USER}.csr -CA ~/.minikube/ca.crt -CAkey ~/.minikube/ca.key -CAcreateserial -out ./certs/${USER}.crt -days 365
    
    kubectl config set-credentials ${USER} --client-certificate=./certs/${USER}.crt --client-key=./certs/${USER}.key
    
    kubectl config set-context ${USER}-context --cluster=minikube --user=${USER}
    
    echo "✓ Пользователь $USER создан"
    echo ""
done

echo "=== Все пользователи успешно созданы ==="
echo ""
echo "Список созданных пользователей:"
for USER in "${USERS[@]}"; do
    echo "  - $USER"
done
echo ""
echo "Для переключения на пользователя используйте:"
echo "  kubectl config use-context <USER>-context"

