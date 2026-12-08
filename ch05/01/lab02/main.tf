module "workload" {
    source = "./modules/workload"

    namespace = local.namespace

    vpc_id = module.network.vpc_id
    subnet_id = module.network.subnet_id

    instance_iam_instance_profile = module.iam.iam_instance_profile
}

module "iam" {
    source = "./modules/iam"

    namespace = local.namespace
}

module "network" {
    source = "./modules/network"

    namespace = local.namespace
}