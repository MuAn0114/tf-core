variable "namespace" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "lb_security_group" {
  type = string
}

variable "target_group_arn" {
  type = string
}

variable "instance_profile" {
  type = string
}

variable "database" {
  type = object({
    host              = string
    port              = number
    name              = string
    master_secret_arn = string
    app_secret_arn    = string
  })
}

variable "service_port" {
  type = number
}

variable "profile" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "deployment_version" {
  type = string
}
