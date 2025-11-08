#!/bin/bash

set -e

echo "=== Создание namespace для задания 5 ==="
kubectl create namespace app-demo --dry-run=client -o yaml | kubectl apply -f -
echo "✓ Namespace app-demo создан"
echo ""

echo "=== Развертывание 4 сервисов с метками ==="

echo "1. Создание front-end сервиса..."
kubectl run front-end-app --image=nginx --labels role=front-end --namespace=app-demo
kubectl expose pod front-end-app --port=80 --namespace=app-demo
echo "✓ front-end-app создан"

echo "2. Создание back-end-api сервиса..."
kubectl run back-end-api-app --image=nginx --labels role=back-end-api --namespace=app-demo
kubectl expose pod back-end-api-app --port=80 --namespace=app-demo
echo "✓ back-end-api-app создан"

echo "3. Создание admin-front-end сервиса..."
kubectl run admin-front-end-app --image=nginx --labels role=admin-front-end --namespace=app-demo
kubectl expose pod admin-front-end-app --port=80 --namespace=app-demo
echo "✓ admin-front-end-app создан"

echo "4. Создание admin-back-end-api сервиса..."
kubectl run admin-back-end-api-app --image=nginx --labels role=admin-back-end-api --namespace=app-demo
kubectl expose pod admin-back-end-api-app --port=80 --namespace=app-demo
echo "✓ admin-back-end-api-app создан"

echo ""
echo "=== Ожидание готовности подов ==="
kubectl wait --for=condition=ready pod -l role --namespace=app-demo --timeout=60s

echo ""
echo "=== Сервисы успешно развернуты ==="
kubectl get pods -n app-demo --show-labels
echo ""
kubectl get services -n app-demo

