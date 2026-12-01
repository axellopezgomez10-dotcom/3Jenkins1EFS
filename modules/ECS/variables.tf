variable "region" {
  type = string
  default = "eu-west-1"
}

variable "vpc_id" {
  type = string
}

variable "sg_id" {
  type = map(string)
}


variable "subnet_id" {
  type = map(string)
  
}

variable "repo_url" {
  type = string
  
}

variable "dns_url" {
  type = string
}

variable "servicio" {
  description = "Variables para crear el controller (1 de momento)"
  type = map(object({
    version = string
    cpu = optional(string, "1024")
    memory = optional(string, "2048")
  }))
  
}


variable "agents" {
  description = "Variables para crear varios agentes"
  type = map(object({
    cpu = optional(string, "1024")
    memory = optional(string, "2048")
  }))
  
}

variable "agent_secrets" {
  description = "ARN de los secretos de Jenkins Agents en Secrets Manager"
  type        = map(string)
}

variable "tg_arn" {
  type = string
}

variable "efs_id" {
  type = string
}
variable "ap_id" {
  type = string
}