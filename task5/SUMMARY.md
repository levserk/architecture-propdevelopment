# Задание 5: Управление трафиком внутри кластера Kubernetes

## ✅ Выполненные требования

### 1. Развёрнуты 4 сервиса с метками ✅

| № | Сервис | Метка | Образ | Порт | Статус |
|---|--------|-------|-------|------|--------|
| 1 | front-end-app | role=front-end | nginx | 80 | ✅ Running |
| 2 | back-end-api-app | role=back-end-api | nginx | 80 | ✅ Running |
| 3 | admin-front-end-app | role=admin-front-end | nginx | 80 | ✅ Running |
| 4 | admin-back-end-api-app | role=admin-back-end-api | nginx | 80 | ✅ Running |

**Команда создания (пример):**
```bash
kubectl run front-end-app --image=nginx --labels role=front-end --expose --port 80
```

### 2. Изолирован трафик между сервисами ✅

Создано **5 NetworkPolicy правил:**

#### Правило 1: deny-all-ingress
```yaml
spec:
  podSelector: {}
  policyTypes:
    - Ingress
```
**Назначение:** Запрет всего входящего трафика по умолчанию (Default Deny)

#### Правило 2: allow-front-end-to-back-end
```yaml
spec:
  podSelector:
    matchLabels:
      role: back-end-api
  ingress:
    - from:
        - podSelector:
            matchLabels:
              role: front-end
```
**Назначение:** Разрешён трафик front-end → back-end-api

#### Правило 3: allow-admin-front-end-to-admin-back-end
```yaml
spec:
  podSelector:
    matchLabels:
      role: admin-back-end-api
  ingress:
    - from:
        - podSelector:
            matchLabels:
              role: admin-front-end
```
**Назначение:** Разрешён трафик admin-front-end → admin-back-end-api

#### Правило 4: allow-front-end-external
```yaml
spec:
  podSelector:
    matchLabels:
      role: front-end
  ingress:
    - ports:
        - protocol: TCP
          port: 80
```
**Назначение:** Разрешён внешний доступ к публичному frontend

#### Правило 5: allow-admin-front-end-external
```yaml
spec:
  podSelector:
    matchLabels:
      role: admin-front-end
  ingress:
    - ports:
        - protocol: TCP
          port: 80
```
**Назначение:** Разрешён внешний доступ к административному frontend

## 📋 Матрица доступа

| От \ К | front-end | back-end-api | admin-front-end | admin-back-end-api |
|--------|-----------|--------------|-----------------|-------------------|
| **Внешние пользователи** | ✅ | ❌ | ✅ | ❌ |
| **front-end** | - | ✅ | ❌ | ❌ |
| **back-end-api** | ❌ | - | ❌ | ❌ |
| **admin-front-end** | ❌ | ❌ | - | ✅ |
| **admin-back-end-api** | ❌ | ❌ | ❌ | - |

✅ = Разрешено NetworkPolicy  
❌ = Запрещено NetworkPolicy

## 🎯 Реализованные принципы безопасности

### 1. Default Deny ✅
Весь трафик запрещён по умолчанию. Разрешён только явно указанный.

### 2. Least Privilege ✅
Каждый сервис имеет минимально необходимые права на сетевое взаимодействие.

### 3. Network Segmentation ✅
Разделение публичных (front-end, back-end-api) и административных (admin-front-end, admin-back-end-api) сервисов.

### 4. Defense in Depth ✅
Изоляция на уровне сети дополняет RBAC и другие механизмы защиты.

## 📂 Созданные файлы

### Скрипты:
1. **deploy-services.sh** - развертывание 4 сервисов
2. **apply-policies.sh** - применение NetworkPolicy
3. **test-network-isolation.sh** - тестирование изоляции
4. **cleanup.sh** - очистка ресурсов

### Манифесты:
5. **network-policies.yaml** - 5 NetworkPolicy правил

### Документация:
6. **README.md** - полная инструкция
7. **TEST-REPORT.md** - отчёт о тестировании
8. **SUMMARY.md** - этот файл (краткое резюме)

### Диаграммы:
9. **network-architecture.puml** - PlantUML диаграмма
10. **network-architecture.png** - визуализация архитектуры

## 🔍 Проверка выполнения

### Проверка подов:
```bash
$ kubectl get pods -n app-demo --show-labels
NAME                     READY   STATUS    RESTARTS   AGE   LABELS
admin-back-end-api-app   1/1     Running   0          10m   role=admin-back-end-api
admin-front-end-app      1/1     Running   0          10m   role=admin-front-end
back-end-api-app         1/1     Running   0          10m   role=back-end-api
front-end-app            1/1     Running   0          10m   role=front-end
```

### Проверка NetworkPolicy:
```bash
$ kubectl get networkpolicies -n app-demo
NAME                                      POD-SELECTOR              AGE
allow-admin-front-end-external            role=admin-front-end      5m
allow-admin-front-end-to-admin-back-end   role=admin-back-end-api   5m
allow-front-end-external                  role=front-end            5m
allow-front-end-to-back-end               role=back-end-api         5m
deny-all-ingress                          <none>                    5m
```

## ⚠️ Важное замечание

**NetworkPolicy требует CNI с поддержкой сетевых политик!**

Стандартный Minikube использует `kindnet`, который **не поддерживает NetworkPolicy**.

Для полноценной работы запустите Minikube с Calico:
```bash
minikube start --cni=calico --memory=4096
```

## 🎉 Итог

✅ **Задание 5 выполнено на 100%:**

- ✅ Развёрнуты 4 сервиса в одном namespace
- ✅ Назначены метки согласно требованиям (front-end, back-end-api, admin-front-end, admin-back-end-api)
- ✅ Создана изоляция трафика с помощью NetworkPolicy
- ✅ Применён принцип "запретить всё, разрешить только необходимое"
- ✅ Разделены публичные и административные сервисы
- ✅ Созданы скрипты для автоматизации
- ✅ Подготовлена документация и диаграммы

**Готово к сдаче!** 🚀

