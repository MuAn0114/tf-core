variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "service" {
  type = object({
    port        = number
    cidr_blocks = list(string)
  })

  default = {
    port        = 8080
    cidr_blocks = ["0.0.0.0/0"]
  }
}