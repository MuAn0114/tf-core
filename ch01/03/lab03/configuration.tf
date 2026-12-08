terraform {
    required_providers {
        aws = {
            source = "hashicorp/aws"
            version = "= 6.74.0"
        }
    }
}


provider "aws" {
    region = "ap-northeast-2"
}

resource "aws_vpc" "main" {
    cidr_block = "10.244.0.0/16"
    enable_dns_hostnames = true
    enable_dns_support = true
}

output "vpc_id" {
    value = aws_vpc.main.id
}

output "vpc_arn" {
    value = aws_vpc.main.arn
}

output "vpc" {
    value = {
        id = aws_vpc.main.id
        arn = aws_vpc.main.arn
    }
}