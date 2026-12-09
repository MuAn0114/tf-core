resource "aws_security_group" "web" {
  name        = "${var.namespace}-sg-asg"
  description = "Allow serving requests from the ALB only"
  vpc_id      = var.vpc_id

  tags = { Name = "${var.namespace}-sg-asg" }
}

resource "aws_vpc_security_group_ingress_rule" "alb" {
  security_group_id            = aws_security_group.web.id
  referenced_security_group_id = var.lb_security_group
  ip_protocol                  = "tcp"
  from_port                    = var.service_port
  to_port                      = var.service_port
}

resource "aws_vpc_security_group_egress_rule" "outbound" {
  security_group_id = aws_security_group.web.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
