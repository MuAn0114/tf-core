resource "aws_s3_bucket" "this" {
  bucket = local.s3_bucket.bucket

  tags = {
    name = local.s3_bucket.name
  }

  lifecycle {
    prevent_destroy = true
  }
}