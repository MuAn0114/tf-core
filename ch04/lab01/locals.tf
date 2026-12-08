locals {
  org     = "tf-core"
  project = "lab01"

  namespace = "${local.org}-${local.project}"

  s3_bucket = {
    bucket = "${local.namespace}-bucket"
    name   = "${local.namespace}-bucket"

    versioning_configuration = {
      status = "Enabled"
    }
  }

}