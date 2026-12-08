output "instance" {
    value = aws_instance.ssm_test.id
}

output "instance_public_ip" {
    value = aws_instance.ssm_test.public_ip
}

output "instance_security_group_id" {
    value = aws_security_group.instance.id
}