variable "db_password" {
  type      = string
  sensitive = true

  validation {
    condition     = length(var.db_password) >= 4
    error_message = "db_password는 4자 이상이어야 합니다."
  }
}
