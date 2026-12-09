output "vpc" {
  value = { main = { id = aws_vpc.main.id, cidr_block = aws_vpc.main.cidr_block } }
}

output "subnet" {
  value = {
    for name, subnet in aws_subnet.this : name => {
      id                = subnet.id
      cidr_block        = subnet.cidr_block
      availability_zone = subnet.availability_zone
    }
  }

  depends_on = [aws_route.public_internet, aws_route.private_egress, aws_route_table_association.subnet]
}
