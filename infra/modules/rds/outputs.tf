# ============================================================================
# МОДУЛЬ: RDS - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ОПИСАНИЕ: Экспорт данных для подключения приложения и настройки External Secrets
# ============================================================================

output "endpoint" {
  description = "Endpoint для подключения к базе данных (host:port)"
  value       = aws_db_instance.main.endpoint
}

output "address" {
  description = "Только адрес (host) базы данных"
  value       = aws_db_instance.main.address
}

output "port" {
  description = "Порт базы данных"
  value       = aws_db_instance.main.port
}

output "db_name" {
  description = "Имя базы данных"
  value       = aws_db_instance.main.db_name
}

output "username" {
  description = "Имя пользователя (не чувствительно, но скрываем для единообразия)"
  value       = aws_db_instance.main.username
  sensitive   = true
}

output "arn" {
  description = "ARN экземпляра RDS"
  value       = aws_db_instance.main.arn
}
