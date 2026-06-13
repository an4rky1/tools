# Terraform Module: RDS (PostgreSQL)

Модуль создаёт production-ready кластер PostgreSQL с поддержкой Multi-AZ, шифрованием, автоматическим бэкапом и оптимизированными параметрами.

## 📥 Входные переменные (Inputs)

| Name                         | Description                        | Type           | Default                  | Required |
| ---------------------------- | ---------------------------------- | -------------- | ------------------------ | :------: |
| `project_name`               | Имя проекта для нейминга и тегов   | `string`       | `"nestjs-microservices"` |    no    |
| `vpc_id`                     | ID VPC для размещения подсетей     | `string`       | n/a                      | **yes**  |
| `private_subnet_ids`         | Список приватных подсетей (мин. 2) | `list(string)` | n/a                      | **yes**  |
| `database_security_group_id` | SG, разрешающий доступ к БД        | `string`       | n/a                      | **yes**  |
| `instance_class`             | Класс инстанса (dev/prod)          | `string`       | `"db.t3.micro"`          |    no    |
| `multi_az`                   | Включить Multi-AZ развертывание    | `bool`         | `false`                  |    no    |
| `storage_allocated`          | Начальный размер диска в ГБ        | `number`       | `20`                     |    no    |

## 📤 Выходные параметры (Outputs)

| Name       | Description                               |
| ---------- | ----------------------------------------- |
| `endpoint` | Полный endpoint подключения (`host:port`) |
| `address`  | Только хост БД                            |
| `port`     | Порт PostgreSQL                           |
| `db_name`  | Имя созданной базы                        |
| `arn`      | ARN инстанса RDS                          |

## 💡 Пример использования

```hcl
module "rds" {
  source = "./modules/rds"

  project_name             = "nestjs-microservices"
  vpc_id                   = module.vpc.vpc_id
  private_subnet_ids       = module.vpc.private_subnet_ids
  database_security_group_id = module.security_groups.rds_sg_id

  instance_class = var.db_instance_class
  multi_az       = var.db_multi_az
}
```
