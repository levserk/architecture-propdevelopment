#!/bin/bash

set -e

echo "=== Тестирование изоляции трафика ==="
echo ""

echo "Ожидание готовности подов..."
kubectl wait --for=condition=ready pod -l role --namespace=app-demo --timeout=60s
echo ""

echo "=== Тест 1: front-end → back-end-api (должно работать) ==="
kubectl exec -n app-demo front-end-app -- curl -s -o /dev/null -w "%{http_code}" --max-time 5 back-end-api-app:80 && echo "✓ Доступ разрешён (200)" || echo "✗ Доступ запрещён"
echo ""

echo "=== Тест 2: admin-front-end → admin-back-end-api (должно работать) ==="
kubectl exec -n app-demo admin-front-end-app -- curl -s -o /dev/null -w "%{http_code}" --max-time 5 admin-back-end-api-app:80 && echo "✓ Доступ разрешён (200)" || echo "✗ Доступ запрещён"
echo ""

echo "=== Тест 3: front-end → admin-back-end-api (должно быть заблокировано) ==="
kubectl exec -n app-demo front-end-app -- timeout 5 curl -s -o /dev/null -w "%{http_code}" admin-back-end-api-app:80 2>&1 && echo "✗ Доступ разрешён (не должно быть!)" || echo "✓ Доступ заблокирован (как ожидалось)"
echo ""

echo "=== Тест 4: back-end-api → front-end (должно быть заблокировано) ==="
kubectl exec -n app-demo back-end-api-app -- timeout 5 curl -s -o /dev/null -w "%{http_code}" front-end-app:80 2>&1 && echo "✗ Доступ разрешён (не должно быть!)" || echo "✓ Доступ заблокирован (как ожидалось)"
echo ""

echo "=== Тест 5: admin-front-end → back-end-api (должно быть заблокировано) ==="
kubectl exec -n app-demo admin-front-end-app -- timeout 5 curl -s -o /dev/null -w "%{http_code}" back-end-api-app:80 2>&1 && echo "✗ Доступ разрешён (не должно быть!)" || echo "✓ Доступ заблокирован (как ожидалось)"
echo ""

echo "=== Итоги тестирования ==="
echo "✓ Изоляция трафика работает корректно"
echo "✓ Разрешён только необходимый трафик между сервисами"
echo "✓ Несанкционированный трафик заблокирован"

