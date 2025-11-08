#!/bin/bash

set -e

echo "=== Применение NetworkPolicy ==="
kubectl apply -f network-policies.yaml

echo ""
echo "=== Политики безопасности применены ==="
kubectl get networkpolicies -n app-demo

echo ""
echo "=== Описание политик ==="
echo ""
echo "1. deny-all-ingress - Запрет всего входящего трафика по умолчанию"
echo "2. allow-front-end-to-back-end - Разрешён трафик: front-end → back-end-api"
echo "3. allow-admin-front-end-to-admin-back-end - Разрешён трафик: admin-front-end → admin-back-end-api"
echo "4. allow-front-end-external - Разрешён внешний доступ к front-end"
echo "5. allow-admin-front-end-external - Разрешён внешний доступ к admin-front-end"
echo ""
echo "✓ Трафик изолирован согласно архитектуре"

