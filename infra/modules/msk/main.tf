# ============================================================================
# МОДУЛЬ: MSK - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Provisioned MSK Cluster с аутентификацией через IAM
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: IAM аутентификация предпочтительнее TLS для интеграции с EKS IRSA
# ============================================================================

# ----------------------------------------------------------------------------
# 1. MSK CLUSTER CONFIGURATION
# ----------------------------------------------------------------------------
resource "aws_msk_configuration" "main" {
  kafka_versions = [var.kafka_version]
  name           = "${var.project_name}-msk-config"

  server_properties = <<PROPERTIES
auto.create.topics.enable = false
default.replication.factor = 3
min.insync.replicas = 2
log.retention.hours = 168
PROPERTIES

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-msk-config"
  })
}

# ----------------------------------------------------------------------------
# 2. MSK CLUSTER
# ----------------------------------------------------------------------------
resource "aws_msk_cluster" "main" {
  cluster_name           = "${var.project_name}-kafka"
  kafka_version          = var.kafka_version
  number_of_broker_nodes = var.number_of_broker_nodes

  broker_node_group_info {
    instance_type   = var.broker_instance_type
    client_subnets  = var.private_subnet_ids
    security_groups = [var.msk_security_group_id]

    # Рекомендуемый объем хранилища на один брокер
    storage_info {
      ebs_storage_info {
        volume_size = 100 # ГБ
      }
    }
  }

  # Включаем шифрование в покое и при передаче
  encryption_info {
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster    = true
    }
    encryption_at_rest_kms_key_arn = aws_kms_key.msk.arn
  }

  # Аутентификация через IAM (идеально для EKS IRSA)
  client_authentication {
    sasl {
      iam = true
    }
  }

  configuration_info {
    arn      = aws_msk_configuration.main.arn
    revision = aws_msk_configuration.main.latest_revision
  }

  # Мониторинг
  open_monitoring {
    prometheus {
      jmx_exporter {
        enabled_in_broker = true
      }
      node_exporter {
        enabled_in_broker = true
      }
    }
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-kafka"
  })
}

# ----------------------------------------------------------------------------
# 3. KMS KEY FOR MSK ENCRYPTION
# ----------------------------------------------------------------------------
resource "aws_kms_key" "msk" {
  description             = "KMS key for MSK encryption at rest"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-msk-kms"
  })
}

resource "aws_kms_alias" "msk" {
  name          = "alias/${var.project_name}-msk"
  target_key_id = aws_kms_key.msk.key_id
}
