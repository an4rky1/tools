# ============================================================================
# ОКРУЖЕНИЕ: PRODUCTION - PROVIDER
# ОПИСАНИЕ: Стандартная конфигурация AWS провайдера для production среды
# ВЕРСИЯ: 1.0.0
# ПРИМЕЧАНИЕ: Креденшалы берутся из переменных окружения или AWS SSO/Profiles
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

  # В production используем стандартный механизм аутентификации AWS
  # (AWS_PROFILE, AWS_ACCESS_KEY_ID, или IAM Role через OIDC в CI/CD)

  # Добавляем default tags ко всем ресурсам, поддерживающим теги
  default_tags {
    tags = {
      Environment = "production"
      Project     = "nestjs-microservices"
      ManagedBy   = "Terraform"
      CostCenter  = "engineering"
    }
  }
}
