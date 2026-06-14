# ============================================================================
# МОДУЛЬ: ROUTE53 (Global) — Multi-Region Failover
# ОПИСАНИЕ: Primary ALB + DR ALB с health check и failover routing
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Active-Passive — трафик идёт в primary, при падении — в DR
# ============================================================================

data "aws_route53_zone" "main" {
  name = var.domain_name
}

# ----------------------------------------------------------------------------
# 1. HEALTH CHECK для primary endpoint
# ----------------------------------------------------------------------------
resource "aws_route53_health_check" "primary" {
  count = var.dr_enabled ? 1 : 0

  fqdn              = var.primary_alb_dns_name
  port              = 443
  type              = "HTTPS"
  resource_path     = "/health"
  failure_threshold = 3
  request_interval  = 30

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-primary-health-check"
  })
}

# ----------------------------------------------------------------------------
# 2. PRIMARY DNS RECORD (активный)
# ----------------------------------------------------------------------------
resource "aws_route53_record" "primary" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.primary_alb_dns_name
    zone_id                = var.primary_alb_zone_id
    evaluate_target_health = true
  }

  dynamic "failover_routing_policy" {
    for_each = var.dr_enabled ? [1] : []
    content {
      type = "PRIMARY"
    }
  }

  dynamic "health_check_id" {
    for_each = var.dr_enabled ? [aws_route53_health_check.primary[0].id] : []
    content {
      value = health_check_id.value
    }
  }

  set_identifier = "primary-${var.primary_region}"
}

# ----------------------------------------------------------------------------
# 3. DR DNS RECORD (пассивный, резервный)
# ----------------------------------------------------------------------------
resource "aws_route53_record" "dr" {
  count = var.dr_enabled ? 1 : 0

  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.dr_alb_dns_name
    zone_id                = var.dr_alb_zone_id
    evaluate_target_health = true
  }

  failover_routing_policy {
    type = "SECONDARY"
  }

  set_identifier = "dr-${var.dr_region}"
}
