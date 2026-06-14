# ============================================================================
# ОКРУЖЕНИЕ: LOCAL - PROVIDER
# ОПИСАНИЕ: Конфигурация AWS провайдера для перенаправления всех запросов в LocalStack
# ВЕРСИЯ: 1.0.0
# ПРИМЕЧАНИЕ: Отключаем проверки, которые не работают с LocalStack
# ============================================================================

terraform {
  required_version = ">= 1.5.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  # Фиктивные креденшалы для MiniStack
  access_key = "test"
  secret_key = "test"

  # Отключаем проверки, которые падают при работе с эмулятором
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true

  # MiniStack использует path-style для S3 (не virtual-hosted)
  s3_use_path_style = true

  # Перенаправляем все API-вызовы на локальный эмулятор
  endpoints {
    acm            = "http://localhost:4566"
    apigateway     = "http://localhost:4566"
    cloudformation = "http://localhost:4566"
    cloudwatch     = "http://localhost:4566"
    dynamodb       = "http://localhost:4566"
    ec2            = "http://localhost:4566"
    elasticache    = "http://localhost:4566"
    iam            = "http://localhost:4566"
    kms            = "http://localhost:4566"
    lambda         = "http://localhost:4566"
    rds            = "http://localhost:4566"
    route53        = "http://localhost:4566"
    s3             = "http://localhost:4566"
    secretsmanager = "http://localhost:4566"
    sns            = "http://localhost:4566"
    sqs            = "http://localhost:4566"
    sts            = "http://localhost:4566"
    # Примечание: EKS и MSK требуют LocalStack Pro для полноценной эмуляции,
    # но конфигурация провайдера остается единой для соблюдения DRY.
  }
}
