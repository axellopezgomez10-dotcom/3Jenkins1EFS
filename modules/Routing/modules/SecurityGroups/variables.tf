variable "security_groups" {
  description = "Creación de Security Groups"

  type = map(object({
    description = string

    ingress = list(object({
      rule_name  = string
      from_port  = number
      to_port    = number
      protocol   = string
      cidr_block = optional(string)
      source_sg  = optional(string)
      
    }))

    egress = list(object({
      rule_name      = string
      from_port      = number
      to_port        = number
      protocol       = string
      cidr_block     = optional(string)
      destination_sg = optional(string)
      
    }))
  }))
}

variable "vpc_id" {
  type = string
}
