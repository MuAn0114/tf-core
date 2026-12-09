resource "aws_security_group" "alb" {
  name        = "${var.namespace}-sg-alb"
  description = "Allow HTTP from the lab client"
  vpc_id      = var.vpc_id

  tags = { Name = "${var.namespace}-sg-alb" }
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = var.allowed_cidr
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "alb_to_hosts" {
  for_each = var.private_subnet_cidrs

  security_group_id = aws_security_group.alb.id
  cidr_ipv4         = each.value
  ip_protocol       = "tcp"
  from_port         = var.service_port
  to_port           = var.service_port
}

resource "aws_lb" "web" {
  name               = "${var.namespace}-alb-web"
  load_balancer_type = "application"
  internal           = false
  subnets            = var.public_subnet_ids
  security_groups    = [aws_security_group.alb.id]

  tags = { Name = "${var.namespace}-alb-web" }
}

resource "aws_lb_target_group" "web" {
  name                 = "${var.namespace}-tg-web"
  vpc_id               = var.vpc_id
  protocol             = "HTTP"
  port                 = var.service_port
  target_type          = "instance"
  deregistration_delay = 30

  health_check {
    path                = var.health_path
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = { Name = "${var.namespace}-tg-web" }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.web.arn
  protocol          = "HTTP"
  port              = 80

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }
}
