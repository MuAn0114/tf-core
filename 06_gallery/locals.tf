locals {
  org     = "tf-core"
  project = "gallery"

  namespace = "${local.org}-${local.project}"

  vpc = data.aws_vpc.default.id
  # IAM에 사용할 값
  iamrole = {
    name = "instance"

    # 신뢰 정책 (trust policy)
    assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

    # 권한 정책 (permission policy)
    policy_arn = data.aws_iam_policy.ssm_core.arn
  }

  # 인스턴스에 사용할 값
  instance = {
    name = "app"

    ami                         = data.aws_ami.amazon_linux.id
    instance_type               = var.instance_type
    associate_public_ip_address = true
    subnet_id                   = data.aws_subnets.default.ids[0]

    allow_access = {
      port        = var.service.port
      cidr_blocks = var.service.cidr_blocks
    }
  }
}
