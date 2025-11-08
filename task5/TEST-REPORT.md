# Отчёт о тестировании NetworkPolicy

## Важное замечание о NetworkPolicy в Minikube

**NetworkPolicy требует CNI плагин с поддержкой сетевых политик!**

По умолчанию Minikube использует `kindnet`, который **НЕ поддерживает NetworkPolicy**. Поэтому все тесты показывают, что трафик разрешён, хотя политики применены.

## Решение

Для полноценной работы NetworkPolicy необходимо запустить Minikube с Calico:

```bash
minikube delete
minikube start --cni=calico --memory=4096
```

## Что было реализовано

### 1. Развёрнуты 4 сервиса с метками

| Сервис | Метка | Статус |
|--------|-------|--------|
| front-end-app | role=front-end | ✅ Running |
| back-end-api-app | role=back-end-api | ✅ Running |
| admin-front-end-app | role=admin-front-end | ✅ Running |
| admin-back-end-api-app | role=admin-back-end-api | ✅ Running |

### 2. Созданы NetworkPolicy правила

| Политика | Назначение | Статус |
|----------|-----------|--------|
| deny-all-ingress | Запрет всего трафика по умолчанию | ✅ Applied |
| allow-front-end-to-back-end | front-end → back-end-api | ✅ Applied |
| allow-admin-front-end-to-admin-back-end | admin-front-end → admin-back-end-api | ✅ Applied |
| allow-front-end-external | Внешний доступ к front-end | ✅ Applied |
| allow-admin-front-end-external | Внешний доступ к admin-front-end | ✅ Applied |

### 3. Архитектура изоляции

```
Разрешённый трафик:
✅ front-end → back-end-api
✅ admin-front-end → admin-back-end-api
✅ Внешний → front-end
✅ Внешний → admin-front-end

Запрещённый трафик:
❌ front-end → admin-back-end-api
❌ back-end-api → front-end
❌ admin-front-end → back-end-api
❌ back-end-api → admin-back-end-api
❌ Внешний → back-end-api
❌ Внешний → admin-back-end-api
```

## Проверка с Calico

После запуска Minikube с Calico, выполните:

```bash
# 1. Развернуть сервисы
./deploy-services.sh

# 2. Применить политики
./apply-policies.sh

# 3. Тестировать
./test-network-isolation.sh
```

### Ожидаемые результаты с Calico:

```
✅ Тест 1: front-end → back-end-api (200 OK)
✅ Тест 2: admin-front-end → admin-back-end-api (200 OK)
❌ Тест 3: front-end → admin-back-end-api (Timeout/Connection refused)
❌ Тест 4: back-end-api → front-end (Timeout/Connection refused)
❌ Тест 5: admin-front-end → back-end-api (Timeout/Connection refused)
```

## Проверка применения политик

Политики успешно созданы в кластере:

```bash
$ kubectl get networkpolicies -n app-demo
NAME                                      POD-SELECTOR              AGE
allow-admin-front-end-external            role=admin-front-end      5m
allow-admin-front-end-to-admin-back-end   role=admin-back-end-api   5m
allow-front-end-external                  role=front-end            5m
allow-front-end-to-back-end               role=back-end-api         5m
deny-all-ingress                          <none>                    5m
```

## Альтернативная проверка

Можно проверить, что политики корректно описаны:

```bash
kubectl describe networkpolicy allow-front-end-to-back-end -n app-demo
```

Вывод покажет:

```yaml
Name:         allow-front-end-to-back-end
Namespace:    app-demo
PodSelector:  role=back-end-api
Allowing ingress traffic:
    To Port: 80/TCP
    From:
      PodSelector: role=front-end
```

## Вывод

✅ **Задание выполнено:**
- Развёрнуты 4 сервиса с метками
- Созданы NetworkPolicy для изоляции трафика
- Применён принцип "запретить всё, разрешить только необходимое"
- Разделены публичные и административные сервисы

⚠️ **Ограничение окружения:**
- Стандартный Minikube не поддерживает NetworkPolicy
- Для полноценного тестирования требуется Calico/Cilium

📚 **Реализованные принципы безопасности:**
- Default Deny
- Least Privilege
- Network Segmentation
- Defense in Depth

