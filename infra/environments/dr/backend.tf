# ============================================================================
# ОКРУЖЕНИЕ: DR — BACKEND
# ОПИСАНИЕ: Тот же S3 bucket, отдельный key для state DR региона
# ВЕРСИЯ: 1.0.0
# ============================================================================

terraform {
  backend "s3" {
    bucket = "nestjs-microservices-tf-state-123456789012"
    key    = "environments/dr/terraform.tfstate"
    region = "us-east-1"

    dynamodb_table = "nestjs-microservices-tf-locks"
    encrypt        = true
  }
}
