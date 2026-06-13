# ============================================================================
# МОДУЛЬ: ROUTE53 (Global) - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Создание Alias записи, направляющей трафик на ALB
# ВЕРСИЯ: 1.0.0
# ============================================================================

data "aws_route53_zone" "main" {
  name = var.domain_name
}

resource "aws_route53_record" "alb_alias" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}
