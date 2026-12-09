resource "aws_eip" "nat" {
  domain = "vpc"

  tags = { Name = "${var.namespace}-eip-nat" }
}

resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.this["public-a"].id

  tags = { Name = "${var.namespace}-natgw-main" }

  depends_on = [aws_internet_gateway.main]
}
