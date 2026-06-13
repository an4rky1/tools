variable "project_name" {
  description = "Имя проекта"
  type        = string
}

variable "domain_name" {
  description = "Основной домен"
  type        = string
}

variable "alb_dns_name" {
  description = "DNS имя Application Load Balancer"
  type        = string
}

variable "alb_zone_id" {
  description = "Route53 Zone ID для ALB"
  type        = string
}
