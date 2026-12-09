output "endpoint" {
  description = "Public listener address for the Harupyo ALB."
  value       = module.platform.alb["web"].url
}

output "deployment" {
  description = "AWS identifiers for verifying the ASG and ALB target health."
  value = {
    asg_name           = module.workload.asg["web"].name
    launch_template_id = module.workload.launch_template["web"].id
    launch_version     = module.workload.launch_template["web"].version
    target_group_arn   = module.platform.target_group["web"].arn
    db_id              = module.platform.database["main"].identifier
    version            = var.deployment_version
  }
}
