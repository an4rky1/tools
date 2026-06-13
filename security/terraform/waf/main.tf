# ============================================================================
# МОДУЛЬ: WAF - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Создание WebACL с правилами защиты от SQLi, XSS и Rate Limiting
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Security by Default (блокировка известных атак по умолчанию)
# ============================================================================

# ----------------------------------------------------------------------------
# 1. WEB ACL
# ----------------------------------------------------------------------------
resource "aws_wafv2_web_acl" "main" {
  name        = "${var.project_name}-web-acl"
  description = "WAF WebACL for NestJS microservices protection"
  scope       = var.scope

  # Правило по умолчанию: разрешать трафик (блокировка применяется на уровне правил)
  default_action {
    allow {}
  }

  # ----------------------------------------------------------------------------
  # ПРАВИЛО 1: AWS Managed Rules - Common Rule Set (SQLi, XSS, и др.)
  # ----------------------------------------------------------------------------
  rule {
    name     = "AWSManagedRulesCommonRuleSet"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWSManagedRulesCommonRuleSet"
      sampled_requests_enabled   = true
    }
  }

  # ----------------------------------------------------------------------------
  # ПРАВИЛО 2: Rate Limiting (защита от DDoS и брутфорса)
  # ----------------------------------------------------------------------------
  rule {
    name     = "RateLimitRule"
    priority = 2

    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = var.rate_limit
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "RateLimitRule"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${var.project_name}-web-acl-metrics"
    sampled_requests_enabled   = true
  }

  tags = var.common_tags
}

# ----------------------------------------------------------------------------
# 3. АССОЦИАЦИЯ WAF С РЕСУРСОМ (если ARN предоставлен)
# ----------------------------------------------------------------------------
resource "aws_wafv2_web_acl_association" "main" {
  count = var.resource_arn != "" ? 1 : 0

  resource_arn = var.resource_arn
  web_acl_arn  = aws_wafv2_web_acl.main.arn
}
