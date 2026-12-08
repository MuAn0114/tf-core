resource "aws_security_group" "this" {
    name        = local.namespace

    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
    
    tags = {
        Name = "${local.namespace}-sg"
    }
}

resource "aws_security_group" "that" {
    name        = "${local.namespace}-that"

    egress {
        from_port   = 0
        to_port     = 0
        protocol    = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }

    tags = {
        Name = "${local.namespace}-that"
    }
}