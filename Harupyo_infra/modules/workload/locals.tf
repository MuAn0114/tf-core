locals {
  user_data = templatefile("${path.module}/templates/user_data.sh.tpl", {
    repository          = "https://github.com/MuAn0114/harupyo.git"
    app_revision        = "6c41034232414f3f8e40330d2af7a39a474c47bc"
    database            = var.database
    region              = data.aws_region.current.region
    service_port        = var.service_port
    profile             = var.profile
    bootstrap_db_base64 = filebase64("${path.module}/templates/bootstrap_db.py")
  })
}
