# ============================================================================
# МОДУЛЬ: ALB - ОСНОВНЫЕ РЕСУРСЫ
# ОПИСАНИЕ: Internet-facing ALB с базовой конфигурацией для интеграции с EKS
# ВЕРСИЯ: 1.0.0
# ПРИНЦИП: Безопасность по умолчанию, подготовка для AWS Load Balancer Controller
# ============================================================================

# ----------------------------------------------------------------------------
# 1. SECURITY GROUP ДЛЯ ALB
# ----------------------------------------------------------------------------
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Security group for Application Load Balancer"
  vpc_id      = var.vpc_id

  # Разрешаем входящий HTTP трафик из интернета (для production добавить HTTPS/ACM)
  ingress {
    description = "HTTP from Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Разрешаем исходящий трафик к EKS Node Group
  egress {
    description     = "Traffic to EKS Cluster"
    from_port       = 0
    to_port         = 0
    protocol        = "-1"
    security_groups = [var.cluster_security_group_id]
  }

  tags = merge(var.common_tags, { Name = "${var.project_name}-alb-sg" })
}

# ----------------------------------------------------------------------------
# 2. APPLICATION LOAD BALANCER
# ----------------------------------------------------------------------------
resource "aws_lb" "main" {
  name               = "${var.project_name}-alb"
  internal           = var.internal
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.public_subnet_ids

  # Оптимизация для микросервисов: таймаут 60 секунд (дефолт), включены логи доступа
  idle_timeout               = 60
  enable_deletion_protection = false # В production рекомендуется true
  enable_http2               = true

  tags = merge(var.common_tags, { Name = "${var.project_name}-alb" })
}

# ----------------------------------------------------------------------------
# 3. TARGET GROUP (Базовая, для интеграции с EKS Ingress или NodePort)
# ----------------------------------------------------------------------------
resource "aws_lb_target_group" "main" {
  name        = "${var.project_name}-tg"
  port        = 80
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "instance" # EKS NodePort использует тип instance

  health_check {
    enabled             = true
    healthy_threshold   = 2
    interval            = 30
    matcher             = "200"
    path                = "/health" # Стандартный healthcheck endpoint NestJS
    port                = "traffic-port"
    protocol            = "HTTP"
    timeout             = 5
    unhealthy_threshold = 2
  }

  # Стикли сессий отключены для stateless микросервисов
  stickiness {
    enabled = false
    type    = "lb_cookie"
  }

  tags = merge(var.common_tags, { Name = "${var.project_name}-tg" })
}

# ----------------------------------------------------------------------------
# 4. LISTENER (HTTP)
# ----------------------------------------------------------------------------
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }

  tags = merge(var.common_tags, { Name = "${var.project_name}-alb-http-listener" })
}
