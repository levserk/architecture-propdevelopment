# Задание 5: Управление трафиком внутри кластера Kubernetes

## Описание

Реализация сетевой изоляции между сервисами с помощью NetworkPolicy. Демонстрация разграничения трафика между публичными и административными сервисами.

## Архитектура

### Развёрнутые сервисы:

```
┌─────────────────────┐
│   Внешний трафик    │
└──────────┬──────────┘
           │
    ┌──────┴──────┐
    │             │
    ▼             ▼
┌──────────┐  ┌────────────────┐
│ front-end│  │ admin-front-end│
└────┬─────┘  └───────┬────────┘
     │                │
     │ ✓ Разрешено    │ ✓ Разрешено
     ▼                ▼
┌──────────────┐  ┌──────────────────────┐
│ back-end-api │  │ admin-back-end-api   │
└──────────────┘  └──────────────────────┘

✗ Весь остальной трафик запрещён
```

### Метки (labels):

| Под | Метка | Роль |
|-----|-------|------|
| `front-end-app` | `role=front-end` | Публичный frontend |
| `back-end-api-app` | `role=back-end-api` | Публичный backend API |
| `admin-front-end-app` | `role=admin-front-end` | Административный frontend |
| `admin-back-end-api-app` | `role=admin-back-end-api` | Административный backend API |

## NetworkPolicy правила

### 1. `deny-all-ingress` - Запрет по умолчанию

Блокирует весь входящий трафик ко всем подам в namespace. Это базовая политика безопасности "запретить всё".

```yaml
spec:
  podSelector: {}
  policyTypes:
    - Ingress
```

### 2. `allow-front-end-to-back-end` - Публичный трафик

Разрешает трафик от `front-end` к `back-end-api` на порт 80.

**Бизнес-логика:** Пользовательский frontend должен обращаться к публичному API.

### 3. `allow-admin-front-end-to-admin-back-end` - Административный трафик

Разрешает трафик от `admin-front-end` к `admin-back-end-api` на порт 80.

**Бизнес-логика:** Административная панель должна обращаться к административному API.

### 4. `allow-front-end-external` - Внешний доступ к frontend

Разрешает внешний трафик к `front-end` на порт 80.

**Бизнес-логика:** Пользователи должны иметь доступ к публичному frontend.

### 5. `allow-admin-front-end-external` - Внешний доступ к admin

Разрешает внешний трафик к `admin-front-end` на порт 80.

**Бизнес-логика:** Администраторы должны иметь доступ к административной панели.

## Матрица доступа

| От \ К | front-end | back-end-api | admin-front-end | admin-back-end-api |
|--------|-----------|--------------|-----------------|-------------------|
| **Внешний трафик** | ✅ | ❌ | ✅ | ❌ |
| **front-end** | ❌ | ✅ | ❌ | ❌ |
| **back-end-api** | ❌ | ❌ | ❌ | ❌ |
| **admin-front-end** | ❌ | ❌ | ❌ | ✅ |
| **admin-back-end-api** | ❌ | ❌ | ❌ | ❌ |

## Файлы

- `deploy-services.sh` - скрипт развертывания 4 сервисов
- `network-policies.yaml` - манифест с NetworkPolicy правилами
- `apply-policies.sh` - скрипт применения политик
- `test-network-isolation.sh` - скрипт тестирования изоляции
- `cleanup.sh` - скрипт очистки ресурсов

## Порядок выполнения

### 1. Развертывание сервисов

```bash
chmod +x deploy-services.sh
./deploy-services.sh
```

Создаёт namespace `app-demo` и разворачивает 4 пода с nginx.

### 2. Применение NetworkPolicy

```bash
chmod +x apply-policies.sh
./apply-policies.sh
```

Применяет 5 политик для изоляции трафика.

### 3. Тестирование изоляции

```bash
chmod +x test-network-isolation.sh
./test-network-isolation.sh
```

Выполняет 5 тестов для проверки работы NetworkPolicy.

### 4. Очистка

```bash
chmod +x cleanup.sh
./cleanup.sh
```

Удаляет namespace и все ресурсы.

## Проверка вручную

### Просмотр подов

```bash
kubectl get pods -n app-demo --show-labels
```

### Просмотр сервисов

```bash
kubectl get services -n app-demo
```

### Просмотр NetworkPolicy

```bash
kubectl get networkpolicies -n app-demo
```

### Детальное описание политики

```bash
kubectl describe networkpolicy allow-front-end-to-back-end -n app-demo
```

### Тест доступа (разрешённый)

```bash
kubectl exec -n app-demo front-end-app -- curl -s back-end-api-app:80
```

### Тест доступа (заблокированный)

```bash
kubectl exec -n app-demo front-end-app -- timeout 5 curl -s admin-back-end-api-app:80
```

Должен завершиться с ошибкой таймаута.

## Принципы безопасности

1. **Default Deny** - Запрет всего трафика по умолчанию
2. **Least Privilege** - Разрешён только необходимый трафик
3. **Segmentation** - Разделение публичных и административных сервисов
4. **Defense in Depth** - Изоляция на уровне сети дополняет RBAC

## Сценарии использования

### Сценарий 1: Публичный пользователь

```
Пользователь → front-end → back-end-api
```

✅ Доступ разрешён для взаимодействия с публичным API.

### Сценарий 2: Администратор

```
Администратор → admin-front-end → admin-back-end-api
```

✅ Доступ разрешён для административных функций.

### Сценарий 3: Попытка обхода (заблокирован)

```
front-end → admin-back-end-api ❌
```

❌ Доступ запрещён - публичный frontend не может обращаться к административному API.

### Сценарий 4: Lateral movement (заблокирован)

```
back-end-api → admin-back-end-api ❌
```

❌ Доступ запрещён - backend сервисы не могут взаимодействовать между собой без явного разрешения.

## Рекомендации

1. ✅ Использовать NetworkPolicy в production окружении
2. ✅ Комбинировать с RBAC для полной защиты
3. ✅ Регулярно аудировать политики
4. ✅ Мониторить отклонённые соединения
5. ✅ Документировать все исключения в политиках

## Требования для работы NetworkPolicy

- Minikube должен быть запущен с CNI плагином, поддерживающим NetworkPolicy (Calico, Cilium)
- По умолчанию Minikube использует kindnet, который не поддерживает NetworkPolicy полностью
- Для полноценной работы рекомендуется запустить Minikube с Calico:

```bash
minikube start --cni=calico
```

