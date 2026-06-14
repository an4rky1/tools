# ============================================================================
# МОДУЛЬ: Velero Backup (S3 + IAM)
# ОПИСАНИЕ: S3 bucket для бэкапов Kubernetes + IAM роль для Velero
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Шифрование, версионирование, минимальные права (IRSA)
# ============================================================================

locals {
  bucket_name = "${var.project_name}-velero-backups-${var.aws_account_id}"
}

# ----------------------------------------------------------------------------
# 1. S3 BUCKET ДЛЯ БЭКАПОВ
# ----------------------------------------------------------------------------
resource "aws_s3_bucket" "velero" {
  bucket = local.bucket_name
  tags = merge(var.common_tags, {
    Name = local.bucket_name
  })
}

resource "aws_s3_bucket_versioning" "velero" {
  bucket = aws_s3_bucket.velero.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "velero" {
  bucket = aws_s3_bucket.velero.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "aws:kms"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_public_access_block" "velero" {
  bucket = aws_s3_bucket.velero.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "velero" {
  bucket = aws_s3_bucket.velero.id
  rule {
    id     = "expire-old-backups"
    status = "Enabled"
    expiration {
      days = var.backup_retention_days
    }
    noncurrent_version_expiration {
      noncurrent_days = var.backup_retention_days
    }
  }
}

# ----------------------------------------------------------------------------
# 1b. S3 CROSS-REGION REPLICATION (DR)
# ----------------------------------------------------------------------------
resource "aws_iam_role" "replication" {
  count = var.replication_enabled ? 1 : 0

  name = "${var.project_name}-velero-replication-role"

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
  name  = "${var.project_name}-velero-replication-policy"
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
        Resource = aws_s3_bucket.velero.arn
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObjectVersionForReplication",
          "s3:GetObjectVersionAcl",
          "s3:GetObjectVersionTagging"
        ]
        Resource = "${aws_s3_bucket.velero.arn}/*"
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

resource "aws_s3_bucket_replication_configuration" "velero" {
  count = var.replication_enabled ? 1 : 0

  bucket = aws_s3_bucket.velero.id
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

  depends_on = [aws_s3_bucket_versioning.velero]
}

# ----------------------------------------------------------------------------
# 2. IAM ROLE ДЛЯ VELERO (IRSA)
# ----------------------------------------------------------------------------
resource "aws_iam_role" "velero" {
  name = "${var.project_name}-velero-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = var.oidc_provider_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${replace(var.oidc_provider_url, "https://", "")}:sub" = "system:serviceaccount:velero:velero"
            "${replace(var.oidc_provider_url, "https://", "")}:aud" = "sts.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = merge(var.common_tags, { Name = "${var.project_name}-velero-role" })
}

resource "aws_iam_role_policy" "velero" {
  name = "${var.project_name}-velero-policy"
  role = aws_iam_role.velero.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ]
        Resource = [
          aws_s3_bucket.velero.arn,
          "${aws_s3_bucket.velero.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "ec2:DescribeSnapshots",
          "ec2:CreateSnapshot",
          "ec2:DeleteSnapshot",
          "ec2:CreateTags",
          "ec2:DescribeVolumes",
          "ec2:DescribeInstances"
        ]
        Resource = "*"
      }
    ]
  })
}
