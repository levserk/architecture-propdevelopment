#!/bin/bash

set -e

echo "=== Очистка ресурсов задания 5 ==="

echo "Удаление namespace app-demo..."
kubectl delete namespace app-demo --ignore-not-found=true

echo ""
echo "✓ Все ресурсы удалены"
echo ""
echo "Для повторного запуска выполните:"
echo "  ./deploy-services.sh"
echo "  ./apply-policies.sh"

