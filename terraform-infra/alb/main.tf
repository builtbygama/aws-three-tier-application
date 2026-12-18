resource "aws_lb" "main" {
  name                             = "${local.common_tags.Project}-${var.name_prefix}-alb"
  internal                         = var.internal
  load_balancer_type               = "application"
  security_groups                  = [var.security_group_id] # Security Group ID(s), Should be a list.
  subnets                          = var.subnet_ids          # Public Subnet IDs, Should contain at least two subnets in different Availability Zones for an ALB.
  enable_deletion_protection       = var.enable_deletion_protection
  enable_http2                     = true
  enable_cross_zone_load_balancing = true
  idle_timeout                     = 60

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-${var.name_prefix}-alb"
    }
  )
}

resource "aws_lb_target_group" "main" {
  name     = "${local.common_tags.Project}-${var.name_prefix}-tg"
  port     = var.target_group_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    enabled             = true
    path                = "/health" # Health Check Path
    protocol            = "HTTP"
    matcher             = "200 - 299" # Success Code, Should be an HTTP status code.
    interval            = 30          # Interval (Seconds)
    timeout             = 5           # Timeout (Seconds)
    healthy_threshold   = 2           # number, consecutive health checks before AWS marks it as Healthy
    unhealthy_threshold = 3           # number, consecutive health checks before AWS marks it as Unhealthy
  }
  deregistration_delay = 30
  stickiness {
    type            = "lb_cookie"
    cookie_duration = 86400
    enabled         = true
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_tags.Project}-${var.name_prefix}-tg"
    }
  )

}


resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.main.arn
  }
  tags = merge(
    local.common_tags,
  )
}
