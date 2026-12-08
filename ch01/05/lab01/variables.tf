variable "instance_type" {
  type        = string
  default     = "t3.small"

  validation {
    condition = contains(["t3.small"], var.instance_type)
    error_message = "instance_type은 t3.small 만 가능합니다."    
  }
}

variable "service" {
  type = object({
    port        = number
    cidr_blocks = list(string)
  })

  default = {
    port        = 80
    cidr_blocks = ["0.0.0.0/0"]
  }
}