variable "namespace" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "private_subnet_cidrs" {
  type = map(string)
}

variable "allowed_cidr" {
  type = string
}

variable "service_port" {
  type = number
}

variable "health_path" {
  type = string
}
