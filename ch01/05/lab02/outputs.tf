output "instance" {
  value = aws_instance.app.id
}

output "instance_public_ip" {
  value = aws_instance.app.public_ip
}

output "instance_security_group_id" {
  value = aws_security_group.instance.id
}

output "subnets" {
  value = data.aws_subnets.default.ids[0]
}