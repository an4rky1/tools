# ============================================================================
# МОДУЛЬ: ELASTICACHE - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Redis Replication Group с поддержкой Multi-AZ
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Использование replication_group вместо cluster для простоты и HA
# ============================================================================

# ----------------------------------------------------------------------------
# 1. SUBNET GROUP
# ----------------------------------------------------------------------------
resource "aws_elasticache_subnet_group" "main" {
  name       = "${var.project_name}-redis-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-redis-subnet-group"
  })
}

# ----------------------------------------------------------------------------
# 2. PARAMETER GROUP
# ----------------------------------------------------------------------------
resource "aws_elasticache_parameter_group" "main" {
  name   = "${var.project_name}-redis-params"
  family = "redis7"

  parameter {
    name  = "maxmemory-policy"
    value = "allkeys-lru" # Оптимально для кэширования в NestJS
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-redis-params"
  })
}

# ----------------------------------------------------------------------------
# 3. REPLICATION GROUP (Redis)
# ----------------------------------------------------------------------------
resource "aws_elasticache_replication_group" "main" {
  replication_group_id = "${var.project_name}-redis"
  description          = "Redis replication group for ${var.project_name}"

  engine         = "redis"
  engine_version = var.engine_version
  node_type      = var.node_type

  # Для production: num_cache_clusters = 3 (1 primary, 2 replicas)
  num_cache_clusters         = var.cluster_mode_enabled ? 1 : 2
  automatic_failover_enabled = !var.cluster_mode_enabled # Включает Multi-AZ

  subnet_group_name    = aws_elasticache_subnet_group.main.name
  security_group_ids   = [var.cache_security_group_id]
  parameter_group_name = aws_elasticache_parameter_group.main.name

  # Безопасность
  at_rest_encryption_enabled = true
  transit_encryption_enabled = true

  # Обслуживание
  maintenance_window       = "sun:05:00-sun:06:00" # UTC, минимальная нагрузка
  snapshot_window          = "04:00-05:00"
  snapshot_retention_limit = 3 # Хранить снапшоты 3 дня

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-redis"
  })

  depends_on = [
    aws_elasticache_subnet_group.main,
    aws_elasticache_parameter_group.main
  ]
}
