# ============================================================================
# МОДУЛЬ: S3 - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: S3 Bucket с принудительным шифрованием, версионированием и блокировкой публичного доступа
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Security by Default (никакого публичного доступа, шифрование KMS)
# ============================================================================

locals {
  # Формируем глобально уникальное имя бакета
  bucket_name = "${var.project_name}-${var.environment}-${var.bucket_suffix}-${var.aws_account_id}"
}

# ----------------------------------------------------------------------------
# 1. S3 BUCKET
# ----------------------------------------------------------------------------
resource "aws_s3_bucket" "main" {
  bucket = local.bucket_name

  tags = merge(var.common_tags, {
    Name = local.bucket_name
  })
}

# ----------------------------------------------------------------------------
# 2. S3 VERSIONING
# ----------------------------------------------------------------------------
resource "aws_s3_bucket_versioning" "main" {
  bucket = aws_s3_bucket.main.id
  versioning_configuration {
    status = var.versioning_enabled ? "Enabled" : "Suspended"
  }
}

# ----------------------------------------------------------------------------
# 3. S3 SERVER-SIDE ENCRYPTION (SSE-KMS)
# ----------------------------------------------------------------------------
resource "aws_s3_bucket_server_side_encryption_configuration" "main" {
  bucket = aws_s3_bucket.main.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
    bucket_key_enabled = true # Снижает стоимость запросов к KMS
  }
}

# ----------------------------------------------------------------------------
# 4. S3 PUBLIC ACCESS BLOCK (КРИТИЧЕСКИ ВАЖНО ДЛЯ БЕЗОПАСНОСТИ)
# ----------------------------------------------------------------------------
resource "aws_s3_bucket_public_access_block" "main" {
  bucket = aws_s3_bucket.main.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ----------------------------------------------------------------------------
# 5. S3 CROSS-REGION REPLICATION (для DR)
# ----------------------------------------------------------------------------
resource "aws_iam_role" "replication" {
  count = var.replication_enabled ? 1 : 0

  name = "${var.project_name}-${var.bucket_suffix}-replication-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy" "replication" {
  count = var.replication_enabled ? 1 : 0
  name  = "${var.project_name}-${var.bucket_suffix}-replication-policy"
  role  = aws_iam_role.replication[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetReplicationConfiguration",
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.main.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObjectVersionForReplication",
          "s3:GetObjectVersionAcl",
          "s3:GetObjectVersionTagging"
        ]
        Resource = "${aws_s3_bucket.main.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:ReplicateObject",
          "s3:ReplicateDelete",
          "s3:ReplicateTags"
        ]
        Resource = "${var.replication_destination_bucket_arn}/*"
      }
    ]
  })
}

resource "aws_s3_bucket_replication_configuration" "main" {
  count = var.replication_enabled ? 1 : 0

  bucket = aws_s3_bucket.main.id
  role   = aws_iam_role.replication[0].arn

  rule {
    id     = "cross-region-replication"
    status = "Enabled"

    destination {
      bucket        = var.replication_destination_bucket_arn
      region        = var.replication_destination_region
      storage_class = "STANDARD"
    }
  }

  depends_on = [aws_s3_bucket_versioning.main]
}

# ----------------------------------------------------------------------------
# 6. S3 LIFECYCLE CONFIGURATION (Опционально, для оптимизации затрат)
# ----------------------------------------------------------------------------
resource "aws_s3_bucket_lifecycle_configuration" "main" {
  bucket = aws_s3_bucket.main.id

  # Правило: Перевод старых версий объектов в Glacier через 30 дней
  rule {
    id     = "archive-old-versions"
    status = "Enabled"

    noncurrent_version_expiration {
      noncurrent_days = 90 # Полное удаление версий старше 90 дней
    }

    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "GLACIER"
    }
  }
}
