module "network" {
  source    = "./modules/network"
  namespace = local.namespace
  vpc_cidr  = "10.52.0.0/16"

  subnets = {
    public-a  = { cidr = "10.52.0.0/24", az = "ap-northeast-2a", public = true }
    public-c  = { cidr = "10.52.1.0/24", az = "ap-northeast-2c", public = true }
    private-a = { cidr = "10.52.16.0/24", az = "ap-northeast-2a", public = false }
    private-c = { cidr = "10.52.17.0/24", az = "ap-northeast-2c", public = false }
  }
}

module "platform" {
  source               = "./modules/platform"
  namespace            = local.namespace
  vpc_id               = module.network.vpc["main"].id
  public_subnet_ids    = [for name in local.public_subnets : module.network.subnet[name].id]
  private_subnet_ids   = [for name in local.private_subnets : module.network.subnet[name].id]
  private_subnet_cidrs = { for name in local.private_subnets : name => module.network.subnet[name].cidr_block }
  allowed_cidr         = var.allowed_cidr
  service_port         = var.app_port
  health_path          = "/api/health"
}

module "workload" {
  source             = "./modules/workload"
  namespace          = local.namespace
  vpc_id             = module.network.vpc["main"].id
  private_subnet_ids = [for name in local.private_subnets : module.network.subnet[name].id]
  lb_security_group  = module.platform.alb["web"].security_group_id
  target_group_arn   = module.platform.target_group["web"].arn
  instance_profile   = module.platform.instance_profile["web"].name
  database           = module.platform.database["main"]
  service_port       = var.app_port
  profile            = var.app_profile
  instance_type      = var.instance_type
  deployment_version = var.deployment_version
}
