terraform {
  required_version = ">= 1.17.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "= 6.74.0"
    }
  }

  backend "s3" {
    bucket       = "tf-core-lab01-bucket"
    key          = "ch04/lab02/terraform.tfstate"
    region       = "ap-northeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
provider "aws" {
  region = "ap-northeast-2"
}