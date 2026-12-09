resource "aws_launch_template" "web" {
  name          = "${var.namespace}-lt-web"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  user_data     = base64encode(local.user_data)

  iam_instance_profile {
    name = var.instance_profile
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [aws_security_group.web.id]
  }

  block_device_mappings {
    device_name = "/dev/sda1"

    ebs {
      volume_type           = "gp3"
      volume_size           = 20
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name              = "${var.namespace}-ec2-asg"
      DeploymentVersion = var.deployment_version
    }
  }

  tags = { Name = "${var.namespace}-lt-web" }
}

resource "aws_autoscaling_group" "web" {
  name                      = "${var.namespace}-asg-web"
  vpc_zone_identifier       = var.private_subnet_ids
  target_group_arns         = [var.target_group_arn]
  min_size                  = 2
  desired_capacity          = 2
  max_size                  = 3
  health_check_type         = "ELB"
  health_check_grace_period = 420

  launch_template {
    id      = aws_launch_template.web.id
    version = tostring(aws_launch_template.web.latest_version)
  }

  instance_refresh {
    strategy = "Rolling"
    triggers = ["tag"]

    preferences {
      instance_warmup        = 60
      min_healthy_percentage = 100
      max_healthy_percentage = 150
      skip_matching          = true
    }
  }

  tag {
    key                 = "Name"
    value               = "${var.namespace}-ec2-asg"
    propagate_at_launch = true
  }

  tag {
    key                 = "DeploymentVersion"
    value               = var.deployment_version
    propagate_at_launch = true
  }

  tag {
    key                 = "Project"
    value               = var.namespace
    propagate_at_launch = true
  }

  tag {
    key                 = "ManagedBy"
    value               = "Terraform"
    propagate_at_launch = true
  }

  depends_on = [aws_vpc_security_group_ingress_rule.alb, aws_vpc_security_group_egress_rule.outbound]
}
