#!/bin/bash

set -e

echo "=== Создание namespace для доменов PropDevelopment ==="
kubectl create namespace sales --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace tenant --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace finance --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace data --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace infra --dry-run=client -o yaml | kubectl apply -f -
echo "✓ Namespace созданы"
echo ""

echo "=== Применение ролей ==="
kubectl apply -f domain-admin-role.yaml
kubectl apply -f developer-role.yaml
kubectl apply -f viewer-role.yaml
kubectl apply -f ci-cd-role.yaml
echo "✓ Роли созданы"
echo ""

echo "=== Роли успешно применены ==="
kubectl get clusterroles | grep -E "domain-admin|developer|viewer-role|ci-cd"
kubectl get roles -A | grep -E "domain-admin|developer"

