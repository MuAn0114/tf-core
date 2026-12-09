output "alb" {
  value = {
    web = {
      url               = "http://${aws_lb.web.dns_name}"
      security_group_id = aws_security_group.alb.id
    }
  }
}

output "target_group" {
  value = { web = { arn = aws_lb_target_group.web.arn } }

  depends_on = [aws_lb_listener.http]
}

output "instance_profile" {
  value = { web = { name = aws_iam_instance_profile.web.name } }

  depends_on = [aws_iam_role_policy.db_secrets, aws_iam_role_policy_attachment.ssm]
}

output "database" {
  value = {
    main = {
      identifier        = aws_db_instance.main.identifier
      host              = aws_db_instance.main.address
      port              = aws_db_instance.main.port
      name              = aws_db_instance.main.db_name
      master_secret_arn = aws_db_instance.main.master_user_secret[0].secret_arn
      app_secret_arn    = aws_secretsmanager_secret.app_db.arn
    }
  }

  depends_on = [aws_secretsmanager_secret_version.app_db, aws_vpc_security_group_ingress_rule.mysql]
}
