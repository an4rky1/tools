# ============================================================================
# МОДУЛЬ: VPC - ВЫХОДНЫЕ ПАРАМЕТРЫ
# ОПИСАНИЕ: Экспорт критически важных идентификаторов для использования в других модулях (EKS, RDS)
# ВЕРСИЯ: 1.0.0
# ============================================================================

output "vpc_id" {
  description = "ID созданной VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Список ID публичных подсетей"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Список ID приватных подсетей"
  value       = aws_subnet.private[*].id
}

output "nat_gateway_id" {
  description = "ID NAT Gateway (если создан)"
  value       = var.enable_nat_gateway && var.single_nat_gateway ? aws_nat_gateway.main[0].id : null
}

output "igw_id" {
  description = "ID Internet Gateway"
  value       = aws_internet_gateway.main.id
}

output "private_route_table_id" {
  description = "ID таблицы маршрутизации для приватных подсетей"
  value       = aws_route_table.private.id
}
