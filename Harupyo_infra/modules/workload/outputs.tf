output "asg" {
  value = { web = { name = aws_autoscaling_group.web.name } }
}

output "launch_template" {
  value = {
    web = {
      id      = aws_launch_template.web.id
      version = aws_launch_template.web.latest_version
    }
  }
}
