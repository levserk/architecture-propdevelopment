# Задание 4: Защита доступа к кластеру Kubernetes

## Описание

Реализация ролевой модели доступа к Kubernetes для PropDevelopment с разграничением по доменам компании (Продажи, ЖКУ, Финансы, Дата).

## Файлы

- `roles-table.md` - таблица с описанием ролей и полномочий
- `create-users.sh` - скрипт создания пользователей
- `create-roles.sh` - скрипт создания ролей
- `bind-roles.sh` - скрипт привязки пользователей к ролям
- `*-role.yaml` - манифесты ролей Kubernetes

## Предварительные требования

- Установленный и запущенный Minikube
- kubectl настроенный на работу с Minikube

## Порядок выполнения

### 1. Запуск Minikube

```bash
minikube start
```

### 2. Создание пользователей

```bash
chmod +x create-users.sh
./create-users.sh
```

Создаёт 5 пользователей:

- `devops-admin` - DevOps инженер (cluster-admin)
- `sales-teamlead` - Тимлид домена продаж (domain-admin)
- `sales-developer` - Разработчик домена продаж (developer)
- `tenant-developer` - Разработчик домена ЖКУ (developer)
- `operations-manager` - Операционный менеджер (viewer)

### 3. Создание ролей

```bash
chmod +x create-roles.sh
./create-roles.sh
```

Создаёт namespace (sales, tenant, finance, data, infra) и применяет роли:

- `domain-admin` - полный доступ в namespace
- `developer` - разработка без доступа к secrets
- `viewer` - только просмотр
- `ci-cd` - для CI/CD систем

### 4. Привязка пользователей к ролям

```bash
chmod +x bind-roles.sh
./bind-roles.sh
```

Привязывает созданных пользователей к соответствующим ролям.

## Проверка

### Проверка от имени cluster-admin

```bash
kubectl config use-context devops-admin-context
kubectl get pods -A
kubectl get secrets -A
```

Должен иметь полный доступ.

### Проверка от имени developer

```bash
kubectl config use-context sales-developer-context
kubectl get pods -n sales
kubectl get secrets -n sales
```

Должен видеть pods, но не видеть secrets (ошибка доступа).

### Проверка от имени viewer

```bash
kubectl config use-context operations-manager-context
kubectl get pods -A
kubectl create deployment test --image=nginx -n sales
```

Должен видеть pods, но не может создавать ресурсы (ошибка доступа).

### Возврат к admin контексту

```bash
kubectl config use-context minikube
```

## Роли и полномочия

Подробное описание ролей см. в файле `roles-table.md`.

## Принципы безопасности

1. **Least Privilege** - минимальные необходимые права
2. **Namespace Isolation** - разграничение по доменам компании
3. **Secret Protection** - ограниченный доступ к secrets
4. **Audit Trail** - все действия логируются
5. **Separation of Duties** - разделение обязанностей
