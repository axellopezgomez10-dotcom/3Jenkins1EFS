variable "region" {
  type = string
  default = "eu-west-1"
}

variable "vpc_id" {
  type = string
}

variable "subnets" {
  description = "Creación de todas las subnets"
  type = map(object({
    cidr_block              = string
    availability_zone       = string
    map_public_ip_on_launch = optional(bool, false)
    Name                    = string
  }))
}

variable "balanceadores" {
  description = "Creación de los balanceadores"
  type = map(object({
    name               = optional(string)
    internal           = optional(bool, true)
    load_balancer_type = string
    security_groups    = string
    subnets            = list(string)
  }))
}

variable "listener" {
  description = "Creación de los listener para balanceadores"
  type = map(object({
    load_balancer = string
    protocol      = string
    #dentro de default action
    type         = optional(string, "forward")
  }))


}

variable "security_groups" {
  type = any
}

