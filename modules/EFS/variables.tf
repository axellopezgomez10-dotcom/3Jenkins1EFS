variable "vpc_id" {
  type = string
}

variable "sg_id" {
  type = map(string)
}


variable "subnet_id" {
  type = map(string)
  
}
