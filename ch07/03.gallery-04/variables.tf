variable "env" {
  type = string
}

variable "infra_db_password" {
  type      = string
  sensitive = true

  validation {
    condition     = length(var.infra_db_password) >= 8
    error_message = "db_password는 8자 이상이어야 합니다."
  }
}

#
# lb variables
#
variable "infra_lb_listener_port" {
  type = number
}

#
# lt variables
#
variable "infra_lt_service_port" {
  type = number
}

variable "infra_lt_instance_type" {
  type = string
}

#
# asg variables
#
variable "infra_asg_deploy_version" {
  type = string
}

variable "infra_asg_max_size" {
  type = number
}

variable "infra_asg_min_size" {
  type = number
}

variable "infra_asg_desired_capacity" {
  type = number
}
