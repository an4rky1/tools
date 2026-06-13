# ============================================================================
# ОКРУЖЕНИЕ: PRODUCTION - BACKEND
# ОПИСАНИЕ: Удаленное хранение state-файла в S3 с блокировкой через DynamoDB
# ВЕРСИЯ: 1.0.0
# ПРИМЕЧАНИЕ: Бакет и таблица DynamoDB должны быть созданы заранее (bootstrap)
# ============================================================================

terraform {
  backend "s3" {
    # Имя бакета для хранения state (должен быть создан заранее)
    bucket = "nestjs-microservices-tf-state-prod-123456789012"
    # Путь к файлу состояния внутри бакета
    key    = "environments/production/terraform.tfstate"
    region = "us-east-1"

    # Таблица DynamoDB для предотвращения конкурентных изменений (state locking)
    dynamodb_table = "nestjs-microservices-tf-locks"

    # Включение шифрования state-файла на стороне сервера (SSE-S3)
    encrypt = true
  }
}
