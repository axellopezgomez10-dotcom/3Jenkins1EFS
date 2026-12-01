#-----------VPC-----------
resource "aws_vpc" "vpc-agomgome" {
  cidr_block           = "10.3.0.0/16"
  instance_tenancy     = "default"
  enable_dns_support   = "true"
  enable_dns_hostnames = "true"

  tags = {
    Student = "agomgome",
    Name    = "vpc-agomgome"
  }
}

#----------MODULO ECR------------
module "ecr" {
  source = "./modules/ECR-IMAGES"
}

#----------MODULO ROUTING------------
module "Routing" {
  source        = "./modules/Routing"
  subnets       = var.Routing.subnets
  balanceadores = var.Routing.balanceadores
  listener      = var.Routing.listener

  #Para el submodulo security groups
  security_groups = var.Routing.security_groups
  vpc_id          = aws_vpc.vpc-agomgome.id
}

#----------MODULO ECS------------
module "ecs" {
  source        = "./modules/ECS"
  servicio      = var.ecs.servicio
  agents        = var.ecs.agents
  agent_secrets = var.ecs.agent_secrets

  vpc_id    = aws_vpc.vpc-agomgome.id
  subnet_id = module.Routing.subnet_id
  sg_id     = module.Routing.sg_id
  repo_url  = module.ecr.url
  tg_arn    = module.Routing.tg_arn
  efs_id    = module.efs.efs_id
  ap_id     = module.efs.ap_id
  dns_url   = module.Routing.dns_url
}

#----------MODULO EFS------------
module "efs" {
  source = "./modules/EFS"

  vpc_id    = aws_vpc.vpc-agomgome.id
  subnet_id = module.Routing.subnet_id
  sg_id     = module.Routing.sg_id
}