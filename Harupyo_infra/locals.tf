locals {
  org       = "tf-core"
  project   = "harupyo"
  namespace = local.project

  public_subnets  = ["public-a", "public-c"]
  private_subnets = ["private-a", "private-c"]
}
