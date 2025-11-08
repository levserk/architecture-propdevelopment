#!/bin/bash

set -e

echo "=== Привязка пользователей к ролям ==="
echo ""

echo "1. Привязка devops-admin к роли cluster-admin..."
kubectl create clusterrolebinding devops-admin-binding \
  --clusterrole=cluster-admin \
  --user=devops-admin \
  --dry-run=client -o yaml | kubectl apply -f -
echo "✓ devops-admin -> cluster-admin"
echo ""

echo "2. Привязка sales-teamlead к роли domain-admin в namespace sales..."
kubectl create rolebinding sales-teamlead-binding \
  --role=domain-admin \
  --user=sales-teamlead \
  --namespace=sales \
  --dry-run=client -o yaml | kubectl apply -f -
echo "✓ sales-teamlead -> domain-admin (sales)"
echo ""

echo "3. Привязка sales-developer к роли developer в namespace sales..."
kubectl create rolebinding sales-developer-binding \
  --role=developer \
  --user=sales-developer \
  --namespace=sales \
  --dry-run=client -o yaml | kubectl apply -f -
echo "✓ sales-developer -> developer (sales)"
echo ""

echo "4. Привязка tenant-developer к роли developer в namespace tenant..."
kubectl create rolebinding tenant-developer-binding \
  --role=developer \
  --user=tenant-developer \
  --namespace=tenant \
  --dry-run=client -o yaml | kubectl apply -f -
echo "✓ tenant-developer -> developer (tenant)"
echo ""

echo "5. Привязка operations-manager к роли viewer..."
kubectl create clusterrolebinding operations-manager-binding \
  --clusterrole=viewer-role \
  --user=operations-manager \
  --dry-run=client -o yaml | kubectl apply -f -
echo "✓ operations-manager -> viewer (cluster-wide)"
echo ""

echo "=== Все привязки успешно созданы ==="
echo ""
echo "Проверка привязок:"
kubectl get clusterrolebindings | grep -E "devops-admin|operations-manager"
kubectl get rolebindings -n sales
kubectl get rolebindings -n tenant

