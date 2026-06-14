# ============================================================================
# МОДУЛЬ: ROUTE53 (Global) — ПЕРЕМЕННЫЕ
# ВЕРСИЯ: 1.0.0
# ============================================================================

variable "project_name" {
  description = "Имя проекта"
  type        = string
}

variable "domain_name" {
  description = "Основной домен (api.example.com)"
  type        = string
}

variable "primary_alb_dns_name" {
  description = "DNS имя ALB в primary регионе (us-east-1)"
  type        = string
}

variable "primary_alb_zone_id" {
  description = "Route53 Zone ID ALB в primary регионе"
  type        = string
}

variable "primary_region" {
  description = "Primary AWS регион"
  type        = string
  default     = "us-east-1"
}

variable "dr_enabled" {
  description = "Включить multi-region DNS failover"
  type        = bool
  default     = false
}

variable "dr_alb_dns_name" {
  description = "DNS имя ALB в DR регионе (us-west-2)"
  type        = string
  default     = ""
}

variable "dr_alb_zone_id" {
  description = "Route53 Zone ID ALB в DR регионе"
  type        = string
  default     = ""
}

variable "dr_region" {
  description = "DR AWS регион"
  type        = string
  default     = "us-west-2"
}

variable "common_tags" {
  description = "Общие теги"
  type        = map(string)
  default     = {}
}
