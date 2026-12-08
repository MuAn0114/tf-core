resource "aws_vpc" "this" {
    
    cidr_block = "10.0.1.0/24"
    enable_dns_support = true
    enable_dns_hostnames = true

    tags = {
        Name = "${local.namespace}-vpc-${local.vpc.name}"
    }
}