resource "aws_security_group" "this" {
    name        = local.namespace
    description = "Security group for ${local.namespace}"
    vpc_id      = data.aws_vpc.default.id

    ingress {
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }
}