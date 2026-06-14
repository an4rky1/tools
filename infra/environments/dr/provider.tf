# ============================================================================
# ОКРУЖЕНИЕ: DR — PROVIDER
# ОПИСАНИЕ: us-west-2 (standby) + alias для us-east-1 (RDS replica source)
# ВЕРСИЯ: 1.0.0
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
  region = "us-west-2"

  default_tags {
    tags = {
      Environment = "dr"
      Project     = "nestjs-microservices"
      ManagedBy   = "Terraform"
    }
  }
}

# Alias для чтения primary RDS в us-east-1
provider "aws" {
  alias  = "primary"
  region = "us-east-1"
}
