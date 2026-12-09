resource "aws_security_group" "db" {
  name        = "${var.namespace}-sg-mysql"
  description = "Allow MySQL from private application subnets"
  vpc_id      = var.vpc_id

  tags = { Name = "${var.namespace}-sg-mysql" }
}

resource "aws_vpc_security_group_ingress_rule" "mysql" {
  for_each = var.private_subnet_cidrs

  security_group_id = aws_security_group.db.id
  cidr_ipv4         = each.value
  ip_protocol       = "tcp"
  from_port         = 3306
  to_port           = 3306
}

resource "aws_db_subnet_group" "main" {
  name       = "${var.namespace}-dbsubnet-main"
  subnet_ids = var.private_subnet_ids

  tags = { Name = "${var.namespace}-dbsubnet-main" }
}

resource "aws_db_parameter_group" "mysql" {
  name   = "${var.namespace}-mysql-tls"
  family = "mysql8.4"

  parameter {
    name         = "require_secure_transport"
    value        = "1"
    apply_method = "immediate"
  }
}

resource "aws_db_instance" "main" {
  identifier                  = "${var.namespace}-mysql"
  engine                      = "mysql"
  engine_version              = "8.4.13"
  engine_lifecycle_support    = "open-source-rds-extended-support-disabled"
  instance_class              = "db.t4g.micro"
  allocated_storage           = 20
  storage_type                = "gp3"
  storage_encrypted           = true
  db_name                     = "schedule"
  username                    = "harupyo_dbadmin"
  manage_master_user_password = true
  db_subnet_group_name        = aws_db_subnet_group.main.name
  parameter_group_name        = aws_db_parameter_group.mysql.name
  vpc_security_group_ids      = [aws_security_group.db.id]
  publicly_accessible         = false
  multi_az                    = false
  backup_retention_period     = 1
  skip_final_snapshot         = false
  final_snapshot_identifier   = "${var.namespace}-mysql-final"

  tags = { Name = "${var.namespace}-mysql" }
}

resource "aws_secretsmanager_secret" "app_db" {
  name = "${var.namespace}/day5/database-app"
}

ephemeral "random_password" "app_db" {
  length  = 40
  special = false
}

resource "aws_secretsmanager_secret_version" "app_db" {
  secret_id = aws_secretsmanager_secret.app_db.id
  secret_string_wo = jsonencode({
    username = "harupyo_app"
    password = ephemeral.random_password.app_db.result
  })
  secret_string_wo_version = 1
}
