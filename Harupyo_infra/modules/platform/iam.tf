data "aws_iam_policy_document" "ec2_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "web" {
  name               = "${var.namespace}-iamrole-web"
  assume_role_policy = data.aws_iam_policy_document.ec2_trust.json

  tags = { Name = "${var.namespace}-iamrole-web" }
}

resource "aws_iam_role_policy_attachment" "ssm" {
  role       = aws_iam_role.web.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

data "aws_iam_policy_document" "db_secrets" {
  statement {
    actions = ["secretsmanager:GetSecretValue"]
    resources = [
      aws_db_instance.main.master_user_secret[0].secret_arn,
      aws_secretsmanager_secret.app_db.arn
    ]
  }
}

resource "aws_iam_role_policy" "db_secrets" {
  name   = "read-harupyo-database-credentials"
  role   = aws_iam_role.web.id
  policy = data.aws_iam_policy_document.db_secrets.json
}

resource "aws_iam_instance_profile" "web" {
  name = "${var.namespace}-iamprofile-web"
  role = aws_iam_role.web.name

  tags = { Name = "${var.namespace}-iamprofile-web" }
}
