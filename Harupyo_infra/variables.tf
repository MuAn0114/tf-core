variable "instance_type" {
  description = "EC2 instance type for the web and WAS containers."
  type        = string
  default     = "t3.medium"
  nullable    = false

  validation {
    condition     = contains(["t3.small", "t3.medium", "t3.large"], var.instance_type)
    error_message = "Choose t3.small, t3.medium, or t3.large."
  }
}

variable "app_port" {
  description = "Host port published by the Apache container on EC2."
  type        = number
  default     = 8080
  nullable    = false

  validation {
    condition     = var.app_port == floor(var.app_port) && var.app_port >= 1024 && var.app_port <= 65535
    error_message = "Use a whole-number port from 1024 to 65535."
  }
}

variable "allowed_cidr" {
  description = "The public IPv4 address of the browser accessing the app, in /32 notation."
  type        = string
  nullable    = false

  validation {
    condition     = can(cidrnetmask(var.allowed_cidr)) && endswith(var.allowed_cidr, "/32")
    error_message = "Enter one public IPv4 address in /32 notation."
  }
}

variable "app_profile" {
  description = "Spring Boot profile set by EC2 user data."
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = can(regex("^[A-Za-z0-9_-]+$", var.app_profile))
    error_message = "Use a non-empty profile with only letters, digits, underscores, or hyphens."
  }
}

variable "deployment_version" {
  description = "Release label propagated through the launch template and ASG."
  type        = string
  default     = "v2"
  nullable    = false

  validation {
    condition     = can(regex("^v[0-9]+$", var.deployment_version))
    error_message = "Use a release label such as v1 or v2."
  }
}
